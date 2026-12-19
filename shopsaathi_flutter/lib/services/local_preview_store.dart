import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:shopsaathi_client/shopsaathi_client.dart';

/// In-memory interactive preview store mirroring Sharma General Store
/// so ShopSaathi can be explored end-to-end without an auth page or
/// live local PostgreSQL instance.
///
/// Server-side `requireLogin => true` authorization remains 100% intact
/// on all Serverpod endpoints; whenever connected to Serverpod Cloud or
/// an authenticated session, [ShopApi] routes directly to `client.*`.
class LocalPreviewStore {
  LocalPreviewStore._() {
    _seed();
  }

  static final LocalPreviewStore instance = LocalPreviewStore._();

  final StreamController<SyncEvent> _eventController =
      StreamController<SyncEvent>.broadcast();

  late Shop _shop;
  final List<Product> _products = [];
  final List<Customer> _customers = [];
  final List<DraftAction> _drafts = [];
  final List<ShopOrder> _orders = [];
  final List<OrderItem> _orderItems = [];
  final List<LedgerEntry> _ledgerEntries = [];
  final List<ActivityLog> _activityLogs = [];

  int _nextProductId = 1;
  int _nextCustomerId = 1;
  int _nextDraftId = 1;
  int _nextOrderId = 1;
  int _nextOrderItemId = 1;
  int _nextLedgerId = 1;
  int _nextActivityId = 1;

  Stream<SyncEvent> watchEvents() async* {
    yield SyncEvent(
      eventType: 'connected',
      summary: 'Interactive preview ready',
      timestamp: DateTime.now(),
    );
    yield* _eventController.stream;
  }

  void _emit(String eventType, String summary, {int? entityId}) {
    if (!_eventController.isClosed) {
      _eventController.add(
        SyncEvent(
          eventType: eventType,
          entityId: entityId,
          summary: summary,
          timestamp: DateTime.now(),
        ),
      );
    }
  }

  double _round2(double value) => (value * 100).roundToDouble() / 100;

  void _seed() {
    final now = DateTime.now();
    _shop = Shop(
      id: 1,
      name: 'Sharma General Store',
      ownerUserId: 'preview-owner',
      defaultLanguage: 'indic-auto',
      defaultCreditLimit: 2000,
      phone: '9876543210',
      createdAt: now.subtract(const Duration(days: 60)),
    );

    void addProd(
      String name,
      String unit,
      double price,
      double stock,
      double lowAt,
      String aliases,
    ) {
      _products.add(
        Product(
          id: _nextProductId++,
          shopId: 1,
          name: name,
          unit: unit,
          price: price,
          stockQty: stock,
          lowStockThreshold: lowAt,
          aliasesCsv: aliases,
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),
      );
    }

    addProd('Aashirvaad Atta 5kg', 'bag', 245, 18, 5, 'atta,gehu,aashirvaad,flour');
    addProd('Fortune Sunlite Oil 1L', 'bottle', 142, 3, 6, 'tel,oil,fortune,sunlite,refined');
    addProd('Tata Salt 1kg', 'pack', 28, 34, 8, 'namak,salt,tata');
    addProd('Amul Taaza Milk 1L', 'pack', 56, 2, 8, 'doodh,milk,amul,taaza');
    addProd('India Gate Basmati 5kg', 'bag', 495, 14, 4, 'chawal,rice,basmati,india gate');
    addProd('Toor Dal 1kg', 'kg', 168, 22, 6, 'dal,toor,arhar,lentil');
    addProd('Sugar (Madhur) 1kg', 'kg', 48, 28, 8, 'cheeni,chini,sugar,shakkar');
    addProd('Tata Tea Gold 500g', 'pack', 285, 11, 4, 'chai,tea,patti,tata tea');
    addProd('Amul Butter 100g', 'pack', 58, 2, 6, 'makkhan,butter,amul butter');
    addProd('Parle-G Family Pack', 'pack', 45, 40, 10, 'biscuit,parle,parleg');
    addProd('Maggi Noodles 4-Pack', 'pack', 56, 25, 8, 'maggi,noodles,maggie');
    addProd('Colgate Strong Teeth 200g', 'pack', 110, 16, 5, 'paste,colgate,toothpaste');
    addProd('Dettol Soap (Pack of 4)', 'pack', 148, 12, 4, 'sabun,soap,dettol');
    addProd('Surf Excel Easy Wash 1kg', 'pack', 135, 15, 5, 'surf,detergent,washing powder');
    addProd('Everest Haldi Powder 200g', 'pack', 62, 19, 5, 'haldi,turmeric,everest');
    addProd('MDH Mirch Powder 100g', 'pack', 54, 17, 5, 'mirch,mirchi,chilli,mdh');
    addProd('Kissan Fresh Tomato Ketchup 500g', 'bottle', 95, 10, 3, 'sauce,ketchup,kissan');
    addProd('Britannia Brown Bread', 'pack', 45, 9, 4, 'bread,roti,britannia');

    void addCust(
      String name,
      String? phone,
      double due,
      double limit,
      int daysAgo,
    ) {
      _customers.add(
        Customer(
          id: _nextCustomerId++,
          shopId: 1,
          name: name,
          phone: phone,
          balanceDue: due,
          creditLimit: limit,
          lastActivityAt: now.subtract(Duration(days: daysAgo)),
        ),
      );
    }

    addCust('Ramesh Bhai', '9820112233', 1450, 2000, 12);
    addCust('Sunita Sharma', '9811223344', 620, 1500, 3);
    addCust('Vikram Patel', '9833445566', 1820, 2000, 9);
    addCust('Meena Verma', '9844556677', 0, 2000, 2);
    addCust('Harish Gupta', '9855667788', 940, 2500, 15);
    addCust('Anita Joshi', '9866778899', 260, 1500, 1);
    addCust('Raju Tiwari', '9877889900', 0, 1000, 5);
    addCust('Pooja Nair', '9888990011', 480, 2000, 4);

    // Sample ledger history matching seeded balances
    void addLedger(int custId, String type, double amount, String note, int daysAgo) {
      _ledgerEntries.add(
        LedgerEntry(
          id: _nextLedgerId++,
          shopId: 1,
          customerId: custId,
          entryType: type,
          amount: amount,
          note: note,
          createdAt: now.subtract(Duration(days: daysAgo)),
        ),
      );
    }

    addLedger(1, 'credit_sale', 950, '2x Aashirvaad Atta, 1x Toor Dal, 2x Sugar', 12);
    addLedger(1, 'credit_sale', 500, '1x India Gate Basmati 5kg', 12);
    addLedger(2, 'credit_sale', 620, '2x Tata Tea Gold, 1x Salt', 3);
    addLedger(3, 'credit_sale', 1820, 'Monthly ration credit order', 9);
    addLedger(5, 'credit_sale', 940, '3x Fortune Oil, 4x Milk, 2x Dal', 15);
    addLedger(6, 'credit_sale', 260, '2x Surf Excel', 2);
    addLedger(8, 'credit_sale', 480, 'Tea, Bread, Butter & Biscuits', 4);

    // 4 sample orders across statuses
    void addOrder(
      int? custId,
      String custName,
      String status,
      String mode,
      List<(int, double)> items, {
      String? note,
      int hoursAgo = 1,
    }) {
      var total = 0.0;
      final orderId = _nextOrderId++;
      for (final (prodId, qty) in items) {
        final p = _products.firstWhere((x) => x.id == prodId);
        final line = _round2(qty * p.price);
        total += line;
        _orderItems.add(
          OrderItem(
            id: _nextOrderItemId++,
            shopId: 1,
            orderId: orderId,
            productId: p.id!,
            productName: p.name,
            quantity: qty,
            unit: p.unit,
            unitPrice: p.price,
            lineTotal: line,
          ),
        );
      }
      _orders.add(
        ShopOrder(
          id: orderId,
          shopId: 1,
          customerId: custId,
          customerName: custName,
          status: status,
          paymentMode: mode,
          totalAmount: _round2(total),
          note: note,
          createdAt: now.subtract(Duration(hours: hoursAgo)),
          updatedAt: now.subtract(Duration(hours: hoursAgo)),
        ),
      );
    }

    addOrder(2, 'Sunita Sharma', 'pending', 'upi', [(1, 1), (3, 2)], note: 'Deliver by 6 PM', hoursAgo: 1);
    addOrder(6, 'Anita Joshi', 'packing', 'credit', [(7, 2), (8, 1)], hoursAgo: 2);
    addOrder(4, 'Meena Verma', 'ready', 'cash', [(5, 1), (10, 2)], note: 'Pickup at counter', hoursAgo: 3);
    addOrder(7, 'Raju Tiwari', 'completed', 'cash', [(11, 3), (12, 1), (13, 1)], hoursAgo: 4);

    // 2 ready-to-confirm Draft Actions showcasing guardrails
    _drafts.add(
      _buildDraftFromText(
        'Ramesh Bhai ke liye 2 atta aur 4 fortune oil udhaar mein likh do',
        sourceType: 'whatsapp_paste',
      ),
    );
    _drafts.add(
      _buildDraftFromText(
        'Sunita Sharma ko 2 doodh aur 1 makkhan bhej do UPI',
        sourceType: 'voice',
      ),
    );

    _activityLogs.add(
      ActivityLog(
        id: _nextActivityId++,
        shopId: 1,
        actorId: 'preview-owner',
        actionType: 'draft_confirmed',
        entityType: 'order',
        entityId: 4,
        summary: 'Order #4 confirmed for Raju Tiwari (₹426, cash)',
        beforeJson: jsonEncode({'status': 'pending'}),
        afterJson: jsonEncode({'orderId': 4, 'status': 'completed'}),
        sourceSnippet: 'Raju Tiwari: 3 maggi, 1 colgate, 1 dettol cash',
        isReverted: false,
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
    );
  }

  Future<Shop> getCurrentShop() async => _shop;

  Future<Shop> updateShop(
    String name,
    String defaultLanguage,
    double defaultCreditLimit,
    String? phone,
  ) async {
    _shop = _shop.copyWith(
      name: name,
      defaultLanguage: defaultLanguage,
      defaultCreditLimit: defaultCreditLimit,
      phone: phone,
    );
    _emit('shop_updated', 'Shop settings updated');
    return _shop;
  }

  Future<PulseSummary> getPulseSummary() async {
    final now = DateTime.now();
    final lowStock = _products
        .where((p) => p.stockQty <= p.lowStockThreshold)
        .toList();
    final overdue = _customers.where((c) => _isOverdue(c, now)).toList();
    final todayOrders = _orders.where(
      (o) =>
          o.status != 'cancelled' &&
          o.createdAt.year == now.year &&
          o.createdAt.month == now.month &&
          o.createdAt.day == now.day,
    );
    return PulseSummary(
      pendingDraftsCount: _drafts.where((d) => d.status == 'pending').length,
      pendingOrdersCount: _orders.where((o) => o.status == 'pending').length,
      packingOrdersCount: _orders.where((o) => o.status == 'packing').length,
      readyOrdersCount: _orders.where((o) => o.status == 'ready').length,
      lowStockCount: lowStock.length,
      totalReceivables: _round2(
        _customers.fold(0.0, (sum, c) => sum + (c.balanceDue > 0 ? c.balanceDue : 0)),
      ),
      overdueCustomersCount: overdue.length,
      todaySalesTotal: _round2(
        todayOrders.fold(0.0, (sum, o) => sum + o.totalAmount),
      ),
      todayOrdersCount: todayOrders.length,
      lowStockProducts: lowStock,
      overdueCustomers: overdue,
    );
  }

  bool _isOverdue(Customer c, DateTime now) {
    if (c.balanceDue <= 0) return false;
    final days = now.difference(c.lastActivityAt).inDays;
    return days >= 7 || (c.creditLimit > 0 && c.balanceDue >= c.creditLimit * 0.8);
  }

  Future<List<DraftAction>> listPendingDrafts() async =>
      _drafts.where((d) => d.status == 'pending').toList().reversed.toList();

  Future<DraftAction> submitTextDraft(
    String rawText, {
    required String sourceType,
  }) async {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Please enter or paste a message first.');
    }
    final draft = _buildDraftFromText(trimmed, sourceType: sourceType);
    _drafts.add(draft);
    _emit('draft_created', 'New draft ready for review', entityId: draft.id);
    return draft;
  }

  Future<DraftAction> submitVoiceDraft(
    ByteData audioBytes,
    String fileExtension, {
    String? languageCode,
  }) async {
    throw StateError(
      'Voice transcription via Gnani.ai runs on the Serverpod backend. '
      'Paste or tap a sample WhatsApp message below to test the full flow in Local Preview.',
    );
  }

  Future<DraftAction> dismissDraft(int draftId) async {
    final idx = _drafts.indexWhere((d) => d.id == draftId);
    if (idx < 0) throw StateError('Draft not found.');
    if (_drafts[idx].status == 'confirmed') {
      throw StateError('Confirmed drafts cannot be dismissed. Use Undo from Activity Log.');
    }
    final updated = _drafts[idx].copyWith(status: 'dismissed');
    _drafts[idx] = updated;
    _emit('draft_dismissed', 'Draft dismissed', entityId: draftId);
    return updated;
  }

  Future<ActivityLog> confirmDraft(DraftCommitInput input) async {
    final dIdx = _drafts.indexWhere((d) => d.id == input.draftId);
    if (dIdx < 0) throw StateError('Draft not found.');
    final draft = _drafts[dIdx];
    if (draft.status != 'pending') {
      throw StateError('Draft #${draft.id} has already been processed.');
    }

    final now = DateTime.now();
    late ActivityLog log;

    if (input.intentType == 'create_order') {
      if (input.items.isEmpty) {
        throw ArgumentError('Add at least one item before confirming.');
      }
      final orderId = _nextOrderId++;
      var total = 0.0;
      final beforeItems = <Map<String, dynamic>>[];
      final afterItems = <Map<String, dynamic>>[];

      for (final item in input.items) {
        final pIdx = _products.indexWhere((p) => p.id == item.productId);
        if (pIdx < 0) throw StateError('Product #${item.productId} not found.');
        final prod = _products[pIdx];
        final unitPrice = item.unitPrice > 0 ? item.unitPrice : prod.price;
        final lineTotal = _round2(item.quantity * unitPrice);
        total += lineTotal;
        final priorStock = prod.stockQty;
        final newStock = _round2((priorStock - item.quantity).clamp(0, double.infinity));
        _products[pIdx] = prod.copyWith(stockQty: newStock, updatedAt: now);

        beforeItems.add({'productId': prod.id, 'stockQty': priorStock});
        afterItems.add({
          'productId': prod.id,
          'stockQty': newStock,
          'appliedDelta': _round2(newStock - priorStock),
        });

        _orderItems.add(
          OrderItem(
            id: _nextOrderItemId++,
            shopId: 1,
            orderId: orderId,
            productId: prod.id!,
            productName: prod.name,
            quantity: item.quantity,
            unit: item.unit.isNotEmpty ? item.unit : prod.unit,
            unitPrice: unitPrice,
            lineTotal: lineTotal,
          ),
        );
      }

      total = _round2(total);
      int? custId = input.customerId;
      var custName = (input.customerName ?? '').trim();
      if (custId == null && custName.isNotEmpty) {
        final existing = _customers.where(
          (c) => c.name.toLowerCase() == custName.toLowerCase(),
        );
        if (existing.isNotEmpty) {
          custId = existing.first.id;
          custName = existing.first.name;
        } else {
          final created = Customer(
            id: _nextCustomerId++,
            shopId: 1,
            name: custName,
            balanceDue: 0,
            creditLimit: _shop.defaultCreditLimit,
            lastActivityAt: now,
          );
          _customers.add(created);
          custId = created.id;
        }
      }

      final order = ShopOrder(
        id: orderId,
        shopId: 1,
        customerId: custId,
        customerName: custName.isEmpty ? 'Walk-in Customer' : custName,
        draftActionId: draft.id,
        status: 'pending',
        paymentMode: input.paymentMode,
        totalAmount: total,
        note: input.note,
        dueDate: input.dueDate,
        createdAt: now,
        updatedAt: now,
      );
      _orders.add(order);

      double? beforeBalance;
      double? afterBalance;
      if (input.paymentMode == 'credit' && custId != null) {
        final cIdx = _customers.indexWhere((c) => c.id == custId);
        if (cIdx >= 0) {
          beforeBalance = _customers[cIdx].balanceDue;
          afterBalance = _round2(beforeBalance + total);
          _customers[cIdx] = _customers[cIdx].copyWith(
            balanceDue: afterBalance,
            lastActivityAt: now,
          );
          _ledgerEntries.add(
            LedgerEntry(
              id: _nextLedgerId++,
              shopId: 1,
              customerId: custId,
              orderId: orderId,
              entryType: 'credit_sale',
              amount: total,
              note: 'Order #$orderId (${input.items.length} items)',
              createdAt: now,
            ),
          );
        }
      }

      log = ActivityLog(
        id: _nextActivityId++,
        shopId: 1,
        actorId: 'preview-owner',
        actionType: 'draft_confirmed',
        entityType: 'order',
        entityId: orderId,
        summary:
            'Order #$orderId confirmed for ${order.customerName} (₹${total.toStringAsFixed(0)}, ${input.paymentMode})',
        beforeJson: jsonEncode({
          'intentType': 'create_order',
          'items': beforeItems,
          'balanceDue': ?beforeBalance,
        }),
        afterJson: jsonEncode({
          'intentType': 'create_order',
          'orderId': orderId,
          'customerId': custId,
          'paymentMode': input.paymentMode,
          'totalAmount': total,
          'items': afterItems,
          'balanceDue': ?afterBalance,
        }),
        sourceSnippet: draft.rawText,
        isReverted: false,
        createdAt: now,
      );
    } else if (input.intentType == 'restock') {
      final beforeItems = <Map<String, dynamic>>[];
      final afterItems = <Map<String, dynamic>>[];
      for (final item in input.items) {
        final pIdx = _products.indexWhere((p) => p.id == item.productId);
        if (pIdx < 0) continue;
        final prod = _products[pIdx];
        final prior = prod.stockQty;
        final next = _round2(prior + item.quantity);
        _products[pIdx] = prod.copyWith(stockQty: next, updatedAt: now);
        beforeItems.add({'productId': prod.id, 'stockQty': prior});
        afterItems.add({
          'productId': prod.id,
          'stockQty': next,
          'appliedDelta': _round2(next - prior),
        });
      }
      log = ActivityLog(
        id: _nextActivityId++,
        shopId: 1,
        actorId: 'preview-owner',
        actionType: 'draft_confirmed',
        entityType: 'product',
        entityId: input.items.isNotEmpty ? input.items.first.productId : 0,
        summary: 'Restocked ${input.items.length} item(s)',
        beforeJson: jsonEncode({'intentType': 'restock', 'items': beforeItems}),
        afterJson: jsonEncode({'intentType': 'restock', 'items': afterItems}),
        sourceSnippet: draft.rawText,
        isReverted: false,
        createdAt: now,
      );
    } else {
      final amount = input.paymentAmount ?? 0;
      if (amount <= 0) throw ArgumentError('Enter a payment amount > ₹0.');
      final custId = input.customerId;
      final cIdx = custId != null
          ? _customers.indexWhere((c) => c.id == custId)
          : _customers.indexWhere(
              (c) => c.name.toLowerCase() == (input.customerName ?? '').toLowerCase(),
            );
      if (cIdx < 0) throw StateError('Select a matching customer first.');
      final cust = _customers[cIdx];
      final prior = cust.balanceDue;
      final next = _round2(prior - amount);
      _customers[cIdx] = cust.copyWith(balanceDue: next, lastActivityAt: now);
      _ledgerEntries.add(
        LedgerEntry(
          id: _nextLedgerId++,
          shopId: 1,
          customerId: cust.id!,
          entryType: 'payment',
          amount: -amount,
          note: input.note ?? 'Payment received',
          createdAt: now,
        ),
      );
      log = ActivityLog(
        id: _nextActivityId++,
        shopId: 1,
        actorId: 'preview-owner',
        actionType: 'draft_confirmed',
        entityType: 'customer',
        entityId: cust.id!,
        summary: 'Received ₹${amount.toStringAsFixed(0)} from ${cust.name}',
        beforeJson: jsonEncode({
          'intentType': 'payment_received',
          'customerId': cust.id,
          'balanceDue': prior,
        }),
        afterJson: jsonEncode({
          'intentType': 'payment_received',
          'customerId': cust.id,
          'paymentAmount': amount,
          'balanceDue': next,
        }),
        sourceSnippet: draft.rawText,
        isReverted: false,
        createdAt: now,
      );
    }

    _drafts[dIdx] = draft.copyWith(status: 'confirmed');
    _activityLogs.add(log);
    _emit('draft_confirmed', log.summary, entityId: log.id);
    return log;
  }

  Future<List<ShopOrder>> listOrders({String? status}) async {
    final list = status == null || status.isEmpty
        ? _orders
        : _orders.where((o) => o.status == status);
    return list.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<List<OrderItem>> listOrderItems(int orderId) async =>
      _orderItems.where((i) => i.orderId == orderId).toList();

  Future<ShopOrder> updateOrderStatus(int orderId, String newStatus) async {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) throw StateError('Order not found.');
    final prior = _orders[idx];
    final updated = prior.copyWith(status: newStatus, updatedAt: DateTime.now());
    _orders[idx] = updated;
    _activityLogs.add(
      ActivityLog(
        id: _nextActivityId++,
        shopId: 1,
        actorId: 'preview-owner',
        actionType: 'order_status',
        entityType: 'order',
        entityId: orderId,
        summary: 'Order #$orderId moved ${prior.status} → $newStatus',
        beforeJson: jsonEncode({'orderId': orderId, 'status': prior.status}),
        afterJson: jsonEncode({'orderId': orderId, 'status': newStatus}),
        isReverted: false,
        createdAt: DateTime.now(),
      ),
    );
    _emit('order_status', 'Order #$orderId is now $newStatus', entityId: orderId);
    return updated;
  }

  Future<ShopOrder> cancelOrder(int orderId, {String? reason}) async {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) throw StateError('Order not found.');
    final order = _orders[idx];
    if (order.status == 'cancelled') return order;
    final now = DateTime.now();

    final restoredItems = <Map<String, dynamic>>[];
    for (final oi in _orderItems.where((x) => x.orderId == orderId)) {
      final pIdx = _products.indexWhere((p) => p.id == oi.productId);
      if (pIdx >= 0) {
        final prior = _products[pIdx].stockQty;
        final next = _round2(prior + oi.quantity);
        _products[pIdx] = _products[pIdx].copyWith(stockQty: next, updatedAt: now);
        restoredItems.add({
          'productId': oi.productId,
          'stockQty': next,
          'appliedDelta': _round2(next - prior),
        });
      }
    }

    double? ledgerReversed;
    if (order.paymentMode == 'credit' && order.customerId != null) {
      final cIdx = _customers.indexWhere((c) => c.id == order.customerId);
      if (cIdx >= 0) {
        final nextBal = _round2(_customers[cIdx].balanceDue - order.totalAmount);
        _customers[cIdx] = _customers[cIdx].copyWith(
          balanceDue: nextBal,
          lastActivityAt: now,
        );
        ledgerReversed = order.totalAmount;
        _ledgerEntries.add(
          LedgerEntry(
            id: _nextLedgerId++,
            shopId: 1,
            customerId: order.customerId!,
            orderId: orderId,
            entryType: 'reversal',
            amount: -order.totalAmount,
            note: 'Order #$orderId cancelled${reason != null && reason.isNotEmpty ? ': $reason' : ''}',
            createdAt: now,
          ),
        );
      }
    }

    final updated = order.copyWith(status: 'cancelled', updatedAt: now);
    _orders[idx] = updated;
    _activityLogs.add(
      ActivityLog(
        id: _nextActivityId++,
        shopId: 1,
        actorId: 'preview-owner',
        actionType: 'order_cancel',
        entityType: 'order',
        entityId: orderId,
        summary: 'Order #$orderId cancelled (${order.customerName})',
        beforeJson: jsonEncode({'orderId': orderId, 'status': order.status}),
        afterJson: jsonEncode({
          'orderId': orderId,
          'status': 'cancelled',
          'customerId': order.customerId,
          'paymentMode': order.paymentMode,
          'ledgerAmount': ledgerReversed ?? 0,
          'items': restoredItems,
        }),
        isReverted: false,
        createdAt: now,
      ),
    );
    _emit('order_cancelled', 'Order #$orderId cancelled', entityId: orderId);
    return updated;
  }

  Future<List<Product>> listProducts({
    String? query,
    required bool lowStockOnly,
  }) async {
    final q = (query ?? '').trim().toLowerCase();
    return _products.where((p) {
      if (lowStockOnly && p.stockQty > p.lowStockThreshold) return false;
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.aliasesCsv.toLowerCase().contains(q);
    }).toList();
  }

  Future<Product> upsertProduct(Product product) async {
    final now = DateTime.now();
    if (product.id != null) {
      final idx = _products.indexWhere((p) => p.id == product.id);
      if (idx >= 0) {
        final updated = product.copyWith(shopId: 1, updatedAt: now);
        _products[idx] = updated;
        _emit('stock_updated', 'Updated ${updated.name}', entityId: updated.id);
        return updated;
      }
    }
    final created = product.copyWith(
      id: _nextProductId++,
      shopId: 1,
      updatedAt: now,
    );
    _products.add(created);
    _emit('stock_updated', 'Added ${created.name}', entityId: created.id);
    return created;
  }

  Future<Product> adjustStock(
    int productId,
    double deltaQty, {
    String? note,
  }) async {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx < 0) throw StateError('Product not found.');
    final prior = _products[idx];
    final nextQty = _round2((prior.stockQty + deltaQty).clamp(0, double.infinity));
    final applied = _round2(nextQty - prior.stockQty);
    final updated = prior.copyWith(stockQty: nextQty, updatedAt: DateTime.now());
    _products[idx] = updated;
    _activityLogs.add(
      ActivityLog(
        id: _nextActivityId++,
        shopId: 1,
        actorId: 'preview-owner',
        actionType: 'stock_adjust',
        entityType: 'product',
        entityId: productId,
        summary:
            '${prior.name}: ${applied >= 0 ? '+' : ''}$applied ${prior.unit} (${note ?? 'quick adjust'})',
        beforeJson: jsonEncode({'productId': productId, 'stockQty': prior.stockQty}),
        afterJson: jsonEncode({
          'productId': productId,
          'stockQty': nextQty,
          'appliedDelta': applied,
        }),
        isReverted: false,
        createdAt: DateTime.now(),
      ),
    );
    _emit('stock_updated', '${prior.name} stock updated', entityId: productId);
    return updated;
  }

  Future<bool> deleteProduct(int productId) async {
    _products.removeWhere((p) => p.id == productId);
    _emit('stock_updated', 'Removed product #$productId');
    return true;
  }

  Future<List<Customer>> listCustomers({
    String? query,
    required bool overdueOnly,
  }) async {
    final now = DateTime.now();
    final q = (query ?? '').trim().toLowerCase();
    return _customers.where((c) {
      if (overdueOnly && !_isOverdue(c, now)) return false;
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          (c.phone ?? '').contains(q);
    }).toList();
  }

  Future<Customer> upsertCustomer(Customer customer) async {
    final now = DateTime.now();
    if (customer.id != null) {
      final idx = _customers.indexWhere((c) => c.id == customer.id);
      if (idx >= 0) {
        final existing = _customers[idx];
        final updated = existing.copyWith(
          name: customer.name,
          phone: customer.phone,
          creditLimit: customer.creditLimit,
        );
        _customers[idx] = updated;
        _emit('customer_updated', 'Updated ${updated.name}', entityId: updated.id);
        return updated;
      }
    }
    final opening = _round2(customer.balanceDue);
    final created = customer.copyWith(
      id: _nextCustomerId++,
      shopId: 1,
      balanceDue: opening,
      lastActivityAt: now,
    );
    _customers.add(created);
    if (opening != 0) {
      _ledgerEntries.add(
        LedgerEntry(
          id: _nextLedgerId++,
          shopId: 1,
          customerId: created.id!,
          entryType: 'adjustment',
          amount: opening,
          note: 'Opening balance',
          createdAt: now,
        ),
      );
      _activityLogs.add(
        ActivityLog(
          id: _nextActivityId++,
          shopId: 1,
          actorId: 'preview-owner',
          actionType: 'opening_balance',
          entityType: 'customer',
          entityId: created.id!,
          summary: 'Opening balance ₹${opening.toStringAsFixed(0)} for ${created.name}',
          beforeJson: jsonEncode({'balanceDue': 0}),
          afterJson: jsonEncode({'balanceDue': opening}),
          isReverted: false,
          createdAt: now,
        ),
      );
    }
    _emit('customer_updated', 'Added ${created.name}', entityId: created.id);
    return created;
  }

  Future<List<LedgerEntry>> listLedgerEntries(int customerId) async =>
      (_ledgerEntries.where((e) => e.customerId == customerId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  Future<LedgerEntry> recordPayment(
    int customerId,
    double amount, {
    String? note,
  }) async {
    final idx = _customers.indexWhere((c) => c.id == customerId);
    if (idx < 0) throw StateError('Customer not found.');
    final cust = _customers[idx];
    final now = DateTime.now();
    final prior = cust.balanceDue;
    final next = _round2(prior - amount);
    _customers[idx] = cust.copyWith(balanceDue: next, lastActivityAt: now);

    final entry = LedgerEntry(
      id: _nextLedgerId++,
      shopId: 1,
      customerId: customerId,
      entryType: 'payment',
      amount: -amount,
      note: (note ?? '').trim().isEmpty ? 'Payment received' : note!.trim(),
      createdAt: now,
    );
    _ledgerEntries.add(entry);
    _activityLogs.add(
      ActivityLog(
        id: _nextActivityId++,
        shopId: 1,
        actorId: 'preview-owner',
        actionType: 'payment',
        entityType: 'customer',
        entityId: customerId,
        summary: 'Received ₹${amount.toStringAsFixed(0)} from ${cust.name}',
        beforeJson: jsonEncode({'customerId': customerId, 'balanceDue': prior}),
        afterJson: jsonEncode({
          'customerId': customerId,
          'paymentAmount': amount,
          'balanceDue': next,
        }),
        isReverted: false,
        createdAt: now,
      ),
    );
    _emit('payment_recorded', 'Payment from ${cust.name}', entityId: customerId);
    return entry;
  }

  Future<ReminderDraft> generateReminder(
    int customerId, {
    required String tone,
    required String language,
  }) async {
    final cust = _customers.firstWhere((c) => c.id == customerId);
    final entries = await listLedgerEntries(customerId);
    final latestCredit = entries.where((e) => e.entryType == 'credit_sale').firstOrNull;
    final amt = cust.balanceDue.toStringAsFixed(0);
    final detail = latestCredit != null ? ' (${latestCredit.note})' : '';
    String message;
    if (language == 'en') {
      message = switch (tone) {
        'friendly' =>
          'Hi ${cust.name}, just a friendly note from ${_shop.name} — ₹$amt is pending on your account$detail. Please settle whenever convenient. Thank you!',
        'firm' =>
          'Hello ${cust.name}, your balance of ₹$amt at ${_shop.name}$detail is overdue. Kindly clear the payment at your earliest convenience. Thank you.',
        _ =>
          'Namaste ${cust.name}, a gentle reminder from ${_shop.name}: ₹$amt is currently due on your khata$detail. Kindly let us know when you can settle it. Thank you!',
      };
    } else {
      message = switch (tone) {
        'friendly' =>
          'Namaste ${cust.name} ji, ${_shop.name} se chhota sa reminder — aapka ₹$amt ka hisaab baaki hai$detail. Jab suvidha ho bhej dijiyega. Dhanyavaad!',
        'firm' =>
          'Namaste ${cust.name} ji, ${_shop.name} par aapka ₹$amt ka udhaar kaafi samay se pending hai$detail. Kripya jald clear karwa dein. Dhanyavaad.',
        _ =>
          'Namaste ${cust.name} ji, ${_shop.name} se pyaar bhara reminder: aapke khate mein ₹$amt baaki hain$detail. Samay milte hi payment kar dijiyega. Shukriya!',
      };
    }
    final digits = (cust.phone ?? '').replaceAll(RegExp(r'\D'), '');
    String? waUrl;
    if (digits.length >= 10) {
      final normalized = digits.length == 10 ? '91$digits' : digits;
      waUrl = 'https://wa.me/$normalized?text=${Uri.encodeComponent(message)}';
    }
    return ReminderDraft(
      customerId: cust.id!,
      customerName: cust.name,
      phone: cust.phone,
      balanceDue: cust.balanceDue,
      tone: tone,
      language: language,
      message: message,
      whatsappUrl: waUrl,
    );
  }

  Future<List<ActivityLog>> listActivityLogs({required int limit}) async {
    final sorted = _activityLogs.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(limit).toList();
  }

  /// Creates an immediate counter sale (1-tap Quick Bill POS).
  Future<(ShopOrder, List<OrderItem>, ActivityLog)> createQuickSale({
    required List<(Product product, double qty)> cart,
    required String paymentMode,
    Customer? customer,
    String? note,
  }) async {
    if (cart.isEmpty) {
      throw ArgumentError('Add at least one item to make a bill.');
    }
    final now = DateTime.now();
    final orderId = _nextOrderId++;
    var total = 0.0;
    final items = <OrderItem>[];
    final afterItems = <Map<String, dynamic>>[];

    for (final (prodRef, qty) in cart) {
      final pIdx = _products.indexWhere((p) => p.id == prodRef.id);
      if (pIdx < 0) continue;
      final prod = _products[pIdx];
      final lineTotal = _round2(qty * prod.price);
      total += lineTotal;
      final prior = prod.stockQty;
      final next = _round2((prior - qty).clamp(0, double.infinity));
      _products[pIdx] = prod.copyWith(stockQty: next, updatedAt: now);
      afterItems.add({
        'productId': prod.id,
        'stockQty': next,
        'appliedDelta': _round2(next - prior),
      });
      final oi = OrderItem(
        id: _nextOrderItemId++,
        shopId: 1,
        orderId: orderId,
        productId: prod.id!,
        productName: prod.name,
        quantity: qty,
        unit: prod.unit,
        unitPrice: prod.price,
        lineTotal: lineTotal,
      );
      _orderItems.add(oi);
      items.add(oi);
    }

    total = _round2(total);
    final custName = customer?.name ?? 'Walk-in Customer';
    final order = ShopOrder(
      id: orderId,
      shopId: 1,
      customerId: customer?.id,
      customerName: custName,
      status: 'completed',
      paymentMode: paymentMode,
      totalAmount: total,
      note: note,
      createdAt: now,
      updatedAt: now,
    );
    _orders.add(order);

    if (paymentMode == 'credit' && customer?.id != null) {
      final cIdx = _customers.indexWhere((c) => c.id == customer!.id);
      if (cIdx >= 0) {
        _customers[cIdx] = _customers[cIdx].copyWith(
          balanceDue: _round2(_customers[cIdx].balanceDue + total),
          lastActivityAt: now,
        );
        _ledgerEntries.add(
          LedgerEntry(
            id: _nextLedgerId++,
            shopId: 1,
            customerId: customer!.id!,
            orderId: orderId,
            entryType: 'credit_sale',
            amount: total,
            note: 'Quick Bill #$orderId (${items.length} items)',
            createdAt: now,
          ),
        );
      }
    }

    final log = ActivityLog(
      id: _nextActivityId++,
      shopId: 1,
      actorId: 'preview-owner',
      actionType: 'draft_confirmed',
      entityType: 'order',
      entityId: orderId,
      summary:
          'Quick Bill #$orderId — $custName (₹${total.toStringAsFixed(0)}, ${paymentMode.toUpperCase()})',
      beforeJson: jsonEncode({'intentType': 'create_order', 'items': const []}),
      afterJson: jsonEncode({
        'intentType': 'create_order',
        'orderId': orderId,
        'customerId': customer?.id,
        'paymentMode': paymentMode,
        'totalAmount': total,
        'items': afterItems,
      }),
      sourceSnippet: 'Counter Quick Bill',
      isReverted: false,
      createdAt: now,
    );
    _activityLogs.add(log);
    _emit('draft_confirmed', log.summary, entityId: orderId);
    return (order, items, log);
  }

  /// Returns today's cash/UPI/udhaar money split (Galla).
  Future<(double cash, double upi, double credit, int count)>
      getTodayGallaSplit() async {
    final now = DateTime.now();
    double cash = 0, upi = 0, credit = 0;
    var count = 0;
    for (final o in _orders) {
      if (o.status == 'cancelled') continue;
      if (o.createdAt.year == now.year &&
          o.createdAt.month == now.month &&
          o.createdAt.day == now.day) {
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
    return (_round2(cash), _round2(upi), _round2(credit), count);
  }

  /// Records a direct udhaar (credit) given without selecting catalog items.
  Future<LedgerEntry> giveUdhaar(
    int customerId,
    double amount, {
    String? note,
  }) async {
    final idx = _customers.indexWhere((c) => c.id == customerId);
    if (idx < 0) throw StateError('Customer not found.');
    final cust = _customers[idx];
    final now = DateTime.now();
    final next = _round2(cust.balanceDue + amount);
    _customers[idx] = cust.copyWith(balanceDue: next, lastActivityAt: now);
    final entry = LedgerEntry(
      id: _nextLedgerId++,
      shopId: 1,
      customerId: customerId,
      entryType: 'credit_sale',
      amount: amount,
      note: (note ?? '').trim().isEmpty ? 'Direct udhaar' : note!.trim(),
      createdAt: now,
    );
    _ledgerEntries.add(entry);
    _activityLogs.add(
      ActivityLog(
        id: _nextActivityId++,
        shopId: 1,
        actorId: 'preview-owner',
        actionType: 'opening_balance',
        entityType: 'customer',
        entityId: customerId,
        summary: 'Udhaar ₹${amount.toStringAsFixed(0)} given to ${cust.name}',
        beforeJson: jsonEncode({'balanceDue': cust.balanceDue}),
        afterJson: jsonEncode({'balanceDue': next}),
        isReverted: false,
        createdAt: now,
      ),
    );
    _emit('payment_recorded', 'Udhaar added for ${cust.name}', entityId: customerId);
    return entry;
  }

  Future<ActivityLog> undoActivity(int activityId) async {
    final idx = _activityLogs.indexWhere((a) => a.id == activityId);
    if (idx < 0) throw StateError('Activity entry not found.');
    final entry = _activityLogs[idx];
    if (entry.isReverted) throw StateError('Already undone.');
    final before = jsonDecode(entry.beforeJson) as Map<String, dynamic>;
    final after = jsonDecode(entry.afterJson) as Map<String, dynamic>;
    final now = DateTime.now();

    void reverseItems(List<dynamic>? items) {
      if (items == null) return;
      for (final raw in items) {
        final m = raw as Map<String, dynamic>;
        final pid = m['productId'] as int?;
        final delta = (m['appliedDelta'] as num?)?.toDouble();
        if (pid == null || delta == null) continue;
        final pIdx = _products.indexWhere((p) => p.id == pid);
        if (pIdx >= 0) {
          final next = _round2((_products[pIdx].stockQty - delta).clamp(0, double.infinity));
          _products[pIdx] = _products[pIdx].copyWith(stockQty: next, updatedAt: now);
        }
      }
    }

    if (entry.actionType == 'stock_adjust') {
      reverseItems([after]);
    } else if (entry.actionType == 'payment') {
      final cid = after['customerId'] as int?;
      final amt = (after['paymentAmount'] as num?)?.toDouble() ?? 0;
      if (cid != null) {
        final cIdx = _customers.indexWhere((c) => c.id == cid);
        if (cIdx >= 0) {
          _customers[cIdx] = _customers[cIdx].copyWith(
            balanceDue: _round2(_customers[cIdx].balanceDue + amt),
          );
          _ledgerEntries.add(
            LedgerEntry(
              id: _nextLedgerId++,
              shopId: 1,
              customerId: cid,
              entryType: 'reversal',
              amount: amt,
              note: 'Undo payment #${entry.id}',
              createdAt: now,
            ),
          );
        }
      }
    } else if (entry.actionType == 'order_status') {
      final oid = after['orderId'] as int?;
      final priorStatus = before['status'] as String?;
      if (oid != null && priorStatus != null) {
        final oIdx = _orders.indexWhere((o) => o.id == oid);
        if (oIdx >= 0) {
          _orders[oIdx] = _orders[oIdx].copyWith(status: priorStatus, updatedAt: now);
        }
      }
    } else if (entry.actionType == 'order_cancel') {
      final oid = after['orderId'] as int?;
      final priorStatus = before['status'] as String?;
      reverseItems(after['items'] as List<dynamic>?);
      final cid = after['customerId'] as int?;
      final ledgerAmt = (after['ledgerAmount'] as num?)?.toDouble() ?? 0;
      if (cid != null && ledgerAmt > 0) {
        final cIdx = _customers.indexWhere((c) => c.id == cid);
        if (cIdx >= 0) {
          _customers[cIdx] = _customers[cIdx].copyWith(
            balanceDue: _round2(_customers[cIdx].balanceDue + ledgerAmt),
          );
          _ledgerEntries.add(
            LedgerEntry(
              id: _nextLedgerId++,
              shopId: 1,
              customerId: cid,
              orderId: oid,
              entryType: 'credit_sale',
              amount: ledgerAmt,
              note: 'Restored cancelled order #$oid',
              createdAt: now,
            ),
          );
        }
      }
      if (oid != null && priorStatus != null) {
        final oIdx = _orders.indexWhere((o) => o.id == oid);
        if (oIdx >= 0) {
          _orders[oIdx] = _orders[oIdx].copyWith(status: priorStatus, updatedAt: now);
        }
      }
    } else if (entry.actionType == 'draft_confirmed') {
      final intent = after['intentType'] as String? ?? 'create_order';
      reverseItems(after['items'] as List<dynamic>?);
      if (intent == 'create_order') {
        final oid = after['orderId'] as int?;
        if (oid != null) {
          final oIdx = _orders.indexWhere((o) => o.id == oid);
          if (oIdx >= 0) {
            if (_orders[oIdx].status == 'cancelled') {
              throw StateError('Order #$oid was already cancelled.');
            }
            _orders[oIdx] = _orders[oIdx].copyWith(status: 'cancelled', updatedAt: now);
          }
        }
        final cid = after['customerId'] as int?;
        final total = (after['totalAmount'] as num?)?.toDouble() ?? 0;
        if (after['paymentMode'] == 'credit' && cid != null && total > 0) {
          final cIdx = _customers.indexWhere((c) => c.id == cid);
          if (cIdx >= 0) {
            _customers[cIdx] = _customers[cIdx].copyWith(
              balanceDue: _round2(_customers[cIdx].balanceDue - total),
            );
            _ledgerEntries.add(
              LedgerEntry(
                id: _nextLedgerId++,
                shopId: 1,
                customerId: cid,
                orderId: oid,
                entryType: 'reversal',
                amount: -total,
                note: 'Undo order #$oid',
                createdAt: now,
              ),
            );
          }
        }
      } else if (intent == 'payment_received') {
        final cid = after['customerId'] as int?;
        final amt = (after['paymentAmount'] as num?)?.toDouble() ?? 0;
        if (cid != null && amt > 0) {
          final cIdx = _customers.indexWhere((c) => c.id == cid);
          if (cIdx >= 0) {
            _customers[cIdx] = _customers[cIdx].copyWith(
              balanceDue: _round2(_customers[cIdx].balanceDue + amt),
            );
          }
        }
      }
    }

    _activityLogs[idx] = entry.copyWith(isReverted: true);
    final undoLog = ActivityLog(
      id: _nextActivityId++,
      shopId: 1,
      actorId: 'preview-owner',
      actionType: 'undo',
      entityType: entry.entityType,
      entityId: entry.entityId,
      summary: 'Undid: ${entry.summary}',
      beforeJson: entry.afterJson,
      afterJson: entry.beforeJson,
      isReverted: false,
      createdAt: now,
    );
    _activityLogs.add(undoLog);
    _emit('undo_completed', undoLog.summary, entityId: undoLog.id);
    return undoLog;
  }

  /// Lightweight Hinglish/English draft parser + live guardrail checks for preview mode.
  DraftAction _buildDraftFromText(String rawText, {required String sourceType}) {
    final lower = rawText.toLowerCase();
    final isPayment = RegExp(r'\b(jama|paid|payment|de diya|vasool|received|mile)\b')
        .hasMatch(lower);
    final isRestock = RegExp(r'\b(restock|stock aaya|maal aaya|refill|aaya)\b')
        .hasMatch(lower);
    final intent = isPayment
        ? 'payment_received'
        : isRestock
            ? 'restock'
            : 'create_order';

    final paymentMode = RegExp(r'\b(udhaar|udhar|baaki|baki|khata|credit)\b')
            .hasMatch(lower)
        ? 'credit'
        : RegExp(r'\b(upi|gpay|phonepe|paytm|online)\b').hasMatch(lower)
            ? 'upi'
            : 'cash';

    Customer? matchedCustomer;
    for (final c in _customers) {
      final first = c.name.toLowerCase().split(' ').first;
      if (lower.contains(c.name.toLowerCase()) ||
          (first.length >= 4 && lower.contains(first))) {
        matchedCustomer = c;
        break;
      }
    }

    final warnings = <String>[];
    final items = <Map<String, dynamic>>[];
    final candidatesByIndex = <String, List<Map<String, dynamic>>>{};
    double? paymentAmount;

    if (intent == 'payment_received') {
      final amtMatch = RegExp(r'(?:₹|rs\.?\s*)?(\d+(?:\.\d+)?)').firstMatch(lower);
      paymentAmount = amtMatch != null ? double.tryParse(amtMatch.group(1)!) : null;
      if (paymentAmount == null || paymentAmount <= 0) {
        warnings.add('Could not detect payment amount — please enter ₹ amount.');
      }
    } else {
      final numWords = {'ek': 1.0, 'do': 2.0, 'teen': 3.0, 'char': 4.0, 'paanch': 5.0, 'aadha': 0.5};
      final segments = rawText.split(RegExp(r',|\baur\b|\band\b|\+|\n', caseSensitive: false));
      var estimatedTotal = 0.0;
      for (final seg in segments) {
        final s = seg.trim().toLowerCase();
        if (s.isEmpty) continue;
        double? qty;
        final dMatch = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(s);
        if (dMatch != null) {
          qty = double.tryParse(dMatch.group(1)!);
        } else {
          for (final e in numWords.entries) {
            if (RegExp('\\b${e.key}\\b').hasMatch(s) &&
                !(e.key == 'do' && RegExp(r'\b(de|bhej|likh)\s+do\b').hasMatch(s))) {
              qty = e.value;
              break;
            }
          }
        }

        Product? best;
        for (final p in _products) {
          final tokens = <String>[
            p.name.toLowerCase(),
            ...p.aliasesCsv.split(',').map((a) => a.trim().toLowerCase()).where((a) => a.isNotEmpty),
          ];
          if (tokens.any((t) => t.length >= 3 && s.contains(t))) {
            best = p;
            break;
          }
        }
        if (best == null) continue;
        final q = qty ?? 1.0;
        String? itemWarn;
        if (intent == 'create_order') {
          if (q > best.stockQty) {
            itemWarn = 'Only ${best.stockQty} ${best.unit} in stock (shortfall).';
            warnings.add('${best.name}: requested $q, only ${best.stockQty} in stock.');
          } else if (best.stockQty - q <= best.lowStockThreshold) {
            itemWarn = 'Stock will drop low after this order.';
            warnings.add('${best.name}: drops below low-stock alert.');
          }
          estimatedTotal += q * best.price;
        }
        final idx = items.length;
        items.add(
          ParsedDraftItem(
            rawName: best.name,
            quantity: q,
            unit: best.unit,
            matchedProductId: best.id,
            matchedProductName: best.name,
            unitPrice: best.price,
            matchScore: 0.92,
            matchStatus: 'matched',
            warning: itemWarn,
            stockQty: best.stockQty,
          ).toJson(),
        );
        candidatesByIndex['$idx'] = _products
            .take(5)
            .map(
              (p) => {
                'id': p.id,
                'name': p.name,
                'unit': p.unit,
                'price': p.price,
                'stockQty': p.stockQty,
              },
            )
            .toList();
      }
      if (intent == 'create_order' &&
          paymentMode == 'credit' &&
          matchedCustomer != null &&
          matchedCustomer.balanceDue + estimatedTotal > matchedCustomer.creditLimit) {
        warnings.add(
          '${matchedCustomer.name} will exceed ₹${matchedCustomer.creditLimit.toStringAsFixed(0)} credit limit.',
        );
      }
      if (items.isEmpty) {
        warnings.add('No catalog items matched — review or pick items manually.');
      }
    }

    return DraftAction(
      id: _nextDraftId++,
      shopId: 1,
      sourceType: sourceType,
      rawText: rawText,
      intentType: intent,
      parsedJson: jsonEncode({
        'intentType': intent,
        'customerId': matchedCustomer?.id,
        'customerName': matchedCustomer?.name ?? '',
        'paymentMode': paymentMode,
        'paymentAmount': paymentAmount,
        'note': '',
        'dueDate': null,
        'items': items,
        'candidatesByIndex': candidatesByIndex,
      }),
      warningsJson: jsonEncode(warnings),
      confidence: warnings.isEmpty ? 0.93 : 0.72,
      parserUsed: 'deterministic_fallback',
      status: 'pending',
      createdAt: DateTime.now(),
    );
  }
}
