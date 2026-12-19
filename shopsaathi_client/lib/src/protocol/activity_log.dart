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

/// Immutable audit log entry supporting 1-tap undo.
abstract class ActivityLog
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ActivityLog._({
    this.id,
    required this.shopId,
    required this.actorId,
    required this.actionType,
    required this.entityType,
    required this.entityId,
    required this.summary,
    required this.beforeJson,
    required this.afterJson,
    this.sourceSnippet,
    required this.isReverted,
    required this.createdAt,
  });

  factory ActivityLog({
    int? id,
    required int shopId,
    required String actorId,
    required String actionType,
    required String entityType,
    required int entityId,
    required String summary,
    required String beforeJson,
    required String afterJson,
    String? sourceSnippet,
    required bool isReverted,
    required DateTime createdAt,
  }) = _ActivityLogImpl;

  factory ActivityLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return ActivityLog(
      id: jsonSerialization['id'] as int?,
      shopId: jsonSerialization['shopId'] as int,
      actorId: jsonSerialization['actorId'] as String,
      actionType: jsonSerialization['actionType'] as String,
      entityType: jsonSerialization['entityType'] as String,
      entityId: jsonSerialization['entityId'] as int,
      summary: jsonSerialization['summary'] as String,
      beforeJson: jsonSerialization['beforeJson'] as String,
      afterJson: jsonSerialization['afterJson'] as String,
      sourceSnippet: jsonSerialization['sourceSnippet'] as String?,
      isReverted: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isReverted'],
      ),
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

  String actorId;

  String actionType;

  String entityType;

  int entityId;

  String summary;

  String beforeJson;

  String afterJson;

  String? sourceSnippet;

  bool isReverted;

  DateTime createdAt;

  /// Returns a shallow copy of this [ActivityLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ActivityLog copyWith({
    int? id,
    int? shopId,
    String? actorId,
    String? actionType,
    String? entityType,
    int? entityId,
    String? summary,
    String? beforeJson,
    String? afterJson,
    String? sourceSnippet,
    bool? isReverted,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ActivityLog',
      if (id != null) 'id': id,
      'shopId': shopId,
      'actorId': actorId,
      'actionType': actionType,
      'entityType': entityType,
      'entityId': entityId,
      'summary': summary,
      'beforeJson': beforeJson,
      'afterJson': afterJson,
      if (sourceSnippet != null) 'sourceSnippet': sourceSnippet,
      'isReverted': isReverted,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ActivityLog',
      if (id != null) 'id': id,
      'shopId': shopId,
      'actorId': actorId,
      'actionType': actionType,
      'entityType': entityType,
      'entityId': entityId,
      'summary': summary,
      'beforeJson': beforeJson,
      'afterJson': afterJson,
      if (sourceSnippet != null) 'sourceSnippet': sourceSnippet,
      'isReverted': isReverted,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ActivityLogImpl extends ActivityLog {
  _ActivityLogImpl({
    int? id,
    required int shopId,
    required String actorId,
    required String actionType,
    required String entityType,
    required int entityId,
    required String summary,
    required String beforeJson,
    required String afterJson,
    String? sourceSnippet,
    required bool isReverted,
    required DateTime createdAt,
  }) : super._(
         id: id,
         shopId: shopId,
         actorId: actorId,
         actionType: actionType,
         entityType: entityType,
         entityId: entityId,
         summary: summary,
         beforeJson: beforeJson,
         afterJson: afterJson,
         sourceSnippet: sourceSnippet,
         isReverted: isReverted,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ActivityLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ActivityLog copyWith({
    Object? id = _Undefined,
    int? shopId,
    String? actorId,
    String? actionType,
    String? entityType,
    int? entityId,
    String? summary,
    String? beforeJson,
    String? afterJson,
    Object? sourceSnippet = _Undefined,
    bool? isReverted,
    DateTime? createdAt,
  }) {
    return ActivityLog(
      id: id is int? ? id : this.id,
      shopId: shopId ?? this.shopId,
      actorId: actorId ?? this.actorId,
      actionType: actionType ?? this.actionType,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      summary: summary ?? this.summary,
      beforeJson: beforeJson ?? this.beforeJson,
      afterJson: afterJson ?? this.afterJson,
      sourceSnippet: sourceSnippet is String?
          ? sourceSnippet
          : this.sourceSnippet,
      isReverted: isReverted ?? this.isReverted,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
