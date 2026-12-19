import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'demo_seed_service.dart';

/// Shared multi-tenant authentication and shop isolation guard.
///
/// Every protected endpoint should keep `bool get requireLogin => true;` and
/// call [ShopAuthGuard.requireShop] to scope all reads/writes to the caller's
/// owning [Shop].
class ShopAuthGuard {
  const ShopAuthGuard._();

  static const String defaultShopName = 'Sharma General Store';
  static const String defaultLanguage = 'hi-IN';
  static const double defaultCreditLimit = 3000.0;
  static const String defaultDemoPhone = '9876500001';

  /// Returns the Serverpod real-time message channel scoped to [shopId].
  static String shopEventChannel(int shopId) => 'shop_events_$shopId';

  /// Extracts the authenticated user's identifier from [session].
  ///
  /// Throws a [StateError] when the session is not authenticated.
  static String requireUserId(Session session) {
    final authInfo = session.authenticated;
    if (authInfo == null || authInfo.userIdentifier.isEmpty) {
      throw StateError('Authentication required to access ShopSaathi.');
    }
    return authInfo.userIdentifier;
  }

  /// Resolves the authenticated caller's owning [Shop].
  ///
  /// On first login for a new user, automatically provisions a demo shop
  /// ("Sharma General Store") and seeds it via [DemoSeedService.seedDemoShop].
  static Future<Shop> requireShop(Session session) async {
    final userId = requireUserId(session);
    return resolveShopForOwner(session, userId);
  }

  /// Resolves or creates the shop owned by [ownerUserId].
  ///
  /// Useful for authenticated endpoints (via [requireShop]) and automated
  /// integration tests that verify tenant isolation.
  static Future<Shop> resolveShopForOwner(
    Session session,
    String ownerUserId, {
    bool seedIfNew = true,
  }) async {
    final existing = await Shop.db.findFirstRow(
      session,
      where: (t) => t.ownerUserId.equals(ownerUserId),
      orderBy: (t) => t.id,
    );
    if (existing != null) {
      return existing;
    }

    final created = await Shop.db.insertRow(
      session,
      Shop(
        name: defaultShopName,
        ownerUserId: ownerUserId,
        defaultLanguage: defaultLanguage,
        defaultCreditLimit: defaultCreditLimit,
        phone: defaultDemoPhone,
        createdAt: DateTime.now().toUtc(),
      ),
    );

    if (seedIfNew) {
      await DemoSeedService.seedDemoShop(
        session,
        created,
        actorId: ownerUserId,
      );
    }

    return created;
  }

  /// Ensures a row belonging to [rowShopId] is owned by [callerShop].
  static void assertSameShop(Shop callerShop, int rowShopId, {String? entity}) {
    if (callerShop.id == null || callerShop.id != rowShopId) {
      final label = entity ?? 'resource';
      throw StateError('Access denied: $label belongs to another shop.');
    }
  }
}
