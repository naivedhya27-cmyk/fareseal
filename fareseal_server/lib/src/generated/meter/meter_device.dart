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

/// A phone that acts as a meter. Its private key never leaves it, so only the public half is here.
abstract class MeterDevice
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  MeterDevice._({
    this.id,
    required this.vehicleId,
    required this.code,
    required this.publicKey,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory MeterDevice({
    int? id,
    required int vehicleId,
    required String code,
    required String publicKey,
    DateTime? createdAt,
  }) = _MeterDeviceImpl;

  factory MeterDevice.fromJson(Map<String, dynamic> jsonSerialization) {
    return MeterDevice(
      id: jsonSerialization['id'] as int?,
      vehicleId: jsonSerialization['vehicleId'] as int,
      code: jsonSerialization['code'] as String,
      publicKey: jsonSerialization['publicKey'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = MeterDeviceTable();

  static const db = MeterDeviceRepository._();

  @override
  int? id;

  int vehicleId;

  /// FS- and ten characters taken from the public key.
  String code;

  /// 32 bytes in base64.
  String publicKey;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [MeterDevice]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MeterDevice copyWith({
    int? id,
    int? vehicleId,
    String? code,
    String? publicKey,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MeterDevice',
      if (id != null) 'id': id,
      'vehicleId': vehicleId,
      'code': code,
      'publicKey': publicKey,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static MeterDeviceInclude include() {
    return MeterDeviceInclude._();
  }

  static MeterDeviceIncludeList includeList({
    _is.WhereExpressionBuilder<MeterDeviceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MeterDeviceTable>? orderBy,
    _is.OrderByListBuilder<MeterDeviceTable>? orderByList,
    MeterDeviceInclude? include,
  }) {
    return MeterDeviceIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MeterDevice.t),
      orderByList: orderByList?.call(MeterDevice.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MeterDeviceImpl extends MeterDevice {
  _MeterDeviceImpl({
    int? id,
    required int vehicleId,
    required String code,
    required String publicKey,
    DateTime? createdAt,
  }) : super._(
         id: id,
         vehicleId: vehicleId,
         code: code,
         publicKey: publicKey,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [MeterDevice]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MeterDevice copyWith({
    Object? id = _Undefined,
    int? vehicleId,
    String? code,
    String? publicKey,
    DateTime? createdAt,
  }) {
    return MeterDevice(
      id: id is int? ? id : this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      code: code ?? this.code,
      publicKey: publicKey ?? this.publicKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class MeterDeviceUpdateTable extends _is.UpdateTable<MeterDeviceTable> {
  MeterDeviceUpdateTable(super.table);

  _is.ColumnValue<int, int> vehicleId(int value) => _is.ColumnValue(
    table.vehicleId,
    value,
  );

  _is.ColumnValue<String, String> code(String value) => _is.ColumnValue(
    table.code,
    value,
  );

  _is.ColumnValue<String, String> publicKey(String value) => _is.ColumnValue(
    table.publicKey,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class MeterDeviceTable extends _is.Table<int?> {
  MeterDeviceTable({super.tableRelation}) : super(tableName: 'meter_device') {
    updateTable = MeterDeviceUpdateTable(this);
    vehicleId = _is.ColumnInt(
      'vehicleId',
      this,
    );
    code = _is.ColumnString(
      'code',
      this,
    );
    publicKey = _is.ColumnString(
      'publicKey',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final MeterDeviceUpdateTable updateTable;

  late final _is.ColumnInt vehicleId;

  /// FS- and ten characters taken from the public key.
  late final _is.ColumnString code;

  /// 32 bytes in base64.
  late final _is.ColumnString publicKey;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    vehicleId,
    code,
    publicKey,
    createdAt,
  ];
}

class MeterDeviceInclude extends _is.IncludeObject {
  MeterDeviceInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => MeterDevice.t;
}

class MeterDeviceIncludeList extends _is.IncludeList {
  MeterDeviceIncludeList._({
    _is.WhereExpressionBuilder<MeterDeviceTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MeterDevice.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => MeterDevice.t;
}

class MeterDeviceRepository {
  const MeterDeviceRepository._();

  /// Returns a list of [MeterDevice]s matching the given query parameters.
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
  Future<List<MeterDevice>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MeterDeviceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MeterDeviceTable>? orderBy,
    _is.OrderByListBuilder<MeterDeviceTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MeterDevice>(
      where: where?.call(MeterDevice.t),
      orderBy: orderBy?.call(MeterDevice.t),
      orderByList: orderByList?.call(MeterDevice.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [MeterDevice]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `MeterDevice.t`.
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
  _ida.Stream<List<MeterDevice>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MeterDeviceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MeterDeviceTable>? orderBy,
    _is.OrderByListBuilder<MeterDeviceTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<MeterDevice>(
      where: where?.call(MeterDevice.t),
      orderBy: orderBy?.call(MeterDevice.t),
      orderByList: orderByList?.call(MeterDevice.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [MeterDevice] matching the given query parameters.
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
  Future<MeterDevice?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MeterDeviceTable>? where,
    int? offset,
    _is.OrderByBuilder<MeterDeviceTable>? orderBy,
    _is.OrderByListBuilder<MeterDeviceTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MeterDevice>(
      where: where?.call(MeterDevice.t),
      orderBy: orderBy?.call(MeterDevice.t),
      orderByList: orderByList?.call(MeterDevice.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MeterDevice] by its [id] or null if no such row exists.
  Future<MeterDevice?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MeterDevice>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MeterDevice]s in the list and returns the inserted rows.
  ///
  /// The returned [MeterDevice]s will have their `id` fields set.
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
  Future<List<MeterDevice>> insert(
    _is.DatabaseSession session,
    List<MeterDevice> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MeterDevice>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MeterDevice] and returns the inserted row.
  ///
  /// The returned [MeterDevice] will have its `id` field set.
  Future<MeterDevice> insertRow(
    _is.DatabaseSession session,
    MeterDevice row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<MeterDevice>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [MeterDevice]s in the list and returns the resulting rows.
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
  /// The returned [MeterDevice]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MeterDevice>> upsert(
    _is.DatabaseSession session,
    List<MeterDevice> rows, {
    required _is.ColumnSelections<MeterDeviceTable> conflictColumns,
    _is.ColumnSelections<MeterDeviceTable>? updateColumns,
    _is.WhereExpressionBuilder<MeterDeviceTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MeterDevice>(
      rows,
      conflictColumns: conflictColumns(MeterDevice.t),
      updateColumns: updateColumns?.call(MeterDevice.t),
      updateWhere: updateWhere?.call(MeterDevice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MeterDevice] and returns the resulting row.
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
  /// The returned [MeterDevice] will have its `id` field set.
  Future<MeterDevice?> upsertRow(
    _is.DatabaseSession session,
    MeterDevice row, {
    required _is.ColumnSelections<MeterDeviceTable> conflictColumns,
    _is.ColumnSelections<MeterDeviceTable>? updateColumns,
    _is.WhereExpressionBuilder<MeterDeviceTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MeterDevice>(
      row,
      conflictColumns: conflictColumns(MeterDevice.t),
      updateColumns: updateColumns?.call(MeterDevice.t),
      updateWhere: updateWhere?.call(MeterDevice.t),
      transaction: transaction,
    );
  }

  /// Updates all [MeterDevice]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MeterDevice>> update(
    _is.DatabaseSession session,
    List<MeterDevice> rows, {
    _is.ColumnSelections<MeterDeviceTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MeterDevice>(
      rows,
      columns: columns?.call(MeterDevice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MeterDevice]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MeterDevice> updateRow(
    _is.DatabaseSession session,
    MeterDevice row, {
    _is.ColumnSelections<MeterDeviceTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<MeterDevice>(
      row,
      columns: columns?.call(MeterDevice.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MeterDevice] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MeterDevice?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<MeterDeviceUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<MeterDevice>(
      id,
      columnValues: columnValues(MeterDevice.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MeterDevice]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MeterDevice>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<MeterDeviceUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<MeterDeviceTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MeterDeviceTable>? orderBy,
    _is.OrderByListBuilder<MeterDeviceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MeterDevice>(
      columnValues: columnValues(MeterDevice.t.updateTable),
      where: where(MeterDevice.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MeterDevice.t),
      orderByList: orderByList?.call(MeterDevice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MeterDevice]s in the list and returns the deleted rows.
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
  Future<List<MeterDevice>> delete(
    _is.DatabaseSession session,
    List<MeterDevice> rows, {
    _is.OrderByBuilder<MeterDeviceTable>? orderBy,
    _is.OrderByListBuilder<MeterDeviceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MeterDevice>(
      rows,
      orderBy: orderBy?.call(MeterDevice.t),
      orderByList: orderByList?.call(MeterDevice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MeterDevice].
  Future<MeterDevice> deleteRow(
    _is.DatabaseSession session,
    MeterDevice row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MeterDevice>(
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
  Future<List<MeterDevice>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MeterDeviceTable> where,
    _is.OrderByBuilder<MeterDeviceTable>? orderBy,
    _is.OrderByListBuilder<MeterDeviceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MeterDevice>(
      where: where(MeterDevice.t),
      orderBy: orderBy?.call(MeterDevice.t),
      orderByList: orderByList?.call(MeterDevice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MeterDeviceTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<MeterDevice>(
      where: where?.call(MeterDevice.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MeterDevice] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MeterDeviceTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MeterDevice>(
      where: where(MeterDevice.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
