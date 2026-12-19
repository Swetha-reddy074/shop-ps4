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
import 'package:shopsaathi_client/src/protocol/protocol.dart' as _ivwby4k9;
import 'draft_commit_item.dart' as _i006nhlw;

/// Typed confirmation payload supplied when committing a DraftAction.
abstract class DraftCommitInput
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DraftCommitInput._({
    required this.draftId,
    required this.intentType,
    this.customerId,
    this.customerName,
    required this.paymentMode,
    this.paymentAmount,
    this.note,
    this.dueDate,
    required this.items,
  });

  factory DraftCommitInput({
    required int draftId,
    required String intentType,
    int? customerId,
    String? customerName,
    required String paymentMode,
    double? paymentAmount,
    String? note,
    DateTime? dueDate,
    required List<_i006nhlw.DraftCommitItem> items,
  }) = _DraftCommitInputImpl;

  factory DraftCommitInput.fromJson(Map<String, dynamic> jsonSerialization) {
    return DraftCommitInput(
      draftId: jsonSerialization['draftId'] as int,
      intentType: jsonSerialization['intentType'] as String,
      customerId: jsonSerialization['customerId'] as int?,
      customerName: jsonSerialization['customerName'] as String?,
      paymentMode: jsonSerialization['paymentMode'] as String,
      paymentAmount: (jsonSerialization['paymentAmount'] as num?)?.toDouble(),
      note: jsonSerialization['note'] as String?,
      dueDate: jsonSerialization['dueDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['dueDate']),
      items: _ivwby4k9.Protocol().deserialize<List<_i006nhlw.DraftCommitItem>>(
        jsonSerialization['items'],
      ),
    );
  }

  int draftId;

  String intentType;

  int? customerId;

  String? customerName;

  String paymentMode;

  double? paymentAmount;

  String? note;

  DateTime? dueDate;

  List<_i006nhlw.DraftCommitItem> items;

  /// Returns a shallow copy of this [DraftCommitInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DraftCommitInput copyWith({
    int? draftId,
    String? intentType,
    int? customerId,
    String? customerName,
    String? paymentMode,
    double? paymentAmount,
    String? note,
    DateTime? dueDate = const _isc.$UndefinedDateTime(),
    List<_i006nhlw.DraftCommitItem>? items,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DraftCommitInput',
      'draftId': draftId,
      'intentType': intentType,
      if (customerId != null) 'customerId': customerId,
      if (customerName != null) 'customerName': customerName,
      'paymentMode': paymentMode,
      if (paymentAmount != null) 'paymentAmount': paymentAmount,
      if (note != null) 'note': note,
      if (dueDate != null) 'dueDate': dueDate?.toJson(),
      'items': items.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DraftCommitInput',
      'draftId': draftId,
      'intentType': intentType,
      if (customerId != null) 'customerId': customerId,
      if (customerName != null) 'customerName': customerName,
      'paymentMode': paymentMode,
      if (paymentAmount != null) 'paymentAmount': paymentAmount,
      if (note != null) 'note': note,
      if (dueDate != null) 'dueDate': dueDate?.toJson(),
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DraftCommitInputImpl extends DraftCommitInput {
  _DraftCommitInputImpl({
    required int draftId,
    required String intentType,
    int? customerId,
    String? customerName,
    required String paymentMode,
    double? paymentAmount,
    String? note,
    DateTime? dueDate,
    required List<_i006nhlw.DraftCommitItem> items,
  }) : super._(
         draftId: draftId,
         intentType: intentType,
         customerId: customerId,
         customerName: customerName,
         paymentMode: paymentMode,
         paymentAmount: paymentAmount,
         note: note,
         dueDate: dueDate,
         items: items,
       );

  /// Returns a shallow copy of this [DraftCommitInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DraftCommitInput copyWith({
    int? draftId,
    String? intentType,
    Object? customerId = _Undefined,
    Object? customerName = _Undefined,
    String? paymentMode,
    Object? paymentAmount = _Undefined,
    Object? note = _Undefined,
    DateTime? dueDate = const _isc.$UndefinedDateTime(),
    List<_i006nhlw.DraftCommitItem>? items,
  }) {
    return DraftCommitInput(
      draftId: draftId ?? this.draftId,
      intentType: intentType ?? this.intentType,
      customerId: customerId is int? ? customerId : this.customerId,
      customerName: customerName is String? ? customerName : this.customerName,
      paymentMode: paymentMode ?? this.paymentMode,
      paymentAmount: paymentAmount is double?
          ? paymentAmount
          : this.paymentAmount,
      note: note is String? ? note : this.note,
      dueDate: dueDate is _isc.UndefinedSentinel ? this.dueDate : dueDate,
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
    );
  }
}
