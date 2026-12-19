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

/// Real-time stream event broadcast to all devices watching a shop.
abstract class SyncEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SyncEvent._({
    required this.eventType,
    this.entityId,
    required this.summary,
    required this.timestamp,
  });

  factory SyncEvent({
    required String eventType,
    int? entityId,
    required String summary,
    required DateTime timestamp,
  }) = _SyncEventImpl;

  factory SyncEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return SyncEvent(
      eventType: jsonSerialization['eventType'] as String,
      entityId: jsonSerialization['entityId'] as int?,
      summary: jsonSerialization['summary'] as String,
      timestamp: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
    );
  }

  String eventType;

  int? entityId;

  String summary;

  DateTime timestamp;

  /// Returns a shallow copy of this [SyncEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SyncEvent copyWith({
    String? eventType,
    int? entityId,
    String? summary,
    DateTime? timestamp,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SyncEvent',
      'eventType': eventType,
      if (entityId != null) 'entityId': entityId,
      'summary': summary,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SyncEvent',
      'eventType': eventType,
      if (entityId != null) 'entityId': entityId,
      'summary': summary,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SyncEventImpl extends SyncEvent {
  _SyncEventImpl({
    required String eventType,
    int? entityId,
    required String summary,
    required DateTime timestamp,
  }) : super._(
         eventType: eventType,
         entityId: entityId,
         summary: summary,
         timestamp: timestamp,
       );

  /// Returns a shallow copy of this [SyncEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SyncEvent copyWith({
    String? eventType,
    Object? entityId = _Undefined,
    String? summary,
    DateTime? timestamp,
  }) {
    return SyncEvent(
      eventType: eventType ?? this.eventType,
      entityId: entityId is int? ? entityId : this.entityId,
      summary: summary ?? this.summary,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
