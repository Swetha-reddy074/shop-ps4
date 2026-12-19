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

/// Customer khata ledger entry (positive = owes more, negative = paid/reversed).
abstract class LedgerEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LedgerEntry._({
    this.id,
    required this.shopId,
    required this.customerId,
    this.orderId,
    required this.entryType,
    required this.amount,
    required this.note,
    required this.createdAt,
  });

  factory LedgerEntry({
    int? id,
    required int shopId,
    required int customerId,
    int? orderId,
    required String entryType,
    required double amount,
    required String note,
    required DateTime createdAt,
  }) = _LedgerEntryImpl;

  factory LedgerEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return LedgerEntry(
      id: jsonSerialization['id'] as int?,
      shopId: jsonSerialization['shopId'] as int,
      customerId: jsonSerialization['customerId'] as int,
      orderId: jsonSerialization['orderId'] as int?,
      entryType: jsonSerialization['entryType'] as String,
      amount: (jsonSerialization['amount'] as num).toDouble(),
      note: jsonSerialization['note'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int shopId;

  int customerId;

  int? orderId;

  String entryType;

  double amount;

  String note;

  DateTime createdAt;

  /// Returns a shallow copy of this [LedgerEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LedgerEntry copyWith({
    int? id,
    int? shopId,
    int? customerId,
    int? orderId,
    String? entryType,
    double? amount,
    String? note,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LedgerEntry',
      if (id != null) 'id': id,
      'shopId': shopId,
      'customerId': customerId,
      if (orderId != null) 'orderId': orderId,
      'entryType': entryType,
      'amount': amount,
      'note': note,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LedgerEntry',
      if (id != null) 'id': id,
      'shopId': shopId,
      'customerId': customerId,
      if (orderId != null) 'orderId': orderId,
      'entryType': entryType,
      'amount': amount,
      'note': note,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LedgerEntryImpl extends LedgerEntry {
  _LedgerEntryImpl({
    int? id,
    required int shopId,
    required int customerId,
    int? orderId,
    required String entryType,
    required double amount,
    required String note,
    required DateTime createdAt,
  }) : super._(
         id: id,
         shopId: shopId,
         customerId: customerId,
         orderId: orderId,
         entryType: entryType,
         amount: amount,
         note: note,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [LedgerEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LedgerEntry copyWith({
    Object? id = _Undefined,
    int? shopId,
    int? customerId,
    Object? orderId = _Undefined,
    String? entryType,
    double? amount,
    String? note,
    DateTime? createdAt,
  }) {
    return LedgerEntry(
      id: id is int? ? id : this.id,
      shopId: shopId ?? this.shopId,
      customerId: customerId ?? this.customerId,
      orderId: orderId is int? ? orderId : this.orderId,
      entryType: entryType ?? this.entryType,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
