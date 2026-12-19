import 'dart:convert';
import 'dart:math' as math;

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'shop_auth_guard.dart';

/// Core transactional operations for ShopSaathi.
///
/// Handles atomic draft confirmation (Order + Stock + Khata Ledger + Audit
/// Log), 1-tap Undo reversal, and real-time Serverpod Stream event broadcasts.
class AtomicOpsService {
  const AtomicOpsService._();

  static const Set<String> validPaymentModes = {'cash', 'upi', 'credit'};

  /// Normalizes user-supplied payment modes into `cash`, `upi`, or `credit`.
  static String normalizePaymentMode(String raw) {
    final normalized = raw.trim().toLowerCase();
    if (normalized.isEmpty) return 'cash';
    if (normalized == 'udhaar' ||
        normalized == 'udhar' ||
        normalized == 'baaki' ||
        normalized == 'baki' ||
        normalized == 'khata') {
      return 'credit';
    }
    if (normalized == 'gpay' ||
        normalized == 'phonepe' ||
        normalized == 'paytm' ||
        normalized == 'online') {
      return 'upi';
    }
    if (!validPaymentModes.contains(normalized)) {
      throw ArgumentError(
        'Invalid payment mode "$raw". Expected cash, upi, or credit.',
      );
    }
    return normalized;
  }

  /// Rounds a double to 2 decimal places and eliminates `-0.0`.
  static double round2(double value) {
    final rounded = (value * 100).roundToDouble() / 100;
    return rounded.abs() < 1e-9 ? 0.0 : rounded;
  }

  /// Broadcasts a [SyncEvent] to all clients watching [shopId]'s stream channel.
  static Future<void> broadcastEvent(
    Session session,
    int shopId,
    String eventType,
    String summary, {
    int? entityId,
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
    } catch (e, stackTrace) {
      session.log(
        'Failed to broadcast SyncEvent ($eventType) for shop $shopId',
        level: LogLevel.warning,
        exception: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Atomically commits a pending [DraftAction] inside a single PostgreSQL
  /// transaction.
  ///
  /// Enforces shop tenant isolation and idempotency (rejects non-pending
  /// drafts). After commit, broadcasts a live [SyncEvent] on the shop channel.
  static Future<ActivityLog> confirmDraftAction(
    Session session, {
    required int shopId,
    required String actorId,
    required DraftCommitInput input,
  }) async {
    final now = DateTime.now().toUtc();
    String eventType = 'draft_confirmed';
    int? eventEntityId;

    final activityLog = await session.db.transaction((transaction) async {
      final draft = await DraftAction.db.findById(
        session,
        input.draftId,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );
      if (draft == null) {
        throw StateError('Draft action #${input.draftId} not found.');
      }
      if (draft.shopId != shopId) {
        throw StateError('Access denied: draft belongs to another shop.');
      }
      if (draft.status != 'pending') {
        throw StateError(
          'Draft action #${input.draftId} has already been ${draft.status}.',
        );
      }

      final intentType = input.intentType.trim().toLowerCase();
      final paymentMode = normalizePaymentMode(input.paymentMode);
      final cleanNote = _cleanOptionalText(input.note);

      late final ActivityLog createdLog;

      switch (intentType) {
        case 'create_order':
          createdLog = await _commitCreateOrder(
            session,
            transaction: transaction,
            shopId: shopId,
            actorId: actorId,
            draft: draft,
            input: input,
            paymentMode: paymentMode,
            note: cleanNote,
            now: now,
          );
          eventType = 'order_created';
          eventEntityId = createdLog.entityId;
          break;
        case 'restock':
          createdLog = await _commitRestock(
            session,
            transaction: transaction,
            shopId: shopId,
            actorId: actorId,
            draft: draft,
            input: input,
            now: now,
          );
          eventType = 'stock_updated';
          eventEntityId = createdLog.entityId;
          break;
        case 'payment_received':
          createdLog = await _commitPaymentReceived(
            session,
            transaction: transaction,
            shopId: shopId,
            actorId: actorId,
            draft: draft,
            input: input,
            paymentMode: paymentMode,
            note: cleanNote,
            now: now,
          );
          eventType = 'payment_recorded';
          eventEntityId = createdLog.entityId;
          break;
        default:
          throw ArgumentError(
            'Unsupported intentType "$intentType". Expected create_order, restock, or payment_received.',
          );
      }

      draft.status = 'confirmed';
      await DraftAction.db.updateRow(
        session,
        draft,
        transaction: transaction,
      );

      return createdLog;
    });

    await broadcastEvent(
      session,
      shopId,
      eventType,
      activityLog.summary,
      entityId: eventEntityId,
    );

    return activityLog;
  }

  static Future<ActivityLog> _commitCreateOrder(
    Session session, {
    required Transaction transaction,
    required int shopId,
    required String actorId,
    required DraftAction draft,
    required DraftCommitInput input,
    required String paymentMode,
    required String? note,
    required DateTime now,
  }) async {
    final validItems = input.items
        .where((item) => item.quantity > 0)
        .toList(growable: false);
    if (validItems.isEmpty) {
      throw ArgumentError(
        'Cannot create an order without at least one item having quantity > 0.',
      );
    }

    final shop = await Shop.db.findById(
      session,
      shopId,
      transaction: transaction,
    );
    if (shop == null) {
      throw StateError('Shop #$shopId not found.');
    }

    // Resolve and validate all products in deterministic ID order with row locks
    // to prevent concurrent stock races and deadlocks.
    final sortedProductIds = validItems.map((i) => i.productId).toSet().toList()
      ..sort();
    final lockedProductsById = <int, Product>{};
    for (final pid in sortedProductIds) {
      final product = await Product.db.findById(
        session,
        pid,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );
      if (product == null) {
        throw StateError('Product #$pid not found.');
      }
      if (product.shopId != shopId) {
        throw StateError(
          'Access denied: product "${product.name}" belongs to another shop.',
        );
      }
      lockedProductsById[pid] = product;
    }

    final resolvedLines = <({
      Product product,
      double quantity,
      String unit,
      double unitPrice,
      double lineTotal,
    })>[];
    var totalAmount = 0.0;

    for (final item in validItems) {
      if (item.quantity <= 0) {
        throw ArgumentError('Item quantity must be greater than zero.');
      }
      final product = lockedProductsById[item.productId]!;

      final unitPrice = round2(
        item.unitPrice > 0 ? item.unitPrice : product.price,
      );
      final qty = round2(item.quantity);
      final lineTotal = round2(qty * unitPrice);
      final unit = item.unit.trim().isNotEmpty ? item.unit.trim() : product.unit;
      totalAmount = round2(totalAmount + lineTotal);

      resolvedLines.add((
        product: product,
        quantity: qty,
        unit: unit,
        unitPrice: unitPrice,
        lineTotal: lineTotal,
      ));
    }

    // Resolve or create customer if provided.
    final customer = await _resolveOrCreateCustomer(
      session,
      transaction: transaction,
      shop: shop,
      customerId: input.customerId,
      customerName: input.customerName,
      createIfMissing: true,
      now: now,
    );

    if (paymentMode == 'credit' && customer == null) {
      throw ArgumentError(
        'Customer is required for credit (udhaar) orders.',
      );
    }

    final resolvedCustomerName =
        customer?.name ??
        _cleanOptionalText(input.customerName) ??
        'Walk-in Customer';

    final order = await ShopOrder.db.insertRow(
      session,
      ShopOrder(
        shopId: shopId,
        customerId: customer?.id,
        customerName: resolvedCustomerName,
        draftActionId: draft.id,
        status: 'pending',
        paymentMode: paymentMode,
        totalAmount: totalAmount,
        note: note,
        dueDate: input.dueDate?.toUtc(),
        createdAt: now,
        updatedAt: now,
      ),
      transaction: transaction,
    );

    // Aggregate per-product stock adjustments so repeated lines for the same
    // product record the true initial stockQty and final stockQty.
    final stockBeforeByProductId = <int, double>{};
    final stockDeltaByProductId = <int, double>{};
    final productsById = <int, Product>{};

    for (final line in resolvedLines) {
      await OrderItem.db.insertRow(
        session,
        OrderItem(
          shopId: shopId,
          orderId: order.id!,
          productId: line.product.id!,
          productName: line.product.name,
          quantity: line.quantity,
          unit: line.unit,
          unitPrice: line.unitPrice,
          lineTotal: line.lineTotal,
        ),
        transaction: transaction,
      );

      final pid = line.product.id!;
      productsById[pid] = line.product;
      stockBeforeByProductId.putIfAbsent(pid, () => round2(line.product.stockQty));
      stockDeltaByProductId[pid] = round2(
        (stockDeltaByProductId[pid] ?? 0.0) + line.quantity,
      );
    }

    final beforeItems = <Map<String, dynamic>>[];
    final afterItems = <Map<String, dynamic>>[];

    for (final entry in stockDeltaByProductId.entries) {
      final product = productsById[entry.key]!;
      final priorStock = stockBeforeByProductId[entry.key]!;
      final delta = entry.value;
      final newStock = round2(math.max(0.0, priorStock - delta));
      final appliedDelta = round2(newStock - priorStock);

      product.stockQty = newStock;
      product.updatedAt = now;
      await Product.db.updateRow(session, product, transaction: transaction);

      beforeItems.add({
        'productId': product.id,
        'productName': product.name,
        'stockQty': priorStock,
      });
      afterItems.add({
        'productId': product.id,
        'productName': product.name,
        'stockQty': newStock,
        'deltaQty': -delta,
        'appliedDelta': appliedDelta,
      });
    }

    double? priorBalance;
    double? newBalance;
    int? ledgerEntryId;

    if (paymentMode == 'credit' && customer != null) {
      priorBalance = round2(customer.balanceDue);
      newBalance = round2(priorBalance + totalAmount);

      final ledger = await LedgerEntry.db.insertRow(
        session,
        LedgerEntry(
          shopId: shopId,
          customerId: customer.id!,
          orderId: order.id,
          entryType: 'credit_sale',
          amount: totalAmount,
          note: note ?? 'Order #${order.id} (udhaar)',
          createdAt: now,
        ),
        transaction: transaction,
      );
      ledgerEntryId = ledger.id;

      customer.balanceDue = newBalance;
      customer.lastActivityAt = now;
      await Customer.db.updateRow(session, customer, transaction: transaction);
    } else if (customer != null) {
      customer.lastActivityAt = now;
      await Customer.db.updateRow(session, customer, transaction: transaction);
    }

    final itemCountLabel =
        '${resolvedLines.length} item${resolvedLines.length == 1 ? '' : 's'}';
    final summary =
        'Created order #${order.id} for $resolvedCustomerName ($itemCountLabel, ₹${_fmtAmount(totalAmount)}, $paymentMode)';

    return ActivityLog.db.insertRow(
      session,
      ActivityLog(
        shopId: shopId,
        actorId: actorId,
        actionType: 'draft_confirmed',
        entityType: 'order',
        entityId: order.id!,
        summary: summary,
        beforeJson: jsonEncode({
          'draftId': draft.id,
          'draftStatus': 'pending',
          'intentType': 'create_order',
          'orderId': order.id,
          'items': beforeItems,
          if (customer != null) 'customerId': customer.id,
          'balanceDue': ?priorBalance,
          if (paymentMode == 'credit') 'ledgerAmount': totalAmount,
        }),
        afterJson: jsonEncode({
          'draftId': draft.id,
          'draftStatus': 'confirmed',
          'intentType': 'create_order',
          'orderId': order.id,
          'orderStatus': 'pending',
          'paymentMode': paymentMode,
          'totalAmount': totalAmount,
          'items': afterItems,
          if (customer != null) 'customerId': customer.id,
          'balanceDue': ?newBalance,
          'ledgerEntryId': ?ledgerEntryId,
        }),
        sourceSnippet: draft.rawText,
        isReverted: false,
        createdAt: now,
      ),
      transaction: transaction,
    );
  }

  static Future<ActivityLog> _commitRestock(
    Session session, {
    required Transaction transaction,
    required int shopId,
    required String actorId,
    required DraftAction draft,
    required DraftCommitInput input,
    required DateTime now,
  }) async {
    final validItems = input.items
        .where((item) => item.quantity > 0)
        .toList(growable: false);
    if (validItems.isEmpty) {
      throw ArgumentError(
        'Cannot restock without at least one item having quantity > 0.',
      );
    }

    final sortedProductIds = validItems.map((i) => i.productId).toSet().toList()
      ..sort();
    final stockBeforeByProductId = <int, double>{};
    final stockDeltaByProductId = <int, double>{};
    final productsById = <int, Product>{};

    for (final pid in sortedProductIds) {
      final product = await Product.db.findById(
        session,
        pid,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );
      if (product == null) {
        throw StateError('Product #$pid not found.');
      }
      if (product.shopId != shopId) {
        throw StateError(
          'Access denied: product "${product.name}" belongs to another shop.',
        );
      }
      productsById[pid] = product;
      stockBeforeByProductId[pid] = round2(product.stockQty);
    }

    for (final item in validItems) {
      final pid = item.productId;
      stockDeltaByProductId[pid] = round2(
        (stockDeltaByProductId[pid] ?? 0.0) + round2(item.quantity),
      );
    }

    final beforeItems = <Map<String, dynamic>>[];
    final afterItems = <Map<String, dynamic>>[];
    final summaryParts = <String>[];
    int? firstProductId;

    for (final entry in stockDeltaByProductId.entries) {
      final product = productsById[entry.key]!;
      firstProductId ??= product.id;
      final priorStock = stockBeforeByProductId[entry.key]!;
      final delta = entry.value;
      final newStock = round2(priorStock + delta);
      final appliedDelta = round2(newStock - priorStock);

      product.stockQty = newStock;
      product.updatedAt = now;
      await Product.db.updateRow(session, product, transaction: transaction);

      beforeItems.add({
        'productId': product.id,
        'productName': product.name,
        'stockQty': priorStock,
      });
      afterItems.add({
        'productId': product.id,
        'productName': product.name,
        'stockQty': newStock,
        'deltaQty': delta,
        'appliedDelta': appliedDelta,
      });
      summaryParts.add('${product.name} (+${_fmtQty(delta)} ${product.unit})');
    }

    final summary = 'Restocked ${summaryParts.join(', ')}';

    return ActivityLog.db.insertRow(
      session,
      ActivityLog(
        shopId: shopId,
        actorId: actorId,
        actionType: 'draft_confirmed',
        entityType: 'product',
        entityId: firstProductId ?? draft.id!,
        summary: summary,
        beforeJson: jsonEncode({
          'draftId': draft.id,
          'draftStatus': 'pending',
          'intentType': 'restock',
          'items': beforeItems,
        }),
        afterJson: jsonEncode({
          'draftId': draft.id,
          'draftStatus': 'confirmed',
          'intentType': 'restock',
          'items': afterItems,
        }),
        sourceSnippet: draft.rawText,
        isReverted: false,
        createdAt: now,
      ),
      transaction: transaction,
    );
  }

  static Future<ActivityLog> _commitPaymentReceived(
    Session session, {
    required Transaction transaction,
    required int shopId,
    required String actorId,
    required DraftAction draft,
    required DraftCommitInput input,
    required String paymentMode,
    required String? note,
    required DateTime now,
  }) async {
    final amount = round2(input.paymentAmount ?? 0.0);
    if (amount <= 0) {
      throw ArgumentError('Payment amount must be greater than zero.');
    }

    final shop = await Shop.db.findById(
      session,
      shopId,
      transaction: transaction,
    );
    if (shop == null) {
      throw StateError('Shop #$shopId not found.');
    }

    final customer = await _resolveOrCreateCustomer(
      session,
      transaction: transaction,
      shop: shop,
      customerId: input.customerId,
      customerName: input.customerName,
      createIfMissing: false,
      now: now,
    );
    if (customer == null) {
      throw ArgumentError('Customer is required to record a payment.');
    }

    final priorBalance = round2(customer.balanceDue);
    final newBalance = round2(priorBalance - amount);
    final ledgerNote =
        note ?? 'Payment received (${paymentMode == 'upi' ? 'UPI' : 'Cash'})';

    final ledger = await LedgerEntry.db.insertRow(
      session,
      LedgerEntry(
        shopId: shopId,
        customerId: customer.id!,
        entryType: 'payment',
        amount: -amount,
        note: ledgerNote,
        createdAt: now,
      ),
      transaction: transaction,
    );

    customer.balanceDue = newBalance;
    customer.lastActivityAt = now;
    await Customer.db.updateRow(session, customer, transaction: transaction);

    final summary =
        'Received ₹${_fmtAmount(amount)} from ${customer.name} (balance ₹${_fmtAmount(newBalance)})';

    return ActivityLog.db.insertRow(
      session,
      ActivityLog(
        shopId: shopId,
        actorId: actorId,
        actionType: 'draft_confirmed',
        entityType: 'customer',
        entityId: customer.id!,
        summary: summary,
        beforeJson: jsonEncode({
          'draftId': draft.id,
          'draftStatus': 'pending',
          'intentType': 'payment_received',
          'customerId': customer.id,
          'balanceDue': priorBalance,
          'amount': amount,
        }),
        afterJson: jsonEncode({
          'draftId': draft.id,
          'draftStatus': 'confirmed',
          'intentType': 'payment_received',
          'customerId': customer.id,
          'balanceDue': newBalance,
          'ledgerEntryId': ledger.id,
          'amount': amount,
        }),
        sourceSnippet: draft.rawText,
        isReverted: false,
        createdAt: now,
      ),
      transaction: transaction,
    );
  }

  /// Records a direct payment outside of DraftAction inside a transaction.
  static Future<({LedgerEntry entry, Customer customer, ActivityLog log})>
  recordCustomerPayment(
    Session session, {
    required int shopId,
    required String actorId,
    required int customerId,
    required double amount,
    String? note,
  }) async {
    final cleanAmount = round2(amount);
    if (cleanAmount <= 0) {
      throw ArgumentError('Payment amount must be greater than zero.');
    }

    final cleanNote = _cleanOptionalText(note) ?? 'Payment received';
    final now = DateTime.now().toUtc();

    final result = await session.db.transaction((transaction) async {
      final customer = await Customer.db.findById(
        session,
        customerId,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );
      if (customer == null) {
        throw StateError('Customer #$customerId not found.');
      }
      if (customer.shopId != shopId) {
        throw StateError('Access denied: customer belongs to another shop.');
      }

      final priorBalance = round2(customer.balanceDue);
      final newBalance = round2(priorBalance - cleanAmount);

      final entry = await LedgerEntry.db.insertRow(
        session,
        LedgerEntry(
          shopId: shopId,
          customerId: customer.id!,
          entryType: 'payment',
          amount: -cleanAmount,
          note: cleanNote,
          createdAt: now,
        ),
        transaction: transaction,
      );

      customer.balanceDue = newBalance;
      customer.lastActivityAt = now;
      final updatedCustomer = await Customer.db.updateRow(
        session,
        customer,
        transaction: transaction,
      );

      final log = await ActivityLog.db.insertRow(
        session,
        ActivityLog(
          shopId: shopId,
          actorId: actorId,
          actionType: 'payment',
          entityType: 'customer',
          entityId: customer.id!,
          summary:
              'Recorded payment of ₹${_fmtAmount(cleanAmount)} from ${customer.name} (balance ₹${_fmtAmount(newBalance)})',
          beforeJson: jsonEncode({
            'customerId': customer.id,
            'balanceDue': priorBalance,
            'amount': cleanAmount,
          }),
          afterJson: jsonEncode({
            'customerId': customer.id,
            'balanceDue': newBalance,
            'ledgerEntryId': entry.id,
            'amount': cleanAmount,
          }),
          sourceSnippet: cleanNote,
          isReverted: false,
          createdAt: now,
        ),
        transaction: transaction,
      );

      return (entry: entry, customer: updatedCustomer, log: log);
    });

    await broadcastEvent(
      session,
      shopId,
      'payment_recorded',
      result.log.summary,
      entityId: result.customer.id,
    );

    return result;
  }

  /// Atomically adjusts a product's stock and writes a reversible `ActivityLog`.
  static Future<({Product product, ActivityLog log})> adjustProductStock(
    Session session, {
    required int shopId,
    required String actorId,
    required int productId,
    required double deltaQty,
    String? note,
  }) async {
    final cleanDelta = round2(deltaQty);
    if (cleanDelta == 0) {
      throw ArgumentError('Stock adjustment delta cannot be zero.');
    }

    final cleanNote = _cleanOptionalText(note);
    final now = DateTime.now().toUtc();

    final result = await session.db.transaction((transaction) async {
      final product = await Product.db.findById(
        session,
        productId,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );
      if (product == null) {
        throw StateError('Product #$productId not found.');
      }
      if (product.shopId != shopId) {
        throw StateError('Access denied: product belongs to another shop.');
      }

      final priorStock = round2(product.stockQty);
      final newStock = round2(math.max(0.0, priorStock + cleanDelta));
      final appliedDelta = round2(newStock - priorStock);

      product.stockQty = newStock;
      product.updatedAt = now;
      final updatedProduct = await Product.db.updateRow(
        session,
        product,
        transaction: transaction,
      );

      final sign = cleanDelta > 0 ? '+' : '';
      final verb = cleanDelta > 0 ? 'Restocked' : 'Adjusted';
      final summary =
          '$verb ${product.name} ($sign${_fmtQty(cleanDelta)} ${product.unit})';

      final log = await ActivityLog.db.insertRow(
        session,
        ActivityLog(
          shopId: shopId,
          actorId: actorId,
          actionType: 'stock_adjust',
          entityType: 'product',
          entityId: product.id!,
          summary: summary,
          beforeJson: jsonEncode({'stockQty': priorStock}),
          afterJson: jsonEncode({
            'stockQty': newStock,
            'deltaQty': cleanDelta,
            'appliedDelta': appliedDelta,
          }),
          sourceSnippet: cleanNote,
          isReverted: false,
          createdAt: now,
        ),
        transaction: transaction,
      );

      return (product: updatedProduct, log: log);
    });

    await broadcastEvent(
      session,
      shopId,
      'stock_updated',
      result.log.summary,
      entityId: result.product.id,
    );

    return result;
  }

  /// Atomically reverses a prior [ActivityLog] entry (`draft_confirmed`,
  /// `stock_adjust`, `payment`, or `order_status`).
  ///
  /// Marks the original entry `isReverted = true`, inserts a new `undo` audit
  /// entry, and broadcasts a live [SyncEvent].
  static Future<ActivityLog> undoActivity(
    Session session, {
    required int shopId,
    required String actorId,
    required int activityId,
  }) async {
    final now = DateTime.now().toUtc();
    String eventType = 'activity_undone';
    int? eventEntityId;

    final undoLog = await session.db.transaction((transaction) async {
      final original = await ActivityLog.db.findById(
        session,
        activityId,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );
      if (original == null) {
        throw StateError('Activity log #$activityId not found.');
      }
      if (original.shopId != shopId) {
        throw StateError('Access denied: activity log belongs to another shop.');
      }
      if (original.isReverted) {
        throw StateError('Activity log #$activityId has already been undone.');
      }
      if (original.actionType == 'undo') {
        throw StateError('Cannot undo an undo log entry.');
      }

      final beforeMap = _decodeJsonMap(original.beforeJson);
      final afterMap = _decodeJsonMap(original.afterJson);

      String undoSummary;
      final undoBefore = <String, dynamic>{'originalActivityId': original.id};
      final undoAfter = <String, dynamic>{'reverted': true};

      switch (original.actionType) {
        case 'draft_confirmed':
          final intentType =
              (beforeMap['intentType'] ?? afterMap['intentType'])?.toString() ??
              '';
          if (intentType == 'create_order') {
            final orderId = _asInt(beforeMap['orderId']) ??
                _asInt(afterMap['orderId']) ??
                original.entityId;
            final order = await ShopOrder.db.findById(
              session,
              orderId,
              transaction: transaction,
              lockMode: LockMode.forUpdate,
            );
            if (order != null && order.shopId == shopId) {
              if (order.status == 'cancelled') {
                throw StateError(
                  'Order #$orderId is already cancelled. Cannot undo again to avoid double-restoring stock and khata.',
                );
              }
              undoBefore['orderStatus'] = order.status;
              order.status = 'cancelled';
              order.updatedAt = now;
              await ShopOrder.db.updateRow(
                session,
                order,
                transaction: transaction,
              );
              undoAfter['orderStatus'] = 'cancelled';
            }

            await _reverseStockChanges(
              session,
              transaction: transaction,
              shopId: shopId,
              beforeItems: beforeMap['items'],
              afterItems: afterMap['items'],
              now: now,
            );

            final customerId = _asInt(beforeMap['customerId']);
            final ledgerAmount = _asDouble(beforeMap['ledgerAmount']);
            if (customerId != null && ledgerAmount != null && ledgerAmount > 0) {
              final customer = await Customer.db.findById(
                session,
                customerId,
                transaction: transaction,
                lockMode: LockMode.forUpdate,
              );
              if (customer != null && customer.shopId == shopId) {
                undoBefore['balanceDue'] = round2(customer.balanceDue);
                await LedgerEntry.db.insertRow(
                  session,
                  LedgerEntry(
                    shopId: shopId,
                    customerId: customer.id!,
                    orderId: orderId,
                    entryType: 'reversal',
                    amount: -round2(ledgerAmount),
                    note: 'Undo order #$orderId',
                    createdAt: now,
                  ),
                  transaction: transaction,
                );
                customer.balanceDue = round2(
                  customer.balanceDue - ledgerAmount,
                );
                customer.lastActivityAt = now;
                await Customer.db.updateRow(
                  session,
                  customer,
                  transaction: transaction,
                );
                undoAfter['balanceDue'] = customer.balanceDue;
              }
            }

            undoSummary = 'Undid: ${original.summary}';
            eventType = 'order_cancelled';
            eventEntityId = orderId;
          } else if (intentType == 'restock') {
            await _reverseStockChanges(
              session,
              transaction: transaction,
              shopId: shopId,
              beforeItems: beforeMap['items'],
              afterItems: afterMap['items'],
              now: now,
            );
            undoSummary = 'Undid: ${original.summary}';
            eventType = 'stock_updated';
            eventEntityId = original.entityId;
          } else if (intentType == 'payment_received') {
            final customerId =
                _asInt(beforeMap['customerId']) ?? original.entityId;
            final amount = _asDouble(beforeMap['amount']) ??
                _asDouble(afterMap['amount']) ??
                0.0;
            if (amount > 0) {
              final customer = await Customer.db.findById(
                session,
                customerId,
                transaction: transaction,
                lockMode: LockMode.forUpdate,
              );
              if (customer != null && customer.shopId == shopId) {
                undoBefore['balanceDue'] = round2(customer.balanceDue);
                await LedgerEntry.db.insertRow(
                  session,
                  LedgerEntry(
                    shopId: shopId,
                    customerId: customer.id!,
                    entryType: 'reversal',
                    amount: round2(amount),
                    note: 'Undo payment (activity #${original.id})',
                    createdAt: now,
                  ),
                  transaction: transaction,
                );
                customer.balanceDue = round2(customer.balanceDue + amount);
                customer.lastActivityAt = now;
                await Customer.db.updateRow(
                  session,
                  customer,
                  transaction: transaction,
                );
                undoAfter['balanceDue'] = customer.balanceDue;
              }
            }
            undoSummary = 'Undid: ${original.summary}';
            eventType = 'payment_recorded';
            eventEntityId = customerId;
          } else {
            throw StateError(
              'Unsupported draft_confirmed intentType "$intentType" for undo.',
            );
          }
          break;

        case 'stock_adjust':
          final appliedDelta = _asDouble(afterMap['appliedDelta']) ??
              (_asDouble(afterMap['stockQty']) != null &&
                      _asDouble(beforeMap['stockQty']) != null
                  ? round2(
                      _asDouble(afterMap['stockQty'])! -
                          _asDouble(beforeMap['stockQty'])!,
                    )
                  : null);
          final priorStock = _asDouble(beforeMap['stockQty']);
          if (appliedDelta == null && priorStock == null) {
            throw StateError(
              'Cannot undo stock_adjust #${original.id}: missing prior stock snapshot.',
            );
          }
          final product = await Product.db.findById(
            session,
            original.entityId,
            transaction: transaction,
            lockMode: LockMode.forUpdate,
          );
          if (product == null || product.shopId != shopId) {
            throw StateError('Product #${original.entityId} not found.');
          }
          undoBefore['stockQty'] = round2(product.stockQty);
          product.stockQty = appliedDelta != null
              ? round2(math.max(0.0, product.stockQty - appliedDelta))
              : round2(priorStock!);
          product.updatedAt = now;
          await Product.db.updateRow(
            session,
            product,
            transaction: transaction,
          );
          undoAfter['stockQty'] = product.stockQty;
          undoSummary = 'Undid: ${original.summary}';
          eventType = 'stock_updated';
          eventEntityId = product.id;
          break;

        case 'payment':
          final customerId =
              _asInt(beforeMap['customerId']) ?? original.entityId;
          final amount = _asDouble(beforeMap['amount']) ??
              _asDouble(afterMap['amount']) ??
              0.0;
          if (amount <= 0) {
            throw StateError(
              'Cannot undo payment #${original.id}: missing amount.',
            );
          }
          final customer = await Customer.db.findById(
            session,
            customerId,
            transaction: transaction,
            lockMode: LockMode.forUpdate,
          );
          if (customer == null || customer.shopId != shopId) {
            throw StateError('Customer #$customerId not found.');
          }
          undoBefore['balanceDue'] = round2(customer.balanceDue);
          await LedgerEntry.db.insertRow(
            session,
            LedgerEntry(
              shopId: shopId,
              customerId: customer.id!,
              entryType: 'reversal',
              amount: round2(amount),
              note: 'Undo payment (activity #${original.id})',
              createdAt: now,
            ),
            transaction: transaction,
          );
          customer.balanceDue = round2(customer.balanceDue + amount);
          customer.lastActivityAt = now;
          await Customer.db.updateRow(
            session,
            customer,
            transaction: transaction,
          );
          undoAfter['balanceDue'] = customer.balanceDue;
          undoSummary = 'Undid: ${original.summary}';
          eventType = 'payment_recorded';
          eventEntityId = customer.id;
          break;

        case 'order_cancel':
          final priorStatus = beforeMap['status']?.toString();
          if (priorStatus == null ||
              priorStatus.isEmpty ||
              priorStatus == 'cancelled') {
            throw StateError(
              'Cannot undo order_cancel #${original.id}: missing valid prior status.',
            );
          }
          final order = await ShopOrder.db.findById(
            session,
            original.entityId,
            transaction: transaction,
            lockMode: LockMode.forUpdate,
          );
          if (order == null || order.shopId != shopId) {
            throw StateError('Order #${original.entityId} not found.');
          }
          if (order.status != 'cancelled') {
            throw StateError(
              'Order #${original.entityId} is not cancelled (current status: ${order.status}).',
            );
          }

          await _reverseStockChanges(
            session,
            transaction: transaction,
            shopId: shopId,
            beforeItems: beforeMap['items'],
            afterItems: afterMap['items'],
            now: now,
          );

          final customerId = _asInt(beforeMap['customerId']);
          final ledgerAmount = _asDouble(beforeMap['ledgerAmount']);
          if (customerId != null && ledgerAmount != null && ledgerAmount > 0) {
            final customer = await Customer.db.findById(
              session,
              customerId,
              transaction: transaction,
              lockMode: LockMode.forUpdate,
            );
            if (customer != null && customer.shopId == shopId) {
              undoBefore['balanceDue'] = round2(customer.balanceDue);
              await LedgerEntry.db.insertRow(
                session,
                LedgerEntry(
                  shopId: shopId,
                  customerId: customer.id!,
                  orderId: order.id,
                  entryType: 'credit_sale',
                  amount: round2(ledgerAmount),
                  note: 'Restored cancelled order #${order.id}',
                  createdAt: now,
                ),
                transaction: transaction,
              );
              customer.balanceDue = round2(customer.balanceDue + ledgerAmount);
              customer.lastActivityAt = now;
              await Customer.db.updateRow(
                session,
                customer,
                transaction: transaction,
              );
              undoAfter['balanceDue'] = customer.balanceDue;
            }
          }

          undoBefore['status'] = order.status;
          order.status = priorStatus;
          order.updatedAt = now;
          await ShopOrder.db.updateRow(
            session,
            order,
            transaction: transaction,
          );
          undoAfter['status'] = priorStatus;
          undoSummary = 'Undid: ${original.summary}';
          eventType = 'order_status_updated';
          eventEntityId = order.id;
          break;

        case 'order_status':
          final priorStatus = beforeMap['status']?.toString();
          if (priorStatus == null || priorStatus.isEmpty) {
            throw StateError(
              'Cannot undo order_status #${original.id}: missing prior status.',
            );
          }
          final order = await ShopOrder.db.findById(
            session,
            original.entityId,
            transaction: transaction,
            lockMode: LockMode.forUpdate,
          );
          if (order == null || order.shopId != shopId) {
            throw StateError('Order #${original.entityId} not found.');
          }
          if (order.status == 'cancelled') {
            throw StateError(
              'Order #${original.entityId} is cancelled. Undo the cancellation entry instead.',
            );
          }
          undoBefore['status'] = order.status;
          order.status = priorStatus;
          order.updatedAt = now;
          await ShopOrder.db.updateRow(
            session,
            order,
            transaction: transaction,
          );
          undoAfter['status'] = priorStatus;
          undoSummary = 'Undid: ${original.summary}';
          eventType = 'order_status_updated';
          eventEntityId = order.id;
          break;

        default:
          throw StateError(
            'Undo is not supported for action type "${original.actionType}".',
          );
      }

      original.isReverted = true;
      await ActivityLog.db.updateRow(
        session,
        original,
        transaction: transaction,
      );

      return ActivityLog.db.insertRow(
        session,
        ActivityLog(
          shopId: shopId,
          actorId: actorId,
          actionType: 'undo',
          entityType: original.entityType,
          entityId: original.entityId,
          summary: undoSummary,
          beforeJson: jsonEncode(undoBefore),
          afterJson: jsonEncode(undoAfter),
          sourceSnippet: 'Reverted activity #${original.id}',
          isReverted: false,
          createdAt: now,
        ),
        transaction: transaction,
      );
    });

    await broadcastEvent(
      session,
      shopId,
      eventType,
      undoLog.summary,
      entityId: eventEntityId,
    );

    return undoLog;
  }

  static Future<void> _reverseStockChanges(
    Session session, {
    required Transaction transaction,
    required int shopId,
    required Object? beforeItems,
    required Object? afterItems,
    required DateTime now,
  }) async {
    final beforeById = <int, double>{};
    if (beforeItems is List) {
      for (final raw in beforeItems) {
        if (raw is! Map) continue;
        final productId = _asInt(raw['productId']);
        final priorStock = _asDouble(raw['stockQty']);
        if (productId != null && priorStock != null) {
          beforeById[productId] = round2(priorStock);
        }
      }
    }

    final appliedDeltaById = <int, double>{};
    if (afterItems is List) {
      for (final raw in afterItems) {
        if (raw is! Map) continue;
        final productId = _asInt(raw['productId']);
        if (productId == null) continue;
        final explicitDelta = _asDouble(raw['appliedDelta']);
        if (explicitDelta != null) {
          appliedDeltaById[productId] = round2(
            (appliedDeltaById[productId] ?? 0.0) + explicitDelta,
          );
        } else {
          final afterStock = _asDouble(raw['stockQty']);
          final priorStock = beforeById[productId];
          if (afterStock != null && priorStock != null) {
            appliedDeltaById[productId] = round2(afterStock - priorStock);
          }
        }
      }
    }

    final productIds = <int>{...beforeById.keys, ...appliedDeltaById.keys}
        .toList()
      ..sort();
    for (final productId in productIds) {
      final product = await Product.db.findById(
        session,
        productId,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );
      if (product == null || product.shopId != shopId) continue;

      final appliedDelta = appliedDeltaById[productId];
      if (appliedDelta != null) {
        // Subtract exact applied delta so intermediate stock edits are preserved.
        product.stockQty = round2(
          math.max(0.0, product.stockQty - appliedDelta),
        );
      } else {
        product.stockQty = round2(beforeById[productId]!);
      }
      product.updatedAt = now;
      await Product.db.updateRow(session, product, transaction: transaction);
    }
  }

  static Future<Customer?> _resolveOrCreateCustomer(
    Session session, {
    required Transaction transaction,
    required Shop shop,
    required int? customerId,
    required String? customerName,
    required bool createIfMissing,
    required DateTime now,
  }) async {
    final shopId = shop.id!;
    if (customerId != null) {
      final customer = await Customer.db.findById(
        session,
        customerId,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );
      if (customer == null) {
        throw StateError('Customer #$customerId not found.');
      }
      if (customer.shopId != shopId) {
        throw StateError('Access denied: customer belongs to another shop.');
      }
      return customer;
    }

    final cleanName = _cleanOptionalText(customerName);
    if (cleanName == null) return null;

    final existingCustomers = await Customer.db.find(
      session,
      where: (t) => t.shopId.equals(shopId),
      transaction: transaction,
    );
    final lowerName = cleanName.toLowerCase();
    for (final c in existingCustomers) {
      if (c.name.trim().toLowerCase() == lowerName) {
        return c;
      }
    }

    if (!createIfMissing) {
      throw StateError('Customer "$cleanName" not found in this shop.');
    }

    return Customer.db.insertRow(
      session,
      Customer(
        shopId: shopId,
        name: cleanName,
        phone: null,
        balanceDue: 0,
        creditLimit: shop.defaultCreditLimit,
        lastActivityAt: now,
      ),
      transaction: transaction,
    );
  }

  static Map<String, dynamic> _decodeJsonMap(String raw) {
    if (raw.trim().isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) {
      return decoded.map((key, value) => MapEntry(key.toString(), value));
    }
    return <String, dynamic>{};
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _asDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static String? _cleanOptionalText(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String _fmtAmount(double amount) {
    final rounded = round2(amount);
    if (rounded == rounded.roundToDouble()) {
      return rounded.toInt().toString();
    }
    return rounded.toStringAsFixed(2);
  }

  static String _fmtQty(double qty) {
    final rounded = round2(qty);
    if (rounded == rounded.roundToDouble()) {
      return rounded.toInt().toString();
    }
    return rounded.toString();
  }
}
