import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/atomic_ops_service.dart';
import '../services/shop_auth_guard.dart';

/// Order listing, line-item inspection, status progression, and cancellation.
class OrderEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const Set<String> validStatuses = {
    'pending',
    'packing',
    'ready',
    'completed',
    'cancelled',
  };

  /// Lists orders for the caller's shop, optionally filtered by [status].
  Future<List<ShopOrder>> listOrders(
    Session session, {
    String? status,
  }) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final shopId = shop.id!;
    final normalizedStatus = status?.trim().toLowerCase() ?? '';

    if (normalizedStatus.isNotEmpty && normalizedStatus != 'all') {
      return ShopOrder.db.find(
        session,
        where: (t) =>
            t.shopId.equals(shopId) & t.status.equals(normalizedStatus),
        orderBy: (t) => t.createdAt.desc(),
      );
    }

    return ShopOrder.db.find(
      session,
      where: (t) => t.shopId.equals(shopId),
      orderBy: (t) => t.createdAt.desc(),
    );
  }

  /// Returns all [OrderItem] rows for [orderId] after verifying ownership.
  Future<List<OrderItem>> listOrderItems(Session session, int orderId) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final order = await ShopOrder.db.findById(session, orderId);
    if (order == null) {
      throw StateError('Order #$orderId not found.');
    }
    ShopAuthGuard.assertSameShop(shop, order.shopId, entity: 'order');

    return OrderItem.db.find(
      session,
      where: (t) => t.shopId.equals(shop.id!) & t.orderId.equals(orderId),
      orderBy: (t) => t.id,
    );
  }

  /// Advances or changes an order's fulfillment status, logging an
  /// `order_status` [ActivityLog] and broadcasting a live [SyncEvent].
  Future<ShopOrder> updateOrderStatus(
    Session session,
    int orderId,
    String newStatus,
  ) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final actorId = ShopAuthGuard.requireUserId(session);
    final shopId = shop.id!;
    final normalized = newStatus.trim().toLowerCase();

    if (!validStatuses.contains(normalized)) {
      throw ArgumentError(
        'Invalid order status "$newStatus". Expected one of: ${validStatuses.join(', ')}.',
      );
    }
    if (normalized == 'cancelled') {
      return cancelOrder(session, orderId);
    }

    final now = DateTime.now().toUtc();
    final updated = await session.db.transaction((transaction) async {
      final order = await ShopOrder.db.findById(
        session,
        orderId,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );
      if (order == null) {
        throw StateError('Order #$orderId not found.');
      }
      ShopAuthGuard.assertSameShop(shop, order.shopId, entity: 'order');
      if (order.status == 'cancelled') {
        throw StateError(
          'Cannot change status of cancelled order #$orderId.',
        );
      }

      final priorStatus = order.status;
      if (priorStatus == normalized) {
        return order;
      }

      order.status = normalized;
      order.updatedAt = now;
      final saved = await ShopOrder.db.updateRow(
        session,
        order,
        transaction: transaction,
      );

      await ActivityLog.db.insertRow(
        session,
        ActivityLog(
          shopId: shopId,
          actorId: actorId,
          actionType: 'order_status',
          entityType: 'order',
          entityId: order.id!,
          summary:
              'Moved order #${order.id} for ${order.customerName} from $priorStatus to $normalized',
          beforeJson: jsonEncode({'status': priorStatus}),
          afterJson: jsonEncode({'status': normalized}),
          isReverted: false,
          createdAt: now,
        ),
        transaction: transaction,
      );

      return saved;
    });

    await AtomicOpsService.broadcastEvent(
      session,
      shopId,
      'order_status_updated',
      'Order #${updated.id} is now ${updated.status}',
      entityId: updated.id,
    );
    return updated;
  }

  /// Atomically cancels [orderId], restores stock for all its line items,
  /// reverses any linked credit ledger charge, logs the action, and broadcasts
  /// a live [SyncEvent].
  Future<ShopOrder> cancelOrder(
    Session session,
    int orderId, {
    String? reason,
  }) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final actorId = ShopAuthGuard.requireUserId(session);
    final shopId = shop.id!;
    final cleanReason = reason?.trim();
    final now = DateTime.now().toUtc();

    final result = await session.db.transaction((transaction) async {
      final order = await ShopOrder.db.findById(
        session,
        orderId,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );
      if (order == null) {
        throw StateError('Order #$orderId not found.');
      }
      ShopAuthGuard.assertSameShop(shop, order.shopId, entity: 'order');

      if (order.status == 'cancelled') {
        return (order: order, alreadyCancelled: true);
      }

      final priorStatus = order.status;
      final items = await OrderItem.db.find(
        session,
        where: (t) => t.shopId.equals(shopId) & t.orderId.equals(orderId),
        transaction: transaction,
      );

      final qtyByProductId = <int, double>{};
      for (final item in items) {
        qtyByProductId[item.productId] = AtomicOpsService.round2(
          (qtyByProductId[item.productId] ?? 0.0) + item.quantity,
        );
      }
      final sortedProductIds = qtyByProductId.keys.toList()..sort();

      final beforeItems = <Map<String, dynamic>>[];
      final afterItems = <Map<String, dynamic>>[];

      for (final productId in sortedProductIds) {
        final qtyToRestore = qtyByProductId[productId]!;
        final product = await Product.db.findById(
          session,
          productId,
          transaction: transaction,
          lockMode: LockMode.forUpdate,
        );
        if (product != null && product.shopId == shopId) {
          final priorStock = AtomicOpsService.round2(product.stockQty);
          final restoredStock =
              AtomicOpsService.round2(priorStock + qtyToRestore);
          final appliedDelta =
              AtomicOpsService.round2(restoredStock - priorStock);
          product.stockQty = restoredStock;
          product.updatedAt = now;
          await Product.db.updateRow(
            session,
            product,
            transaction: transaction,
          );
          beforeItems.add({
            'productId': product.id,
            'productName': product.name,
            'stockQty': priorStock,
          });
          afterItems.add({
            'productId': product.id,
            'productName': product.name,
            'stockQty': restoredStock,
            'appliedDelta': appliedDelta,
          });
        }
      }

      double? priorBalance;
      double? newBalance;
      double? ledgerAmount;

      if (order.paymentMode == 'credit' &&
          order.customerId != null &&
          order.totalAmount > 0) {
        final customer = await Customer.db.findById(
          session,
          order.customerId!,
          transaction: transaction,
          lockMode: LockMode.forUpdate,
        );
        if (customer != null && customer.shopId == shopId) {
          ledgerAmount = AtomicOpsService.round2(order.totalAmount);
          priorBalance = AtomicOpsService.round2(customer.balanceDue);
          newBalance = AtomicOpsService.round2(priorBalance - ledgerAmount);
          await LedgerEntry.db.insertRow(
            session,
            LedgerEntry(
              shopId: shopId,
              customerId: customer.id!,
              orderId: order.id,
              entryType: 'reversal',
              amount: -ledgerAmount,
              note: (cleanReason != null && cleanReason.isNotEmpty)
                  ? 'Order #${order.id} cancelled: $cleanReason'
                  : 'Order #${order.id} cancelled',
              createdAt: now,
            ),
            transaction: transaction,
          );
          customer.balanceDue = newBalance;
          customer.lastActivityAt = now;
          await Customer.db.updateRow(
            session,
            customer,
            transaction: transaction,
          );
        }
      }

      order.status = 'cancelled';
      if (cleanReason != null && cleanReason.isNotEmpty) {
        final existingNote = order.note?.trim() ?? '';
        order.note = existingNote.isEmpty
            ? 'Cancelled: $cleanReason'
            : '$existingNote | Cancelled: $cleanReason';
      }
      order.updatedAt = now;
      final saved = await ShopOrder.db.updateRow(
        session,
        order,
        transaction: transaction,
      );

      final summary = (cleanReason != null && cleanReason.isNotEmpty)
          ? 'Cancelled order #${order.id} for ${order.customerName} ($cleanReason)'
          : 'Cancelled order #${order.id} for ${order.customerName}';

      await ActivityLog.db.insertRow(
        session,
        ActivityLog(
          shopId: shopId,
          actorId: actorId,
          actionType: 'order_cancel',
          entityType: 'order',
          entityId: order.id!,
          summary: summary,
          beforeJson: jsonEncode({
            'status': priorStatus,
            'paymentMode': order.paymentMode,
            'items': beforeItems,
            if (ledgerAmount != null && order.customerId != null)
              'customerId': order.customerId,
            'ledgerAmount': ?ledgerAmount,
            'balanceDue': ?priorBalance,
          }),
          afterJson: jsonEncode({
            'status': 'cancelled',
            'items': afterItems,
            if (ledgerAmount != null && order.customerId != null)
              'customerId': order.customerId,
            'ledgerAmount': ?ledgerAmount,
            'balanceDue': ?newBalance,
          }),
          sourceSnippet: cleanReason,
          isReverted: false,
          createdAt: now,
        ),
        transaction: transaction,
      );

      return (order: saved, alreadyCancelled: false);
    });

    if (!result.alreadyCancelled) {
      await AtomicOpsService.broadcastEvent(
        session,
        shopId,
        'order_cancelled',
        'Cancelled order #${result.order.id} for ${result.order.customerName}',
        entityId: result.order.id,
      );
    }

    return result.order;
  }
}
