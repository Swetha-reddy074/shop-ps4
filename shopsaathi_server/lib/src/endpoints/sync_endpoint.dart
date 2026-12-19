import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/shop_auth_guard.dart';

/// Real-time Serverpod Stream endpoint pushing shop mutations to all connected
/// mobile and web devices in under 1 second.
class SyncEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Yields an initial `connected` heartbeat followed by live [SyncEvent]s
  /// scoped strictly to the authenticated caller's shop channel.
  Stream<SyncEvent> watchShopEvents(Session session) async* {
    final shop = await ShopAuthGuard.requireShop(session);
    final channelName = ShopAuthGuard.shopEventChannel(shop.id!);

    yield SyncEvent(
      eventType: 'connected',
      entityId: shop.id,
      summary: 'Connected to live updates for ${shop.name}',
      timestamp: DateTime.now().toUtc(),
    );

    final stream = session.messages.createStream<SyncEvent>(channelName);
    await for (final event in stream) {
      yield event;
    }
  }
}
