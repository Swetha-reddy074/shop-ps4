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

/// Draft-first action captured from voice, WhatsApp paste, or manual entry.
abstract class DraftAction
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DraftAction._({
    this.id,
    required this.shopId,
    required this.sourceType,
    required this.rawText,
    this.audioStoragePath,
    required this.intentType,
    required this.parsedJson,
    required this.warningsJson,
    required this.confidence,
    required this.parserUsed,
    required this.status,
    required this.createdAt,
  });

  factory DraftAction({
    int? id,
    required int shopId,
    required String sourceType,
    required String rawText,
    String? audioStoragePath,
    required String intentType,
    required String parsedJson,
    required String warningsJson,
    required double confidence,
    required String parserUsed,
    required String status,
    required DateTime createdAt,
  }) = _DraftActionImpl;

  factory DraftAction.fromJson(Map<String, dynamic> jsonSerialization) {
    return DraftAction(
      id: jsonSerialization['id'] as int?,
      shopId: jsonSerialization['shopId'] as int,
      sourceType: jsonSerialization['sourceType'] as String,
      rawText: jsonSerialization['rawText'] as String,
      audioStoragePath: jsonSerialization['audioStoragePath'] as String?,
      intentType: jsonSerialization['intentType'] as String,
      parsedJson: jsonSerialization['parsedJson'] as String,
      warningsJson: jsonSerialization['warningsJson'] as String,
      confidence: (jsonSerialization['confidence'] as num).toDouble(),
      parserUsed: jsonSerialization['parserUsed'] as String,
      status: jsonSerialization['status'] as String,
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

  String sourceType;

  String rawText;

  String? audioStoragePath;

  String intentType;

  String parsedJson;

  String warningsJson;

  double confidence;

  String parserUsed;

  String status;

  DateTime createdAt;

  /// Returns a shallow copy of this [DraftAction]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DraftAction copyWith({
    int? id,
    int? shopId,
    String? sourceType,
    String? rawText,
    String? audioStoragePath,
    String? intentType,
    String? parsedJson,
    String? warningsJson,
    double? confidence,
    String? parserUsed,
    String? status,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DraftAction',
      if (id != null) 'id': id,
      'shopId': shopId,
      'sourceType': sourceType,
      'rawText': rawText,
      if (audioStoragePath != null) 'audioStoragePath': audioStoragePath,
      'intentType': intentType,
      'parsedJson': parsedJson,
      'warningsJson': warningsJson,
      'confidence': confidence,
      'parserUsed': parserUsed,
      'status': status,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DraftAction',
      if (id != null) 'id': id,
      'shopId': shopId,
      'sourceType': sourceType,
      'rawText': rawText,
      if (audioStoragePath != null) 'audioStoragePath': audioStoragePath,
      'intentType': intentType,
      'parsedJson': parsedJson,
      'warningsJson': warningsJson,
      'confidence': confidence,
      'parserUsed': parserUsed,
      'status': status,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DraftActionImpl extends DraftAction {
  _DraftActionImpl({
    int? id,
    required int shopId,
    required String sourceType,
    required String rawText,
    String? audioStoragePath,
    required String intentType,
    required String parsedJson,
    required String warningsJson,
    required double confidence,
    required String parserUsed,
    required String status,
    required DateTime createdAt,
  }) : super._(
         id: id,
         shopId: shopId,
         sourceType: sourceType,
         rawText: rawText,
         audioStoragePath: audioStoragePath,
         intentType: intentType,
         parsedJson: parsedJson,
         warningsJson: warningsJson,
         confidence: confidence,
         parserUsed: parserUsed,
         status: status,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [DraftAction]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DraftAction copyWith({
    Object? id = _Undefined,
    int? shopId,
    String? sourceType,
    String? rawText,
    Object? audioStoragePath = _Undefined,
    String? intentType,
    String? parsedJson,
    String? warningsJson,
    double? confidence,
    String? parserUsed,
    String? status,
    DateTime? createdAt,
  }) {
    return DraftAction(
      id: id is int? ? id : this.id,
      shopId: shopId ?? this.shopId,
      sourceType: sourceType ?? this.sourceType,
      rawText: rawText ?? this.rawText,
      audioStoragePath: audioStoragePath is String?
          ? audioStoragePath
          : this.audioStoragePath,
      intentType: intentType ?? this.intentType,
      parsedJson: parsedJson ?? this.parsedJson,
      warningsJson: warningsJson ?? this.warningsJson,
      confidence: confidence ?? this.confidence,
      parserUsed: parserUsed ?? this.parserUsed,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
