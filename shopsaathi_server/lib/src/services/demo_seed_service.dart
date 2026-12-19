import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Idempotent demo seed for a newly provisioned ShopSaathi store.
class DemoSeedService {
  const DemoSeedService._();

  /// Populates [shop] with realistic Indian kirana products, customers,
  /// orders, draft actions, ledger entries, and activity logs if the shop is
  /// currently empty.
  static Future<void> seedDemoShop(
    Session session,
    Shop shop, {
    String? actorId,
  }) async {
    final shopId = shop.id;
    if (shopId == null) {
      throw ArgumentError.notNull('shop.id');
    }

    final existingProducts = await Product.db.count(
      session,
      where: (t) => t.shopId.equals(shopId),
    );
    final existingCustomers = await Customer.db.count(
      session,
      where: (t) => t.shopId.equals(shopId),
    );
    if (existingProducts > 0 || existingCustomers > 0) {
      return;
    }

    final now = DateTime.now().toUtc();
    final effectiveActor = actorId ?? shop.ownerUserId;

    // 1. Seed 18 everyday Indian kirana products (3 intentionally low-stock).
    final productDefs = <({
      String name,
      String unit,
      double price,
      double stockQty,
      double lowStockThreshold,
      String aliasesCsv,
    })>[
      (
        name: 'Aashirvaad Atta 5kg',
        unit: 'bag',
        price: 265,
        stockQty: 14,
        lowStockThreshold: 5,
        aliasesCsv: 'atta,aashirvaad,gehu,flour,chakki atta',
      ),
      (
        name: 'Fortune Sunlite Oil 1L',
        unit: 'pouch',
        price: 155,
        stockQty: 3, // Low stock
        lowStockThreshold: 6,
        aliasesCsv: 'oil,tel,fortune,sunlite,refined oil,cooking oil',
      ),
      (
        name: 'Tata Salt 1kg',
        unit: 'pack',
        price: 28,
        stockQty: 26,
        lowStockThreshold: 8,
        aliasesCsv: 'salt,namak,tata salt,iodized salt',
      ),
      (
        name: 'Amul Taaza Milk 1L',
        unit: 'pack',
        price: 66,
        stockQty: 2, // Low stock
        lowStockThreshold: 6,
        aliasesCsv: 'milk,doodh,amul,taaza,dudh',
      ),
      (
        name: 'India Gate Basmati 5kg',
        unit: 'bag',
        price: 540,
        stockQty: 9,
        lowStockThreshold: 3,
        aliasesCsv: 'rice,chawal,basmati,india gate',
      ),
      (
        name: 'Toor Dal 1kg',
        unit: 'kg',
        price: 165,
        stockQty: 12,
        lowStockThreshold: 4,
        aliasesCsv: 'dal,toor,arhar,arhar dal,toor daal',
      ),
      (
        name: 'Moong Dal 1kg',
        unit: 'kg',
        price: 130,
        stockQty: 10,
        lowStockThreshold: 4,
        aliasesCsv: 'moong,moong dal,peeli dal,daal',
      ),
      (
        name: 'Sugar (Cheeni) 1kg',
        unit: 'kg',
        price: 46,
        stockQty: 22,
        lowStockThreshold: 8,
        aliasesCsv: 'sugar,cheeni,chini,shakkar',
      ),
      (
        name: 'Tata Tea Gold 500g',
        unit: 'pack',
        price: 310,
        stockQty: 11,
        lowStockThreshold: 4,
        aliasesCsv: 'tea,chai,chay,chai patti,tata tea',
      ),
      (
        name: 'Maggi 2-Minute Noodles',
        unit: 'pack',
        price: 14,
        stockQty: 45,
        lowStockThreshold: 12,
        aliasesCsv: 'maggi,noodles,maggie,2 minute',
      ),
      (
        name: 'Parle-G Gold Biscuit',
        unit: 'pack',
        price: 20,
        stockQty: 38,
        lowStockThreshold: 10,
        aliasesCsv: 'parle g,parleg,biscuit,biscut,biskut',
      ),
      (
        name: 'Amul Butter 100g',
        unit: 'pack',
        price: 60,
        stockQty: 4, // Low stock
        lowStockThreshold: 6,
        aliasesCsv: 'butter,makkhan,amul butter,makhhan',
      ),
      (
        name: 'Surf Excel Easy Wash 1kg',
        unit: 'pack',
        price: 148,
        stockQty: 15,
        lowStockThreshold: 5,
        aliasesCsv: 'surf,surf excel,detergent,washing powder,kapde dhone',
      ),
      (
        name: 'Colgate Strong Teeth 200g',
        unit: 'pack',
        price: 118,
        stockQty: 13,
        lowStockThreshold: 4,
        aliasesCsv: 'colgate,toothpaste,paste,manjan',
      ),
      (
        name: 'Dettol Soap (Pack of 4)',
        unit: 'pack',
        price: 160,
        stockQty: 8,
        lowStockThreshold: 3,
        aliasesCsv: 'dettol,soap,sabun,nahane ka sabun',
      ),
      (
        name: 'MDH Garam Masala 100g',
        unit: 'pack',
        price: 88,
        stockQty: 16,
        lowStockThreshold: 4,
        aliasesCsv: 'garam masala,mdh,masala,spice',
      ),
      (
        name: 'Poha (Thick) 1kg',
        unit: 'kg',
        price: 62,
        stockQty: 14,
        lowStockThreshold: 4,
        aliasesCsv: 'poha,chivda,flattened rice',
      ),
      (
        name: 'Besan 500g',
        unit: 'pack',
        price: 55,
        stockQty: 19,
        lowStockThreshold: 5,
        aliasesCsv: 'besan,gram flour,chana flour',
      ),
    ];

    final products = <String, Product>{};
    for (final def in productDefs) {
      final inserted = await Product.db.insertRow(
        session,
        Product(
          shopId: shopId,
          name: def.name,
          unit: def.unit,
          price: def.price,
          stockQty: def.stockQty,
          lowStockThreshold: def.lowStockThreshold,
          aliasesCsv: def.aliasesCsv,
          updatedAt: now,
        ),
      );
      products[def.name] = inserted;
    }

    // 2. Seed 8 customers (mix of clear, overdue udhaar, near credit limit).
    final customerDefs = <({
      String name,
      String phone,
      double balanceDue,
      double creditLimit,
      Duration age,
    })>[
      (
        name: 'Ramesh Verma',
        phone: '9876543210',
        balanceDue: 1850,
        creditLimit: 2000,
        age: const Duration(days: 11),
      ),
      (
        name: 'Sunita Devi',
        phone: '9820112233',
        balanceDue: 1420,
        creditLimit: 3000,
        age: const Duration(days: 9),
      ),
      (
        name: 'Vikram Patel',
        phone: '9811223344',
        balanceDue: 2850,
        creditLimit: 3000,
        age: const Duration(days: 14),
      ),
      (
        name: 'Priya Nair',
        phone: '9898776655',
        balanceDue: 0,
        creditLimit: 2500,
        age: const Duration(days: 1),
      ),
      (
        name: 'Imran Khan',
        phone: '9765432198',
        balanceDue: 640,
        creditLimit: 2000,
        age: const Duration(days: 2),
      ),
      (
        name: 'Kavita Joshi',
        phone: '9845098450',
        balanceDue: 0,
        creditLimit: 1500,
        age: const Duration(days: 3),
      ),
      (
        name: 'Manoj Agarwal',
        phone: '9830123456',
        balanceDue: 980,
        creditLimit: 1000,
        age: const Duration(days: 8),
      ),
      (
        name: 'Deepak Gupta',
        phone: '9910099100',
        balanceDue: 0,
        creditLimit: 3000,
        age: const Duration(hours: 5),
      ),
    ];

    final customers = <String, Customer>{};
    for (final def in customerDefs) {
      final inserted = await Customer.db.insertRow(
        session,
        Customer(
          shopId: shopId,
          name: def.name,
          phone: def.phone,
          balanceDue: def.balanceDue,
          creditLimit: def.creditLimit,
          lastActivityAt: now.subtract(def.age),
        ),
      );
      customers[def.name] = inserted;
    }

    // Helper for inserting orders + items cleanly.
    Future<ShopOrder> insertOrderWithItems({
      required String customerName,
      required String status,
      required String paymentMode,
      required List<(String productName, double qty)> lines,
      required DateTime createdAt,
      String? note,
      DateTime? dueDate,
    }) async {
      final customer = customers[customerName];
      var total = 0.0;
      for (final (productName, qty) in lines) {
        final product = products[productName]!;
        total += product.price * qty;
      }

      final order = await ShopOrder.db.insertRow(
        session,
        ShopOrder(
          shopId: shopId,
          customerId: customer?.id,
          customerName: customerName,
          status: status,
          paymentMode: paymentMode,
          totalAmount: total,
          note: note,
          dueDate: dueDate,
          createdAt: createdAt,
          updatedAt: createdAt,
        ),
      );

      for (final (productName, qty) in lines) {
        final product = products[productName]!;
        await OrderItem.db.insertRow(
          session,
          OrderItem(
            shopId: shopId,
            orderId: order.id!,
            productId: product.id!,
            productName: product.name,
            quantity: qty,
            unit: product.unit,
            unitPrice: product.price,
            lineTotal: product.price * qty,
          ),
        );
      }

      return order;
    }

    // 3. Seed 4 orders across pending / packing / ready / completed.
    final pendingOrder = await insertOrderWithItems(
      customerName: 'Ramesh Verma',
      status: 'pending',
      paymentMode: 'credit',
      lines: [
        ('Aashirvaad Atta 5kg', 2),
        ('Tata Salt 1kg', 1),
      ],
      note: 'Send with evening delivery boy',
      dueDate: now.add(const Duration(days: 7)),
      createdAt: now.subtract(const Duration(hours: 2)),
    );

    final packingOrder = await insertOrderWithItems(
      customerName: 'Sunita Devi',
      status: 'packing',
      paymentMode: 'upi',
      lines: [
        ('India Gate Basmati 5kg', 1),
        ('Toor Dal 1kg', 2),
      ],
      note: 'Double bag for basmati',
      createdAt: now.subtract(const Duration(hours: 3)),
    );

    await insertOrderWithItems(
      customerName: 'Priya Nair',
      status: 'ready',
      paymentMode: 'cash',
      lines: [
        ('Amul Taaza Milk 1L', 2),
        ('Amul Butter 100g', 1),
        ('Maggi 2-Minute Noodles', 3),
      ],
      note: 'Pickup at counter',
      createdAt: now.subtract(const Duration(hours: 4)),
    );

    final completedOrder = await insertOrderWithItems(
      customerName: 'Deepak Gupta',
      status: 'completed',
      paymentMode: 'upi',
      lines: [
        ('Tata Tea Gold 500g', 1),
        ('Sugar (Cheeni) 1kg', 2),
        ('Surf Excel Easy Wash 1kg', 1),
      ],
      note: 'Paid via PhonePe',
      createdAt: now.subtract(const Duration(hours: 5)),
    );

    // 4. Seed initial ledger entries matching customer balances.
    final ramesh = customers['Ramesh Verma']!;
    final sunita = customers['Sunita Devi']!;
    final vikram = customers['Vikram Patel']!;
    final priya = customers['Priya Nair']!;
    final imran = customers['Imran Khan']!;
    final manoj = customers['Manoj Agarwal']!;

    await LedgerEntry.db.insert(
      session,
      [
        LedgerEntry(
          shopId: shopId,
          customerId: ramesh.id!,
          orderId: pendingOrder.id,
          entryType: 'credit_sale',
          amount: 1850,
          note: 'Monthly ration & atta udhaar',
          createdAt: now.subtract(const Duration(days: 11)),
        ),
        LedgerEntry(
          shopId: shopId,
          customerId: sunita.id!,
          entryType: 'credit_sale',
          amount: 1920,
          note: 'Festival groceries udhaar',
          createdAt: now.subtract(const Duration(days: 12)),
        ),
        LedgerEntry(
          shopId: shopId,
          customerId: sunita.id!,
          entryType: 'payment',
          amount: -500,
          note: 'Partial cash payment received',
          createdAt: now.subtract(const Duration(days: 9)),
        ),
        LedgerEntry(
          shopId: shopId,
          customerId: vikram.id!,
          entryType: 'credit_sale',
          amount: 2850,
          note: 'Bulk oil, rice & dal udhaar',
          createdAt: now.subtract(const Duration(days: 14)),
        ),
        LedgerEntry(
          shopId: shopId,
          customerId: priya.id!,
          entryType: 'credit_sale',
          amount: 420,
          note: 'Daily milk & breakfast items',
          createdAt: now.subtract(const Duration(days: 5)),
        ),
        LedgerEntry(
          shopId: shopId,
          customerId: priya.id!,
          entryType: 'payment',
          amount: -420,
          note: 'Settled via UPI',
          createdAt: now.subtract(const Duration(days: 1)),
        ),
        LedgerEntry(
          shopId: shopId,
          customerId: imran.id!,
          entryType: 'credit_sale',
          amount: 640,
          note: 'Tea, sugar & biscuit udhaar',
          createdAt: now.subtract(const Duration(days: 2)),
        ),
        LedgerEntry(
          shopId: shopId,
          customerId: manoj.id!,
          entryType: 'credit_sale',
          amount: 980,
          note: 'Weekly kitchen supplies',
          createdAt: now.subtract(const Duration(days: 8)),
        ),
      ],
    );

    // 5. Seed 2 ready-to-confirm pending DraftActions.
    final atta = products['Aashirvaad Atta 5kg']!;
    final oil = products['Fortune Sunlite Oil 1L']!;

    await DraftAction.db.insert(
      session,
      [
        DraftAction(
          shopId: shopId,
          sourceType: 'whatsapp_paste',
          rawText:
              'Ramesh bhai ke liye 2 Aashirvaad atta aur 1 Fortune oil udhaar mein likh do',
          intentType: 'create_order',
          parsedJson: jsonEncode({
            'intentType': 'create_order',
            'customerId': ramesh.id,
            'customerName': ramesh.name,
            'paymentMode': 'credit',
            'items': [
              {
                'rawName': 'Aashirvaad atta',
                'quantity': 2.0,
                'unit': atta.unit,
                'matchedProductId': atta.id,
                'matchedProductName': atta.name,
                'unitPrice': atta.price,
                'matchScore': 0.96,
                'matchStatus': 'matched',
                'stockQty': atta.stockQty,
                'warning': null,
              },
              {
                'rawName': 'Fortune oil',
                'quantity': 1.0,
                'unit': oil.unit,
                'matchedProductId': oil.id,
                'matchedProductName': oil.name,
                'unitPrice': oil.price,
                'matchScore': 0.91,
                'matchStatus': 'matched',
                'stockQty': oil.stockQty,
                'warning': 'Low stock after order (2 pouch left)',
              },
            ],
          }),
          warningsJson: jsonEncode([
            'Fortune Sunlite Oil 1L will drop to 2 pouches (below threshold 6).',
            'Ramesh Verma credit limit warning: ₹1850 + ₹685 = ₹2535 > ₹2000 limit.',
          ]),
          confidence: 0.91,
          parserUsed: 'deterministic_fallback',
          status: 'pending',
          createdAt: now.subtract(const Duration(minutes: 18)),
        ),
        DraftAction(
          shopId: shopId,
          sourceType: 'voice',
          rawText: 'Sunita ji ne 500 rupaye jama kar diye',
          intentType: 'payment_received',
          parsedJson: jsonEncode({
            'intentType': 'payment_received',
            'customerId': sunita.id,
            'customerName': sunita.name,
            'paymentMode': 'cash',
            'paymentAmount': 500.0,
            'items': [],
          }),
          warningsJson: jsonEncode([]),
          confidence: 0.94,
          parserUsed: 'deterministic_fallback',
          status: 'pending',
          createdAt: now.subtract(const Duration(minutes: 6)),
        ),
      ],
    );

    // 6. Seed initial ActivityLog entries.
    await ActivityLog.db.insert(
      session,
      [
        ActivityLog(
          shopId: shopId,
          actorId: effectiveActor,
          actionType: 'order_status',
          entityType: 'order',
          entityId: completedOrder.id!,
          summary:
              'Completed order #${completedOrder.id} for Deepak Gupta (₹${completedOrder.totalAmount.toStringAsFixed(0)}, UPI)',
          beforeJson: jsonEncode({'status': 'ready'}),
          afterJson: jsonEncode({'status': 'completed'}),
          sourceSnippet: 'Paid via PhonePe',
          isReverted: false,
          createdAt: now.subtract(const Duration(hours: 4, minutes: 30)),
        ),
        ActivityLog(
          shopId: shopId,
          actorId: effectiveActor,
          actionType: 'order_status',
          entityType: 'order',
          entityId: packingOrder.id!,
          summary: 'Moved order #${packingOrder.id} for Sunita Devi to packing',
          beforeJson: jsonEncode({'status': 'pending'}),
          afterJson: jsonEncode({'status': 'packing'}),
          isReverted: false,
          createdAt: now.subtract(const Duration(hours: 2, minutes: 40)),
        ),
        ActivityLog(
          shopId: shopId,
          actorId: effectiveActor,
          actionType: 'stock_adjust',
          entityType: 'product',
          entityId: atta.id!,
          summary: 'Restocked Aashirvaad Atta 5kg (+10 bag)',
          beforeJson: jsonEncode({'stockQty': 4}),
          afterJson: jsonEncode({'stockQty': 14}),
          sourceSnippet: 'Morning distributor delivery',
          isReverted: false,
          createdAt: now.subtract(const Duration(hours: 1, minutes: 20)),
        ),
      ],
    );
  }
}
