import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';

import '../client.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/status_widgets.dart';
import '../models/draft_view_model.dart';
import '../providers/shop_providers.dart';
import '../services/audio_recorder_service.dart';

const List<(String, String)> _captureLanguages = [
  ('indic-auto', 'Auto (Hinglish)'),
  ('hi-IN', 'Hindi'),
  ('en-IN', 'English'),
  ('ta-IN', 'Tamil'),
  ('te-IN', 'Telugu'),
  ('kn-IN', 'Kannada'),
  ('mr-IN', 'Marathi'),
];

const List<(String, String)> _sampleWhatsAppChips = [
  (
    'Hinglish Order',
    'Ramesh bhai ke liye 2 Aashirvaad atta aur 1 Fortune tel bhej do',
  ),
  (
    'Udhaar Order',
    'Sharma ji ko 2 kg chini, 1 Tata namak aur 2 Amul doodh udhaar mein likh do',
  ),
  (
    'Payment Received',
    'Verma ji se ₹500 udhaar jama ho gaya UPI se',
  ),
  (
    'Restock',
    'Stock aaya: 10 Amul Taaza milk aur 5 Fortune Sunlite oil refill kar do',
  ),
];

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  final TextEditingController _pasteCtrl = TextEditingController();
  final AudioRecorderService _recorder = AudioRecorderService();

  bool _isSubmittingText = false;
  bool _isRecording = false;
  bool _isUploadingVoice = false;
  int _recordSeconds = 0;
  double _amplitudeNorm = 0.0;
  Timer? _recordTimer;
  StreamSubscription<Amplitude>? _ampSub;
  String? _captureFeedback;
  bool _captureFeedbackIsError = false;

  @override
  void dispose() {
    _pasteCtrl.dispose();
    _recordTimer?.cancel();
    _ampSub?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  void _setFeedback(String message, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      _captureFeedback = message;
      _captureFeedbackIsError = isError;
    });
  }

  Future<void> _submitText({String? overrideText}) async {
    final text = (overrideText ?? _pasteCtrl.text).trim();
    if (text.isEmpty) {
      _setFeedback('Paste or type a WhatsApp order message first.', isError: true);
      return;
    }
    if (_isSubmittingText) return;

    setState(() {
      _isSubmittingText = true;
      _captureFeedback = null;
    });
    try {
      await client.capture.submitTextDraft(
        text,
        sourceType: 'whatsapp_paste',
      );
      if (overrideText == null) {
        _pasteCtrl.clear();
      }
      ref.invalidate(pendingDraftsProvider);
      ref.invalidate(pulseSummaryProvider);
      _setFeedback('Draft ready below. Review stock & warnings, then tap Confirm.');
    } catch (e) {
      _setFeedback(humanizeError(e), isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSubmittingText = false);
      }
    }
  }

  Future<void> _toggleRecording() async {
    if (_isUploadingVoice) return;
    if (_isRecording) {
      await _stopAndUploadVoice();
      return;
    }

    // Friendly explanation modal before triggering the OS permission prompt.
    final alreadyAllowed = await _recorder.hasPermissionWithoutPrompt();
    if (!alreadyAllowed) {
      if (!mounted) return;
      final proceed = await showMicPermissionDialog(context);
      if (!proceed) return;
      final granted = await _recorder.requestPermission();
      if (!granted) {
        _setFeedback(
          'Microphone permission was denied. You can enable it in browser/device settings or paste a message instead.',
          isError: true,
        );
        return;
      }
    }

    try {
      await _recorder.start();
      _recordSeconds = 0;
      _amplitudeNorm = 0;
      _recordTimer?.cancel();
      _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _recordSeconds++);
        if (_recordSeconds >= 45) {
          _stopAndUploadVoice();
        }
      });
      _ampSub?.cancel();
      _ampSub = _recorder.amplitudeStream().listen((amp) {
        if (!mounted) return;
        // Convert dBFS (-60..0) into smooth 0..1 level for visual feedback.
        final norm = ((amp.current + 55) / 55).clamp(0.0, 1.0);
        setState(() => _amplitudeNorm = norm);
      });
      setState(() {
        _isRecording = true;
        _captureFeedback = null;
      });
    } catch (e) {
      _setFeedback(
        'Could not start microphone: ${humanizeError(e)} You can use the WhatsApp paste box below anytime.',
        isError: true,
      );
    }
  }

  Future<void> _cancelRecording() async {
    _recordTimer?.cancel();
    _ampSub?.cancel();
    await _recorder.cancel();
    if (!mounted) return;
    setState(() {
      _isRecording = false;
      _recordSeconds = 0;
      _amplitudeNorm = 0;
    });
  }

  Future<void> _stopAndUploadVoice() async {
    _recordTimer?.cancel();
    _ampSub?.cancel();
    setState(() {
      _isRecording = false;
      _isUploadingVoice = true;
      _captureFeedback = null;
    });

    try {
      final wavBytes = await _recorder.stopAndBuildWav();
      final language = ref.read(captureLanguageProvider);
      await client.capture.submitVoiceDraft(
        wavBytes,
        'wav',
        languageCode: language,
      );
      ref.invalidate(pendingDraftsProvider);
      ref.invalidate(pulseSummaryProvider);
      _setFeedback(
        'Voice note transcribed into a draft below. Check matches before confirming.',
      );
    } catch (e) {
      final message = humanizeError(e);
      if (message.toLowerCase().contains('gnani') ||
          message.toLowerCase().contains('api key') ||
          message.toLowerCase().contains('configured')) {
        _setFeedback(
          'Voice STT is not configured on this server yet (missing Gnani API key). Use the WhatsApp paste box or sample chips below!',
          isError: true,
        );
      } else {
        _setFeedback(message, isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingVoice = false;
          _recordSeconds = 0;
          _amplitudeNorm = 0;
        });
      }
    }
  }

  Future<void> _handleConfirmUndo(int activityId, String summary) async {
    try {
      await client.shop.undoActivity(activityId);
      invalidateShopData(ref);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reverted: $summary'),
            backgroundColor: ShopColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Undo failed: ${humanizeError(e)}'),
            backgroundColor: ShopColors.terracotta,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final draftsAsync = ref.watch(pendingDraftsProvider);
    final products = ref.watch(allProductsProvider).value ?? const <Product>[];
    final language = ref.watch(captureLanguageProvider);
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    final captureCard = SectionCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Capture Order, Restock or Payment',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Nothing changes live stock or khata until you review & tap Confirm.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Language selector chip
              PopupMenuButton<String>(
                tooltip: 'Voice language',
                initialValue: language,
                onSelected: (code) =>
                    ref.read(captureLanguageProvider.notifier).select(code),
                itemBuilder: (_) => _captureLanguages
                    .map(
                      (l) => PopupMenuItem(
                        value: l.$1,
                        child: Text(l.$2),
                      ),
                    )
                    .toList(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: ShopColors.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: ShopColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.translate_rounded,
                        size: 14,
                        color: ShopColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _captureLanguages
                            .firstWhere(
                              (l) => l.$1 == language,
                              orElse: () => _captureLanguages.first,
                            )
                            .$2,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ShopColors.primary,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 16,
                        color: ShopColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Dual capture panel
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 240,
                  child: _buildVoiceTile(theme),
                ),
                const SizedBox(width: 14),
                Expanded(child: _buildPasteTile(theme)),
              ],
            )
          else ...[
            _buildVoiceTile(theme),
            const SizedBox(height: 12),
            _buildPasteTile(theme),
          ],

          const SizedBox(height: 12),
          Text(
            'Quick sample messages (1-tap test)',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: ShopColors.inkMuted,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _sampleWhatsAppChips.map((sample) {
              return ActionChip(
                avatar: const Icon(
                  Icons.bolt_rounded,
                  size: 15,
                  color: ShopColors.primary,
                ),
                label: Text(sample.$1),
                onPressed: _isSubmittingText
                    ? null
                    : () {
                        _pasteCtrl.text = sample.$2;
                        _submitText(overrideText: sample.$2);
                      },
              );
            }).toList(),
          ),

          if (_captureFeedback != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: _captureFeedbackIsError
                    ? ShopColors.terracottaSoft
                    : ShopColors.forestSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _captureFeedbackIsError
                      ? const Color(0xFFFDBA74)
                      : const Color(0xFF86EFAC),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _captureFeedbackIsError
                        ? Icons.info_outline_rounded
                        : Icons.check_circle_outline_rounded,
                    size: 18,
                    color: _captureFeedbackIsError
                        ? ShopColors.terracotta
                        : ShopColors.forest,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _captureFeedback!,
                      style: TextStyle(
                        fontSize: 13,
                        color: _captureFeedbackIsError
                            ? const Color(0xFF7C2D12)
                            : const Color(0xFF14532D),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    return RefreshIndicator(
      color: ShopColors.primary,
      onRefresh: () async {
        ref.invalidate(pendingDraftsProvider);
        ref.invalidate(allProductsProvider);
        await ref.read(pendingDraftsProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          ResponsivePageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                captureCard,
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      'Pending Drafts',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(width: 8),
                    if ((draftsAsync.value?.length ?? 0) > 0)
                      StatusBadge.warning(
                        '${draftsAsync.value!.length} awaiting review',
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                draftsAsync.when(
                  loading: () => const LoadingShimmerList(
                    itemCount: 2,
                    height: 180,
                  ),
                  error: (err, _) => ErrorStateView(
                    error: err,
                    onRetry: () => ref.invalidate(pendingDraftsProvider),
                  ),
                  data: (drafts) {
                    if (drafts.isEmpty) {
                      return const EmptyStateView(
                        icon: Icons.inbox_outlined,
                        title: 'Inbox is clear',
                        message:
                            'Tap Record Voice or try one of the WhatsApp sample chips above to see live draft verification.',
                      );
                    }
                    return Column(
                      children: drafts.map((draft) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _DraftActionCard(
                            key: ValueKey('draft-${draft.id}'),
                            draft: draft,
                            catalogProducts: products,
                            onDismissed: () {
                              ref.invalidate(pendingDraftsProvider);
                              ref.invalidate(pulseSummaryProvider);
                            },
                            onConfirmed: (activityLog) {
                              invalidateShopData(ref);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  duration: const Duration(seconds: 6),
                                  content: Text(activityLog.summary),
                                  action: activityLog.id != null
                                      ? SnackBarAction(
                                          label: 'UNDO',
                                          onPressed: () => _handleConfirmUndo(
                                            activityLog.id!,
                                            activityLog.summary,
                                          ),
                                        )
                                      : null,
                                ),
                              );
                            },
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceTile(ThemeData theme) {
    final bgColor = _isRecording
        ? ShopColors.terracottaSoft
        : ShopColors.primarySoft;
    final borderColor = _isRecording
        ? ShopColors.terracottaBorder
        : ShopColors.primary.withValues(alpha: 0.25);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(ShopSpacing.radiusMd),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isRecording
                      ? ShopColors.terracotta
                      : ShopColors.primary,
                  boxShadow: _isRecording
                      ? [
                          BoxShadow(
                            color: ShopColors.terracotta.withValues(
                              alpha: 0.25 + _amplitudeNorm * 0.3,
                            ),
                            blurRadius: 10 + _amplitudeNorm * 10,
                            spreadRadius: 2 + _amplitudeNorm * 4,
                          ),
                        ]
                      : null,
                ),
                child: IconButton(
                  tooltip: _isRecording ? 'Stop & transcribe' : 'Record voice',
                  onPressed: _isUploadingVoice ? null : _toggleRecording,
                  icon: _isUploadingVoice
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          _isRecording
                              ? Icons.stop_rounded
                              : Icons.mic_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isUploadingVoice
                          ? 'Transcribing...'
                          : (_isRecording
                                ? 'Listening ${_recordSeconds}s'
                                : 'Tap to Record Voice'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: _isRecording
                            ? ShopColors.terracotta
                            : ShopColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _isRecording
                          ? 'Tap stop when finished'
                          : 'Hinglish & regional notes',
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_isRecording) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _amplitudeNorm.clamp(0.08, 1.0),
                minHeight: 5,
                backgroundColor: Colors.white.withValues(alpha: 0.7),
                color: ShopColors.terracotta,
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: _cancelRecording,
              child: const Text('Cancel recording'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPasteTile(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _pasteCtrl,
          minLines: 2,
          maxLines: 4,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _submitText(),
          decoration: const InputDecoration(
            hintText:
                'Paste WhatsApp message (e.g. "Ramesh bhai ke liye 2 atta aur 1 oil udhaar")',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: _isSubmittingText ? null : () => _submitText(),
            icon: _isSubmittingText
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.auto_fix_high_rounded, size: 18),
            label: Text(
              _isSubmittingText ? 'Parsing...' : 'Parse into Draft',
            ),
          ),
        ),
      ],
    );
  }
}

class _DraftActionCard extends StatefulWidget {
  const _DraftActionCard({
    super.key,
    required this.draft,
    required this.catalogProducts,
    required this.onDismissed,
    required this.onConfirmed,
  });

  final DraftAction draft;
  final List<Product> catalogProducts;
  final VoidCallback onDismissed;
  final void Function(ActivityLog log) onConfirmed;

  @override
  State<_DraftActionCard> createState() => _DraftActionCardState();
}

class _DraftActionCardState extends State<_DraftActionCard> {
  late ParsedDraftData _parsed;
  late TextEditingController _customerCtrl;
  late TextEditingController _paymentAmountCtrl;
  late String _paymentMode;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _parsed = ParsedDraftData.fromDraft(widget.draft);
    _customerCtrl = TextEditingController(text: _parsed.customerName ?? '');
    _paymentAmountCtrl = TextEditingController(
      text: _parsed.paymentAmount != null && _parsed.paymentAmount! > 0
          ? formatQty(_parsed.paymentAmount!)
          : '',
    );
    _paymentMode = _parsed.paymentMode;
  }

  @override
  void dispose() {
    _customerCtrl.dispose();
    _paymentAmountCtrl.dispose();
    super.dispose();
  }

  bool get _hasUnmatchedItems =>
      _parsed.intentType != 'payment_received' &&
      _parsed.items.any((i) => i.matchedProductId == null);

  double get _estimatedTotal =>
      _parsed.items.fold(0.0, (sum, i) => sum + i.lineTotal);

  Future<void> _pickProductForItem(EditableDraftItem item) async {
    final chosen = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => _ProductPickerSheet(
        rawName: item.rawName,
        candidates: item.candidates,
        allProducts: widget.catalogProducts,
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      item.applyProduct(chosen);
    });
  }

  Future<void> _dismiss() async {
    final id = widget.draft.id;
    if (id == null || _busy) return;
    setState(() => _busy = true);
    try {
      await client.capture.dismissDraft(id);
      widget.onDismissed();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(humanizeError(e)),
            backgroundColor: ShopColors.terracotta,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() async {
    final id = widget.draft.id;
    if (id == null || _busy) return;

    final isPayment = _parsed.intentType == 'payment_received';
    if (!isPayment && _parsed.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add or match at least one item before confirming.'),
          backgroundColor: ShopColors.terracotta,
        ),
      );
      return;
    }
    if (!isPayment && _hasUnmatchedItems) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please match every highlighted item to a product first.'),
          backgroundColor: ShopColors.terracotta,
        ),
      );
      return;
    }

    final paymentAmount = double.tryParse(_paymentAmountCtrl.text.trim());
    if (isPayment && (paymentAmount == null || paymentAmount <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid payment amount greater than ₹0.'),
          backgroundColor: ShopColors.terracotta,
        ),
      );
      return;
    }

    final commitInput = DraftCommitInput(
      draftId: id,
      intentType: _parsed.intentType == 'unknown'
          ? 'create_order'
          : _parsed.intentType,
      customerId: _parsed.customerId,
      customerName: _customerCtrl.text.trim().isEmpty
          ? null
          : _customerCtrl.text.trim(),
      paymentMode: _paymentMode,
      paymentAmount: isPayment ? paymentAmount : null,
      note: _parsed.note,
      dueDate: _parsed.dueDate,
      items: isPayment
          ? const []
          : _parsed.items
                .map(
                  (item) => DraftCommitItem(
                    productId: item.matchedProductId!,
                    productName: item.matchedProductName,
                    quantity: item.quantity <= 0 ? 1 : item.quantity,
                    unit: item.unit,
                    unitPrice: item.unitPrice,
                  ),
                )
                .toList(),
    );

    setState(() => _busy = true);
    try {
      final log = await client.capture.confirmDraft(commitInput);
      widget.onConfirmed(log);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(humanizeError(e)),
            backgroundColor: ShopColors.terracotta,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final confidencePct = (widget.draft.confidence * 100).round().clamp(0, 100);
    final confBadge = confidencePct >= 80
        ? StatusBadge.success('$confidencePct% sure')
        : (confidencePct >= 55
              ? StatusBadge.warning('$confidencePct% check')
              : StatusBadge.danger('$confidencePct% low'));

    final intentBadge = switch (_parsed.intentType) {
      'restock' => StatusBadge.info(
        'Restock',
        icon: Icons.add_box_outlined,
      ),
      'payment_received' => StatusBadge.success(
        'Payment',
        icon: Icons.payments_outlined,
      ),
      _ => StatusBadge.brand(
        intentLabel(_parsed.intentType),
        icon: Icons.shopping_bag_outlined,
      ),
    };

    final hasWarnings = _parsed.warnings.isNotEmpty || _hasUnmatchedItems;

    return SectionCard(
      borderColor: hasWarnings ? ShopColors.amberBorder : ShopColors.border,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header badges + timestamp
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              intentBadge,
              confBadge,
              StatusBadge.neutral(
                widget.draft.sourceType == 'voice' ? 'Voice' : 'WhatsApp',
                icon: widget.draft.sourceType == 'voice'
                    ? Icons.mic_none_rounded
                    : Icons.chat_bubble_outline_rounded,
              ),
              Text(
                formatRelativeTime(widget.draft.createdAt),
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Source quote bubble
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: ShopColors.surfaceMuted,
              borderRadius: BorderRadius.circular(10),
              border: const Border(
                left: BorderSide(color: ShopColors.primary, width: 3),
              ),
            ),
            child: Text(
              '"${widget.draft.rawText}"',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: ShopColors.inkSecondary,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Editable customer & payment mode
          if (_parsed.intentType != 'restock') ...[
            TextField(
              controller: _customerCtrl,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                prefixIcon: Icon(Icons.person_outline_rounded),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
          ],

          if (_parsed.intentType == 'payment_received') ...[
            TextField(
              controller: _paymentAmountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount Received (₹)',
                prefixIcon: Icon(Icons.currency_rupee_rounded),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
          ],

          if (_parsed.intentType != 'restock') ...[
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'cash', label: Text('Cash')),
                ButtonSegment(value: 'upi', label: Text('UPI')),
                ButtonSegment(value: 'credit', label: Text('Udhaar')),
              ],
              selected: {_paymentMode},
              onSelectionChanged: (set) {
                setState(() => _paymentMode = set.first);
              },
            ),
            const SizedBox(height: 14),
          ],

          // Line items
          if (_parsed.intentType != 'payment_received') ...[
            Text(
              'Verified Items (${_parsed.items.length})',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            ..._parsed.items.map((item) => _buildItemRow(theme, item)),
            if (_parsed.intentType != 'restock' && _parsed.items.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    'Estimated Total',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: ShopColors.inkSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatRupees(_estimatedTotal),
                    style: ShopTheme.tabular(
                      theme.textTheme.titleLarge?.copyWith(
                        color: ShopColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],

          // Guardrail warnings
          if (_parsed.warnings.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: ShopColors.amberSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFCD34D)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        size: 16,
                        color: Color(0xFFB45309),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Guardrail Checks',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ..._parsed.warnings.map(
                    (w) => Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        '• $w',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF78350F),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),
          // Actions
          Row(
            children: [
              OutlinedButton(
                onPressed: _busy ? null : _dismiss,
                child: const Text('Dismiss'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: (_busy || _hasUnmatchedItems) ? null : _confirm,
                  icon: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_rounded, size: 19),
                  label: Text(
                    _hasUnmatchedItems
                        ? 'Match Items First'
                        : (_parsed.intentType == 'payment_received'
                              ? 'Confirm Payment'
                              : (_parsed.intentType == 'restock'
                                    ? 'Confirm Restock'
                                    : 'Confirm & Update All')),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(ThemeData theme, EditableDraftItem item) {
    final (dotColor, statusText) = switch (item.matchStatus) {
      'matched' => (ShopColors.forest, 'Matched'),
      'ambiguous' => (ShopColors.amber, 'Needs Review'),
      _ => (ShopColors.terracotta, 'Unmatched'),
    };
    final hasShortfall =
        _parsed.intentType != 'restock' &&
        item.stockQty != null &&
        item.quantity > item.stockQty!;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hasShortfall
              ? ShopColors.terracottaBorder
              : (item.matchStatus == 'matched'
                    ? ShopColors.border
                    : dotColor.withValues(alpha: 0.6)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.matchedProductName ?? item.rawName,
                      style: theme.textTheme.titleSmall?.copyWith(fontSize: 14),
                    ),
                    Text(
                      '$statusText · from "${item.rawName}"'
                      '${item.stockQty != null ? ' · In stock: ${formatQty(item.stockQty!)} ${item.unit}' : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        color: hasShortfall
                            ? ShopColors.terracotta
                            : ShopColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _pickProductForItem(item),
                child: Text(
                  item.matchedProductId == null ? 'Select' : 'Swap',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // Qty stepper
              Container(
                decoration: BoxDecoration(
                  color: ShopColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 38,
                      ),
                      onPressed: item.quantity <= 0.5
                          ? null
                          : () => setState(() {
                              item.quantity = (item.quantity - 1) <= 0
                                  ? 0.5
                                  : item.quantity - 1;
                            }),
                      icon: const Icon(Icons.remove_rounded, size: 17),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        '${formatQty(item.quantity)} ${item.unit}',
                        style: ShopTheme.tabular(
                          theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 38,
                      ),
                      onPressed: () => setState(() {
                        item.quantity += 1;
                      }),
                      icon: const Icon(Icons.add_rounded, size: 17),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                '${formatRupees(item.unitPrice)} × ${formatQty(item.quantity)} = ',
                style: ShopTheme.tabular(
                  theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                ),
              ),
              Text(
                formatRupees(item.lineTotal),
                style: ShopTheme.tabular(
                  theme.textTheme.titleSmall?.copyWith(
                    color: ShopColors.primary,
                  ),
                ),
              ),
            ],
          ),
          if (item.candidates.isNotEmpty && item.matchStatus != 'matched') ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: item.candidates.take(3).map((c) {
                return ActionChip(
                  label: Text('${c.name} (${formatQty(c.stockQty)} left)'),
                  onPressed: () => setState(() => item.applyCandidate(c)),
                );
              }).toList(),
            ),
          ],
          if (item.warning != null && item.warning!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.warning!,
              style: const TextStyle(
                fontSize: 12,
                color: ShopColors.terracotta,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductPickerSheet extends StatefulWidget {
  const _ProductPickerSheet({
    required this.rawName,
    required this.candidates,
    required this.allProducts,
  });

  final String rawName;
  final List<DraftProductCandidate> candidates;
  final List<Product> allProducts;

  @override
  State<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<_ProductPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = widget.allProducts.where((p) {
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.aliasesCsv.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.92,
      builder: (context, scrollCtrl) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Match "${widget.rawName}"',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                TextField(
                  autofocus: false,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Search product or Hinglish alias...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 6),
              itemBuilder: (context, idx) {
                final p = filtered[idx];
                return ListTile(
                  tileColor: ShopColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: ShopColors.border),
                  ),
                  title: Text(
                    p.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${formatRupees(p.price)} / ${p.unit} · Stock: ${formatQty(p.stockQty)}',
                  ),
                  trailing: const Icon(Icons.check_circle_outline_rounded),
                  onTap: () => Navigator.of(context).pop(p),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
