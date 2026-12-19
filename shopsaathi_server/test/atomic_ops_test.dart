import 'dart:convert';

import 'package:shopsaathi_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'integration/test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given ShopSaathi endpoints & AtomicOpsService', (
    sessionBuilder,
    endpoints,
  ) {
    TestSessionBuilder asUser(String userId) {
      return sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          userId,
          const {},
        ),
      );
    }

    final userA = asUser('user-shop-a');
    final userB = asUser('user-shop-b');
    final unauth = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.unauthenticated(),
    );

    group('Authentication & Tenant Isolation', () {
      test('unauthenticated requests are rejected on protected endpoints', () async {
        await expectLater(
          endpoints.shop.getCurrentShop(unauth),
          throwsA(anything),
        );
        await expectLater(
          endpoints.catalog.listProducts(unauth, lowStockOnly: false),
          throwsA(anything),
        );
        await expectLater(
          endpoints.order.listOrders(unauth),
          throwsA(anything),
        );
        await expectLater(
          endpoints.khata.listCustomers(unauth, overdueOnly: false),
          throwsA(anything),
        );
        await expectLater(
          endpoints.capture.listPendingDrafts(unauth),
          throwsA(anything),
        );
        await expectLater(
          endpoints.shop.listActivityLogs(unauth, limit: 10),
          throwsA(anything),
        );
      });

      test(
        'User B cannot read, confirm, adjust, delete, cancel, or undo User A resources',
        () async {
          final shopA = await endpoints.shop.getCurrentShop(userA);
          final shopB = await endpoints.shop.getCurrentShop(userB);
          expect(shopA.id, isNot(equals(shopB.id)));

          final productsA = await endpoints.catalog.listProducts(
            userA,
            lowStockOnly: false,
          );
          final customersA = await endpoints.khata.listCustomers(
            userA,
            overdueOnly: false,
          );
          final ordersA = await endpoints.order.listOrders(userA);
          final draftsA = await endpoints.capture.listPendingDrafts(userA);
          final logsA = await endpoints.shop.listActivityLogs(userA, limit: 10);

          final prodA = productsA.first;
          final custA = customersA.first;
          final orderA = ordersA.first;
          final draftA = draftsA.first;
          final logA = logsA.first;

          // Shop B's list calls do not leak Shop A's IDs
          final productsB = await endpoints.catalog.listProducts(
            userB,
            lowStockOnly: false,
          );
          expect(productsB.any((p) => p.id == prodA.id), isFalse);

          // Cross-tenant product mutation & delete
          await expectLater(
            endpoints.catalog.adjustStock(userB, prodA.id!, 5),
            throwsA(isA<StateError>()),
          );
          await expectLater(
            endpoints.catalog.deleteProduct(userB, prodA.id!),
            throwsA(isA<StateError>()),
          );
          await expectLater(
            endpoints.catalog.upsertProduct(userB, prodA.copyWith(name: 'Hack')),
            throwsA(isA<StateError>()),
          );

          // Cross-tenant customer read/write/payment/reminder
          await expectLater(
            endpoints.khata.listLedgerEntries(userB, custA.id!),
            throwsA(isA<StateError>()),
          );
          await expectLater(
            endpoints.khata.recordPayment(userB, custA.id!, 100),
            throwsA(isA<StateError>()),
          );
          await expectLater(
            endpoints.khata.generateReminder(
              userB,
              custA.id!,
              tone: 'polite',
              language: 'hinglish',
            ),
            throwsA(isA<StateError>()),
          );
          await expectLater(
            endpoints.khata.upsertCustomer(userB, custA.copyWith(name: 'Hack')),
            throwsA(isA<StateError>()),
          );

          // Cross-tenant order read/status/cancel
          await expectLater(
            endpoints.order.listOrderItems(userB, orderA.id!),
            throwsA(isA<StateError>()),
          );
          await expectLater(
            endpoints.order.updateOrderStatus(userB, orderA.id!, 'completed'),
            throwsA(isA<StateError>()),
          );
          await expectLater(
            endpoints.order.cancelOrder(userB, orderA.id!, reason: 'Attack'),
            throwsA(isA<StateError>()),
          );

          // Cross-tenant draft dismiss & confirm
          await expectLater(
            endpoints.capture.dismissDraft(userB, draftA.id!),
            throwsA(isA<StateError>()),
          );
          await expectLater(
            endpoints.capture.confirmDraft(
              userB,
              DraftCommitInput(
                draftId: draftA.id!,
                intentType: 'create_order',
                customerId: custA.id,
                paymentMode: 'credit',
                items: [
                  DraftCommitItem(
                    productId: prodA.id!,
                    quantity: 1,
                    unit: prodA.unit,
                    unitPrice: prodA.price,
                  ),
                ],
              ),
            ),
            throwsA(isA<StateError>()),
          );

          // Cross-tenant undo
          await expectLater(
            endpoints.shop.undoActivity(userB, logA.id!),
            throwsA(isA<StateError>()),
          );
        },
      );
    });

    group('Capture text draft flow', () {
      test(
        'submitTextDraft persists pending DraftAction with structured parsedJson and warningsJson',
        () async {
          await endpoints.shop.getCurrentShop(userA);
          final draft = await endpoints.capture.submitTextDraft(
            userA,
            'Ramesh bhai ke liye 2 Aashirvaad atta aur 5 Amul taaza milk udhaar',
            sourceType: 'whatsapp_paste',
          );

          expect(draft.id, isNotNull);
          expect(draft.status, 'pending');
          expect(draft.intentType, 'create_order');
          expect(draft.sourceType, 'whatsapp_paste');

          final parsed = jsonDecode(draft.parsedJson) as Map<String, dynamic>;
          expect(parsed['intentType'], 'create_order');
          expect(parsed['paymentMode'], 'credit');
          expect(parsed['items'], isA<List>());
          expect((parsed['items'] as List).length, 2);

          final warnings = jsonDecode(draft.warningsJson) as List<dynamic>;
          expect(warnings, isNotEmpty);
          expect(
            warnings.any(
              (w) => w.toString().toLowerCase().contains('shortfall'),
            ),
            isTrue,
          );

          final pending = await endpoints.capture.listPendingDrafts(userA);
          expect(pending.any((d) => d.id == draft.id), isTrue);
        },
      );
    });

    group('Atomic Commit ("One Tap, Three Updates") & Idempotency', () {
      test(
        'confirmDraft for create_order commits Order, OrderItems, stock decrement, credit LedgerEntry, Customer balance, and ActivityLog atomically',
        () async {
          final shop = await endpoints.shop.getCurrentShop(userA);
          final products = await endpoints.catalog.listProducts(
            userA,
            query: 'Tata Salt',
            lowStockOnly: false,
          );
          final customers = await endpoints.khata.listCustomers(
            userA,
            query: 'Priya Nair',
            overdueOnly: false,
          );
          final salt = products.first;
          final priya = customers.first;
          final initialStock = salt.stockQty;
          final initialBalance = priya.balanceDue;

          final draft = await endpoints.capture.submitTextDraft(
            userA,
            'Priya: 3 pack tata salt udhaar',
            sourceType: 'whatsapp_paste',
          );

          final input = DraftCommitInput(
            draftId: draft.id!,
            intentType: 'create_order',
            customerId: priya.id,
            customerName: priya.name,
            paymentMode: 'credit',
            note: 'Atomic commit test',
            items: [
              DraftCommitItem(
                productId: salt.id!,
                productName: salt.name,
                quantity: 3,
                unit: salt.unit,
                unitPrice: salt.price,
              ),
            ],
          );

          final log = await endpoints.capture.confirmDraft(userA, input);
          expect(log.actionType, 'draft_confirmed');
          expect(log.entityType, 'order');
          expect(log.shopId, shop.id);
          expect(log.isReverted, isFalse);

          // 1. Draft status is now 'confirmed'
          final pendingAfter = await endpoints.capture.listPendingDrafts(userA);
          expect(pendingAfter.any((d) => d.id == draft.id), isFalse);

          // 2. Order + OrderItems persisted
          final orderId = log.entityId;
          final items = await endpoints.order.listOrderItems(userA, orderId);
          expect(items.length, 1);
          expect(items.first.productId, salt.id);
          expect(items.first.quantity, 3);
          final expectedTotal = salt.price * 3;
          expect(items.first.lineTotal, expectedTotal);

          // 3. Stock decremented
          final updatedSalt = (await endpoints.catalog.listProducts(
            userA,
            query: 'Tata Salt',
            lowStockOnly: false,
          ))
              .first;
          expect(updatedSalt.stockQty, initialStock - 3);

          // 4. LedgerEntry created & Customer.balanceDue incremented
          final ledger = await endpoints.khata.listLedgerEntries(userA, priya.id!);
          expect(
            ledger.any(
              (e) =>
                  e.orderId == orderId &&
                  e.entryType == 'credit_sale' &&
                  e.amount == expectedTotal,
            ),
            isTrue,
          );
          final updatedPriya = (await endpoints.khata.listCustomers(
            userA,
            query: 'Priya Nair',
            overdueOnly: false,
          ))
              .first;
          expect(updatedPriya.balanceDue, initialBalance + expectedTotal);

          // 5. Idempotency: double-confirming throws and does NOT double-deduct or double-charge
          await expectLater(
            endpoints.capture.confirmDraft(userA, input),
            throwsA(isA<StateError>()),
          );

          final saltAfterDouble = (await endpoints.catalog.listProducts(
            userA,
            query: 'Tata Salt',
            lowStockOnly: false,
          ))
              .first;
          final priyaAfterDouble = (await endpoints.khata.listCustomers(
            userA,
            query: 'Priya Nair',
            overdueOnly: false,
          ))
              .first;
          expect(saltAfterDouble.stockQty, initialStock - 3);
          expect(priyaAfterDouble.balanceDue, initialBalance + expectedTotal);
        },
      );
    });

    group('Reversible Undo across all action types', () {
      test(
        'undo confirmed credit order restores stock, reverses balanceDue, cancels order, marks log reverted, and rejects double-undo',
        () async {
          await endpoints.shop.getCurrentShop(userA);
          final salt = (await endpoints.catalog.listProducts(
            userA,
            query: 'Tata Salt',
            lowStockOnly: false,
          ))
              .first;
          final priya = (await endpoints.khata.listCustomers(
            userA,
            query: 'Priya Nair',
            overdueOnly: false,
          ))
              .first;
          final initialStock = salt.stockQty;
          final initialBalance = priya.balanceDue;

          final draft = await endpoints.capture.submitTextDraft(
            userA,
            'Priya: 2 pack tata salt udhaar',
            sourceType: 'manual',
          );
          final confirmLog = await endpoints.capture.confirmDraft(
            userA,
            DraftCommitInput(
              draftId: draft.id!,
              intentType: 'create_order',
              customerId: priya.id,
              customerName: priya.name,
              paymentMode: 'credit',
              items: [
                DraftCommitItem(
                  productId: salt.id!,
                  quantity: 2,
                  unit: salt.unit,
                  unitPrice: salt.price,
                ),
              ],
            ),
          );

          final undoLog = await endpoints.shop.undoActivity(userA, confirmLog.id!);
          expect(undoLog.actionType, 'undo');

          // Stock restored
          final saltAfter = (await endpoints.catalog.listProducts(
            userA,
            query: 'Tata Salt',
            lowStockOnly: false,
          ))
              .first;
          expect(saltAfter.stockQty, initialStock);

          // Balance reversed via reversal ledger entry
          final priyaAfter = (await endpoints.khata.listCustomers(
            userA,
            query: 'Priya Nair',
            overdueOnly: false,
          ))
              .first;
          expect(priyaAfter.balanceDue, initialBalance);
          final ledgerAfter = await endpoints.khata.listLedgerEntries(
            userA,
            priya.id!,
          );
          expect(
            ledgerAfter.any(
              (e) =>
                  e.orderId == confirmLog.entityId &&
                  e.entryType == 'reversal' &&
                  e.amount == -(salt.price * 2),
            ),
            isTrue,
          );

          // Order marked cancelled
          final cancelledOrders = await endpoints.order.listOrders(
            userA,
            status: 'cancelled',
          );
          expect(
            cancelledOrders.any((o) => o.id == confirmLog.entityId),
            isTrue,
          );

          // Original log marked isReverted = true
          final logs = await endpoints.shop.listActivityLogs(userA, limit: 20);
          final reloadedOriginal = logs.firstWhere((l) => l.id == confirmLog.id);
          expect(reloadedOriginal.isReverted, isTrue);

          // Double-undo rejected
          await expectLater(
            endpoints.shop.undoActivity(userA, confirmLog.id!),
            throwsA(isA<StateError>()),
          );
          // Undoing the undo log itself rejected
          await expectLater(
            endpoints.shop.undoActivity(userA, undoLog.id!),
            throwsA(isA<StateError>()),
          );
        },
      );

      test('undo stock_adjust restores exact prior stock (even after clamping)', () async {
        await endpoints.shop.getCurrentShop(userA);
        final milk = (await endpoints.catalog.listProducts(
          userA,
          query: 'Amul Taaza Milk',
          lowStockOnly: false,
        ))
            .first;
        final initialStock = milk.stockQty; // 2

        // Subtract more than available so stock clamps to 0
        final adjusted = await endpoints.catalog.adjustStock(
          userA,
          milk.id!,
          -10,
          note: 'Spillage test',
        );
        expect(adjusted.stockQty, 0);

        final logs = await endpoints.shop.listActivityLogs(userA, limit: 10);
        final adjustLog = logs.firstWhere(
          (l) => l.actionType == 'stock_adjust' && l.entityId == milk.id,
        );

        await endpoints.shop.undoActivity(userA, adjustLog.id!);
        final restored = (await endpoints.catalog.listProducts(
          userA,
          query: 'Amul Taaza Milk',
          lowStockOnly: false,
        ))
            .first;
        expect(restored.stockQty, initialStock);
      });

      test('undo payment reverses balanceDue and adds reversal ledger entry', () async {
        await endpoints.shop.getCurrentShop(userA);
        final ramesh = (await endpoints.khata.listCustomers(
          userA,
          query: 'Ramesh Verma',
          overdueOnly: false,
        ))
            .first;
        final initialBalance = ramesh.balanceDue;

        await endpoints.khata.recordPayment(
          userA,
          ramesh.id!,
          500,
          note: 'Cash test',
        );

        final afterPay = (await endpoints.khata.listCustomers(
          userA,
          query: 'Ramesh Verma',
          overdueOnly: false,
        ))
            .first;
        expect(afterPay.balanceDue, initialBalance - 500);

        final logs = await endpoints.shop.listActivityLogs(userA, limit: 10);
        final payLog = logs.firstWhere(
          (l) => l.actionType == 'payment' && l.entityId == ramesh.id,
        );

        await endpoints.shop.undoActivity(userA, payLog.id!);
        final afterUndo = (await endpoints.khata.listCustomers(
          userA,
          query: 'Ramesh Verma',
          overdueOnly: false,
        ))
            .first;
        expect(afterUndo.balanceDue, initialBalance);

        final ledger = await endpoints.khata.listLedgerEntries(userA, ramesh.id!);
        expect(
          ledger.any((e) => e.entryType == 'reversal' && e.amount == 500),
          isTrue,
        );
      });

      test('undo restock draft restores exact stockQty', () async {
        await endpoints.shop.getCurrentShop(userA);
        final oil = (await endpoints.catalog.listProducts(
          userA,
          query: 'Fortune Sunlite Oil',
          lowStockOnly: false,
        ))
            .first;
        final initialStock = oil.stockQty;

        final draft = await endpoints.capture.submitTextDraft(
          userA,
          'stock aaya 12 pouch fortune oil',
          sourceType: 'manual',
        );
        expect(draft.intentType, 'restock');

        final confirmLog = await endpoints.capture.confirmDraft(
          userA,
          DraftCommitInput(
            draftId: draft.id!,
            intentType: 'restock',
            paymentMode: 'cash',
            items: [
              DraftCommitItem(
                productId: oil.id!,
                quantity: 12,
                unit: oil.unit,
                unitPrice: oil.price,
              ),
            ],
          ),
        );

        final afterRestock = (await endpoints.catalog.listProducts(
          userA,
          query: 'Fortune Sunlite Oil',
          lowStockOnly: false,
        ))
            .first;
        expect(afterRestock.stockQty, initialStock + 12);

        await endpoints.shop.undoActivity(userA, confirmLog.id!);
        final afterUndo = (await endpoints.catalog.listProducts(
          userA,
          query: 'Fortune Sunlite Oil',
          lowStockOnly: false,
        ))
            .first;
        expect(afterUndo.stockQty, initialStock);
      });

      test('undo order_status restores prior fulfillment status', () async {
        await endpoints.shop.getCurrentShop(userA);
        final pendingOrders = await endpoints.order.listOrders(
          userA,
          status: 'pending',
        );
        final order = pendingOrders.first;
        expect(order.status, 'pending');

        final packed = await endpoints.order.updateOrderStatus(
          userA,
          order.id!,
          'packing',
        );
        expect(packed.status, 'packing');

        final logs = await endpoints.shop.listActivityLogs(userA, limit: 10);
        final statusLog = logs.firstWhere(
          (l) => l.actionType == 'order_status' && l.entityId == order.id,
        );

        await endpoints.shop.undoActivity(userA, statusLog.id!);
        final ordersAfter = await endpoints.order.listOrders(
          userA,
          status: 'pending',
        );
        expect(ordersAfter.any((o) => o.id == order.id), isTrue);
      });
    });

    group('Order cancellation', () {
      test('cancelling a credit order restores stock and reverses credit ledger', () async {
        await endpoints.shop.getCurrentShop(userA);
        final sugar = (await endpoints.catalog.listProducts(
          userA,
          query: 'Sugar',
          lowStockOnly: false,
        ))
            .first;
        final priya = (await endpoints.khata.listCustomers(
          userA,
          query: 'Priya Nair',
          overdueOnly: false,
        ))
            .first;
        final initialStock = sugar.stockQty;
        final initialBalance = priya.balanceDue;

        final draft = await endpoints.capture.submitTextDraft(
          userA,
          'Priya: 4 kg sugar udhaar',
          sourceType: 'whatsapp_paste',
        );
        final confirmLog = await endpoints.capture.confirmDraft(
          userA,
          DraftCommitInput(
            draftId: draft.id!,
            intentType: 'create_order',
            customerId: priya.id,
            customerName: priya.name,
            paymentMode: 'credit',
            items: [
              DraftCommitItem(
                productId: sugar.id!,
                quantity: 4,
                unit: sugar.unit,
                unitPrice: sugar.price,
              ),
            ],
          ),
        );

        final orderId = confirmLog.entityId;
        final cancelled = await endpoints.order.cancelOrder(
          userA,
          orderId,
          reason: 'Customer changed mind',
        );
        expect(cancelled.status, 'cancelled');
        expect(cancelled.note, contains('Customer changed mind'));

        final sugarAfter = (await endpoints.catalog.listProducts(
          userA,
          query: 'Sugar',
          lowStockOnly: false,
        ))
            .first;
        final priyaAfter = (await endpoints.khata.listCustomers(
          userA,
          query: 'Priya Nair',
          overdueOnly: false,
        ))
            .first;
        expect(sugarAfter.stockQty, initialStock);
        expect(priyaAfter.balanceDue, initialBalance);

        final ledger = await endpoints.khata.listLedgerEntries(userA, priya.id!);
        expect(
          ledger.any(
            (e) =>
                e.orderId == orderId &&
                e.entryType == 'reversal' &&
                e.amount == -(sugar.price * 4),
          ),
          isTrue,
        );
      });
    });
  });
}
