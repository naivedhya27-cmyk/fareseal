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

/// A family saying it was asked for more than the sealed fare. No name or phone number is taken.
abstract class OverchargeReport
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  OverchargeReport._({
    this.id,
    required this.tripId,
    required this.asked,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory OverchargeReport({
    int? id,
    required int tripId,
    required double asked,
    DateTime? createdAt,
  }) = _OverchargeReportImpl;

  factory OverchargeReport.fromJson(Map<String, dynamic> jsonSerialization) {
    return OverchargeReport(
      id: jsonSerialization['id'] as int?,
      tripId: jsonSerialization['tripId'] as int,
      asked: (jsonSerialization['asked'] as num).toDouble(),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = OverchargeReportTable();

  static const db = OverchargeReportRepository._();

  @override
  int? id;

  int tripId;

  /// Rupees the crew asked for.
  double asked;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [OverchargeReport]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  OverchargeReport copyWith({
    int? id,
    int? tripId,
    double? asked,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OverchargeReport',
      if (id != null) 'id': id,
      'tripId': tripId,
      'asked': asked,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static OverchargeReportInclude include() {
    return OverchargeReportInclude._();
  }

  static OverchargeReportIncludeList includeList({
    _is.WhereExpressionBuilder<OverchargeReportTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OverchargeReportTable>? orderBy,
    _is.OrderByListBuilder<OverchargeReportTable>? orderByList,
    OverchargeReportInclude? include,
  }) {
    return OverchargeReportIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OverchargeReport.t),
      orderByList: orderByList?.call(OverchargeReport.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OverchargeReportImpl extends OverchargeReport {
  _OverchargeReportImpl({
    int? id,
    required int tripId,
    required double asked,
    DateTime? createdAt,
  }) : super._(
         id: id,
         tripId: tripId,
         asked: asked,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [OverchargeReport]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  OverchargeReport copyWith({
    Object? id = _Undefined,
    int? tripId,
    double? asked,
    DateTime? createdAt,
  }) {
    return OverchargeReport(
      id: id is int? ? id : this.id,
      tripId: tripId ?? this.tripId,
      asked: asked ?? this.asked,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class OverchargeReportUpdateTable
    extends _is.UpdateTable<OverchargeReportTable> {
  OverchargeReportUpdateTable(super.table);

  _is.ColumnValue<int, int> tripId(int value) => _is.ColumnValue(
    table.tripId,
    value,
  );

  _is.ColumnValue<double, double> asked(double value) => _is.ColumnValue(
    table.asked,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class OverchargeReportTable extends _is.Table<int?> {
  OverchargeReportTable({super.tableRelation})
    : super(tableName: 'overcharge_report') {
    updateTable = OverchargeReportUpdateTable(this);
    tripId = _is.ColumnInt(
      'tripId',
      this,
    );
    asked = _is.ColumnDouble(
      'asked',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final OverchargeReportUpdateTable updateTable;

  late final _is.ColumnInt tripId;

  /// Rupees the crew asked for.
  late final _is.ColumnDouble asked;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    tripId,
    asked,
    createdAt,
  ];
}

class OverchargeReportInclude extends _is.IncludeObject {
  OverchargeReportInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => OverchargeReport.t;
}

class OverchargeReportIncludeList extends _is.IncludeList {
  OverchargeReportIncludeList._({
    _is.WhereExpressionBuilder<OverchargeReportTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(OverchargeReport.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => OverchargeReport.t;
}

class OverchargeReportRepository {
  const OverchargeReportRepository._();

  /// Returns a list of [OverchargeReport]s matching the given query parameters.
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
  Future<List<OverchargeReport>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OverchargeReportTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OverchargeReportTable>? orderBy,
    _is.OrderByListBuilder<OverchargeReportTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<OverchargeReport>(
      where: where?.call(OverchargeReport.t),
      orderBy: orderBy?.call(OverchargeReport.t),
      orderByList: orderByList?.call(OverchargeReport.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [OverchargeReport]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `OverchargeReport.t`.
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
  _ida.Stream<List<OverchargeReport>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OverchargeReportTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OverchargeReportTable>? orderBy,
    _is.OrderByListBuilder<OverchargeReportTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<OverchargeReport>(
      where: where?.call(OverchargeReport.t),
      orderBy: orderBy?.call(OverchargeReport.t),
      orderByList: orderByList?.call(OverchargeReport.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [OverchargeReport] matching the given query parameters.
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
  Future<OverchargeReport?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OverchargeReportTable>? where,
    int? offset,
    _is.OrderByBuilder<OverchargeReportTable>? orderBy,
    _is.OrderByListBuilder<OverchargeReportTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<OverchargeReport>(
      where: where?.call(OverchargeReport.t),
      orderBy: orderBy?.call(OverchargeReport.t),
      orderByList: orderByList?.call(OverchargeReport.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [OverchargeReport] by its [id] or null if no such row exists.
  Future<OverchargeReport?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<OverchargeReport>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [OverchargeReport]s in the list and returns the inserted rows.
  ///
  /// The returned [OverchargeReport]s will have their `id` fields set.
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
  Future<List<OverchargeReport>> insert(
    _is.DatabaseSession session,
    List<OverchargeReport> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<OverchargeReport>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [OverchargeReport] and returns the inserted row.
  ///
  /// The returned [OverchargeReport] will have its `id` field set.
  Future<OverchargeReport> insertRow(
    _is.DatabaseSession session,
    OverchargeReport row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<OverchargeReport>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [OverchargeReport]s in the list and returns the resulting rows.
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
  /// The returned [OverchargeReport]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OverchargeReport>> upsert(
    _is.DatabaseSession session,
    List<OverchargeReport> rows, {
    required _is.ColumnSelections<OverchargeReportTable> conflictColumns,
    _is.ColumnSelections<OverchargeReportTable>? updateColumns,
    _is.WhereExpressionBuilder<OverchargeReportTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<OverchargeReport>(
      rows,
      conflictColumns: conflictColumns(OverchargeReport.t),
      updateColumns: updateColumns?.call(OverchargeReport.t),
      updateWhere: updateWhere?.call(OverchargeReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [OverchargeReport] and returns the resulting row.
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
  /// The returned [OverchargeReport] will have its `id` field set.
  Future<OverchargeReport?> upsertRow(
    _is.DatabaseSession session,
    OverchargeReport row, {
    required _is.ColumnSelections<OverchargeReportTable> conflictColumns,
    _is.ColumnSelections<OverchargeReportTable>? updateColumns,
    _is.WhereExpressionBuilder<OverchargeReportTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<OverchargeReport>(
      row,
      conflictColumns: conflictColumns(OverchargeReport.t),
      updateColumns: updateColumns?.call(OverchargeReport.t),
      updateWhere: updateWhere?.call(OverchargeReport.t),
      transaction: transaction,
    );
  }

  /// Updates all [OverchargeReport]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OverchargeReport>> update(
    _is.DatabaseSession session,
    List<OverchargeReport> rows, {
    _is.ColumnSelections<OverchargeReportTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<OverchargeReport>(
      rows,
      columns: columns?.call(OverchargeReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [OverchargeReport]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<OverchargeReport> updateRow(
    _is.DatabaseSession session,
    OverchargeReport row, {
    _is.ColumnSelections<OverchargeReportTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<OverchargeReport>(
      row,
      columns: columns?.call(OverchargeReport.t),
      transaction: transaction,
    );
  }

  /// Updates a single [OverchargeReport] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<OverchargeReport?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<OverchargeReportUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<OverchargeReport>(
      id,
      columnValues: columnValues(OverchargeReport.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [OverchargeReport]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OverchargeReport>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<OverchargeReportUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<OverchargeReportTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OverchargeReportTable>? orderBy,
    _is.OrderByListBuilder<OverchargeReportTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<OverchargeReport>(
      columnValues: columnValues(OverchargeReport.t.updateTable),
      where: where(OverchargeReport.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OverchargeReport.t),
      orderByList: orderByList?.call(OverchargeReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [OverchargeReport]s in the list and returns the deleted rows.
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
  Future<List<OverchargeReport>> delete(
    _is.DatabaseSession session,
    List<OverchargeReport> rows, {
    _is.OrderByBuilder<OverchargeReportTable>? orderBy,
    _is.OrderByListBuilder<OverchargeReportTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<OverchargeReport>(
      rows,
      orderBy: orderBy?.call(OverchargeReport.t),
      orderByList: orderByList?.call(OverchargeReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [OverchargeReport].
  Future<OverchargeReport> deleteRow(
    _is.DatabaseSession session,
    OverchargeReport row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<OverchargeReport>(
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
  Future<List<OverchargeReport>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OverchargeReportTable> where,
    _is.OrderByBuilder<OverchargeReportTable>? orderBy,
    _is.OrderByListBuilder<OverchargeReportTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<OverchargeReport>(
      where: where(OverchargeReport.t),
      orderBy: orderBy?.call(OverchargeReport.t),
      orderByList: orderByList?.call(OverchargeReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OverchargeReportTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<OverchargeReport>(
      where: where?.call(OverchargeReport.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [OverchargeReport] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OverchargeReportTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<OverchargeReport>(
      where: where(OverchargeReport.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
