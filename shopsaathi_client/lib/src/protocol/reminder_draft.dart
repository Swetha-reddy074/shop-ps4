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

/// Itemized relationship-safe WhatsApp reminder draft.
abstract class ReminderDraft
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ReminderDraft._({
    required this.customerId,
    required this.customerName,
    this.phone,
    required this.balanceDue,
    required this.tone,
    required this.language,
    required this.message,
    this.whatsappUrl,
  });

  factory ReminderDraft({
    required int customerId,
    required String customerName,
    String? phone,
    required double balanceDue,
    required String tone,
    required String language,
    required String message,
    String? whatsappUrl,
  }) = _ReminderDraftImpl;

  factory ReminderDraft.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReminderDraft(
      customerId: jsonSerialization['customerId'] as int,
      customerName: jsonSerialization['customerName'] as String,
      phone: jsonSerialization['phone'] as String?,
      balanceDue: (jsonSerialization['balanceDue'] as num).toDouble(),
      tone: jsonSerialization['tone'] as String,
      language: jsonSerialization['language'] as String,
      message: jsonSerialization['message'] as String,
      whatsappUrl: jsonSerialization['whatsappUrl'] as String?,
    );
  }

  int customerId;

  String customerName;

  String? phone;

  double balanceDue;

  String tone;

  String language;

  String message;

  String? whatsappUrl;

  /// Returns a shallow copy of this [ReminderDraft]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ReminderDraft copyWith({
    int? customerId,
    String? customerName,
    String? phone,
    double? balanceDue,
    String? tone,
    String? language,
    String? message,
    String? whatsappUrl,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReminderDraft',
      'customerId': customerId,
      'customerName': customerName,
      if (phone != null) 'phone': phone,
      'balanceDue': balanceDue,
      'tone': tone,
      'language': language,
      'message': message,
      if (whatsappUrl != null) 'whatsappUrl': whatsappUrl,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReminderDraft',
      'customerId': customerId,
      'customerName': customerName,
      if (phone != null) 'phone': phone,
      'balanceDue': balanceDue,
      'tone': tone,
      'language': language,
      'message': message,
      if (whatsappUrl != null) 'whatsappUrl': whatsappUrl,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReminderDraftImpl extends ReminderDraft {
  _ReminderDraftImpl({
    required int customerId,
    required String customerName,
    String? phone,
    required double balanceDue,
    required String tone,
    required String language,
    required String message,
    String? whatsappUrl,
  }) : super._(
         customerId: customerId,
         customerName: customerName,
         phone: phone,
         balanceDue: balanceDue,
         tone: tone,
         language: language,
         message: message,
         whatsappUrl: whatsappUrl,
       );

  /// Returns a shallow copy of this [ReminderDraft]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ReminderDraft copyWith({
    int? customerId,
    String? customerName,
    Object? phone = _Undefined,
    double? balanceDue,
    String? tone,
    String? language,
    String? message,
    Object? whatsappUrl = _Undefined,
  }) {
    return ReminderDraft(
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      phone: phone is String? ? phone : this.phone,
      balanceDue: balanceDue ?? this.balanceDue,
      tone: tone ?? this.tone,
      language: language ?? this.language,
      message: message ?? this.message,
      whatsappUrl: whatsappUrl is String? ? whatsappUrl : this.whatsappUrl,
    );
  }
}
