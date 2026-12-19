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

/// Represents a shop customer with optional udhaar credit tracking.
abstract class Customer
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Customer._({
    this.id,
    required this.shopId,
    required this.name,
    this.phone,
    required this.balanceDue,
    required this.creditLimit,
    required this.lastActivityAt,
  });

  factory Customer({
    int? id,
    required int shopId,
    required String name,
    String? phone,
    required double balanceDue,
    required double creditLimit,
    required DateTime lastActivityAt,
  }) = _CustomerImpl;

  factory Customer.fromJson(Map<String, dynamic> jsonSerialization) {
    return Customer(
      id: jsonSerialization['id'] as int?,
      shopId: jsonSerialization['shopId'] as int,
      name: jsonSerialization['name'] as String,
      phone: jsonSerialization['phone'] as String?,
      balanceDue: (jsonSerialization['balanceDue'] as num).toDouble(),
      creditLimit: (jsonSerialization['creditLimit'] as num).toDouble(),
      lastActivityAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastActivityAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int shopId;

  String name;

  String? phone;

  double balanceDue;

  double creditLimit;

  DateTime lastActivityAt;

  /// Returns a shallow copy of this [Customer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Customer copyWith({
    int? id,
    int? shopId,
    String? name,
    String? phone,
    double? balanceDue,
    double? creditLimit,
    DateTime? lastActivityAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Customer',
      if (id != null) 'id': id,
      'shopId': shopId,
      'name': name,
      if (phone != null) 'phone': phone,
      'balanceDue': balanceDue,
      'creditLimit': creditLimit,
      'lastActivityAt': lastActivityAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Customer',
      if (id != null) 'id': id,
      'shopId': shopId,
      'name': name,
      if (phone != null) 'phone': phone,
      'balanceDue': balanceDue,
      'creditLimit': creditLimit,
      'lastActivityAt': lastActivityAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CustomerImpl extends Customer {
  _CustomerImpl({
    int? id,
    required int shopId,
    required String name,
    String? phone,
    required double balanceDue,
    required double creditLimit,
    required DateTime lastActivityAt,
  }) : super._(
         id: id,
         shopId: shopId,
         name: name,
         phone: phone,
         balanceDue: balanceDue,
         creditLimit: creditLimit,
         lastActivityAt: lastActivityAt,
       );

  /// Returns a shallow copy of this [Customer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Customer copyWith({
    Object? id = _Undefined,
    int? shopId,
    String? name,
    Object? phone = _Undefined,
    double? balanceDue,
    double? creditLimit,
    DateTime? lastActivityAt,
  }) {
    return Customer(
      id: id is int? ? id : this.id,
      shopId: shopId ?? this.shopId,
      name: name ?? this.name,
      phone: phone is String? ? phone : this.phone,
      balanceDue: balanceDue ?? this.balanceDue,
      creditLimit: creditLimit ?? this.creditLimit,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
    );
  }
}
