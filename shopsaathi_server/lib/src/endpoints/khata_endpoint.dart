import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/atomic_ops_service.dart';
import '../services/reminder_service.dart';
import '../services/shop_auth_guard.dart';

/// Customer udhaar (khata) ledger, payments, and polite WhatsApp reminders.
class KhataEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Lists customers for the caller's shop with optional search and overdue
  /// filtering.
  Future<List<Customer>> listCustomers(
    Session session, {
    String? query,
    bool overdueOnly = false,
  }) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final now = DateTime.now().toUtc();
    final overdueCutoff = now.subtract(const Duration(days: 7));

    final all = await Customer.db.find(
      session,
      where: (t) => t.shopId.equals(shop.id!),
      orderBy: (t) => t.name,
    );

    final trimmedQuery = query?.trim().toLowerCase() ?? '';
    final filtered = all.where((c) {
      if (overdueOnly) {
        final hasDue = c.balanceDue > 0;
        final isStale = c.lastActivityAt.isBefore(overdueCutoff);
        final isNearLimit =
            c.creditLimit > 0 && c.balanceDue > c.creditLimit * 0.8;
        if (!(hasDue && (isStale || isNearLimit))) {
          return false;
        }
      }
      if (trimmedQuery.isNotEmpty) {
        final nameMatch = c.name.toLowerCase().contains(trimmedQuery);
        final phoneMatch = (c.phone ?? '').toLowerCase().contains(trimmedQuery);
        return nameMatch || phoneMatch;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      final dueCmp = b.balanceDue.compareTo(a.balanceDue);
      if (dueCmp != 0) return dueCmp;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return filtered;
  }

  /// Creates or updates a [Customer] strictly scoped to the caller's shop.
  Future<Customer> upsertCustomer(Session session, Customer customer) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final shopId = shop.id!;

    final cleanName = customer.name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError('Customer name cannot be empty.');
    }
    if (customer.creditLimit < 0) {
      throw ArgumentError('Credit limit cannot be negative.');
    }
    final cleanPhone = customer.phone?.trim();
    final normalizedPhone =
        (cleanPhone != null && cleanPhone.isNotEmpty) ? cleanPhone : null;
    final now = DateTime.now().toUtc();

    late final Customer saved;
    if (customer.id != null) {
      saved = await session.db.transaction((transaction) async {
        final existing = await Customer.db.findById(
          session,
          customer.id!,
          transaction: transaction,
          lockMode: LockMode.forUpdate,
        );
        if (existing == null) {
          throw StateError('Customer #${customer.id} not found.');
        }
        ShopAuthGuard.assertSameShop(shop, existing.shopId, entity: 'customer');

        // Keep balanceDue immutable here so it never drifts from LedgerEntry.
        // Balance changes must go through recordPayment, confirmDraft,
        // cancelOrder, or undoActivity.
        existing.name = cleanName;
        existing.phone = normalizedPhone;
        existing.creditLimit = AtomicOpsService.round2(customer.creditLimit);
        existing.lastActivityAt = now;
        return Customer.db.updateRow(
          session,
          existing,
          transaction: transaction,
        );
      });
    } else {
      final actorId = ShopAuthGuard.requireUserId(session);
      final openingBalance = AtomicOpsService.round2(customer.balanceDue);
      saved = await session.db.transaction((transaction) async {
        final inserted = await Customer.db.insertRow(
          session,
          Customer(
            shopId: shopId,
            name: cleanName,
            phone: normalizedPhone,
            balanceDue: openingBalance,
            creditLimit: AtomicOpsService.round2(customer.creditLimit),
            lastActivityAt: now,
          ),
          transaction: transaction,
        );
        if (openingBalance != 0) {
          final entry = await LedgerEntry.db.insertRow(
            session,
            LedgerEntry(
              shopId: shopId,
              customerId: inserted.id!,
              entryType: 'adjustment',
              amount: openingBalance,
              note: 'Opening balance',
              createdAt: now,
            ),
            transaction: transaction,
          );
          await ActivityLog.db.insertRow(
            session,
            ActivityLog(
              shopId: shopId,
              actorId: actorId,
              actionType: 'opening_balance',
              entityType: 'customer',
              entityId: inserted.id!,
              summary:
                  'Added customer "${inserted.name}" with opening balance ₹${openingBalance.toStringAsFixed(openingBalance == openingBalance.roundToDouble() ? 0 : 2)}',
              beforeJson: jsonEncode({'balanceDue': 0.0}),
              afterJson: jsonEncode({
                'balanceDue': openingBalance,
                'ledgerEntryId': entry.id,
              }),
              isReverted: false,
              createdAt: now,
            ),
            transaction: transaction,
          );
        }
        return inserted;
      });
    }

    await AtomicOpsService.broadcastEvent(
      session,
      shopId,
      'customer_updated',
      'Saved customer "${saved.name}"',
      entityId: saved.id,
    );
    return saved;
  }

  /// Returns chronological ledger entries (newest first) for [customerId].
  Future<List<LedgerEntry>> listLedgerEntries(
    Session session,
    int customerId,
  ) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final customer = await Customer.db.findById(session, customerId);
    if (customer == null) {
      throw StateError('Customer #$customerId not found.');
    }
    ShopAuthGuard.assertSameShop(shop, customer.shopId, entity: 'customer');

    return LedgerEntry.db.find(
      session,
      where: (t) =>
          t.shopId.equals(shop.id!) & t.customerId.equals(customerId),
      orderBy: (t) => t.createdAt.desc(),
    );
  }

  /// Atomically records a payment against [customerId]'s balance, writes a
  /// reversible [ActivityLog], and broadcasts a live [SyncEvent].
  Future<LedgerEntry> recordPayment(
    Session session,
    int customerId,
    double amount, {
    String? note,
  }) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final actorId = ShopAuthGuard.requireUserId(session);
    final result = await AtomicOpsService.recordCustomerPayment(
      session,
      shopId: shop.id!,
      actorId: actorId,
      customerId: customerId,
      amount: amount,
      note: note,
    );
    return result.entry;
  }

  /// Generates a polite, itemized WhatsApp reminder draft (`wa.me` deep link)
  /// for [customerId].
  Future<ReminderDraft> generateReminder(
    Session session,
    int customerId, {
    String tone = 'polite',
    String language = 'hinglish',
  }) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final customer = await Customer.db.findById(session, customerId);
    if (customer == null) {
      throw StateError('Customer #$customerId not found.');
    }
    ShopAuthGuard.assertSameShop(shop, customer.shopId, entity: 'customer');

    final entries = await LedgerEntry.db.find(
      session,
      where: (t) =>
          t.shopId.equals(shop.id!) & t.customerId.equals(customerId),
      orderBy: (t) => t.createdAt.desc(),
      limit: 20,
    );

    return ReminderService.buildReminder(
      customer: customer,
      entries: entries,
      shopName: shop.name,
      tone: tone,
      language: language,
    );
  }
}
