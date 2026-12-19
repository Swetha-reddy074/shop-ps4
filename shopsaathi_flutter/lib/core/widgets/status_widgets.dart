// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Compact semantic badge pill (Paid, Udhaar, Low Stock, Needs Review, etc.).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
    this.icon,
    this.borderColor,
  });

  final String label;
  final Color color;
  final Color backgroundColor;
  final IconData? icon;
  final Color? borderColor;

  factory StatusBadge.success(String label, {IconData? icon}) => StatusBadge(
    label: label,
    color: ShopColors.forest,
    backgroundColor: ShopColors.forestSoft,
    icon: icon,
  );

  factory StatusBadge.warning(String label, {IconData? icon}) => StatusBadge(
    label: label,
    color: const Color(0xFFB45309),
    backgroundColor: ShopColors.amberSoft,
    borderColor: const Color(0xFFFCD34D),
    icon: icon,
  );

  factory StatusBadge.danger(String label, {IconData? icon}) => StatusBadge(
    label: label,
    color: ShopColors.terracotta,
    backgroundColor: ShopColors.terracottaSoft,
    borderColor: const Color(0xFFFDBA74),
    icon: icon,
  );

  factory StatusBadge.info(String label, {IconData? icon}) => StatusBadge(
    label: label,
    color: ShopColors.info,
    backgroundColor: ShopColors.infoSoft,
    icon: icon,
  );

  factory StatusBadge.brand(String label, {IconData? icon}) => StatusBadge(
    label: label,
    color: ShopColors.primary,
    backgroundColor: ShopColors.primarySoft,
    icon: icon,
  );

  factory StatusBadge.neutral(String label, {IconData? icon}) => StatusBadge(
    label: label,
    color: ShopColors.inkSecondary,
    backgroundColor: ShopColors.surfaceMuted,
    icon: icon,
  );

  factory StatusBadge.paymentMode(String mode) {
    return switch (mode.toLowerCase()) {
      'credit' || 'udhaar' => StatusBadge.danger(
        'Udhaar',
        icon: Icons.account_balance_wallet_outlined,
      ),
      'upi' => StatusBadge.info('UPI', icon: Icons.qr_code_2_rounded),
      _ => StatusBadge.success('Cash', icon: Icons.payments_outlined),
    };
  }

  factory StatusBadge.orderStatus(String status) {
    return switch (status.toLowerCase()) {
      'pending' => StatusBadge.warning('Pending', icon: Icons.schedule_rounded),
      'packing' => StatusBadge.info(
        'Packing',
        icon: Icons.inventory_2_outlined,
      ),
      'ready' => StatusBadge.brand(
        'Ready',
        icon: Icons.check_circle_outline_rounded,
      ),
      'completed' => StatusBadge.success(
        'Completed',
        icon: Icons.verified_outlined,
      ),
      'cancelled' => StatusBadge.neutral(
        'Cancelled',
        icon: Icons.cancel_outlined,
      ),
      _ => StatusBadge.neutral(orderStatusLabel(status)),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor ?? Colors.transparent),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle live-sync pill in the app bar that pulses when a Serverpod Stream
/// event arrives.
class LiveSyncPill extends StatefulWidget {
  const LiveSyncPill({
    super.key,
    required this.isConnected,
    required this.pulseTick,
    this.lastSummary,
  });

  final bool isConnected;
  final int pulseTick;
  final String? lastSummary;

  @override
  State<LiveSyncPill> createState() => _LiveSyncPillState();
}

class _LiveSyncPillState extends State<LiveSyncPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didUpdateWidget(covariant LiveSyncPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulseTick != oldWidget.pulseTick && widget.pulseTick > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dotColor = widget.isConnected
        ? ShopColors.forest
        : ShopColors.amber;
    final bgColor = widget.isConnected
        ? ShopColors.forestSoft
        : ShopColors.amberSoft;
    final label = widget.isConnected ? 'Live' : 'Syncing';

    return Tooltip(
      message: widget.lastSummary?.isNotEmpty == true
          ? 'Last sync: ${widget.lastSummary}'
          : (widget.isConnected
                ? 'Live multi-device sync connected'
                : 'Reconnecting live sync...'),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final pulse = 1.0 + (0.45 * (1.0 - _controller.value) * (_controller.isAnimating ? 1 : 0));
          final ringOpacity = (1.0 - _controller.value) * 0.55;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: dotColor.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 12,
                  height: 12,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_controller.isAnimating)
                        Transform.scale(
                          scale: 1.0 + (_controller.value * 1.1),
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: dotColor.withValues(alpha: ringOpacity),
                            ),
                          ),
                        ),
                      Transform.scale(
                        scale: pulse,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: dotColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: dotColor,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Crisp white elevated card with hairline border matching warm paper aesthetic.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.color,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: color ?? ShopColors.surface,
      borderRadius: BorderRadius.circular(ShopSpacing.radiusMd),
      border: Border.all(color: borderColor ?? ShopColors.border),
    );

    if (onTap == null) {
      return Container(
        decoration: decoration,
        padding: padding,
        child: child,
      );
    }

    return Material(
      color: color ?? ShopColors.surface,
      borderRadius: BorderRadius.circular(ShopSpacing.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ShopSpacing.radiusMd),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ShopSpacing.radiusMd),
            border: Border.all(color: borderColor ?? ShopColors.border),
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// Calm KPI tile with icon, tabular figure, and optional tap action.
class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.subtitle,
    this.accentColor = ShopColors.primary,
    this.onTap,
  });

  final String label;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: accentColor),
              ),
              const Spacer(),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: ShopColors.inkMuted,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ShopTheme.tabular(
              theme.textTheme.headlineSmall?.copyWith(
                fontSize: 22,
                color: ShopColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: ShopColors.inkSecondary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: ShopColors.inkMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Helpful empty state with icon, calm copy, and optional primary action.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ShopColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, size: 32, color: ShopColors.primary),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Actionable error state with human-friendly message and Retry button.
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ShopColors.terracottaSoft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.cloud_off_rounded,
                  size: 30,
                  color: ShopColors.terracotta,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Could not load data',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                humanizeError(error),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lightweight shimmer-like placeholder cards during initial load.
class LoadingShimmerList extends StatefulWidget {
  const LoadingShimmerList({super.key, this.itemCount = 4, this.height = 92});

  final int itemCount;
  final double height;

  @override
  State<LoadingShimmerList> createState() => _LoadingShimmerListState();
}

class _LoadingShimmerListState extends State<LoadingShimmerList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final color = Color.lerp(
          ShopColors.surfaceMuted,
          const Color(0xFFEBE5DA),
          _controller.value,
        );
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: widget.itemCount,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, _) => Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(ShopSpacing.radiusMd),
              border: Border.all(color: ShopColors.border),
            ),
          ),
        );
      },
    );
  }
}

/// Friendly explanation modal shown BEFORE the OS microphone prompt.
Future<bool> showMicPermissionDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: ShopColors.primarySoft,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.mic_rounded,
          color: ShopColors.primary,
          size: 28,
        ),
      ),
      title: const Text('Use Microphone for Voice Orders?'),
      content: const Text(
        'ShopSaathi listens only while you tap Record to turn Hinglish or regional voice notes into editable draft orders. Nothing is ever saved to orders or khata until you tap Confirm.',
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Not Now'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pop(true),
          icon: const Icon(Icons.mic_rounded, size: 18),
          label: const Text('Allow Microphone'),
        ),
      ],
    ),
  );
  return result == true;
}

/// Standardized scrollable centered container for comfortable desktop/web width.
class ResponsivePageBody extends StatelessWidget {
  const ResponsivePageBody({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 28),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ShopSpacing.maxContentWidth,
        ),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
