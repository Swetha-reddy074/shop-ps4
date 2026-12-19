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

/// Confirmed customer order.
abstract class ShopOrder
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ShopOrder._({
    this.id,
    required this.shopId,
    this.customerId,
    required this.customerName,
    this.draftActionId,
    required this.status,
    required this.paymentMode,
    required this.totalAmount,
    this.note,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ShopOrder({
    int? id,
    required int shopId,
    int? customerId,
    required String customerName,
    int? draftActionId,
    required String status,
    required String paymentMode,
    required double totalAmount,
    String? note,
    DateTime? dueDate,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ShopOrderImpl;

  factory ShopOrder.fromJson(Map<String, dynamic> jsonSerialization) {
    return ShopOrder(
      id: jsonSerialization['id'] as int?,
      shopId: jsonSerialization['shopId'] as int,
      customerId: jsonSerialization['customerId'] as int?,
      customerName: jsonSerialization['customerName'] as String,
      draftActionId: jsonSerialization['draftActionId'] as int?,
      status: jsonSerialization['status'] as String,
      paymentMode: jsonSerialization['paymentMode'] as String,
      totalAmount: (jsonSerialization['totalAmount'] as num).toDouble(),
      note: jsonSerialization['note'] as String?,
      dueDate: jsonSerialization['dueDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['dueDate']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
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

  int? customerId;

  String customerName;

  int? draftActionId;

  String status;

  String paymentMode;

  double totalAmount;

  String? note;

  DateTime? dueDate;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [ShopOrder]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ShopOrder copyWith({
    int? id,
    int? shopId,
    int? customerId,
    String? customerName,
    int? draftActionId,
    String? status,
    String? paymentMode,
    double? totalAmount,
    String? note,
    DateTime? dueDate = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ShopOrder',
      if (id != null) 'id': id,
      'shopId': shopId,
      if (customerId != null) 'customerId': customerId,
      'customerName': customerName,
      if (draftActionId != null) 'draftActionId': draftActionId,
      'status': status,
      'paymentMode': paymentMode,
      'totalAmount': totalAmount,
      if (note != null) 'note': note,
      if (dueDate != null) 'dueDate': dueDate?.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ShopOrder',
      if (id != null) 'id': id,
      'shopId': shopId,
      if (customerId != null) 'customerId': customerId,
      'customerName': customerName,
      if (draftActionId != null) 'draftActionId': draftActionId,
      'status': status,
      'paymentMode': paymentMode,
      'totalAmount': totalAmount,
      if (note != null) 'note': note,
      if (dueDate != null) 'dueDate': dueDate?.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ShopOrderImpl extends ShopOrder {
  _ShopOrderImpl({
    int? id,
    required int shopId,
    int? customerId,
    required String customerName,
    int? draftActionId,
    required String status,
    required String paymentMode,
    required double totalAmount,
    String? note,
    DateTime? dueDate,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         shopId: shopId,
         customerId: customerId,
         customerName: customerName,
         draftActionId: draftActionId,
         status: status,
         paymentMode: paymentMode,
         totalAmount: totalAmount,
         note: note,
         dueDate: dueDate,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [ShopOrder]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ShopOrder copyWith({
    Object? id = _Undefined,
    int? shopId,
    Object? customerId = _Undefined,
    String? customerName,
    Object? draftActionId = _Undefined,
    String? status,
    String? paymentMode,
    double? totalAmount,
    Object? note = _Undefined,
    DateTime? dueDate = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ShopOrder(
      id: id is int? ? id : this.id,
      shopId: shopId ?? this.shopId,
      customerId: customerId is int? ? customerId : this.customerId,
      customerName: customerName ?? this.customerName,
      draftActionId: draftActionId is int? ? draftActionId : this.draftActionId,
      status: status ?? this.status,
      paymentMode: paymentMode ?? this.paymentMode,
      totalAmount: totalAmount ?? this.totalAmount,
      note: note is String? ? note : this.note,
      dueDate: dueDate is _isc.UndefinedSentinel ? this.dueDate : dueDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
