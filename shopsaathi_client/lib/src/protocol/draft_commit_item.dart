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

/// Typed line item edit supplied when confirming a DraftAction.
abstract class DraftCommitItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DraftCommitItem._({
    required this.productId,
    this.productName,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
  });

  factory DraftCommitItem({
    required int productId,
    String? productName,
    required double quantity,
    required String unit,
    required double unitPrice,
  }) = _DraftCommitItemImpl;

  factory DraftCommitItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return DraftCommitItem(
      productId: jsonSerialization['productId'] as int,
      productName: jsonSerialization['productName'] as String?,
      quantity: (jsonSerialization['quantity'] as num).toDouble(),
      unit: jsonSerialization['unit'] as String,
      unitPrice: (jsonSerialization['unitPrice'] as num).toDouble(),
    );
  }

  int productId;

  String? productName;

  double quantity;

  String unit;

  double unitPrice;

  /// Returns a shallow copy of this [DraftCommitItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DraftCommitItem copyWith({
    int? productId,
    String? productName,
    double? quantity,
    String? unit,
    double? unitPrice,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DraftCommitItem',
      'productId': productId,
      if (productName != null) 'productName': productName,
      'quantity': quantity,
      'unit': unit,
      'unitPrice': unitPrice,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DraftCommitItem',
      'productId': productId,
      if (productName != null) 'productName': productName,
      'quantity': quantity,
      'unit': unit,
      'unitPrice': unitPrice,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DraftCommitItemImpl extends DraftCommitItem {
  _DraftCommitItemImpl({
    required int productId,
    String? productName,
    required double quantity,
    required String unit,
    required double unitPrice,
  }) : super._(
         productId: productId,
         productName: productName,
         quantity: quantity,
         unit: unit,
         unitPrice: unitPrice,
       );

  /// Returns a shallow copy of this [DraftCommitItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DraftCommitItem copyWith({
    int? productId,
    Object? productName = _Undefined,
    double? quantity,
    String? unit,
    double? unitPrice,
  }) {
    return DraftCommitItem(
      productId: productId ?? this.productId,
      productName: productName is String? ? productName : this.productName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }
}
