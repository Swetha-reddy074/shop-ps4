import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';

import '../services/shop_api.dart';
import 'shop_providers.dart';

/// Current state of the live Serverpod Stream connection for this shop.
class SyncStatusState {
  final bool isConnected;
  final int pulseTick;
  final SyncEvent? lastEvent;

  const SyncStatusState({
    this.isConnected = false,
    this.pulseTick = 0,
    this.lastEvent,
  });

  SyncStatusState copyWith({
    bool? isConnected,
    int? pulseTick,
    SyncEvent? lastEvent,
  }) {
    return SyncStatusState(
      isConnected: isConnected ?? this.isConnected,
      pulseTick: pulseTick ?? this.pulseTick,
      lastEvent: lastEvent ?? this.lastEvent,
    );
  }
}

/// Manages `client.sync.watchShopEvents()` with automatic exponential backoff
/// reconnect when authenticated, and invalidates affected providers on every
/// incoming [SyncEvent].
class SyncStatusNotifier extends Notifier<SyncStatusState> {
  StreamSubscription<SyncEvent>? _subscription;
  Timer? _retryTimer;
  int _retryAttempt = 0;
  bool _running = false;
  bool _disposed = false;

  @override
  SyncStatusState build() {
    ref.onDispose(() {
      _disposed = true;
      _stopListening();
    });
    return const SyncStatusState();
  }

  /// Starts watching the shop event stream if not already active.
  void start() {
    if (_running || _disposed) return;
    _running = true;
    _retryAttempt = 0;
    _connect();
  }

  /// Stops watching (for example on sign-out).
  void stop() {
    _running = false;
    _stopListening();
    state = const SyncStatusState();
  }

  void _stopListening() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _subscription?.cancel();
    _subscription = null;
  }

  void _connect() {
    if (!_running || _disposed) return;
    _subscription?.cancel();

    try {
      final stream = ShopApi.watchShopEvents();
      _subscription = stream.listen(
        _handleEvent,
        onError: (_) {
          _scheduleReconnect();
        },
        onDone: () {
          _scheduleReconnect();
        },
        cancelOnError: true,
      );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _handleEvent(SyncEvent event) {
    if (_disposed) return;
    _retryAttempt = 0;

    final isHeartbeat = event.eventType == 'connected';
    state = state.copyWith(
      isConnected: true,
      pulseTick: isHeartbeat ? state.pulseTick : state.pulseTick + 1,
      lastEvent: event,
    );

    if (!isHeartbeat) {
      _invalidateAffectedProviders(event.eventType);
    }
  }

  void _invalidateAffectedProviders(String eventType) {
    // Always refresh pulse summary and activity logs on real mutations.
    ref.invalidate(pulseSummaryProvider);
    ref.invalidate(activityLogsProvider);

    final type = eventType.toLowerCase();
    if (type.contains('draft')) {
      ref.invalidate(pendingDraftsProvider);
    }
    if (type.contains('order') || type.contains('draft') || type.contains('undo')) {
      ref.invalidate(ordersProvider);
      ref.invalidate(orderItemsProvider);
    }
    if (type.contains('stock') ||
        type.contains('product') ||
        type.contains('order') ||
        type.contains('draft') ||
        type.contains('undo')) {
      ref.invalidate(productsProvider);
      ref.invalidate(allProductsProvider);
    }
    if (type.contains('payment') ||
        type.contains('customer') ||
        type.contains('khata') ||
        type.contains('order') ||
        type.contains('draft') ||
        type.contains('undo')) {
      ref.invalidate(customersProvider);
      ref.invalidate(ledgerEntriesProvider);
    }
    if (type.contains('shop')) {
      ref.invalidate(currentShopProvider);
    }
  }

  void _scheduleReconnect() {
    if (_disposed || !_running) return;
    state = state.copyWith(isConnected: false);
    _subscription?.cancel();
    _subscription = null;

    final seconds = min(30, pow(2, _retryAttempt).toInt());
    _retryAttempt = min(_retryAttempt + 1, 5);
    _retryTimer?.cancel();
    _retryTimer = Timer(Duration(seconds: seconds), _connect);
  }
}

final syncStatusProvider =
    NotifierProvider<SyncStatusNotifier, SyncStatusState>(
      SyncStatusNotifier.new,
    );
