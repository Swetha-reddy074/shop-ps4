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

/// Verified parsed line item produced by extractor and guardrail verifier.
abstract class ParsedDraftItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ParsedDraftItem._({
    required this.rawName,
    required this.quantity,
    required this.unit,
    this.matchedProductId,
    this.matchedProductName,
    this.unitPrice,
    required this.matchScore,
    required this.matchStatus,
    this.warning,
    this.stockQty,
  });

  factory ParsedDraftItem({
    required String rawName,
    required double quantity,
    required String unit,
    int? matchedProductId,
    String? matchedProductName,
    double? unitPrice,
    required double matchScore,
    required String matchStatus,
    String? warning,
    double? stockQty,
  }) = _ParsedDraftItemImpl;

  factory ParsedDraftItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return ParsedDraftItem(
      rawName: jsonSerialization['rawName'] as String,
      quantity: (jsonSerialization['quantity'] as num).toDouble(),
      unit: jsonSerialization['unit'] as String,
      matchedProductId: jsonSerialization['matchedProductId'] as int?,
      matchedProductName: jsonSerialization['matchedProductName'] as String?,
      unitPrice: (jsonSerialization['unitPrice'] as num?)?.toDouble(),
      matchScore: (jsonSerialization['matchScore'] as num).toDouble(),
      matchStatus: jsonSerialization['matchStatus'] as String,
      warning: jsonSerialization['warning'] as String?,
      stockQty: (jsonSerialization['stockQty'] as num?)?.toDouble(),
    );
  }

  String rawName;

  double quantity;

  String unit;

  int? matchedProductId;

  String? matchedProductName;

  double? unitPrice;

  double matchScore;

  String matchStatus;

  String? warning;

  double? stockQty;

  /// Returns a shallow copy of this [ParsedDraftItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ParsedDraftItem copyWith({
    String? rawName,
    double? quantity,
    String? unit,
    int? matchedProductId,
    String? matchedProductName,
    double? unitPrice,
    double? matchScore,
    String? matchStatus,
    String? warning,
    double? stockQty,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ParsedDraftItem',
      'rawName': rawName,
      'quantity': quantity,
      'unit': unit,
      if (matchedProductId != null) 'matchedProductId': matchedProductId,
      if (matchedProductName != null) 'matchedProductName': matchedProductName,
      if (unitPrice != null) 'unitPrice': unitPrice,
      'matchScore': matchScore,
      'matchStatus': matchStatus,
      if (warning != null) 'warning': warning,
      if (stockQty != null) 'stockQty': stockQty,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ParsedDraftItem',
      'rawName': rawName,
      'quantity': quantity,
      'unit': unit,
      if (matchedProductId != null) 'matchedProductId': matchedProductId,
      if (matchedProductName != null) 'matchedProductName': matchedProductName,
      if (unitPrice != null) 'unitPrice': unitPrice,
      'matchScore': matchScore,
      'matchStatus': matchStatus,
      if (warning != null) 'warning': warning,
      if (stockQty != null) 'stockQty': stockQty,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ParsedDraftItemImpl extends ParsedDraftItem {
  _ParsedDraftItemImpl({
    required String rawName,
    required double quantity,
    required String unit,
    int? matchedProductId,
    String? matchedProductName,
    double? unitPrice,
    required double matchScore,
    required String matchStatus,
    String? warning,
    double? stockQty,
  }) : super._(
         rawName: rawName,
         quantity: quantity,
         unit: unit,
         matchedProductId: matchedProductId,
         matchedProductName: matchedProductName,
         unitPrice: unitPrice,
         matchScore: matchScore,
         matchStatus: matchStatus,
         warning: warning,
         stockQty: stockQty,
       );

  /// Returns a shallow copy of this [ParsedDraftItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ParsedDraftItem copyWith({
    String? rawName,
    double? quantity,
    String? unit,
    Object? matchedProductId = _Undefined,
    Object? matchedProductName = _Undefined,
    Object? unitPrice = _Undefined,
    double? matchScore,
    String? matchStatus,
    Object? warning = _Undefined,
    Object? stockQty = _Undefined,
  }) {
    return ParsedDraftItem(
      rawName: rawName ?? this.rawName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      matchedProductId: matchedProductId is int?
          ? matchedProductId
          : this.matchedProductId,
      matchedProductName: matchedProductName is String?
          ? matchedProductName
          : this.matchedProductName,
      unitPrice: unitPrice is double? ? unitPrice : this.unitPrice,
      matchScore: matchScore ?? this.matchScore,
      matchStatus: matchStatus ?? this.matchStatus,
      warning: warning is String? ? warning : this.warning,
      stockQty: stockQty is double? ? stockQty : this.stockQty,
    );
  }
}
