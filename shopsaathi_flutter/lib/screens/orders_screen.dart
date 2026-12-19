// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';

import '../services/shop_api.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/status_widgets.dart';
import '../providers/shop_providers.dart';

const List<(String?, String)> _orderFilters = [
  (null, 'All'),
  ('pending', 'Pending'),
  ('packing', 'Packing'),
  ('ready', 'Ready'),
  ('completed', 'Completed'),
  ('cancelled', 'Cancelled'),
];

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  final Set<int> _expandedOrderIds = {};
  final Set<int> _busyOrderIds = {};

  Future<void> _advanceStatus(ShopOrder order, String nextStatus) async {
    final id = order.id;
    if (id == null || _busyOrderIds.contains(id)) return;
    setState(() => _busyOrderIds.add(id));
    try {
      await ShopApi.updateOrderStatus(id, nextStatus);
      ref.invalidate(ordersProvider);
      ref.invalidate(pulseSummaryProvider);
      ref.invalidate(activityLogsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${order.customerName} order marked ${orderStatusLabel(nextStatus)}.',
            ),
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
      if (mounted) setState(() => _busyOrderIds.remove(id));
    }
  }

  Future<void> _cancelOrder(ShopOrder order) async {
    final id = order.id;
    if (id == null || _busyOrderIds.contains(id)) return;
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this order?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Stock will be restored automatically${order.paymentMode == 'credit' ? ' and ${order.customerName}\'s udhaar balance will be reversed' : ''}.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                hintText: 'Customer changed mind',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep Order'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ShopColors.terracotta,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busyOrderIds.add(id));
    try {
      await ShopApi.cancelOrder(
        id,
        reason: reasonCtrl.text.trim().isEmpty ? null : reasonCtrl.text.trim(),
      );
      invalidateShopData(ref);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order cancelled & stock restored for ${order.customerName}.'),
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
      if (mounted) setState(() => _busyOrderIds.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeFilter = ref.watch(orderStatusFilterProvider);
    final ordersAsync = ref.watch(ordersProvider);

    return RefreshIndicator(
      color: ShopColors.primary,
      onRefresh: () async {
        ref.invalidate(ordersProvider);
        ref.invalidate(orderItemsProvider);
        await ref.read(ordersProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          ResponsivePageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Horizontal filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(top: 4, bottom: 12),
                  child: Row(
                    children: _orderFilters.map((filter) {
                      final selected = activeFilter == filter.$1;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter.$2),
                          selected: selected,
                          onSelected: (_) => ref
                              .read(orderStatusFilterProvider.notifier)
                              .select(filter.$1),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                ordersAsync.when(
                  loading: () => const LoadingShimmerList(
                    itemCount: 4,
                    height: 126,
                  ),
                  error: (err, _) => ErrorStateView(
                    error: err,
                    onRetry: () => ref.invalidate(ordersProvider),
                  ),
                  data: (orders) {
                    if (orders.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: activeFilter == null
                            ? 'No orders yet'
                            : 'No ${orderStatusLabel(activeFilter).toLowerCase()} orders',
                        message:
                            'Confirm a draft in Action Inbox to create orders, update stock, and track udhaar automatically.',
                        actionLabel: activeFilter == null
                            ? 'Go to Inbox'
                            : 'Show All Orders',
                        onAction: () {
                          if (activeFilter == null) {
                            ref
                                .read(selectedTabProvider.notifier)
                                .select(ShopTab.inbox);
                          } else {
                            ref
                                .read(orderStatusFilterProvider.notifier)
                                .select(null);
                          }
                        },
                      );
                    }

                    return Column(
                      children: orders.map((order) {
                        final id = order.id ?? -1;
                        final expanded = _expandedOrderIds.contains(id);
                        final busy = _busyOrderIds.contains(id);
                        final nextStatus = nextOrderStatus(order.status);
                        final nextLabel = nextOrderActionLabel(order.status);
                        final canCancel =
                            order.status != 'cancelled' &&
                            order.status != 'completed';

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SectionCard(
                            onTap: id > 0
                                ? () => setState(() {
                                    if (expanded) {
                                      _expandedOrderIds.remove(id);
                                    } else {
                                      _expandedOrderIds.add(id);
                                    }
                                  })
                                : null,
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
                                          Text(
                                            order.customerName,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 6,
                                            children: [
                                              StatusBadge.orderStatus(
                                                order.status,
                                              ),
                                              StatusBadge.paymentMode(
                                                order.paymentMode,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          formatRupees(order.totalAmount),
                                          style: ShopTheme.tabular(
                                            Theme.of(
                                              context,
                                            ).textTheme.titleLarge?.copyWith(
                                              color: order.status == 'cancelled'
                                                  ? ShopColors.inkMuted
                                                  : ShopColors.ink,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          formatRelativeTime(order.createdAt),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall?.copyWith(
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                if (order.note != null &&
                                    order.note!.trim().isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    order.note!,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      expanded
                                          ? Icons.expand_less_rounded
                                          : Icons.expand_more_rounded,
                                      size: 18,
                                      color: ShopColors.inkMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      expanded
                                          ? 'Hide items'
                                          : 'Tap to view items',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall?.copyWith(
                                        color: ShopColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                if (expanded && id > 0) ...[
                                  const SizedBox(height: 10),
                                  const Divider(),
                                  const SizedBox(height: 8),
                                  _OrderItemsList(orderId: id),
                                ],
                                if (nextStatus != null || canCancel) ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      if (canCancel)
                                        OutlinedButton(
                                          onPressed: busy
                                              ? null
                                              : () => _cancelOrder(order),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                ShopColors.terracotta,
                                          ),
                                          child: const Text('Cancel'),
                                        ),
                                      if (canCancel && nextStatus != null)
                                        const SizedBox(width: 10),
                                      if (nextStatus != null &&
                                          nextLabel != null)
                                        Expanded(
                                          child: FilledButton(
                                            onPressed: busy
                                                ? null
                                                : () => _advanceStatus(
                                                    order,
                                                    nextStatus,
                                                  ),
                                            child: busy
                                                ? const SizedBox(
                                                    width: 18,
                                                    height: 18,
                                                    child:
                                                        CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color: Colors.white,
                                                        ),
                                                  )
                                                : Text(nextLabel),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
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

class _OrderItemsList extends ConsumerWidget {
  const _OrderItemsList({required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(orderItemsProvider(orderId));
    return itemsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: LinearProgressIndicator(minHeight: 2),
      ),
      error: (err, _) => Text(
        humanizeError(err),
        style: const TextStyle(color: ShopColors.terracotta, fontSize: 12.5),
      ),
      data: (items) {
        if (items.isEmpty) {
          return Text(
            'No item details recorded.',
            style: Theme.of(context).textTheme.bodySmall,
          );
        }
        return Column(
          children: items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.productName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    '${formatQty(item.quantity)} ${item.unit} × ${formatRupees(item.unitPrice)}',
                    style: ShopTheme.tabular(
                      Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 68,
                    child: Text(
                      formatRupees(item.lineTotal),
                      textAlign: TextAlign.end,
                      style: ShopTheme.tabular(
                        Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
