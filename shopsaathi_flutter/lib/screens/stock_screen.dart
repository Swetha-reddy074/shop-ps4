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

class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({super.key});

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends ConsumerState<StockScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<int> _busyIds = {};

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _adjustStock(Product product, double delta) async {
    final id = product.id;
    if (id == null || _busyIds.contains(id)) return;
    setState(() => _busyIds.add(id));
    try {
      await client.catalog.adjustStock(
        id,
        delta,
        note: delta > 0 ? 'Quick add from Stock' : 'Quick minus from Stock',
      );
      ref.invalidate(productsProvider);
      ref.invalidate(allProductsProvider);
      ref.invalidate(pulseSummaryProvider);
      ref.invalidate(activityLogsProvider);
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
      if (mounted) setState(() => _busyIds.remove(id));
    }
  }

  Future<void> _openProductSheet({Product? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final unitCtrl = TextEditingController(text: existing?.unit ?? 'kg');
    final priceCtrl = TextEditingController(
      text: existing != null ? formatQty(existing.price) : '',
    );
    final stockCtrl = TextEditingController(
      text: existing != null ? formatQty(existing.stockQty) : '0',
    );
    final lowCtrl = TextEditingController(
      text: existing != null ? formatQty(existing.lowStockThreshold) : '5',
    );
    final aliasesCtrl = TextEditingController(text: existing?.aliasesCsv ?? '');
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
                  existing == null ? 'Add Product' : 'Edit Product',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Product Name',
                    hintText: 'Aashirvaad Atta 5kg',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Price (₹)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: unitCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Unit',
                          hintText: 'kg, L, pack',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: stockCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Stock Qty',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: lowCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Low Stock Alert',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: aliasesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Hinglish / Local Aliases (comma separated)',
                    hintText: 'atta, gehu, aashirvaad',
                    helperText:
                        'Helps voice & WhatsApp capture recognize your shop slang.',
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final name = nameCtrl.text.trim();
                          final price = double.tryParse(priceCtrl.text.trim());
                          final stock =
                              double.tryParse(stockCtrl.text.trim()) ?? 0;
                          final low =
                              double.tryParse(lowCtrl.text.trim()) ?? 5;
                          if (name.isEmpty || price == null || price < 0) {
                            ScaffoldMessenger.of(sheetCtx).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Enter a valid product name and price.',
                                ),
                                backgroundColor: ShopColors.terracotta,
                              ),
                            );
                            return;
                          }
                          setModalState(() => saving = true);
                          try {
                            final product = Product(
                              id: existing?.id,
                              shopId: existing?.shopId ?? 0,
                              name: name,
                              unit: unitCtrl.text.trim().isEmpty
                                  ? 'pcs'
                                  : unitCtrl.text.trim(),
                              price: price,
                              stockQty: stock < 0 ? 0 : stock,
                              lowStockThreshold: low < 0 ? 0 : low,
                              aliasesCsv: aliasesCtrl.text.trim(),
                              updatedAt: DateTime.now().toUtc(),
                            );
                            await client.catalog.upsertProduct(product);
                            ref.invalidate(productsProvider);
                            ref.invalidate(allProductsProvider);
                            ref.invalidate(pulseSummaryProvider);
                            if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    existing == null
                                        ? 'Added $name.'
                                        : 'Updated $name.',
                                  ),
                                  backgroundColor: ShopColors.primary,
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
                      : Text(existing == null ? 'Add Product' : 'Save Changes'),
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
    final filter = ref.watch(productFilterProvider);
    final productsAsync = ref.watch(productsProvider);
    final theme = Theme.of(context);

    return RefreshIndicator(
      color: ShopColors.primary,
      onRefresh: () async {
        ref.invalidate(productsProvider);
        ref.invalidate(allProductsProvider);
        await ref.read(productsProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          ResponsivePageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Search & Add row
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => ref
                              .read(productFilterProvider.notifier)
                              .setQuery(v),
                          decoration: InputDecoration(
                            hintText: 'Search product or alias (e.g. atta)...',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: filter.query.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      ref
                                          .read(productFilterProvider.notifier)
                                          .setQuery('');
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: () => _openProductSheet(),
                        icon: const Icon(Icons.add_rounded, size: 19),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                ),

                // Low stock toggle
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilterChip(
                    selected: filter.lowStockOnly,
                    avatar: Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: filter.lowStockOnly
                          ? const Color(0xFFB45309)
                          : ShopColors.inkSecondary,
                    ),
                    selectedColor: ShopColors.amberSoft,
                    label: const Text('Low Stock Only'),
                    onSelected: (v) => ref
                        .read(productFilterProvider.notifier)
                        .toggleLowStock(v),
                  ),
                ),
                const SizedBox(height: 12),

                productsAsync.when(
                  loading: () => const LoadingShimmerList(
                    itemCount: 5,
                    height: 112,
                  ),
                  error: (err, _) => ErrorStateView(
                    error: err,
                    onRetry: () => ref.invalidate(productsProvider),
                  ),
                  data: (products) {
                    if (products.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.inventory_2_outlined,
                        title: filter.lowStockOnly
                            ? 'No low-stock items'
                            : 'No products found',
                        message: filter.lowStockOnly
                            ? 'All items are currently above their low-stock threshold.'
                            : 'Add products with Hinglish aliases so voice and WhatsApp orders match accurately.',
                        actionLabel: filter.lowStockOnly
                            ? 'Show All Products'
                            : 'Add First Product',
                        onAction: () {
                          if (filter.lowStockOnly) {
                            ref
                                .read(productFilterProvider.notifier)
                                .toggleLowStock(false);
                          } else {
                            _openProductSheet();
                          }
                        },
                      );
                    }

                    return Column(
                      children: products.map((product) {
                        final isLow =
                            product.stockQty <= product.lowStockThreshold;
                        final targetMax = (product.lowStockThreshold * 3).clamp(
                          10.0,
                          double.infinity,
                        );
                        final level = (product.stockQty / targetMax).clamp(
                          0.04,
                          1.0,
                        );
                        final aliases = product.aliasesCsv
                            .split(',')
                            .map((s) => s.trim())
                            .where((s) => s.isNotEmpty)
                            .toList();
                        final busy = _busyIds.contains(product.id);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SectionCard(
                            borderColor: isLow
                                ? const Color(0xFFFCD34D)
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
                                                  product.name,
                                                  style: theme
                                                      .textTheme
                                                      .titleMedium
                                                      ?.copyWith(fontSize: 15.5),
                                                ),
                                              ),
                                              if (isLow) ...[
                                                const SizedBox(width: 6),
                                                StatusBadge.warning('Low'),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${formatRupees(product.price)} / ${product.unit}',
                                            style: ShopTheme.tabular(
                                              theme.textTheme.bodySmall,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Edit product & aliases',
                                      onPressed: () =>
                                          _openProductSheet(existing: product),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 20,
                                        color: ShopColors.inkSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                // Stock level meter
                                Row(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: level,
                                          minHeight: 7,
                                          backgroundColor:
                                              ShopColors.surfaceMuted,
                                          color: isLow
                                              ? ShopColors.amber
                                              : ShopColors.forest,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      '${formatQty(product.stockQty)} ${product.unit}',
                                      style: ShopTheme.tabular(
                                        theme.textTheme.titleSmall?.copyWith(
                                          color: isLow
                                              ? const Color(0xFFB45309)
                                              : ShopColors.ink,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                if (aliases.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: aliases
                                        .take(5)
                                        .map(
                                          (a) => Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: ShopColors.surfaceMuted,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              a,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: ShopColors.inkSecondary,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],

                                const SizedBox(height: 12),
                                // >=48px touch target quick adjust buttons
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed:
                                            busy || product.stockQty <= 0
                                            ? null
                                            : () => _adjustStock(product, -1),
                                        child: const Text('−1'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: busy
                                            ? null
                                            : () => _adjustStock(product, 1),
                                        child: const Text('+1'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: busy
                                            ? null
                                            : () => _adjustStock(product, 10),
                                        child: const Text('+10'),
                                      ),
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
