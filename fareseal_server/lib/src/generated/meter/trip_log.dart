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

/// A stretch of a trip's events, kept as the exact lines the phone wrote.
abstract class TripLog
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  TripLog._({
    this.id,
    required this.tripId,
    required this.firstSeq,
    required this.lastSeq,
    required this.lines,
  });

  factory TripLog({
    int? id,
    required int tripId,
    required int firstSeq,
    required int lastSeq,
    required String lines,
  }) = _TripLogImpl;

  factory TripLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return TripLog(
      id: jsonSerialization['id'] as int?,
      tripId: jsonSerialization['tripId'] as int,
      firstSeq: jsonSerialization['firstSeq'] as int,
      lastSeq: jsonSerialization['lastSeq'] as int,
      lines: jsonSerialization['lines'] as String,
    );
  }

  static final t = TripLogTable();

  static const db = TripLogRepository._();

  @override
  int? id;

  int tripId;

  int firstSeq;

  int lastSeq;

  String lines;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [TripLog]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  TripLog copyWith({
    int? id,
    int? tripId,
    int? firstSeq,
    int? lastSeq,
    String? lines,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TripLog',
      if (id != null) 'id': id,
      'tripId': tripId,
      'firstSeq': firstSeq,
      'lastSeq': lastSeq,
      'lines': lines,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static TripLogInclude include() {
    return TripLogInclude._();
  }

  static TripLogIncludeList includeList({
    _is.WhereExpressionBuilder<TripLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripLogTable>? orderBy,
    _is.OrderByListBuilder<TripLogTable>? orderByList,
    TripLogInclude? include,
  }) {
    return TripLogIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TripLog.t),
      orderByList: orderByList?.call(TripLog.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TripLogImpl extends TripLog {
  _TripLogImpl({
    int? id,
    required int tripId,
    required int firstSeq,
    required int lastSeq,
    required String lines,
  }) : super._(
         id: id,
         tripId: tripId,
         firstSeq: firstSeq,
         lastSeq: lastSeq,
         lines: lines,
       );

  /// Returns a shallow copy of this [TripLog]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  TripLog copyWith({
    Object? id = _Undefined,
    int? tripId,
    int? firstSeq,
    int? lastSeq,
    String? lines,
  }) {
    return TripLog(
      id: id is int? ? id : this.id,
      tripId: tripId ?? this.tripId,
      firstSeq: firstSeq ?? this.firstSeq,
      lastSeq: lastSeq ?? this.lastSeq,
      lines: lines ?? this.lines,
    );
  }
}

class TripLogUpdateTable extends _is.UpdateTable<TripLogTable> {
  TripLogUpdateTable(super.table);

  _is.ColumnValue<int, int> tripId(int value) => _is.ColumnValue(
    table.tripId,
    value,
  );

  _is.ColumnValue<int, int> firstSeq(int value) => _is.ColumnValue(
    table.firstSeq,
    value,
  );

  _is.ColumnValue<int, int> lastSeq(int value) => _is.ColumnValue(
    table.lastSeq,
    value,
  );

  _is.ColumnValue<String, String> lines(String value) => _is.ColumnValue(
    table.lines,
    value,
  );
}

class TripLogTable extends _is.Table<int?> {
  TripLogTable({super.tableRelation}) : super(tableName: 'trip_log') {
    updateTable = TripLogUpdateTable(this);
    tripId = _is.ColumnInt(
      'tripId',
      this,
    );
    firstSeq = _is.ColumnInt(
      'firstSeq',
      this,
    );
    lastSeq = _is.ColumnInt(
      'lastSeq',
      this,
    );
    lines = _is.ColumnString(
      'lines',
      this,
    );
  }

  late final TripLogUpdateTable updateTable;

  late final _is.ColumnInt tripId;

  late final _is.ColumnInt firstSeq;

  late final _is.ColumnInt lastSeq;

  late final _is.ColumnString lines;

  @override
  List<_is.Column> get columns => [
    id,
    tripId,
    firstSeq,
    lastSeq,
    lines,
  ];
}

class TripLogInclude extends _is.IncludeObject {
  TripLogInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => TripLog.t;
}

class TripLogIncludeList extends _is.IncludeList {
  TripLogIncludeList._({
    _is.WhereExpressionBuilder<TripLogTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(TripLog.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => TripLog.t;
}

class TripLogRepository {
  const TripLogRepository._();

  /// Returns a list of [TripLog]s matching the given query parameters.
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
  Future<List<TripLog>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripLogTable>? orderBy,
    _is.OrderByListBuilder<TripLogTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<TripLog>(
      where: where?.call(TripLog.t),
      orderBy: orderBy?.call(TripLog.t),
      orderByList: orderByList?.call(TripLog.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [TripLog]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `TripLog.t`.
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
  _ida.Stream<List<TripLog>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripLogTable>? orderBy,
    _is.OrderByListBuilder<TripLogTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<TripLog>(
      where: where?.call(TripLog.t),
      orderBy: orderBy?.call(TripLog.t),
      orderByList: orderByList?.call(TripLog.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [TripLog] matching the given query parameters.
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
  Future<TripLog?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripLogTable>? where,
    int? offset,
    _is.OrderByBuilder<TripLogTable>? orderBy,
    _is.OrderByListBuilder<TripLogTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<TripLog>(
      where: where?.call(TripLog.t),
      orderBy: orderBy?.call(TripLog.t),
      orderByList: orderByList?.call(TripLog.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [TripLog] by its [id] or null if no such row exists.
  Future<TripLog?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<TripLog>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [TripLog]s in the list and returns the inserted rows.
  ///
  /// The returned [TripLog]s will have their `id` fields set.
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
  Future<List<TripLog>> insert(
    _is.DatabaseSession session,
    List<TripLog> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<TripLog>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [TripLog] and returns the inserted row.
  ///
  /// The returned [TripLog] will have its `id` field set.
  Future<TripLog> insertRow(
    _is.DatabaseSession session,
    TripLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<TripLog>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [TripLog]s in the list and returns the resulting rows.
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
  /// The returned [TripLog]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TripLog>> upsert(
    _is.DatabaseSession session,
    List<TripLog> rows, {
    required _is.ColumnSelections<TripLogTable> conflictColumns,
    _is.ColumnSelections<TripLogTable>? updateColumns,
    _is.WhereExpressionBuilder<TripLogTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<TripLog>(
      rows,
      conflictColumns: conflictColumns(TripLog.t),
      updateColumns: updateColumns?.call(TripLog.t),
      updateWhere: updateWhere?.call(TripLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [TripLog] and returns the resulting row.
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
  /// The returned [TripLog] will have its `id` field set.
  Future<TripLog?> upsertRow(
    _is.DatabaseSession session,
    TripLog row, {
    required _is.ColumnSelections<TripLogTable> conflictColumns,
    _is.ColumnSelections<TripLogTable>? updateColumns,
    _is.WhereExpressionBuilder<TripLogTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<TripLog>(
      row,
      conflictColumns: conflictColumns(TripLog.t),
      updateColumns: updateColumns?.call(TripLog.t),
      updateWhere: updateWhere?.call(TripLog.t),
      transaction: transaction,
    );
  }

  /// Updates all [TripLog]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TripLog>> update(
    _is.DatabaseSession session,
    List<TripLog> rows, {
    _is.ColumnSelections<TripLogTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<TripLog>(
      rows,
      columns: columns?.call(TripLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [TripLog]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<TripLog> updateRow(
    _is.DatabaseSession session,
    TripLog row, {
    _is.ColumnSelections<TripLogTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<TripLog>(
      row,
      columns: columns?.call(TripLog.t),
      transaction: transaction,
    );
  }

  /// Updates a single [TripLog] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<TripLog?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<TripLogUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<TripLog>(
      id,
      columnValues: columnValues(TripLog.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [TripLog]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TripLog>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<TripLogUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<TripLogTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripLogTable>? orderBy,
    _is.OrderByListBuilder<TripLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<TripLog>(
      columnValues: columnValues(TripLog.t.updateTable),
      where: where(TripLog.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TripLog.t),
      orderByList: orderByList?.call(TripLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [TripLog]s in the list and returns the deleted rows.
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
  Future<List<TripLog>> delete(
    _is.DatabaseSession session,
    List<TripLog> rows, {
    _is.OrderByBuilder<TripLogTable>? orderBy,
    _is.OrderByListBuilder<TripLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<TripLog>(
      rows,
      orderBy: orderBy?.call(TripLog.t),
      orderByList: orderByList?.call(TripLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [TripLog].
  Future<TripLog> deleteRow(
    _is.DatabaseSession session,
    TripLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<TripLog>(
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
  Future<List<TripLog>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TripLogTable> where,
    _is.OrderByBuilder<TripLogTable>? orderBy,
    _is.OrderByListBuilder<TripLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<TripLog>(
      where: where(TripLog.t),
      orderBy: orderBy?.call(TripLog.t),
      orderByList: orderByList?.call(TripLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripLogTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<TripLog>(
      where: where?.call(TripLog.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [TripLog] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TripLogTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<TripLog>(
      where: where(TripLog.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
