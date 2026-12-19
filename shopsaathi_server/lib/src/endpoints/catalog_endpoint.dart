import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/atomic_ops_service.dart';
import '../services/shop_auth_guard.dart';

/// Inventory catalog, aliases, and quick stock adjustment endpoint.
class CatalogEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Lists products for the caller's shop with optional search and low-stock
  /// filtering. Search matches both product name and Hinglish aliases.
  Future<List<Product>> listProducts(
    Session session, {
    String? query,
    bool lowStockOnly = false,
  }) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final all = await Product.db.find(
      session,
      where: (t) => t.shopId.equals(shop.id!),
      orderBy: (t) => t.name,
    );

    final trimmedQuery = query?.trim().toLowerCase() ?? '';
    return all.where((p) {
      if (lowStockOnly && p.stockQty > p.lowStockThreshold) {
        return false;
      }
      if (trimmedQuery.isNotEmpty) {
        final nameMatch = p.name.toLowerCase().contains(trimmedQuery);
        final aliasMatch = p.aliasesCsv.toLowerCase().contains(trimmedQuery);
        final unitMatch = p.unit.toLowerCase().contains(trimmedQuery);
        return nameMatch || aliasMatch || unitMatch;
      }
      return true;
    }).toList();
  }

  /// Creates or updates a [Product] strictly scoped to the caller's shop.
  Future<Product> upsertProduct(Session session, Product product) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final shopId = shop.id!;

    final cleanName = product.name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError('Product name cannot be empty.');
    }
    final cleanUnit = product.unit.trim().isNotEmpty ? product.unit.trim() : 'pack';
    if (product.price < 0) {
      throw ArgumentError('Product price cannot be negative.');
    }
    if (product.stockQty < 0) {
      throw ArgumentError('Stock quantity cannot be negative.');
    }
    if (product.lowStockThreshold < 0) {
      throw ArgumentError('Low-stock threshold cannot be negative.');
    }

    final normalizedAliases = product.aliasesCsv
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .join(',');
    final now = DateTime.now().toUtc();

    late final Product saved;
    if (product.id != null) {
      final existing = await Product.db.findById(session, product.id!);
      if (existing == null) {
        throw StateError('Product #${product.id} not found.');
      }
      ShopAuthGuard.assertSameShop(shop, existing.shopId, entity: 'product');

      existing.name = cleanName;
      existing.unit = cleanUnit;
      existing.price = AtomicOpsService.round2(product.price);
      existing.stockQty = AtomicOpsService.round2(product.stockQty);
      existing.lowStockThreshold =
          AtomicOpsService.round2(product.lowStockThreshold);
      existing.aliasesCsv = normalizedAliases;
      existing.updatedAt = now;
      saved = await Product.db.updateRow(session, existing);
    } else {
      saved = await Product.db.insertRow(
        session,
        Product(
          shopId: shopId,
          name: cleanName,
          unit: cleanUnit,
          price: AtomicOpsService.round2(product.price),
          stockQty: AtomicOpsService.round2(product.stockQty),
          lowStockThreshold: AtomicOpsService.round2(product.lowStockThreshold),
          aliasesCsv: normalizedAliases,
          updatedAt: now,
        ),
      );
    }

    await AtomicOpsService.broadcastEvent(
      session,
      shopId,
      'product_updated',
      'Saved product "${saved.name}"',
      entityId: saved.id,
    );
    return saved;
  }

  /// Atomically adjusts a product's stock by [deltaQty] and records a
  /// reversible `stock_adjust` [ActivityLog].
  Future<Product> adjustStock(
    Session session,
    int productId,
    double deltaQty, {
    String? note,
  }) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final actorId = ShopAuthGuard.requireUserId(session);
    final result = await AtomicOpsService.adjustProductStock(
      session,
      shopId: shop.id!,
      actorId: actorId,
      productId: productId,
      deltaQty: deltaQty,
      note: note,
    );
    return result.product;
  }

  /// Deletes a product belonging to the caller's shop.
  Future<bool> deleteProduct(Session session, int productId) async {
    final shop = await ShopAuthGuard.requireShop(session);
    final existing = await Product.db.findById(session, productId);
    if (existing == null) {
      return false;
    }
    ShopAuthGuard.assertSameShop(shop, existing.shopId, entity: 'product');

    await Product.db.deleteRow(session, existing);
    await AtomicOpsService.broadcastEvent(
      session,
      shop.id!,
      'product_deleted',
      'Deleted product "${existing.name}"',
      entityId: productId,
    );
    return true;
  }
}
