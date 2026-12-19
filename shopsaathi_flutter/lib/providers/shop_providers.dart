import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';

import '../services/shop_api.dart';

/// Top-level navigation destinations in ShopSaathi.
enum ShopTab { pulse, inbox, orders, stock, khata, audit }

/// Selected tab index notifier (Riverpod 3.5 idiomatic Notifier).
class SelectedTabNotifier extends Notifier<ShopTab> {
  @override
  ShopTab build() => ShopTab.pulse;

  void select(ShopTab tab) => state = tab;
}

final selectedTabProvider = NotifierProvider<SelectedTabNotifier, ShopTab>(
  SelectedTabNotifier.new,
);

/// Selected order status filter (`null` = All).
class OrderStatusFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? status) => state = status;
}

final orderStatusFilterProvider =
    NotifierProvider<OrderStatusFilterNotifier, String?>(
      OrderStatusFilterNotifier.new,
    );

/// Product catalog filter state.
class ProductFilterState {
  final String query;
  final bool lowStockOnly;

  const ProductFilterState({this.query = '', this.lowStockOnly = false});

  ProductFilterState copyWith({String? query, bool? lowStockOnly}) =>
      ProductFilterState(
        query: query ?? this.query,
        lowStockOnly: lowStockOnly ?? this.lowStockOnly,
      );
}

class ProductFilterNotifier extends Notifier<ProductFilterState> {
  @override
  ProductFilterState build() => const ProductFilterState();

  void setQuery(String query) => state = state.copyWith(query: query);
  void toggleLowStock(bool value) => state = state.copyWith(lowStockOnly: value);
}

final productFilterProvider =
    NotifierProvider<ProductFilterNotifier, ProductFilterState>(
      ProductFilterNotifier.new,
    );

/// Customer khata filter state.
class CustomerFilterState {
  final String query;
  final bool overdueOnly;

  const CustomerFilterState({this.query = '', this.overdueOnly = false});

  CustomerFilterState copyWith({String? query, bool? overdueOnly}) =>
      CustomerFilterState(
        query: query ?? this.query,
        overdueOnly: overdueOnly ?? this.overdueOnly,
      );
}

class CustomerFilterNotifier extends Notifier<CustomerFilterState> {
  @override
  CustomerFilterState build() => const CustomerFilterState();

  void setQuery(String query) => state = state.copyWith(query: query);
  void toggleOverdue(bool value) => state = state.copyWith(overdueOnly: value);
}

final customerFilterProvider =
    NotifierProvider<CustomerFilterNotifier, CustomerFilterState>(
      CustomerFilterNotifier.new,
    );

/// Selected voice language code for Gnani STT (`indic-auto` default).
class CaptureLanguageNotifier extends Notifier<String> {
  @override
  String build() => 'indic-auto';

  void select(String code) => state = code;
}

final captureLanguageProvider =
    NotifierProvider<CaptureLanguageNotifier, String>(
      CaptureLanguageNotifier.new,
    );

/// Current shop profile (live Serverpod or local preview).
final currentShopProvider = FutureProvider<Shop>((ref) async {
  return ShopApi.getCurrentShop();
});

/// Action-first Today's Pulse summary.
final pulseSummaryProvider = FutureProvider<PulseSummary>((ref) async {
  return ShopApi.getPulseSummary();
});

/// Today's cash-register split (Cash / UPI / Udhaar).
final todayGallaProvider =
    FutureProvider<(double cash, double upi, double credit, int count)>((
      ref,
    ) async {
      return ShopApi.getTodayGallaSplit();
    });

/// Pending DraftAction queue for Action Inbox.
final pendingDraftsProvider = FutureProvider<List<DraftAction>>((ref) async {
  return ShopApi.listPendingDrafts();
});

/// Live orders filtered by [orderStatusFilterProvider].
final ordersProvider = FutureProvider<List<ShopOrder>>((ref) async {
  final status = ref.watch(orderStatusFilterProvider);
  return ShopApi.listOrders(status: status);
});

/// Order line items fetched lazily per order card.
final orderItemsProvider = FutureProvider.family<List<OrderItem>, int>((
  ref,
  orderId,
) async {
  return ShopApi.listOrderItems(orderId);
});

/// Filtered product catalog for Stock Quick Manager.
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final filter = ref.watch(productFilterProvider);
  final query = filter.query.trim();
  return ShopApi.listProducts(
    query: query.isEmpty ? null : query,
    lowStockOnly: filter.lowStockOnly,
  );
});

/// Full unfiltered product list used for Draft Card product pickers.
final allProductsProvider = FutureProvider<List<Product>>((ref) async {
  return ShopApi.listProducts(lowStockOnly: false);
});

/// Filtered customer list for Khata screen.
final customersProvider = FutureProvider<List<Customer>>((ref) async {
  final filter = ref.watch(customerFilterProvider);
  final query = filter.query.trim();
  return ShopApi.listCustomers(
    query: query.isEmpty ? null : query,
    overdueOnly: filter.overdueOnly,
  );
});

/// Customer khata statement ledger entries fetched lazily.
final ledgerEntriesProvider = FutureProvider.family<List<LedgerEntry>, int>((
  ref,
  customerId,
) async {
  return ShopApi.listLedgerEntries(customerId);
});

/// Immutable activity audit timeline.
final activityLogsProvider = FutureProvider<List<ActivityLog>>((ref) async {
  return ShopApi.listActivityLogs(limit: 40);
});

/// Helper to invalidate all shop data after a major mutation (e.g. Undo / Confirm).
void invalidateShopData(WidgetRef ref) {
  ref.invalidate(pulseSummaryProvider);
  ref.invalidate(todayGallaProvider);
  ref.invalidate(pendingDraftsProvider);
  ref.invalidate(ordersProvider);
  ref.invalidate(orderItemsProvider);
  ref.invalidate(productsProvider);
  ref.invalidate(allProductsProvider);
  ref.invalidate(customersProvider);
  ref.invalidate(ledgerEntriesProvider);
  ref.invalidate(activityLogsProvider);
}
