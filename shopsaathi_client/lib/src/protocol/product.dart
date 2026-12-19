/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Represents an inventory product belonging to a shop.
abstract class Product
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Product._({
    this.id,
    required this.shopId,
    required this.name,
    required this.unit,
    required this.price,
    required this.stockQty,
    required this.lowStockThreshold,
    required this.aliasesCsv,
    required this.updatedAt,
  });

  factory Product({
    int? id,
    required int shopId,
    required String name,
    required String unit,
    required double price,
    required double stockQty,
    required double lowStockThreshold,
    required String aliasesCsv,
    required DateTime updatedAt,
  }) = _ProductImpl;

  factory Product.fromJson(Map<String, dynamic> jsonSerialization) {
    return Product(
      id: jsonSerialization['id'] as int?,
      shopId: jsonSerialization['shopId'] as int,
      name: jsonSerialization['name'] as String,
      unit: jsonSerialization['unit'] as String,
      price: (jsonSerialization['price'] as num).toDouble(),
      stockQty: (jsonSerialization['stockQty'] as num).toDouble(),
      lowStockThreshold: (jsonSerialization['lowStockThreshold'] as num)
          .toDouble(),
      aliasesCsv: jsonSerialization['aliasesCsv'] as String,
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int shopId;

  String name;

  String unit;

  double price;

  double stockQty;

  double lowStockThreshold;

  String aliasesCsv;

  DateTime updatedAt;

  /// Returns a shallow copy of this [Product]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Product copyWith({
    int? id,
    int? shopId,
    String? name,
    String? unit,
    double? price,
    double? stockQty,
    double? lowStockThreshold,
    String? aliasesCsv,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Product',
      if (id != null) 'id': id,
      'shopId': shopId,
      'name': name,
      'unit': unit,
      'price': price,
      'stockQty': stockQty,
      'lowStockThreshold': lowStockThreshold,
      'aliasesCsv': aliasesCsv,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Product',
      if (id != null) 'id': id,
      'shopId': shopId,
      'name': name,
      'unit': unit,
      'price': price,
      'stockQty': stockQty,
      'lowStockThreshold': lowStockThreshold,
      'aliasesCsv': aliasesCsv,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProductImpl extends Product {
  _ProductImpl({
    int? id,
    required int shopId,
    required String name,
    required String unit,
    required double price,
    required double stockQty,
    required double lowStockThreshold,
    required String aliasesCsv,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         shopId: shopId,
         name: name,
         unit: unit,
         price: price,
         stockQty: stockQty,
         lowStockThreshold: lowStockThreshold,
         aliasesCsv: aliasesCsv,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Product]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Product copyWith({
    Object? id = _Undefined,
    int? shopId,
    String? name,
    String? unit,
    double? price,
    double? stockQty,
    double? lowStockThreshold,
    String? aliasesCsv,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id is int? ? id : this.id,
      shopId: shopId ?? this.shopId,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      stockQty: stockQty ?? this.stockQty,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      aliasesCsv: aliasesCsv ?? this.aliasesCsv,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
