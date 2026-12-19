// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/shop_api.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/status_widgets.dart';
import '../providers/shop_providers.dart';

class KhataScreen extends ConsumerStatefulWidget {
  const KhataScreen({super.key});

  @override
  ConsumerState<KhataScreen> createState() => _KhataScreenState();
}

class _KhataScreenState extends ConsumerState<KhataScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCustomerSheet({Customer? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final limitCtrl = TextEditingController(
      text: existing != null ? formatQty(existing.creditLimit) : '3000',
    );
    var saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? 'Add Customer' : 'Edit Customer',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Customer Name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'WhatsApp Phone (for reminders)',
                    hintText: '9876543210',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: limitCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Credit Limit (₹)',
                    prefixIcon: Icon(Icons.shield_outlined),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final name = nameCtrl.text.trim();
                          if (name.isEmpty) return;
                          final limit =
                              double.tryParse(limitCtrl.text.trim()) ?? 3000;
                          setModalState(() => saving = true);
                          try {
                            await ShopApi.upsertCustomer(
                              Customer(
                                id: existing?.id,
                                shopId: existing?.shopId ?? 0,
                                name: name,
                                phone: phoneCtrl.text.trim().isEmpty
                                    ? null
                                    : phoneCtrl.text.trim(),
                                balanceDue: existing?.balanceDue ?? 0,
                                creditLimit: limit < 0 ? 0 : limit,
                                lastActivityAt:
                                    existing?.lastActivityAt ??
                                    DateTime.now().toUtc(),
                              ),
                            );
                            ref.invalidate(customersProvider);
                            ref.invalidate(pulseSummaryProvider);
                            if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                          } catch (e) {
                            if (sheetCtx.mounted) {
                              ScaffoldMessenger.of(sheetCtx).showSnackBar(
                                SnackBar(
                                  content: Text(humanizeError(e)),
                                  backgroundColor: ShopColors.terracotta,
                                ),
                              );
                            }
                          } finally {
                            if (sheetCtx.mounted) {
                              setModalState(() => saving = false);
                            }
                          }
                        },
                  child: const Text('Save Customer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openPaymentSheet(Customer customer) async {
    final id = customer.id;
    if (id == null) return;
    final amountCtrl = TextEditingController(
      text: customer.balanceDue > 0 ? formatQty(customer.balanceDue) : '',
    );
    final noteCtrl = TextEditingController(text: 'Payment received');
    var saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Record Payment',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '${customer.name} · Balance due: ${formatRupees(customer.balanceDue)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount Received (₹)',
                    prefixIcon: Icon(Icons.currency_rupee_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final preset in <double>[100, 500])
                      ActionChip(
                        label: Text('₹${preset.toInt()}'),
                        onPressed: () {
                          amountCtrl.text = preset.toInt().toString();
                        },
                      ),
                    if (customer.balanceDue > 0)
                      ActionChip(
                        label: Text('Full (${formatRupees(customer.balanceDue)})'),
                        onPressed: () {
                          amountCtrl.text = formatQty(customer.balanceDue);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Note (e.g. UPI / Cash)',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: saving
                      ? null
                      : () async {
                          final amount = double.tryParse(
                            amountCtrl.text.trim(),
                          );
                          if (amount == null || amount <= 0) {
                            ScaffoldMessenger.of(sheetCtx).showSnackBar(
                              const SnackBar(
                                content: Text('Enter an amount above ₹0.'),
                                backgroundColor: ShopColors.terracotta,
                              ),
                            );
                            return;
                          }
                          setModalState(() => saving = true);
                          try {
                            await ShopApi.recordPayment(
                              id,
                              amount,
                              note: noteCtrl.text.trim().isEmpty
                                  ? null
                                  : noteCtrl.text.trim(),
                            );
                            invalidateShopData(ref);
                            if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Recorded ${formatRupees(amount)} from ${customer.name}.',
                                  ),
                                  backgroundColor: ShopColors.forest,
                                ),
                              );
                            }
                          } catch (e) {
                            if (sheetCtx.mounted) {
                              ScaffoldMessenger.of(sheetCtx).showSnackBar(
                                SnackBar(
                                  content: Text(humanizeError(e)),
                                  backgroundColor: ShopColors.terracotta,
                                ),
                              );
                            }
                          } finally {
                            if (sheetCtx.mounted) {
                              setModalState(() => saving = false);
                            }
                          }
                        },
                  icon: const Icon(Icons.check_rounded, size: 19),
                  label: const Text('Save Payment'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openStatementSheet(Customer customer) async {
    final id = customer.id;
    if (id == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _LedgerStatementSheet(customer: customer),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(customerFilterProvider);
    final customersAsync = ref.watch(customersProvider);
    final theme = Theme.of(context);

    final totalReceivables = (customersAsync.value ?? const <Customer>[])
        .fold<double>(
          0,
          (sum, c) => sum + (c.balanceDue > 0 ? c.balanceDue : 0),
        );

    return RefreshIndicator(
      color: ShopColors.primary,
      onRefresh: () async {
        ref.invalidate(customersProvider);
        ref.invalidate(ledgerEntriesProvider);
        await ref.read(customersProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          ResponsivePageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Total receivables header card
                SectionCard(
                  color: ShopColors.primarySoft,
                  borderColor: ShopColors.primary.withValues(alpha: 0.2),
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Receivables (Udhaar)',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: ShopColors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatRupees(totalReceivables),
                              style: ShopTheme.tabular(
                                theme.textTheme.headlineSmall?.copyWith(
                                  fontSize: 28,
                                  color: ShopColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _openCustomerSheet(),
                        icon: const Icon(Icons.person_add_outlined, size: 18),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Search & Overdue toggle
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) =>
                      ref.read(customerFilterProvider.notifier).setQuery(v),
                  decoration: InputDecoration(
                    hintText: 'Search customer name or phone...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: filter.query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              ref
                                  .read(customerFilterProvider.notifier)
                                  .setQuery('');
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilterChip(
                    selected: filter.overdueOnly,
                    selectedColor: ShopColors.terracottaSoft,
                    avatar: Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: filter.overdueOnly
                          ? ShopColors.terracotta
                          : ShopColors.inkSecondary,
                    ),
                    label: const Text('Overdue / Near Limit Only'),
                    onSelected: (v) => ref
                        .read(customerFilterProvider.notifier)
                        .toggleOverdue(v),
                  ),
                ),
                const SizedBox(height: 12),

                customersAsync.when(
                  loading: () => const LoadingShimmerList(
                    itemCount: 4,
                    height: 128,
                  ),
                  error: (err, _) => ErrorStateView(
                    error: err,
                    onRetry: () => ref.invalidate(customersProvider),
                  ),
                  data: (customers) {
                    if (customers.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.people_outline_rounded,
                        title: filter.overdueOnly
                            ? 'No overdue customers'
                            : 'No customers yet',
                        message: filter.overdueOnly
                            ? 'Great job! No customers are overdue or near their credit limit.'
                            : 'Add regular customers to track udhaar balances and send polite WhatsApp reminders.',
                        actionLabel: filter.overdueOnly
                            ? 'Show All Customers'
                            : 'Add Customer',
                        onAction: () {
                          if (filter.overdueOnly) {
                            ref
                                .read(customerFilterProvider.notifier)
                                .toggleOverdue(false);
                          } else {
                            _openCustomerSheet();
                          }
                        },
                      );
                    }

                    return Column(
                      children: customers.map((customer) {
                        final overdue = isCustomerOverdue(customer);
                        final due = customer.balanceDue;
                        final ratio = customer.creditLimit > 0
                            ? (due / customer.creditLimit).clamp(0.0, 1.0)
                            : 0.0;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SectionCard(
                            borderColor: overdue
                                ? const Color(0xFFFDBA74)
                                : ShopColors.border,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  customer.name,
                                                  style: theme
                                                      .textTheme
                                                      .titleMedium,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              if (overdue)
                                                StatusBadge.danger('Overdue')
                                              else if (due <= 0)
                                                StatusBadge.success('Clear'),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${customer.phone ?? 'No phone'} · Last ${formatRelativeTime(customer.lastActivityAt)}',
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          formatRupees(due),
                                          style: ShopTheme.tabular(
                                            theme.textTheme.titleLarge
                                                ?.copyWith(
                                                  color: due > 0
                                                      ? (overdue
                                                            ? ShopColors
                                                                  .terracotta
                                                            : ShopColors.ink)
                                                      : ShopColors.forest,
                                                ),
                                          ),
                                        ),
                                        Text(
                                          'Limit ${formatRupees(customer.creditLimit)}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(fontSize: 11.5),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                if (customer.creditLimit > 0 && due > 0) ...[
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(5),
                                    child: LinearProgressIndicator(
                                      value: ratio,
                                      minHeight: 6,
                                      backgroundColor: ShopColors.surfaceMuted,
                                      color: ratio >= 0.8
                                          ? ShopColors.terracotta
                                          : ShopColors.primary,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    FilledButton.icon(
                                      onPressed: () =>
                                          _openPaymentSheet(customer),
                                      icon: const Icon(
                                        Icons.payments_outlined,
                                        size: 17,
                                      ),
                                      label: const Text('Record Payment'),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () =>
                                          _openStatementSheet(customer),
                                      icon: const Icon(
                                        Icons.receipt_long_outlined,
                                        size: 17,
                                      ),
                                      label: const Text('Statement'),
                                    ),
                                    if (due > 0)
                                      OutlinedButton.icon(
                                        onPressed: () => showReminderSheet(
                                          context,
                                          customer: customer,
                                        ),
                                        icon: const Icon(
                                          Icons.chat_bubble_outline_rounded,
                                          size: 17,
                                        ),
                                        label: const Text('Remind'),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LedgerStatementSheet extends ConsumerWidget {
  const _LedgerStatementSheet({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(ledgerEntriesProvider(customer.id!));
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      maxChildSize: 0.9,
      builder: (context, scrollCtrl) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${customer.name} Statement',
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        'Current balance: ${formatRupees(customer.balanceDue)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: entriesAsync.when(
              loading: () => const LoadingShimmerList(itemCount: 3, height: 68),
              error: (err, _) => ErrorStateView(
                error: err,
                onRetry: () =>
                    ref.invalidate(ledgerEntriesProvider(customer.id!)),
              ),
              data: (entries) {
                if (entries.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.receipt_long_outlined,
                    title: 'No ledger entries yet',
                    message:
                        'Credit sales and recorded payments will appear here.',
                  );
                }
                return ListView.separated(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.all(16),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final entry = entries[idx];
                    final isPayment = entry.amount < 0;
                    return SectionCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isPayment
                                  ? ShopColors.forestSoft
                                  : ShopColors.terracottaSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              isPayment
                                  ? Icons.arrow_downward_rounded
                                  : Icons.arrow_upward_rounded,
                              size: 18,
                              color: isPayment
                                  ? ShopColors.forest
                                  : ShopColors.terracotta,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.note,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${entry.entryType.replaceAll('_', ' ')} · ${formatDateTime(entry.createdAt)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${entry.amount >= 0 ? '+' : ''}${formatRupees(entry.amount)}',
                            style: ShopTheme.tabular(
                              theme.textTheme.titleSmall?.copyWith(
                                color: isPayment
                                    ? ShopColors.forest
                                    : ShopColors.terracotta,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable relationship-safe WhatsApp Reminder sheet opened from both
/// Today's Pulse and Customer Khata.
Future<void> showReminderSheet(
  BuildContext context, {
  required Customer customer,
}) async {
  if (customer.id == null) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ReminderSheet(customer: customer),
  );
}

class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet({required this.customer});

  final Customer customer;

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  String _tone = 'polite';
  String _language = 'hinglish';
  ReminderDraft? _draft;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReminder();
  }

  Future<void> _loadReminder() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final draft = await ShopApi.generateReminder(
        widget.customer.id!,
        tone: _tone,
        language: _language,
      );
      if (!mounted) return;
      setState(() {
        _draft = draft;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = humanizeError(e);
        _loading = false;
      });
    }
  }

  Future<void> _copyMessage() async {
    final msg = _draft?.message;
    if (msg == null || msg.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: msg));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reminder copied to clipboard.'),
          backgroundColor: ShopColors.primary,
        ),
      );
    }
  }

  Future<void> _openWhatsApp() async {
    final url = _draft?.whatsappUrl;
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Add a valid 10-digit phone number for this customer to open WhatsApp directly.',
          ),
          backgroundColor: ShopColors.amber,
        ),
      );
      return;
    }
    final uri = Uri.parse(url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open WhatsApp. You can copy the message instead.'),
          backgroundColor: ShopColors.terracotta,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Polite WhatsApp Reminder',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 2),
            Text(
              '${widget.customer.name} · ${formatRupees(widget.customer.balanceDue)} due',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            Text(
              'Tone',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'friendly', label: Text('Friendly')),
                ButtonSegment(value: 'polite', label: Text('Polite')),
                ButtonSegment(value: 'firm', label: Text('Firm')),
              ],
              selected: {_tone},
              onSelectionChanged: (set) {
                setState(() => _tone = set.first);
                _loadReminder();
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Language',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'hinglish', label: Text('Hinglish')),
                ButtonSegment(value: 'en', label: Text('English')),
              ],
              selected: {_language},
              onSelectionChanged: (set) {
                setState(() => _language = set.first);
                _loadReminder();
              },
            ),
            const SizedBox(height: 14),
            Container(
              constraints: const BoxConstraints(minHeight: 112),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : (_error != null
                        ? Text(
                            _error!,
                            style: const TextStyle(
                              color: ShopColors.terracotta,
                            ),
                          )
                        : SelectableText(
                            _draft?.message ?? '',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.5,
                            ),
                          )),
            ),
            const SizedBox(height: 6),
            Text(
              'You review and tap Send inside WhatsApp — no automated spam.',
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _draft == null ? null : _copyMessage,
                  icon: const Icon(Icons.copy_rounded, size: 17),
                  label: const Text('Copy'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _draft == null ? null : _openWhatsApp,
                    style: FilledButton.styleFrom(
                      backgroundColor: ShopColors.forest,
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: const Text('Open WhatsApp'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
