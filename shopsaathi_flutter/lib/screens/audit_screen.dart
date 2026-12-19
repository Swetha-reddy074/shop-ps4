// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';

import '../services/shop_api.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/status_widgets.dart';
import '../models/draft_view_model.dart';
import '../providers/shop_providers.dart';

class AuditScreen extends ConsumerStatefulWidget {
  const AuditScreen({super.key});

  @override
  ConsumerState<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends ConsumerState<AuditScreen> {
  final Set<int> _undoingIds = {};

  bool _canUndo(ActivityLog log) {
    if (log.isReverted || log.id == null) return false;
    return log.actionType == 'draft_confirmed' ||
        log.actionType == 'stock_adjust' ||
        log.actionType == 'payment' ||
        log.actionType == 'order_status' ||
        log.actionType == 'order_cancel';
  }

  Future<void> _confirmUndo(ActivityLog log) async {
    final id = log.id;
    if (id == null || _undoingIds.contains(id)) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Undo this action?'),
        content: Text(
          'ShopSaathi will restore the exact previous stock, order status, and customer khata balance for:\n\n"${log.summary}"',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: ShopColors.terracotta,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.undo_rounded, size: 18),
            label: const Text('Undo Now'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _undoingIds.add(id));
    try {
      await ShopApi.undoActivity(id);
      invalidateShopData(ref);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reverted: ${log.summary}'),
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
      if (mounted) setState(() => _undoingIds.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(activityLogsProvider);
    final theme = Theme.of(context);

    return RefreshIndicator(
      color: ShopColors.primary,
      onRefresh: () async {
        ref.invalidate(activityLogsProvider);
        await ref.read(activityLogsProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          ResponsivePageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionCard(
                  color: ShopColors.primarySoft,
                  borderColor: ShopColors.primary.withValues(alpha: 0.2),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        color: ShopColors.primary,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Every confirmed order, stock edit, and payment is logged here with before → after snapshots for safe 1-tap Undo.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: ShopColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                logsAsync.when(
                  loading: () => const LoadingShimmerList(
                    itemCount: 4,
                    height: 112,
                  ),
                  error: (err, _) => ErrorStateView(
                    error: err,
                    onRetry: () => ref.invalidate(activityLogsProvider),
                  ),
                  data: (logs) {
                    if (logs.isEmpty) {
                      return const EmptyStateView(
                        icon: Icons.history_rounded,
                        title: 'No activity recorded yet',
                        message:
                            'Confirmed drafts, stock adjustments, and customer payments will appear in this audit timeline.',
                      );
                    }

                    return Column(
                      children: logs.map((log) {
                        final canUndo = _canUndo(log);
                        final busy = _undoingIds.contains(log.id);
                        final diffText = _formatDiffSummary(
                          log.beforeJson,
                          log.afterJson,
                        );
                        final (icon, iconColor, bgColor) = _iconForAction(
                          log.actionType,
                        );

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SectionCard(
                            borderColor: log.isReverted
                                ? ShopColors.border
                                : ShopColors.border,
                            color: log.isReverted
                                ? ShopColors.surfaceMuted.withValues(alpha: 0.6)
                                : ShopColors.surface,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(9),
                                      decoration: BoxDecoration(
                                        color: bgColor,
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: Icon(
                                        icon,
                                        size: 19,
                                        color: iconColor,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            log.summary,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                                  decoration: log.isReverted
                                                      ? TextDecoration
                                                            .lineThrough
                                                      : null,
                                                  color: log.isReverted
                                                      ? ShopColors.inkMuted
                                                      : ShopColors.ink,
                                                ),
                                          ),
                                          const SizedBox(height: 3),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 4,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Text(
                                                formatDateTime(log.createdAt),
                                                style: theme
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(fontSize: 11.5),
                                              ),
                                              if (log.isReverted)
                                                StatusBadge.neutral('Reverted'),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (canUndo)
                                      OutlinedButton.icon(
                                        onPressed: busy
                                            ? null
                                            : () => _confirmUndo(log),
                                        icon: busy
                                            ? const SizedBox(
                                                width: 14,
                                                height: 14,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                              )
                                            : const Icon(
                                                Icons.undo_rounded,
                                                size: 16,
                                              ),
                                        label: const Text('Undo'),
                                      ),
                                  ],
                                ),
                                if (log.sourceSnippet != null &&
                                    log.sourceSnippet!.trim().isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ShopColors.surfaceMuted,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '"${log.sourceSnippet}"',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                  ),
                                ],
                                if (diffText != null) ...[
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: diffText
                                        .map(
                                          (pill) => Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: ShopColors.primarySoft,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              pill,
                                              style: ShopTheme.tabular(
                                                const TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: ShopColors.primaryDark,
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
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

  (IconData, Color, Color) _iconForAction(String actionType) {
    return switch (actionType) {
      'draft_confirmed' => (
        Icons.check_circle_outline_rounded,
        ShopColors.forest,
        ShopColors.forestSoft,
      ),
      'stock_adjust' => (
        Icons.inventory_2_outlined,
        ShopColors.amber,
        ShopColors.amberSoft,
      ),
      'payment' => (
        Icons.payments_outlined,
        ShopColors.primary,
        ShopColors.primarySoft,
      ),
      'order_status' => (
        Icons.local_shipping_outlined,
        ShopColors.info,
        ShopColors.infoSoft,
      ),
      'order_cancel' => (
        Icons.cancel_outlined,
        ShopColors.terracotta,
        ShopColors.terracottaSoft,
      ),
      'opening_balance' => (
        Icons.account_balance_wallet_outlined,
        ShopColors.primary,
        ShopColors.primarySoft,
      ),
      'undo' => (
        Icons.undo_rounded,
        ShopColors.terracotta,
        ShopColors.terracottaSoft,
      ),
      _ => (
        Icons.history_rounded,
        ShopColors.inkSecondary,
        ShopColors.surfaceMuted,
      ),
    };
  }

  List<String>? _formatDiffSummary(String beforeJson, String afterJson) {
    final before = tryParseJsonMap(beforeJson);
    final after = tryParseJsonMap(afterJson);
    final pills = <String>[];

    if (before.containsKey('stockQty') && after.containsKey('stockQty')) {
      final b = (before['stockQty'] as num?)?.toDouble();
      final a = (after['stockQty'] as num?)?.toDouble();
      if (b != null && a != null) {
        pills.add('Stock: ${formatQty(b)} → ${formatQty(a)}');
      }
    }
    if (before.containsKey('balanceDue') && after.containsKey('balanceDue')) {
      final b = (before['balanceDue'] as num?)?.toDouble();
      final a = (after['balanceDue'] as num?)?.toDouble();
      if (b != null && a != null) {
        pills.add('Balance: ${formatRupees(b)} → ${formatRupees(a)}');
      }
    }
    if (before.containsKey('status') && after.containsKey('status')) {
      pills.add('${before['status']} → ${after['status']}');
    }
    if (after.containsKey('orderId') && after['orderId'] != null) {
      pills.add('Order #${after['orderId']}');
    }
    if (after.containsKey('totalAmount') && after['totalAmount'] is num) {
      pills.add(
        'Total ${formatRupees((after['totalAmount'] as num).toDouble())}',
      );
    }
    final itemsList = after['items'] ?? before['items'];
    final productsList = after['products'] ?? before['products'];
    final stockEntries = itemsList is List && itemsList.isNotEmpty
        ? itemsList
        : (productsList is List && productsList.isNotEmpty
              ? productsList
              : null);
    if (stockEntries != null) {
      final count = stockEntries.length;
      pills.add('$count item${count == 1 ? '' : 's'} stock updated');
    }

    return pills.isEmpty ? null : pills;
  }
}
