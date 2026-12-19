import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/atomic_ops_service.dart';
import '../services/shop_auth_guard.dart';

/// Core shop profile, daily pulse summary, activity log, and undo endpoint.
class ShopEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Returns the authenticated caller's [Shop], auto-provisioning and seeding
  /// "Sharma General Store" on first login.
  Future<Shop> getCurrentShop(Session session) async {
    return ShopAuthGuard.requireShop(session);
  }

  /// Updates mutable shop profile settings for the caller's shop.
  Future<Shop> updateShop(
    Session session,
    String name,
    String defaultLanguage,
    double defaultCreditLimit,
    String? phone,
  ) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Shop name cannot be empty.');
    }
    if (defaultCreditLimit < 0) {
      throw ArgumentError('Default credit limit cannot be negative.');
    }
    final trimmedLanguage = defaultLanguage.trim();
    final trimmedPhone = phone?.trim();

    shop.name = trimmedName;
    shop.defaultLanguage =
        trimmedLanguage.isNotEmpty ? trimmedLanguage : ShopAuthGuard.defaultLanguage;
    shop.defaultCreditLimit = AtomicOpsService.round2(defaultCreditLimit);
    shop.phone = (trimmedPhone != null && trimmedPhone.isNotEmpty)
        ? trimmedPhone
        : null;

    final updated = await Shop.db.updateRow(session, shop);
    await AtomicOpsService.broadcastEvent(
      session,
      shop.id!,
      'shop_updated',
      'Updated shop profile "${updated.name}"',
      entityId: updated.id,
    );
    return updated;
  }

  /// Computes the action-first daily operational summary for Today's Pulse.
  Future<PulseSummary> getPulseSummary(Session session) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final shopId = shop.id!;
    final now = DateTime.now().toUtc();

    // Use IST (UTC+5:30) day boundary so "today" matches Indian store hours.
    const istOffset = Duration(hours: 5, minutes: 30);
    final nowIst = now.add(istOffset);
    final startOfDayUtc = DateTime.utc(
      nowIst.year,
      nowIst.month,
      nowIst.day,
    ).subtract(istOffset);
    final overdueCutoff = now.subtract(const Duration(days: 7));

    final pendingDraftsCount = await DraftAction.db.count(
      session,
      where: (t) => t.shopId.equals(shopId) & t.status.equals('pending'),
    );

    final orders = await ShopOrder.db.find(
      session,
      where: (t) => t.shopId.equals(shopId),
    );
    var pendingOrdersCount = 0;
    var packingOrdersCount = 0;
    var readyOrdersCount = 0;
    var todaySalesTotal = 0.0;
    var todayOrdersCount = 0;

    for (final order in orders) {
      switch (order.status) {
        case 'pending':
          pendingOrdersCount++;
          break;
        case 'packing':
          packingOrdersCount++;
          break;
        case 'ready':
          readyOrdersCount++;
          break;
      }
      if (order.status != 'cancelled' &&
          !order.createdAt.isBefore(startOfDayUtc)) {
        todayOrdersCount++;
        todaySalesTotal += order.totalAmount;
      }
    }

    final products = await Product.db.find(
      session,
      where: (t) => t.shopId.equals(shopId),
      orderBy: (t) => t.stockQty,
    );
    final lowStockProducts = products
        .where((p) => p.stockQty <= p.lowStockThreshold)
        .toList();

    final customers = await Customer.db.find(
      session,
      where: (t) => t.shopId.equals(shopId),
    );
    var totalReceivables = 0.0;
    final overdueCustomers = <Customer>[];

    for (final customer in customers) {
      if (customer.balanceDue > 0) {
        totalReceivables += customer.balanceDue;
        final isStale = customer.lastActivityAt.isBefore(overdueCutoff);
        final isNearLimit = customer.creditLimit > 0 &&
            customer.balanceDue > customer.creditLimit * 0.8;
        if (isStale || isNearLimit) {
          overdueCustomers.add(customer);
        }
      }
    }
    overdueCustomers.sort((a, b) => b.balanceDue.compareTo(a.balanceDue));

    return PulseSummary(
      pendingDraftsCount: pendingDraftsCount,
      pendingOrdersCount: pendingOrdersCount,
      packingOrdersCount: packingOrdersCount,
      readyOrdersCount: readyOrdersCount,
      lowStockCount: lowStockProducts.length,
      totalReceivables: AtomicOpsService.round2(totalReceivables),
      overdueCustomersCount: overdueCustomers.length,
      todaySalesTotal: AtomicOpsService.round2(todaySalesTotal),
      todayOrdersCount: todayOrdersCount,
      lowStockProducts: lowStockProducts,
      overdueCustomers: overdueCustomers,
    );
  }

  /// Lists recent immutable activity log entries for the caller's shop.
  Future<List<ActivityLog>> listActivityLogs(
    Session session, {
    int limit = 40,
  }) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final safeLimit = limit.clamp(1, 200);
    return ActivityLog.db.find(
      session,
      where: (t) => t.shopId.equals(shop.id!),
      orderBy: (t) => t.createdAt.desc(),
      limit: safeLimit,
    );
  }

  /// Atomically reverts an [ActivityLog] entry owned by the caller's shop.
  Future<ActivityLog> undoActivity(Session session, int activityId) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final actorId = ShopAuthGuard.requireUserId(session);
    return AtomicOpsService.undoActivity(
      session,
      shopId: shop.id!,
      actorId: actorId,
      activityId: activityId,
    );
  }
}
