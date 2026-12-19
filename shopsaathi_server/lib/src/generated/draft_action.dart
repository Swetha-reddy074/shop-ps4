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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

/// Draft-first action captured from voice, WhatsApp paste, or manual entry.
abstract class DraftAction
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = DraftActionTable();

  static const db = DraftActionRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [DraftAction]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static DraftActionInclude include() {
    return DraftActionInclude._();
  }

  static DraftActionIncludeList includeList({
    _is.WhereExpressionBuilder<DraftActionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DraftActionTable>? orderBy,
    _is.OrderByListBuilder<DraftActionTable>? orderByList,
    DraftActionInclude? include,
  }) {
    return DraftActionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DraftAction.t),
      orderByList: orderByList?.call(DraftAction.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class DraftActionUpdateTable extends _is.UpdateTable<DraftActionTable> {
  DraftActionUpdateTable(super.table);

  _is.ColumnValue<int, int> shopId(int value) => _is.ColumnValue(
    table.shopId,
    value,
  );

  _is.ColumnValue<String, String> sourceType(String value) => _is.ColumnValue(
    table.sourceType,
    value,
  );

  _is.ColumnValue<String, String> rawText(String value) => _is.ColumnValue(
    table.rawText,
    value,
  );

  _is.ColumnValue<String, String> audioStoragePath(String? value) =>
      _is.ColumnValue(
        table.audioStoragePath,
        value,
      );

  _is.ColumnValue<String, String> intentType(String value) => _is.ColumnValue(
    table.intentType,
    value,
  );

  _is.ColumnValue<String, String> parsedJson(String value) => _is.ColumnValue(
    table.parsedJson,
    value,
  );

  _is.ColumnValue<String, String> warningsJson(String value) => _is.ColumnValue(
    table.warningsJson,
    value,
  );

  _is.ColumnValue<double, double> confidence(double value) => _is.ColumnValue(
    table.confidence,
    value,
  );

  _is.ColumnValue<String, String> parserUsed(String value) => _is.ColumnValue(
    table.parserUsed,
    value,
  );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class DraftActionTable extends _is.Table<int?> {
  DraftActionTable({super.tableRelation}) : super(tableName: 'draft_action') {
    updateTable = DraftActionUpdateTable(this);
    shopId = _is.ColumnInt(
      'shopId',
      this,
    );
    sourceType = _is.ColumnString(
      'sourceType',
      this,
    );
    rawText = _is.ColumnString(
      'rawText',
      this,
    );
    audioStoragePath = _is.ColumnString(
      'audioStoragePath',
      this,
    );
    intentType = _is.ColumnString(
      'intentType',
      this,
    );
    parsedJson = _is.ColumnString(
      'parsedJson',
      this,
    );
    warningsJson = _is.ColumnString(
      'warningsJson',
      this,
    );
    confidence = _is.ColumnDouble(
      'confidence',
      this,
    );
    parserUsed = _is.ColumnString(
      'parserUsed',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final DraftActionUpdateTable updateTable;

  late final _is.ColumnInt shopId;

  late final _is.ColumnString sourceType;

  late final _is.ColumnString rawText;

  late final _is.ColumnString audioStoragePath;

  late final _is.ColumnString intentType;

  late final _is.ColumnString parsedJson;

  late final _is.ColumnString warningsJson;

  late final _is.ColumnDouble confidence;

  late final _is.ColumnString parserUsed;

  late final _is.ColumnString status;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    shopId,
    sourceType,
    rawText,
    audioStoragePath,
    intentType,
    parsedJson,
    warningsJson,
    confidence,
    parserUsed,
    status,
    createdAt,
  ];
}

class DraftActionInclude extends _is.IncludeObject {
  DraftActionInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => DraftAction.t;
}

class DraftActionIncludeList extends _is.IncludeList {
  DraftActionIncludeList._({
    _is.WhereExpressionBuilder<DraftActionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(DraftAction.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => DraftAction.t;
}

class DraftActionRepository {
  const DraftActionRepository._();

  /// Returns a list of [DraftAction]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<DraftAction>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DraftActionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DraftActionTable>? orderBy,
    _is.OrderByListBuilder<DraftActionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<DraftAction>(
      where: where?.call(DraftAction.t),
      orderBy: orderBy?.call(DraftAction.t),
      orderByList: orderByList?.call(DraftAction.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [DraftAction]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `DraftAction.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<DraftAction>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DraftActionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DraftActionTable>? orderBy,
    _is.OrderByListBuilder<DraftActionTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<DraftAction>(
      where: where?.call(DraftAction.t),
      orderBy: orderBy?.call(DraftAction.t),
      orderByList: orderByList?.call(DraftAction.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [DraftAction] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<DraftAction?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DraftActionTable>? where,
    int? offset,
    _is.OrderByBuilder<DraftActionTable>? orderBy,
    _is.OrderByListBuilder<DraftActionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<DraftAction>(
      where: where?.call(DraftAction.t),
      orderBy: orderBy?.call(DraftAction.t),
      orderByList: orderByList?.call(DraftAction.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [DraftAction] by its [id] or null if no such row exists.
  Future<DraftAction?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<DraftAction>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [DraftAction]s in the list and returns the inserted rows.
  ///
  /// The returned [DraftAction]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DraftAction>> insert(
    _is.DatabaseSession session,
    List<DraftAction> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<DraftAction>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [DraftAction] and returns the inserted row.
  ///
  /// The returned [DraftAction] will have its `id` field set.
  Future<DraftAction> insertRow(
    _is.DatabaseSession session,
    DraftAction row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<DraftAction>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [DraftAction]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [DraftAction]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DraftAction>> upsert(
    _is.DatabaseSession session,
    List<DraftAction> rows, {
    required _is.ColumnSelections<DraftActionTable> conflictColumns,
    _is.ColumnSelections<DraftActionTable>? updateColumns,
    _is.WhereExpressionBuilder<DraftActionTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<DraftAction>(
      rows,
      conflictColumns: conflictColumns(DraftAction.t),
      updateColumns: updateColumns?.call(DraftAction.t),
      updateWhere: updateWhere?.call(DraftAction.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [DraftAction] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [DraftAction] will have its `id` field set.
  Future<DraftAction?> upsertRow(
    _is.DatabaseSession session,
    DraftAction row, {
    required _is.ColumnSelections<DraftActionTable> conflictColumns,
    _is.ColumnSelections<DraftActionTable>? updateColumns,
    _is.WhereExpressionBuilder<DraftActionTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<DraftAction>(
      row,
      conflictColumns: conflictColumns(DraftAction.t),
      updateColumns: updateColumns?.call(DraftAction.t),
      updateWhere: updateWhere?.call(DraftAction.t),
      transaction: transaction,
    );
  }

  /// Updates all [DraftAction]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DraftAction>> update(
    _is.DatabaseSession session,
    List<DraftAction> rows, {
    _is.ColumnSelections<DraftActionTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<DraftAction>(
      rows,
      columns: columns?.call(DraftAction.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [DraftAction]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<DraftAction> updateRow(
    _is.DatabaseSession session,
    DraftAction row, {
    _is.ColumnSelections<DraftActionTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<DraftAction>(
      row,
      columns: columns?.call(DraftAction.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DraftAction] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<DraftAction?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<DraftActionUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<DraftAction>(
      id,
      columnValues: columnValues(DraftAction.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [DraftAction]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DraftAction>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<DraftActionUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<DraftActionTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DraftActionTable>? orderBy,
    _is.OrderByListBuilder<DraftActionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<DraftAction>(
      columnValues: columnValues(DraftAction.t.updateTable),
      where: where(DraftAction.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DraftAction.t),
      orderByList: orderByList?.call(DraftAction.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [DraftAction]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DraftAction>> delete(
    _is.DatabaseSession session,
    List<DraftAction> rows, {
    _is.OrderByBuilder<DraftActionTable>? orderBy,
    _is.OrderByListBuilder<DraftActionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<DraftAction>(
      rows,
      orderBy: orderBy?.call(DraftAction.t),
      orderByList: orderByList?.call(DraftAction.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [DraftAction].
  Future<DraftAction> deleteRow(
    _is.DatabaseSession session,
    DraftAction row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<DraftAction>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DraftAction>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DraftActionTable> where,
    _is.OrderByBuilder<DraftActionTable>? orderBy,
    _is.OrderByListBuilder<DraftActionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<DraftAction>(
      where: where(DraftAction.t),
      orderBy: orderBy?.call(DraftAction.t),
      orderByList: orderByList?.call(DraftAction.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DraftActionTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<DraftAction>(
      where: where?.call(DraftAction.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [DraftAction] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DraftActionTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<DraftAction>(
      where: where(DraftAction.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
