import 'dart:math';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/atomic_ops_service.dart';
import '../services/elevenlabs_stt_service.dart';
import '../services/gnani_stt_service.dart';
import '../services/guardrail_verifier_service.dart';
import '../services/order_extractor_service.dart';
import '../services/shop_auth_guard.dart';

/// Voice and text draft-capture endpoint implementing the ShopSaathi AI pipeline:
/// Gnani Vachana STT v3 -> Structured Extractor -> Guardrail Verifier -> DraftAction.
class CaptureEndpoint extends Endpoint {
  static const int maxAudioBytes = 5242880; // 5 MB
  static const int maxRawTextLength = 4000;
  static const Set<String> _allowedSourceTypes = {
    'voice',
    'whatsapp_paste',
    'manual',
  };

  @override
  bool get requireLogin => true;

  /// Parses a pasted WhatsApp message or manual text entry into a pending [DraftAction].
  Future<DraftAction> submitTextDraft(
    Session session,
    String rawText, {
    String sourceType = 'whatsapp_paste',
  }) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final shopId = shop.id!;

    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Please enter or paste a message first.');
    }
    if (trimmed.length > maxRawTextLength) {
      throw ArgumentError(
        'Message is too long (max $maxRawTextLength characters).',
      );
    }

    final normalizedSource = _allowedSourceTypes.contains(sourceType)
        ? sourceType
        : 'whatsapp_paste';

    return _buildAndSaveDraft(
      session,
      shopId: shopId,
      sourceType: normalizedSource,
      rawText: trimmed,
      audioStoragePath: null,
    );
  }

  /// Accepts recorded voice audio bytes, transcribes via Gnani Vachana STT v3
  /// with live shop keyterms, verifies extracted items, and stores a pending [DraftAction].
  Future<DraftAction> submitVoiceDraft(
    Session session,
    ByteData audioBytes,
    String fileExtension, {
    String? languageCode,
  }) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final shopId = shop.id!;

    final byteLength = audioBytes.lengthInBytes;
    if (byteLength == 0) {
      throw ArgumentError('Audio recording is empty.');
    }
    if (byteLength > maxAudioBytes) {
      throw ArgumentError(
        'Audio file exceeds the 5 MB limit ($byteLength bytes received).',
      );
    }

    final normalizedExt = GnaniSttService.normalizeExtension(fileExtension);
    final uint8Bytes = audioBytes.buffer.asUint8List(
      audioBytes.offsetInBytes,
      byteLength,
    );

    // Best-effort upload to Serverpod storage; never fail draft creation if
    // storage backend is not configured in a local/test environment.
    String? savedStoragePath;
    try {
      final rand = Random.secure().nextInt(1 << 20).toRadixString(16);
      final candidatePath =
          'shops/$shopId/voice/${DateTime.now().millisecondsSinceEpoch}_$rand$normalizedExt';
      await session.storage.storeFile(
        storageId: 'private',
        path: candidatePath,
        byteData: audioBytes,
      );
      savedStoragePath = candidatePath;
    } catch (e) {
      session.log(
        'Optional audio storage skipped for shop $shopId: $e',
        level: LogLevel.warning,
      );
    }

    final products = await Product.db.find(
      session,
      where: (t) => t.shopId.equals(shopId),
      orderBy: (t) => t.name,
    );
    final customers = await Customer.db.find(
      session,
      where: (t) => t.shopId.equals(shopId),
      orderBy: (t) => t.name,
    );

    String transcript;
    if (ElevenLabsSttService.isConfigured(session)) {
      final sttResult = await ElevenLabsSttService.transcribe(
        session,
        audioBytes: uint8Bytes,
        fileExtension: normalizedExt,
        languageCode: languageCode,
      );
      transcript = sttResult.transcript;
    } else {
      final keyterms = GnaniSttService.buildShopKeyterms(
        products: products,
        customers: customers,
      );
      final sttResult = await GnaniSttService.transcribe(
        session,
        audioBytes: uint8Bytes,
        fileExtension: normalizedExt,
        languageCode: languageCode,
        keyterms: keyterms,
      );
      transcript = sttResult.transcript;
    }

    return _buildAndSaveDraft(
      session,
      shopId: shopId,
      sourceType: 'voice',
      rawText: transcript,
      audioStoragePath: savedStoragePath,
      preloadedProducts: products,
      preloadedCustomers: customers,
    );
  }

  /// Lists all pending drafts for the authenticated shop, newest first.
  Future<List<DraftAction>> listPendingDrafts(Session session) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final shopId = shop.id!;

    return DraftAction.db.find(
      session,
      where: (t) => t.shopId.equals(shopId) & t.status.equals('pending'),
      orderBy: (t) => t.createdAt.desc(),
    );
  }

  /// Dismisses a pending draft belonging to the caller's shop.
  Future<DraftAction> dismissDraft(Session session, int draftId) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final existing = await DraftAction.db.findById(session, draftId);
    if (existing == null) {
      throw StateError('Draft #$draftId not found.');
    }
    ShopAuthGuard.assertSameShop(shop, existing.shopId, entity: 'draft');

    if (existing.status == 'dismissed') {
      return existing;
    }
    if (existing.status == 'confirmed') {
      throw StateError(
        'Draft #$draftId has already been confirmed and cannot be dismissed. '
        'Use Undo from Activity Log instead.',
      );
    }

    existing.status = 'dismissed';
    final updated = await DraftAction.db.updateRow(session, existing);

    await _emitSyncEvent(
      session,
      shopId: shop.id!,
      eventType: 'draft_dismissed',
      entityId: updated.id,
      summary: 'Dismissed draft #${updated.id}',
    );
    return updated;
  }

  /// Commits a reviewed draft atomically via [AtomicOpsService.confirmDraftAction].
  Future<ActivityLog> confirmDraft(
    Session session,
    DraftCommitInput input,
  ) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final actorId = ShopAuthGuard.requireUserId(session);
    return AtomicOpsService.confirmDraftAction(
      session,
      shopId: shop.id!,
      actorId: actorId,
      input: input,
    );
  }

  Future<DraftAction> _buildAndSaveDraft(
    Session session, {
    required int shopId,
    required String sourceType,
    required String rawText,
    required String? audioStoragePath,
    List<Product>? preloadedProducts,
    List<Customer>? preloadedCustomers,
  }) async {
    final products = preloadedProducts ??
        await Product.db.find(
          session,
          where: (t) => t.shopId.equals(shopId),
          orderBy: (t) => t.name,
        );
    final customers = preloadedCustomers ??
        await Customer.db.find(
          session,
          where: (t) => t.shopId.equals(shopId),
          orderBy: (t) => t.name,
        );

    final extraction = await OrderExtractorService.extract(
      session,
      rawText: rawText,
      productHints: products.map((p) => p.name).toList(),
      customerHints: customers.map((c) => c.name).toList(),
    );

    final verification = GuardrailVerifierService.verify(
      extraction: extraction,
      products: products,
      customers: customers,
    );

    final inserted = await DraftAction.db.insertRow(
      session,
      DraftAction(
        shopId: shopId,
        sourceType: sourceType,
        rawText: rawText,
        audioStoragePath: audioStoragePath,
        intentType: extraction.intentType,
        parsedJson: verification.parsedJson,
        warningsJson: verification.warningsJson,
        confidence: verification.confidence,
        parserUsed: extraction.parserUsed,
        status: 'pending',
        createdAt: DateTime.now().toUtc(),
      ),
    );

    await _emitSyncEvent(
      session,
      shopId: shopId,
      eventType: 'draft_created',
      entityId: inserted.id,
      summary: 'New $sourceType draft ready for review (#${inserted.id})',
    );

    return inserted;
  }

  Future<void> _emitSyncEvent(
    Session session, {
    required int shopId,
    required String eventType,
    int? entityId,
    required String summary,
  }) async {
    try {
      await session.messages.postMessage(
        ShopAuthGuard.shopEventChannel(shopId),
        SyncEvent(
          eventType: eventType,
          entityId: entityId,
          summary: summary,
          timestamp: DateTime.now().toUtc(),
        ),
      );
    } catch (e) {
      session.log(
        'Failed to broadcast $eventType for shop $shopId: $e',
        level: LogLevel.warning,
      );
    }
  }
}
