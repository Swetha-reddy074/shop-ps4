// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../core/utils/whatsapp_helpers.dart';
import '../providers/shop_providers.dart';
import '../services/shop_api.dart';

/// Opens the 1-tap Counter Quick Bill POS sheet so owners can bill a walk-in
/// customer in seconds, auto-update stock & udhaar, and share the receipt on WhatsApp.
Future<void> showQuickBillSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: ShopColors.canvas,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const SizedBox.expand(child: QuickBillSheet()),
  );
}

class QuickBillSheet extends ConsumerStatefulWidget {
  const QuickBillSheet({super.key});

  @override
  ConsumerState<QuickBillSheet> createState() => _QuickBillSheetState();
}

class _QuickBillSheetState extends ConsumerState<QuickBillSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Map<int, double> _cartQty = {};
  Customer? _selectedCustomer;
  bool _saving = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _increment(Product p) {
    final id = p.id;
    if (id == null) return;
    setState(() {
      _cartQty[id] = (_cartQty[id] ?? 0) + 1;
    });
  }

  void _decrement(Product p) {
    final id = p.id;
    if (id == null) return;
    setState(() {
      final current = _cartQty[id] ?? 0;
      if (current <= 1) {
        _cartQty.remove(id);
      } else {
        _cartQty[id] = current - 1;
      }
    });
  }

  double _computeTotal(List<Product> all) {
    var total = 0.0;
    for (final p in all) {
      final qty = _cartQty[p.id] ?? 0;
      if (qty > 0) total += qty * p.price;
    }
    return total;
  }

  Future<void> _checkout(
    String paymentMode,
    List<Product> allProducts,
    List<Customer> customers,
  ) async {
    final cart = <(Product, double)>[];
    for (final p in allProducts) {
      final q = _cartQty[p.id] ?? 0;
      if (q > 0) cart.add((p, q));
    }
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tap any item above to add it to the bill.'),
          backgroundColor: ShopColors.amber,
        ),
      );
      return;
    }

    if (paymentMode == 'credit' && _selectedCustomer == null) {
      final picked = await _pickCustomerDialog(customers);
      if (picked == null || !mounted) return;
      setState(() => _selectedCustomer = picked);
    }

    setState(() => _saving = true);
    try {
      final (order, items, log) = await ShopApi.createQuickSale(
        cart: cart,
        paymentMode: paymentMode,
        customer: _selectedCustomer,
      );
      invalidateShopData(ref);
      ref.invalidate(todayGallaProvider);
      if (!mounted) return;
      final shopName =
          ref.read(currentShopProvider).value?.name ?? 'Sharma General Store';
      final phone = _selectedCustomer?.phone;
      setState(() {
        _cartQty.clear();
        _selectedCustomer = null;
        _saving = false;
      });

      final receipt = formatOrderReceipt(
        shopName: shopName,
        order: order,
        items: items,
      );

      await showDialog<void>(
        context: context,
        builder: (dlgCtx) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: ShopColors.forest),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Bill Saved · ${formatRupees(order.totalAmount)}'),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${order.customerName} · ${paymentMode == 'credit' ? 'Added to Udhaar' : 'Paid ${paymentMode.toUpperCase()}'}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                'Stock updated automatically for ${items.length} item${items.length == 1 ? '' : 's'}.',
                style: const TextStyle(
                  color: ShopColors.inkSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(dlgCtx).pop();
                try {
                  await ShopApi.undoActivity(log.id!);
                  invalidateShopData(ref);
                  ref.invalidate(todayGallaProvider);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Bill undone & stock restored.'),
                      ),
                    );
                  }
                } catch (_) {}
              },
              child: const Text('Undo'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dlgCtx).pop(),
              child: const Text('Done'),
            ),
            FilledButton.icon(
              onPressed: () async {
                await shareOnWhatsApp(
                  dlgCtx,
                  message: receipt,
                  phone: phone,
                );
              },
              icon: const Icon(Icons.share_rounded, size: 18),
              label: const Text('Send Bill'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(humanizeError(e)),
            backgroundColor: ShopColors.terracotta,
          ),
        );
      }
    }
  }

  Future<Customer?> _pickCustomerDialog(List<Customer> customers) {
    return showModalBottomSheet<Customer>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Select Customer for Udhaar',
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            for (final c in customers)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: ShopColors.primarySoft,
                  child: Icon(Icons.person_outline, color: ShopColors.primary),
                ),
                title: Text(c.name),
                subtitle: Text(
                  c.balanceDue > 0
                      ? 'Current udhaar: ${formatRupees(c.balanceDue)}'
                      : 'No pending udhaar',
                ),
                onTap: () => Navigator.of(ctx).pop(c),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(allProductsProvider);
    final customers = ref.watch(customersProvider).value ?? const [];
    final query = _searchCtrl.text.trim().toLowerCase();

    return Column(
      children: [
        // Top header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
          child: Row(
            children: [
              const Icon(Icons.point_of_sale_rounded, color: ShopColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Quick Bill (Counter Sale)',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search item (atta, doodh, oil, salt...)',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: productsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(humanizeError(e))),
            data: (allProducts) {
              final filtered = allProducts.where((p) {
                if (query.isEmpty) return true;
                return p.name.toLowerCase().contains(query) ||
                    p.aliasesCsv.toLowerCase().contains(query);
              }).toList();

              final total = _computeTotal(allProducts);
              final itemCount =
                  _cartQty.values.fold<double>(0, (a, b) => a + b);

              return Column(
                children: [
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 230,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.32,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, idx) {
                        final p = filtered[idx];
                        final qty = _cartQty[p.id] ?? 0;
                        final isLow = p.stockQty <= p.lowStockThreshold;
                        final selected = qty > 0;

                        return InkWell(
                          onTap: () => _increment(p),
                          borderRadius: BorderRadius.circular(14),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? ShopColors.primarySoft
                                  : ShopColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? ShopColors.primary
                                    : ShopColors.border,
                                width: selected ? 1.8 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        p.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                    if (isLow)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: ShopColors.amber,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const Spacer(),
                                Row(
                                  children: [
                                    Text(
                                      formatRupees(p.price),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                        color: ShopColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        '${formatQty(p.stockQty)} ${p.unit}',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isLow
                                              ? ShopColors.amber
                                              : ShopColors.inkMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (selected) ...[
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      InkWell(
                                        onTap: () => _decrement(p),
                                        child: Container(
                                          width: 30,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                              color: ShopColors.primary,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.remove_rounded,
                                            size: 16,
                                            color: ShopColors.primary,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        formatQty(qty),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                          color: ShopColors.primary,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => _increment(p),
                                        child: Container(
                                          width: 30,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: ShopColors.primary,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: const Icon(
                                            Icons.add_rounded,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Bottom Checkout Strip
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    decoration: const BoxDecoration(
                      color: ShopColors.surface,
                      border: Border(top: BorderSide(color: ShopColors.border)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: customers.isEmpty
                                    ? null
                                    : () async {
                                        final picked =
                                            await _pickCustomerDialog(
                                          customers,
                                        );
                                        if (picked != null && mounted) {
                                          setState(
                                            () => _selectedCustomer = picked,
                                          );
                                        }
                                      },
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.person_outline_rounded,
                                        size: 18,
                                        color: ShopColors.inkSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          _selectedCustomer?.name ??
                                              'Walk-in Customer (tap to pick)',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              '${formatQty(itemCount)} items · ',
                              style: const TextStyle(
                                fontSize: 13,
                                color: ShopColors.inkSecondary,
                              ),
                            ),
                            Text(
                              formatRupees(total),
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: ShopColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: ShopColors.forest,
                                  minimumSize: const Size.fromHeight(48),
                                ),
                                onPressed: _saving
                                    ? null
                                    : () => _checkout(
                                          'cash',
                                          allProducts,
                                          customers,
                                        ),
                                child: const Text('Cash'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: ShopColors.primary,
                                  minimumSize: const Size.fromHeight(48),
                                ),
                                onPressed: _saving
                                    ? null
                                    : () => _checkout(
                                          'upi',
                                          allProducts,
                                          customers,
                                        ),
                                child: const Text('UPI'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: ShopColors.terracotta,
                                  minimumSize: const Size.fromHeight(48),
                                ),
                                onPressed: _saving
                                    ? null
                                    : () => _checkout(
                                          'credit',
                                          allProducts,
                                          customers,
                                        ),
                                child: const Text('Udhaar'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
