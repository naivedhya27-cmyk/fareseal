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

/// A road distance already looked up, so the same trip never asks the routing service twice.
abstract class RoadLeg
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  RoadLeg._({
    this.id,
    required this.points,
    required this.km,
    required this.minutes,
    DateTime? fetchedAt,
  }) : fetchedAt = fetchedAt ?? DateTime.now();

  factory RoadLeg({
    int? id,
    required String points,
    required double km,
    required double minutes,
    DateTime? fetchedAt,
  }) = _RoadLegImpl;

  factory RoadLeg.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoadLeg(
      id: jsonSerialization['id'] as int?,
      points: jsonSerialization['points'] as String,
      km: (jsonSerialization['km'] as num).toDouble(),
      minutes: (jsonSerialization['minutes'] as num).toDouble(),
      fetchedAt: jsonSerialization['fetchedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['fetchedAt']),
    );
  }

  static final t = RoadLegTable();

  static const db = RoadLegRepository._();

  @override
  int? id;

  /// The points in order, each rounded to about 11 m.
  String points;

  double km;

  double minutes;

  DateTime fetchedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [RoadLeg]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RoadLeg copyWith({
    int? id,
    String? points,
    double? km,
    double? minutes,
    DateTime? fetchedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoadLeg',
      if (id != null) 'id': id,
      'points': points,
      'km': km,
      'minutes': minutes,
      'fetchedAt': fetchedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static RoadLegInclude include() {
    return RoadLegInclude._();
  }

  static RoadLegIncludeList includeList({
    _is.WhereExpressionBuilder<RoadLegTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoadLegTable>? orderBy,
    _is.OrderByListBuilder<RoadLegTable>? orderByList,
    RoadLegInclude? include,
  }) {
    return RoadLegIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RoadLeg.t),
      orderByList: orderByList?.call(RoadLeg.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoadLegImpl extends RoadLeg {
  _RoadLegImpl({
    int? id,
    required String points,
    required double km,
    required double minutes,
    DateTime? fetchedAt,
  }) : super._(
         id: id,
         points: points,
         km: km,
         minutes: minutes,
         fetchedAt: fetchedAt,
       );

  /// Returns a shallow copy of this [RoadLeg]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RoadLeg copyWith({
    Object? id = _Undefined,
    String? points,
    double? km,
    double? minutes,
    DateTime? fetchedAt,
  }) {
    return RoadLeg(
      id: id is int? ? id : this.id,
      points: points ?? this.points,
      km: km ?? this.km,
      minutes: minutes ?? this.minutes,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }
}

class RoadLegUpdateTable extends _is.UpdateTable<RoadLegTable> {
  RoadLegUpdateTable(super.table);

  _is.ColumnValue<String, String> points(String value) => _is.ColumnValue(
    table.points,
    value,
  );

  _is.ColumnValue<double, double> km(double value) => _is.ColumnValue(
    table.km,
    value,
  );

  _is.ColumnValue<double, double> minutes(double value) => _is.ColumnValue(
    table.minutes,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> fetchedAt(DateTime value) =>
      _is.ColumnValue(
        table.fetchedAt,
        value,
      );
}

class RoadLegTable extends _is.Table<int?> {
  RoadLegTable({super.tableRelation}) : super(tableName: 'road_leg') {
    updateTable = RoadLegUpdateTable(this);
    points = _is.ColumnString(
      'points',
      this,
    );
    km = _is.ColumnDouble(
      'km',
      this,
    );
    minutes = _is.ColumnDouble(
      'minutes',
      this,
    );
    fetchedAt = _is.ColumnDateTime(
      'fetchedAt',
      this,
      hasDefault: true,
    );
  }

  late final RoadLegUpdateTable updateTable;

  /// The points in order, each rounded to about 11 m.
  late final _is.ColumnString points;

  late final _is.ColumnDouble km;

  late final _is.ColumnDouble minutes;

  late final _is.ColumnDateTime fetchedAt;

  @override
  List<_is.Column> get columns => [
    id,
    points,
    km,
    minutes,
    fetchedAt,
  ];
}

class RoadLegInclude extends _is.IncludeObject {
  RoadLegInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => RoadLeg.t;
}

class RoadLegIncludeList extends _is.IncludeList {
  RoadLegIncludeList._({
    _is.WhereExpressionBuilder<RoadLegTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RoadLeg.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => RoadLeg.t;
}

class RoadLegRepository {
  const RoadLegRepository._();

  /// Returns a list of [RoadLeg]s matching the given query parameters.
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
  Future<List<RoadLeg>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoadLegTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoadLegTable>? orderBy,
    _is.OrderByListBuilder<RoadLegTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RoadLeg>(
      where: where?.call(RoadLeg.t),
      orderBy: orderBy?.call(RoadLeg.t),
      orderByList: orderByList?.call(RoadLeg.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RoadLeg]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RoadLeg.t`.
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
  _ida.Stream<List<RoadLeg>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoadLegTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoadLegTable>? orderBy,
    _is.OrderByListBuilder<RoadLegTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RoadLeg>(
      where: where?.call(RoadLeg.t),
      orderBy: orderBy?.call(RoadLeg.t),
      orderByList: orderByList?.call(RoadLeg.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RoadLeg] matching the given query parameters.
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
  Future<RoadLeg?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoadLegTable>? where,
    int? offset,
    _is.OrderByBuilder<RoadLegTable>? orderBy,
    _is.OrderByListBuilder<RoadLegTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RoadLeg>(
      where: where?.call(RoadLeg.t),
      orderBy: orderBy?.call(RoadLeg.t),
      orderByList: orderByList?.call(RoadLeg.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RoadLeg] by its [id] or null if no such row exists.
  Future<RoadLeg?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RoadLeg>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RoadLeg]s in the list and returns the inserted rows.
  ///
  /// The returned [RoadLeg]s will have their `id` fields set.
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
  Future<List<RoadLeg>> insert(
    _is.DatabaseSession session,
    List<RoadLeg> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RoadLeg>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RoadLeg] and returns the inserted row.
  ///
  /// The returned [RoadLeg] will have its `id` field set.
  Future<RoadLeg> insertRow(
    _is.DatabaseSession session,
    RoadLeg row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RoadLeg>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RoadLeg]s in the list and returns the resulting rows.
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
  /// The returned [RoadLeg]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoadLeg>> upsert(
    _is.DatabaseSession session,
    List<RoadLeg> rows, {
    required _is.ColumnSelections<RoadLegTable> conflictColumns,
    _is.ColumnSelections<RoadLegTable>? updateColumns,
    _is.WhereExpressionBuilder<RoadLegTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RoadLeg>(
      rows,
      conflictColumns: conflictColumns(RoadLeg.t),
      updateColumns: updateColumns?.call(RoadLeg.t),
      updateWhere: updateWhere?.call(RoadLeg.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RoadLeg] and returns the resulting row.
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
  /// The returned [RoadLeg] will have its `id` field set.
  Future<RoadLeg?> upsertRow(
    _is.DatabaseSession session,
    RoadLeg row, {
    required _is.ColumnSelections<RoadLegTable> conflictColumns,
    _is.ColumnSelections<RoadLegTable>? updateColumns,
    _is.WhereExpressionBuilder<RoadLegTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RoadLeg>(
      row,
      conflictColumns: conflictColumns(RoadLeg.t),
      updateColumns: updateColumns?.call(RoadLeg.t),
      updateWhere: updateWhere?.call(RoadLeg.t),
      transaction: transaction,
    );
  }

  /// Updates all [RoadLeg]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoadLeg>> update(
    _is.DatabaseSession session,
    List<RoadLeg> rows, {
    _is.ColumnSelections<RoadLegTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RoadLeg>(
      rows,
      columns: columns?.call(RoadLeg.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RoadLeg]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RoadLeg> updateRow(
    _is.DatabaseSession session,
    RoadLeg row, {
    _is.ColumnSelections<RoadLegTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RoadLeg>(
      row,
      columns: columns?.call(RoadLeg.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RoadLeg] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RoadLeg?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RoadLegUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RoadLeg>(
      id,
      columnValues: columnValues(RoadLeg.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RoadLeg]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoadLeg>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RoadLegUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RoadLegTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoadLegTable>? orderBy,
    _is.OrderByListBuilder<RoadLegTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RoadLeg>(
      columnValues: columnValues(RoadLeg.t.updateTable),
      where: where(RoadLeg.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RoadLeg.t),
      orderByList: orderByList?.call(RoadLeg.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RoadLeg]s in the list and returns the deleted rows.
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
  Future<List<RoadLeg>> delete(
    _is.DatabaseSession session,
    List<RoadLeg> rows, {
    _is.OrderByBuilder<RoadLegTable>? orderBy,
    _is.OrderByListBuilder<RoadLegTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RoadLeg>(
      rows,
      orderBy: orderBy?.call(RoadLeg.t),
      orderByList: orderByList?.call(RoadLeg.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RoadLeg].
  Future<RoadLeg> deleteRow(
    _is.DatabaseSession session,
    RoadLeg row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RoadLeg>(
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
  Future<List<RoadLeg>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RoadLegTable> where,
    _is.OrderByBuilder<RoadLegTable>? orderBy,
    _is.OrderByListBuilder<RoadLegTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RoadLeg>(
      where: where(RoadLeg.t),
      orderBy: orderBy?.call(RoadLeg.t),
      orderByList: orderByList?.call(RoadLeg.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoadLegTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RoadLeg>(
      where: where?.call(RoadLeg.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RoadLeg] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RoadLegTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RoadLeg>(
      where: where(RoadLeg.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
