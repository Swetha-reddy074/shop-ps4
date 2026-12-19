// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';

import '../client.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/status_widgets.dart';
import '../providers/shop_providers.dart';
import '../providers/sync_provider.dart';
import '../services/shop_api.dart';
import 'audit_screen.dart';
import 'inbox_screen.dart';
import 'khata_screen.dart';
import 'orders_screen.dart';
import 'pulse_screen.dart';
import 'stock_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(syncStatusProvider.notifier).start();
      }
    });
  }

  @override
  void dispose() {
    // Riverpod disposes provider cleanly; we leave sync stop to sign-out.
    super.dispose();
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out of ShopSaathi?'),
        content: const Text('Your orders, stock, and khata stay safely synced on the server.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    ref.read(syncStatusProvider.notifier).stop();
    await client.auth.signOutDevice();
  }

  Future<void> _openShopSettings(Shop shop) async {
    final nameCtrl = TextEditingController(text: shop.name);
    final phoneCtrl = TextEditingController(text: shop.phone ?? '');
    final creditCtrl = TextEditingController(
      text: formatQty(shop.defaultCreditLimit),
    );
    var selectedLang = shop.defaultLanguage;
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
                  'Shop Settings',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Shop Name',
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Shop Phone (optional)',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: creditCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Default Customer Credit Limit (₹)',
                    prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _supportedLangCodes.contains(selectedLang)
                      ? selectedLang
                      : 'indic-auto',
                  decoration: const InputDecoration(
                    labelText: 'Default Voice Language',
                    prefixIcon: Icon(Icons.translate_rounded),
                  ),
                  items: _languageOptions
                      .map(
                        (opt) => DropdownMenuItem(
                          value: opt.$1,
                          child: Text(opt.$2),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setModalState(() => selectedLang = value);
                    }
                  },
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final name = nameCtrl.text.trim();
                          if (name.isEmpty) return;
                          final limit =
                              double.tryParse(creditCtrl.text.trim()) ??
                              shop.defaultCreditLimit;
                          setModalState(() => saving = true);
                          try {
                            await ShopApi.updateShop(
                              name,
                              selectedLang,
                              limit < 0 ? 0 : limit,
                              phoneCtrl.text.trim().isEmpty
                                  ? null
                                  : phoneCtrl.text.trim(),
                            );
                            ref.invalidate(currentShopProvider);
                            ref
                                .read(captureLanguageProvider.notifier)
                                .select(selectedLang);
                            if (sheetCtx.mounted) {
                              Navigator.of(sheetCtx).pop();
                            }
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                const SnackBar(
                                  content: Text('Shop settings updated.'),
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
                  child: saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Settings'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(selectedTabProvider);
    final syncState = ref.watch(syncStatusProvider);
    final shopAsync = ref.watch(currentShopProvider);
    final draftsCount = ref.watch(pendingDraftsProvider).value?.length ?? 0;
    final isWide = MediaQuery.sizeOf(context).width >= 768;

    final shopName = shopAsync.value?.name ?? 'ShopSaathi';

    final body = switch (tab) {
      ShopTab.pulse => const PulseScreen(),
      ShopTab.inbox => const InboxScreen(),
      ShopTab.orders => const OrdersScreen(),
      ShopTab.stock => const StockScreen(),
      ShopTab.khata => const KhataScreen(),
      ShopTab.audit => const AuditScreen(),
    };

    final title = switch (tab) {
      ShopTab.pulse => shopName,
      ShopTab.inbox => 'Take Order (WhatsApp / Voice)',
      ShopTab.orders => 'Orders',
      ShopTab.stock => 'Items & Stock',
      ShopTab.khata => 'Customer Udhaar',
      ShopTab.audit => 'History & Undo',
    };

    final appBar = AppBar(
      titleSpacing: isWide ? 20 : 16,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (tab != ShopTab.pulse)
            Text(
              shopName,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: ShopColors.inkMuted,
              ),
            ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: LiveSyncPill(
            isConnected: syncState.isConnected,
            pulseTick: syncState.pulseTick,
            lastSummary: syncState.lastEvent?.summary,
          ),
        ),
        if (!isWide)
          IconButton(
            tooltip: 'Activity Log & Undo',
            onPressed: () =>
                ref.read(selectedTabProvider.notifier).select(ShopTab.audit),
            icon: Icon(
              tab == ShopTab.audit
                  ? Icons.history_rounded
                  : Icons.history_outlined,
              color: tab == ShopTab.audit
                  ? ShopColors.primary
                  : ShopColors.inkSecondary,
            ),
          ),
        PopupMenuButton<String>(
          tooltip: 'Shop menu',
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (value) async {
            if (value == 'refresh') {
              invalidateShopData(ref);
              ref.invalidate(currentShopProvider);
            } else if (value == 'settings' && shopAsync.value != null) {
              await _openShopSettings(shopAsync.value!);
            } else if (value == 'audit') {
              ref.read(selectedTabProvider.notifier).select(ShopTab.audit);
            } else if (value == 'signout') {
              await _signOut();
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: 'refresh',
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.refresh_rounded),
                title: Text('Refresh all'),
              ),
            ),
            if (shopAsync.value != null)
              const PopupMenuItem(
                value: 'settings',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.store_outlined),
                  title: Text('Shop settings'),
                ),
              ),
            const PopupMenuItem(
              value: 'audit',
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.history_rounded),
                title: Text('Activity & Undo'),
              ),
            ),
            if (ShopApi.isLiveBackend) ...[
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'signout',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.logout_rounded,
                    color: ShopColors.terracotta,
                  ),
                  title: Text(
                    'Sign out',
                    style: TextStyle(color: ShopColors.terracotta),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(width: 4),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1),
      ),
    );

    if (isWide) {
      final railTabs = ShopTab.values;
      final selectedIndex = railTabs.indexOf(tab);
      return Scaffold(
        backgroundColor: ShopColors.canvas,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
              labelType: NavigationRailLabelType.all,
              minWidth: 78,
              onDestinationSelected: (idx) =>
                  ref.read(selectedTabProvider.notifier).select(railTabs[idx]),
              leading: Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 16),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: ShopColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: _DraftBadgeIcon(
                    icon: Icons.add_shopping_cart_outlined,
                    count: draftsCount,
                  ),
                  selectedIcon: _DraftBadgeIcon(
                    icon: Icons.add_shopping_cart_rounded,
                    count: draftsCount,
                  ),
                  label: const Text('Take Order'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long_rounded),
                  label: Text('Orders'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2_rounded),
                  label: Text('Items'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: Icon(Icons.account_balance_wallet_rounded),
                  label: Text('Udhaar'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.history_outlined),
                  selectedIcon: Icon(Icons.history_rounded),
                  label: Text('History'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Scaffold(
                backgroundColor: ShopColors.canvas,
                appBar: appBar,
                body: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: KeyedSubtree(
                    key: ValueKey(tab),
                    child: body,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    const mobileTabs = [
      ShopTab.pulse,
      ShopTab.inbox,
      ShopTab.orders,
      ShopTab.stock,
      ShopTab.khata,
    ];
    final mobileIndex = mobileTabs.indexOf(tab);

    return Scaffold(
      backgroundColor: ShopColors.canvas,
      appBar: appBar,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: KeyedSubtree(
          key: ValueKey(tab),
          child: body,
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: ShopColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: mobileIndex < 0 ? 0 : mobileIndex,
          onDestinationSelected: (idx) =>
              ref.read(selectedTabProvider.notifier).select(mobileTabs[idx]),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: _DraftBadgeIcon(
                icon: Icons.add_shopping_cart_outlined,
                count: draftsCount,
              ),
              selectedIcon: _DraftBadgeIcon(
                icon: Icons.add_shopping_cart_rounded,
                count: draftsCount,
              ),
              label: 'Order',
            ),
            const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Orders',
            ),
            const NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2_rounded),
              label: 'Items',
            ),
            const NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet_rounded),
              label: 'Udhaar',
            ),
          ],
        ),
      ),
    );
  }
}

class _DraftBadgeIcon extends StatelessWidget {
  const _DraftBadgeIcon({required this.icon, required this.count});

  final IconData icon;
  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return Icon(icon);
    return Badge(
      backgroundColor: ShopColors.amber,
      textColor: Colors.white,
      label: Text(count > 99 ? '99+' : '$count'),
      child: Icon(icon),
    );
  }
}

const List<(String, String)> _languageOptions = [
  ('indic-auto', 'Auto (Hinglish)'),
  ('hi-IN', 'Hindi'),
  ('en-IN', 'English'),
  ('ta-IN', 'Tamil'),
  ('te-IN', 'Telugu'),
  ('kn-IN', 'Kannada'),
  ('mr-IN', 'Marathi'),
];

const Set<String> _supportedLangCodes = {
  'indic-auto',
  'hi-IN',
  'en-IN',
  'ta-IN',
  'te-IN',
  'kn-IN',
  'mr-IN',
};
