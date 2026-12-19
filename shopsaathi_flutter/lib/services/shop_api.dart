import 'dart:typed_data';

import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';

import '../client.dart';
import 'local_preview_store.dart';

/// Unified API facade:
/// - When authenticated against a live Serverpod backend (`client.auth.isAuthenticated`),
///   calls go straight through the type-safe generated Serverpod client (with
///   `requireLogin => true` strictly enforced on the server).
/// - Otherwise, seamlessly runs against [LocalPreviewStore] so the app opens
///   directly into the full interactive ShopSaathi experience with zero auth wall.
class ShopApi {
  ShopApi._();

  static bool get isLiveBackend => client.auth.isAuthenticated;

  static Stream<SyncEvent> watchShopEvents() => isLiveBackend
      ? client.sync.watchShopEvents()
      : LocalPreviewStore.instance.watchEvents();

  static Future<Shop> getCurrentShop() => isLiveBackend
      ? client.shop.getCurrentShop()
      : LocalPreviewStore.instance.getCurrentShop();

  static Future<Shop> updateShop(
    String name,
    String defaultLanguage,
    double defaultCreditLimit,
    String? phone,
  ) =>
      isLiveBackend
          ? client.shop.updateShop(
              name,
              defaultLanguage,
              defaultCreditLimit,
              phone,
            )
          : LocalPreviewStore.instance.updateShop(
              name,
              defaultLanguage,
              defaultCreditLimit,
              phone,
            );

  static Future<PulseSummary> getPulseSummary() => isLiveBackend
      ? client.shop.getPulseSummary()
      : LocalPreviewStore.instance.getPulseSummary();

  static Future<List<ActivityLog>> listActivityLogs({int limit = 40}) =>
      isLiveBackend
          ? client.shop.listActivityLogs(limit: limit)
          : LocalPreviewStore.instance.listActivityLogs(limit: limit);

  static Future<ActivityLog> undoActivity(int activityId) => isLiveBackend
      ? client.shop.undoActivity(activityId)
      : LocalPreviewStore.instance.undoActivity(activityId);

  static Future<DraftAction> submitTextDraft(
    String rawText, {
    String sourceType = 'whatsapp_paste',
  }) =>
      isLiveBackend
          ? client.capture.submitTextDraft(rawText, sourceType: sourceType)
          : LocalPreviewStore.instance.submitTextDraft(
              rawText,
              sourceType: sourceType,
            );

  static Future<DraftAction> submitVoiceDraft(
    ByteData audioBytes,
    String fileExtension, {
    String? languageCode,
  }) =>
      isLiveBackend
          ? client.capture.submitVoiceDraft(
              audioBytes,
              fileExtension,
              languageCode: languageCode,
            )
          : LocalPreviewStore.instance.submitVoiceDraft(
              audioBytes,
              fileExtension,
              languageCode: languageCode,
            );

  static Future<List<DraftAction>> listPendingDrafts() => isLiveBackend
      ? client.capture.listPendingDrafts()
      : LocalPreviewStore.instance.listPendingDrafts();

  static Future<DraftAction> dismissDraft(int draftId) => isLiveBackend
      ? client.capture.dismissDraft(draftId)
      : LocalPreviewStore.instance.dismissDraft(draftId);

  static Future<ActivityLog> confirmDraft(DraftCommitInput input) =>
      isLiveBackend
          ? client.capture.confirmDraft(input)
          : LocalPreviewStore.instance.confirmDraft(input);

  static Future<List<Product>> listProducts({
    String? query,
    bool lowStockOnly = false,
  }) =>
      isLiveBackend
          ? client.catalog.listProducts(query: query, lowStockOnly: lowStockOnly)
          : LocalPreviewStore.instance.listProducts(
              query: query,
              lowStockOnly: lowStockOnly,
            );

  static Future<Product> upsertProduct(Product product) => isLiveBackend
      ? client.catalog.upsertProduct(product)
      : LocalPreviewStore.instance.upsertProduct(product);

  static Future<Product> adjustStock(
    int productId,
    double deltaQty, {
    String? note,
  }) =>
      isLiveBackend
          ? client.catalog.adjustStock(productId, deltaQty, note: note)
          : LocalPreviewStore.instance.adjustStock(
              productId,
              deltaQty,
              note: note,
            );

  static Future<List<ShopOrder>> listOrders({String? status}) => isLiveBackend
      ? client.order.listOrders(status: status)
      : LocalPreviewStore.instance.listOrders(status: status);

  static Future<List<OrderItem>> listOrderItems(int orderId) => isLiveBackend
      ? client.order.listOrderItems(orderId)
      : LocalPreviewStore.instance.listOrderItems(orderId);

  static Future<ShopOrder> updateOrderStatus(int orderId, String newStatus) =>
      isLiveBackend
          ? client.order.updateOrderStatus(orderId, newStatus)
          : LocalPreviewStore.instance.updateOrderStatus(orderId, newStatus);

  static Future<ShopOrder> cancelOrder(int orderId, {String? reason}) =>
      isLiveBackend
          ? client.order.cancelOrder(orderId, reason: reason)
          : LocalPreviewStore.instance.cancelOrder(orderId, reason: reason);

  static Future<List<Customer>> listCustomers({
    String? query,
    bool overdueOnly = false,
  }) =>
      isLiveBackend
          ? client.khata.listCustomers(query: query, overdueOnly: overdueOnly)
          : LocalPreviewStore.instance.listCustomers(
              query: query,
              overdueOnly: overdueOnly,
            );

  static Future<Customer> upsertCustomer(Customer customer) => isLiveBackend
      ? client.khata.upsertCustomer(customer)
      : LocalPreviewStore.instance.upsertCustomer(customer);

  static Future<List<LedgerEntry>> listLedgerEntries(int customerId) =>
      isLiveBackend
          ? client.khata.listLedgerEntries(customerId)
          : LocalPreviewStore.instance.listLedgerEntries(customerId);

  static Future<LedgerEntry> recordPayment(
    int customerId,
    double amount, {
    String? note,
  }) =>
      isLiveBackend
          ? client.khata.recordPayment(customerId, amount, note: note)
          : LocalPreviewStore.instance.recordPayment(
              customerId,
              amount,
              note: note,
            );

  static Future<ReminderDraft> generateReminder(
    int customerId, {
    required String tone,
    required String language,
  }) =>
      isLiveBackend
          ? client.khata.generateReminder(
              customerId,
              tone: tone,
              language: language,
            )
          : LocalPreviewStore.instance.generateReminder(
              customerId,
              tone: tone,
              language: language,
            );

  /// Creates a fast counter Quick Bill (routes to local preview store or
  /// creates+confirms a manual draft on the live Serverpod backend).
  static Future<(ShopOrder, List<OrderItem>, ActivityLog)> createQuickSale({
    required List<(Product product, double qty)> cart,
    required String paymentMode,
    Customer? customer,
    String? note,
  }) async {
    if (!isLiveBackend) {
      return LocalPreviewStore.instance.createQuickSale(
        cart: cart,
        paymentMode: paymentMode,
        customer: customer,
        note: note,
      );
    }
    final summaryText = cart
        .map((e) => '${e.$2} ${e.$1.unit} ${e.$1.name}')
        .join(', ');
    final draft = await client.capture.submitTextDraft(
      '${customer != null ? '${customer.name}: ' : ''}$summaryText $paymentMode',
      sourceType: 'manual',
    );
    final log = await client.capture.confirmDraft(
      DraftCommitInput(
        draftId: draft.id!,
        intentType: 'create_order',
        customerId: customer?.id,
        customerName: customer?.name,
        paymentMode: paymentMode,
        note: note,
        items: cart
            .map(
              (e) => DraftCommitItem(
                productId: e.$1.id!,
                productName: e.$1.name,
                quantity: e.$2,
                unit: e.$1.unit,
                unitPrice: e.$1.price,
              ),
            )
            .toList(),
      ),
    );
    final orders = await client.order.listOrders();
    final order = orders.firstWhere((o) => o.id == log.entityId);
    final items = await client.order.listOrderItems(order.id!);
    return (order, items, log);
  }

  /// Returns today's cash/UPI/udhaar money split (Galla).
  static Future<(double cash, double upi, double credit, int count)>
      getTodayGallaSplit() async {
    if (!isLiveBackend) {
      return LocalPreviewStore.instance.getTodayGallaSplit();
    }
    final orders = await client.order.listOrders();
    final now = DateTime.now();
    double cash = 0, upi = 0, credit = 0;
    var count = 0;
    for (final o in orders) {
      if (o.status == 'cancelled') continue;
      final local = o.createdAt.toLocal();
      if (local.year == now.year &&
          local.month == now.month &&
          local.day == now.day) {
        count++;
        if (o.paymentMode == 'cash') {
          cash += o.totalAmount;
        } else if (o.paymentMode == 'upi') {
          upi += o.totalAmount;
        } else {
          credit += o.totalAmount;
        }
      }
    }
    return (cash, upi, credit, count);
  }
}
