// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';

import '../client.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/status_widgets.dart';
import '../providers/shop_providers.dart';
import 'khata_screen.dart';

class PulseScreen extends ConsumerStatefulWidget {
  const PulseScreen({super.key});

  @override
  ConsumerState<PulseScreen> createState() => _PulseScreenState();
}

class _PulseScreenState extends ConsumerState<PulseScreen> {
  final Set<int> _restockingIds = {};

  Future<void> _quickRestock(Product product) async {
    final id = product.id;
    if (id == null || _restockingIds.contains(id)) return;
    setState(() => _restockingIds.add(id));
    try {
      await client.catalog.adjustStock(
        id,
        10,
        note: 'Quick restock from Today\'s Pulse',
      );
      ref.invalidate(pulseSummaryProvider);
      ref.invalidate(productsProvider);
      ref.invalidate(allProductsProvider);
      ref.invalidate(activityLogsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added +10 ${product.unit} to ${product.name}.'),
            backgroundColor: ShopColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(humanizeError(e)),
            backgroundColor: ShopColors.terracotta,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _restockingIds.remove(id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pulseAsync = ref.watch(pulseSummaryProvider);
    final theme = Theme.of(context);

    return RefreshIndicator(
      color: ShopColors.primary,
      onRefresh: () async {
        ref.invalidate(pulseSummaryProvider);
        ref.invalidate(pendingDraftsProvider);
        await ref.read(pulseSummaryProvider.future);
      },
      child: pulseAsync.when(
        loading: () => const LoadingShimmerList(itemCount: 5, height: 108),
        error: (err, _) => ListView(
          children: [
            ErrorStateView(
              error: err,
              onRetry: () => ref.invalidate(pulseSummaryProvider),
            ),
          ],
        ),
        data: (pulse) {
          final isWide = MediaQuery.sizeOf(context).width >= 768;
          final greeting = _timeGreeting();

          return ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              ResponsivePageBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Calm morning brief greeting
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  greeting,
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontSize: 22,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _summaryLine(pulse),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Hero Quick Capture bar
                    SectionCard(
                      color: ShopColors.primary,
                      borderColor: ShopColors.primaryDark,
                      onTap: () => ref
                          .read(selectedTabProvider.notifier)
                          .select(ShopTab.inbox),
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.mic_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Speak Hinglish or Paste WhatsApp',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  pulse.pendingDraftsCount > 0
                                      ? '${pulse.pendingDraftsCount} draft${pulse.pendingDraftsCount == 1 ? '' : 's'} waiting for your 1-tap review'
                                      : 'Turn messy orders into verified drafts instantly',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Capture',
                              style: TextStyle(
                                color: ShopColors.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // KPI Strip (2x2 mobile, 4-column desktop)
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = isWide && constraints.maxWidth >= 680
                            ? 4
                            : 2;
                        const gap = 12.0;
                        final width =
                            (constraints.maxWidth - gap * (cols - 1)) / cols;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            SizedBox(
                              width: width,
                              child: KpiCard(
                                label: "Today's Sales",
                                value: formatRupees(pulse.todaySalesTotal),
                                subtitle:
                                    '${pulse.todayOrdersCount} order${pulse.todayOrdersCount == 1 ? '' : 's'}',
                                icon: Icons.currency_rupee_rounded,
                                accentColor: ShopColors.forest,
                                onTap: () => ref
                                    .read(selectedTabProvider.notifier)
                                    .select(ShopTab.orders),
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: KpiCard(
                                label: 'To Collect',
                                value: formatRupees(pulse.totalReceivables),
                                subtitle:
                                    '${pulse.overdueCustomersCount} overdue',
                                icon: Icons.account_balance_wallet_outlined,
                                accentColor: pulse.overdueCustomersCount > 0
                                    ? ShopColors.terracotta
                                    : ShopColors.primary,
                                onTap: () => ref
                                    .read(selectedTabProvider.notifier)
                                    .select(ShopTab.khata),
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: KpiCard(
                                label: 'Pending Orders',
                                value:
                                    '${pulse.pendingOrdersCount + pulse.packingOrdersCount + pulse.readyOrdersCount}',
                                subtitle:
                                    '${pulse.pendingOrdersCount} new · ${pulse.readyOrdersCount} ready',
                                icon: Icons.receipt_long_outlined,
                                accentColor: ShopColors.info,
                                onTap: () => ref
                                    .read(selectedTabProvider.notifier)
                                    .select(ShopTab.orders),
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: KpiCard(
                                label: 'Low Stock',
                                value: '${pulse.lowStockCount}',
                                subtitle: pulse.lowStockCount > 0
                                    ? 'Items need refill'
                                    : 'Healthy shelves',
                                icon: Icons.inventory_2_outlined,
                                accentColor: pulse.lowStockCount > 0
                                    ? ShopColors.amber
                                    : ShopColors.forest,
                                onTap: () {
                                  ref
                                      .read(productFilterProvider.notifier)
                                      .toggleLowStock(pulse.lowStockCount > 0);
                                  ref
                                      .read(selectedTabProvider.notifier)
                                      .select(ShopTab.stock);
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 22),

                    // Needs Attention Next
                    Row(
                      children: [
                        Text(
                          'Needs Attention Next',
                          style: theme.textTheme.titleMedium,
                        ),
                        const Spacer(),
                        if (pulse.pendingDraftsCount > 0 ||
                            pulse.lowStockProducts.isNotEmpty ||
                            pulse.overdueCustomers.isNotEmpty)
                          StatusBadge.warning(
                            '${(pulse.pendingDraftsCount > 0 ? 1 : 0) + pulse.lowStockProducts.length + pulse.overdueCustomers.length} actions',
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (pulse.pendingDraftsCount == 0 &&
                        pulse.lowStockProducts.isEmpty &&
                        pulse.overdueCustomers.isEmpty)
                      SectionCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 28,
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 34,
                              color: ShopColors.forest,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'All caught up for now',
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'No pending drafts, stock alerts, or overdue udhaar reminders.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      )
                    else ...[
                      if (pulse.pendingDraftsCount > 0) ...[
                        SectionCard(
                          borderColor: const Color(0xFFFCD34D),
                          color: const Color(0xFFFFFBEB),
                          onTap: () => ref
                              .read(selectedTabProvider.notifier)
                              .select(ShopTab.inbox),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: ShopColors.amberSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.inbox_rounded,
                                  color: ShopColors.amber,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${pulse.pendingDraftsCount} Draft${pulse.pendingDraftsCount == 1 ? '' : 's'} Ready to Review',
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Verify stock & udhaar warnings, then confirm in 1 tap.',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: () => ref
                                    .read(selectedTabProvider.notifier)
                                    .select(ShopTab.inbox),
                                child: const Text('Review'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      ...pulse.lowStockProducts.take(4).map((product) {
                        final busy = _restockingIds.contains(product.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SectionCard(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: ShopColors.amberSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.warning_amber_rounded,
                                    color: ShopColors.amber,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: theme.textTheme.titleSmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Only ${formatQty(product.stockQty)} ${product.unit} left (min ${formatQty(product.lowStockThreshold)})',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: const Color(0xFFB45309),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed: busy
                                      ? null
                                      : () => _quickRestock(product),
                                  icon: busy
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.add_rounded, size: 18),
                                  label: const Text('+10'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      ...pulse.overdueCustomers.take(4).map((customer) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SectionCard(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: ShopColors.terracottaSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.person_outline_rounded,
                                    color: ShopColors.terracotta,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        customer.name,
                                        style: theme.textTheme.titleSmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${formatRupees(customer.balanceDue)} due · last ${formatRelativeTime(customer.lastActivityAt)}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: ShopColors.terracotta,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed: () => showReminderSheet(
                                    context,
                                    customer: customer,
                                  ),
                                  icon: const Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Remind'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning — Today\'s Pulse';
    if (hour < 17) return 'Good afternoon — Today\'s Pulse';
    return 'Good evening — Today\'s Pulse';
  }

  String _summaryLine(PulseSummary pulse) {
    final parts = <String>[];
    if (pulse.pendingDraftsCount > 0) {
      parts.add('${pulse.pendingDraftsCount} draft${pulse.pendingDraftsCount == 1 ? '' : 's'}');
    }
    if (pulse.lowStockCount > 0) {
      parts.add('${pulse.lowStockCount} low stock');
    }
    if (pulse.overdueCustomersCount > 0) {
      parts.add('${pulse.overdueCustomersCount} overdue');
    }
    if (parts.isEmpty) {
      return 'Everything looks calm and in sync.';
    }
    return 'Focus list: ${parts.join(' · ')}.';
  }
}
