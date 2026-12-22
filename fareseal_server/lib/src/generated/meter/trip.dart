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
import 'package:fareseal_server/src/generated/protocol.dart' as _idavvuie;
import 'package:serverpod/serverpod.dart' as _is;

/// One ambulance trip, from boarding to the sealed receipt.
abstract class Trip implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Trip._({
    this.id,
    required this.token,
    required this.receiptNo,
    required this.vehicleId,
    required this.deviceId,
    required this.cardId,
    required this.state,
    required this.replay,
    required this.fromName,
    required this.toName,
    required this.concession,
    this.plannedGoKm,
    this.plannedBackKm,
    required this.chainHead,
    required this.lastSeq,
    required this.lastT,
    DateTime? startedAt,
    DateTime? lastSeenAt,
    this.sealedAt,
    this.receiptText,
    this.signature,
    this.total,
    this.kmDriven,
    this.kmBilled,
    this.capSaved,
    required this.notes,
  }) : startedAt = startedAt ?? DateTime.now(),
       lastSeenAt = lastSeenAt ?? DateTime.now();

  factory Trip({
    int? id,
    required String token,
    required String receiptNo,
    required int vehicleId,
    required int deviceId,
    required String cardId,
    required String state,
    required bool replay,
    required String fromName,
    required String toName,
    required String concession,
    double? plannedGoKm,
    double? plannedBackKm,
    required String chainHead,
    required int lastSeq,
    required int lastT,
    DateTime? startedAt,
    DateTime? lastSeenAt,
    DateTime? sealedAt,
    String? receiptText,
    String? signature,
    double? total,
    double? kmDriven,
    double? kmBilled,
    double? capSaved,
    required List<String> notes,
  }) = _TripImpl;

  factory Trip.fromJson(Map<String, dynamic> jsonSerialization) {
    return Trip(
      id: jsonSerialization['id'] as int?,
      token: jsonSerialization['token'] as String,
      receiptNo: jsonSerialization['receiptNo'] as String,
      vehicleId: jsonSerialization['vehicleId'] as int,
      deviceId: jsonSerialization['deviceId'] as int,
      cardId: jsonSerialization['cardId'] as String,
      state: jsonSerialization['state'] as String,
      replay: _is.BoolJsonExtension.fromJson(jsonSerialization['replay']),
      fromName: jsonSerialization['fromName'] as String,
      toName: jsonSerialization['toName'] as String,
      concession: jsonSerialization['concession'] as String,
      plannedGoKm: (jsonSerialization['plannedGoKm'] as num?)?.toDouble(),
      plannedBackKm: (jsonSerialization['plannedBackKm'] as num?)?.toDouble(),
      chainHead: jsonSerialization['chainHead'] as String,
      lastSeq: jsonSerialization['lastSeq'] as int,
      lastT: jsonSerialization['lastT'] as int,
      startedAt: jsonSerialization['startedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['startedAt']),
      lastSeenAt: jsonSerialization['lastSeenAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['lastSeenAt']),
      sealedAt: jsonSerialization['sealedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['sealedAt']),
      receiptText: jsonSerialization['receiptText'] as String?,
      signature: jsonSerialization['signature'] as String?,
      total: (jsonSerialization['total'] as num?)?.toDouble(),
      kmDriven: (jsonSerialization['kmDriven'] as num?)?.toDouble(),
      kmBilled: (jsonSerialization['kmBilled'] as num?)?.toDouble(),
      capSaved: (jsonSerialization['capSaved'] as num?)?.toDouble(),
      notes: _idavvuie.Protocol().deserialize<List<String>>(
        jsonSerialization['notes'],
      ),
    );
  }

  static final t = TripTable();

  static const db = TripRepository._();

  @override
  int? id;

  /// Random, and the only way to open the receipt.
  String token;

  /// The short number printed on the receipt.
  String receiptNo;

  int vehicleId;

  int deviceId;

  String cardId;

  /// running, closing or sealed.
  String state;

  /// True for a real road played with a simulated GPS signal.
  bool replay;

  String fromName;

  String toName;

  String concession;

  /// Road km between the two places when the trip was opened, if they were known.
  double? plannedGoKm;

  double? plannedBackKm;

  /// The SHA-256 chain so far.
  String chainHead;

  int lastSeq;

  /// The phone's clock at the last event, in Unix seconds. It may not run backwards.
  int lastT;

  DateTime startedAt;

  DateTime lastSeenAt;

  DateTime? sealedAt;

  /// The receipt exactly as the phone signed it.
  String? receiptText;

  String? signature;

  double? total;

  double? kmDriven;

  double? kmBilled;

  /// Rupees the route cap took off this trip.
  double? capSaved;

  List<String> notes;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Trip]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Trip copyWith({
    int? id,
    String? token,
    String? receiptNo,
    int? vehicleId,
    int? deviceId,
    String? cardId,
    String? state,
    bool? replay,
    String? fromName,
    String? toName,
    String? concession,
    double? plannedGoKm,
    double? plannedBackKm,
    String? chainHead,
    int? lastSeq,
    int? lastT,
    DateTime? startedAt,
    DateTime? lastSeenAt,
    DateTime? sealedAt = const _is.$UndefinedDateTime(),
    String? receiptText,
    String? signature,
    double? total,
    double? kmDriven,
    double? kmBilled,
    double? capSaved,
    List<String>? notes,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Trip',
      if (id != null) 'id': id,
      'token': token,
      'receiptNo': receiptNo,
      'vehicleId': vehicleId,
      'deviceId': deviceId,
      'cardId': cardId,
      'state': state,
      'replay': replay,
      'fromName': fromName,
      'toName': toName,
      'concession': concession,
      if (plannedGoKm != null) 'plannedGoKm': plannedGoKm,
      if (plannedBackKm != null) 'plannedBackKm': plannedBackKm,
      'chainHead': chainHead,
      'lastSeq': lastSeq,
      'lastT': lastT,
      'startedAt': startedAt.toJson(),
      'lastSeenAt': lastSeenAt.toJson(),
      if (sealedAt != null) 'sealedAt': sealedAt?.toJson(),
      if (receiptText != null) 'receiptText': receiptText,
      if (signature != null) 'signature': signature,
      if (total != null) 'total': total,
      if (kmDriven != null) 'kmDriven': kmDriven,
      if (kmBilled != null) 'kmBilled': kmBilled,
      if (capSaved != null) 'capSaved': capSaved,
      'notes': notes.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static TripInclude include() {
    return TripInclude._();
  }

  static TripIncludeList includeList({
    _is.WhereExpressionBuilder<TripTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripTable>? orderBy,
    _is.OrderByListBuilder<TripTable>? orderByList,
    TripInclude? include,
  }) {
    return TripIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Trip.t),
      orderByList: orderByList?.call(Trip.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TripImpl extends Trip {
  _TripImpl({
    int? id,
    required String token,
    required String receiptNo,
    required int vehicleId,
    required int deviceId,
    required String cardId,
    required String state,
    required bool replay,
    required String fromName,
    required String toName,
    required String concession,
    double? plannedGoKm,
    double? plannedBackKm,
    required String chainHead,
    required int lastSeq,
    required int lastT,
    DateTime? startedAt,
    DateTime? lastSeenAt,
    DateTime? sealedAt,
    String? receiptText,
    String? signature,
    double? total,
    double? kmDriven,
    double? kmBilled,
    double? capSaved,
    required List<String> notes,
  }) : super._(
         id: id,
         token: token,
         receiptNo: receiptNo,
         vehicleId: vehicleId,
         deviceId: deviceId,
         cardId: cardId,
         state: state,
         replay: replay,
         fromName: fromName,
         toName: toName,
         concession: concession,
         plannedGoKm: plannedGoKm,
         plannedBackKm: plannedBackKm,
         chainHead: chainHead,
         lastSeq: lastSeq,
         lastT: lastT,
         startedAt: startedAt,
         lastSeenAt: lastSeenAt,
         sealedAt: sealedAt,
         receiptText: receiptText,
         signature: signature,
         total: total,
         kmDriven: kmDriven,
         kmBilled: kmBilled,
         capSaved: capSaved,
         notes: notes,
       );

  /// Returns a shallow copy of this [Trip]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Trip copyWith({
    Object? id = _Undefined,
    String? token,
    String? receiptNo,
    int? vehicleId,
    int? deviceId,
    String? cardId,
    String? state,
    bool? replay,
    String? fromName,
    String? toName,
    String? concession,
    Object? plannedGoKm = _Undefined,
    Object? plannedBackKm = _Undefined,
    String? chainHead,
    int? lastSeq,
    int? lastT,
    DateTime? startedAt,
    DateTime? lastSeenAt,
    DateTime? sealedAt = const _is.$UndefinedDateTime(),
    Object? receiptText = _Undefined,
    Object? signature = _Undefined,
    Object? total = _Undefined,
    Object? kmDriven = _Undefined,
    Object? kmBilled = _Undefined,
    Object? capSaved = _Undefined,
    List<String>? notes,
  }) {
    return Trip(
      id: id is int? ? id : this.id,
      token: token ?? this.token,
      receiptNo: receiptNo ?? this.receiptNo,
      vehicleId: vehicleId ?? this.vehicleId,
      deviceId: deviceId ?? this.deviceId,
      cardId: cardId ?? this.cardId,
      state: state ?? this.state,
      replay: replay ?? this.replay,
      fromName: fromName ?? this.fromName,
      toName: toName ?? this.toName,
      concession: concession ?? this.concession,
      plannedGoKm: plannedGoKm is double? ? plannedGoKm : this.plannedGoKm,
      plannedBackKm: plannedBackKm is double?
          ? plannedBackKm
          : this.plannedBackKm,
      chainHead: chainHead ?? this.chainHead,
      lastSeq: lastSeq ?? this.lastSeq,
      lastT: lastT ?? this.lastT,
      startedAt: startedAt ?? this.startedAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      sealedAt: sealedAt is _is.UndefinedSentinel ? this.sealedAt : sealedAt,
      receiptText: receiptText is String? ? receiptText : this.receiptText,
      signature: signature is String? ? signature : this.signature,
      total: total is double? ? total : this.total,
      kmDriven: kmDriven is double? ? kmDriven : this.kmDriven,
      kmBilled: kmBilled is double? ? kmBilled : this.kmBilled,
      capSaved: capSaved is double? ? capSaved : this.capSaved,
      notes: notes ?? this.notes.map((e0) => e0).toList(),
    );
  }
}

class TripUpdateTable extends _is.UpdateTable<TripTable> {
  TripUpdateTable(super.table);

  _is.ColumnValue<String, String> token(String value) => _is.ColumnValue(
    table.token,
    value,
  );

  _is.ColumnValue<String, String> receiptNo(String value) => _is.ColumnValue(
    table.receiptNo,
    value,
  );

  _is.ColumnValue<int, int> vehicleId(int value) => _is.ColumnValue(
    table.vehicleId,
    value,
  );

  _is.ColumnValue<int, int> deviceId(int value) => _is.ColumnValue(
    table.deviceId,
    value,
  );

  _is.ColumnValue<String, String> cardId(String value) => _is.ColumnValue(
    table.cardId,
    value,
  );

  _is.ColumnValue<String, String> state(String value) => _is.ColumnValue(
    table.state,
    value,
  );

  _is.ColumnValue<bool, bool> replay(bool value) => _is.ColumnValue(
    table.replay,
    value,
  );

  _is.ColumnValue<String, String> fromName(String value) => _is.ColumnValue(
    table.fromName,
    value,
  );

  _is.ColumnValue<String, String> toName(String value) => _is.ColumnValue(
    table.toName,
    value,
  );

  _is.ColumnValue<String, String> concession(String value) => _is.ColumnValue(
    table.concession,
    value,
  );

  _is.ColumnValue<double, double> plannedGoKm(double? value) => _is.ColumnValue(
    table.plannedGoKm,
    value,
  );

  _is.ColumnValue<double, double> plannedBackKm(double? value) =>
      _is.ColumnValue(
        table.plannedBackKm,
        value,
      );

  _is.ColumnValue<String, String> chainHead(String value) => _is.ColumnValue(
    table.chainHead,
    value,
  );

  _is.ColumnValue<int, int> lastSeq(int value) => _is.ColumnValue(
    table.lastSeq,
    value,
  );

  _is.ColumnValue<int, int> lastT(int value) => _is.ColumnValue(
    table.lastT,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> startedAt(DateTime value) =>
      _is.ColumnValue(
        table.startedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> lastSeenAt(DateTime value) =>
      _is.ColumnValue(
        table.lastSeenAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> sealedAt(DateTime? value) =>
      _is.ColumnValue(
        table.sealedAt,
        value,
      );

  _is.ColumnValue<String, String> receiptText(String? value) => _is.ColumnValue(
    table.receiptText,
    value,
  );

  _is.ColumnValue<String, String> signature(String? value) => _is.ColumnValue(
    table.signature,
    value,
  );

  _is.ColumnValue<double, double> total(double? value) => _is.ColumnValue(
    table.total,
    value,
  );

  _is.ColumnValue<double, double> kmDriven(double? value) => _is.ColumnValue(
    table.kmDriven,
    value,
  );

  _is.ColumnValue<double, double> kmBilled(double? value) => _is.ColumnValue(
    table.kmBilled,
    value,
  );

  _is.ColumnValue<double, double> capSaved(double? value) => _is.ColumnValue(
    table.capSaved,
    value,
  );

  _is.ColumnValue<List<String>, List<String>> notes(List<String> value) =>
      _is.ColumnValue(
        table.notes,
        value,
      );
}

class TripTable extends _is.Table<int?> {
  TripTable({super.tableRelation}) : super(tableName: 'trip') {
    updateTable = TripUpdateTable(this);
    token = _is.ColumnString(
      'token',
      this,
    );
    receiptNo = _is.ColumnString(
      'receiptNo',
      this,
    );
    vehicleId = _is.ColumnInt(
      'vehicleId',
      this,
    );
    deviceId = _is.ColumnInt(
      'deviceId',
      this,
    );
    cardId = _is.ColumnString(
      'cardId',
      this,
    );
    state = _is.ColumnString(
      'state',
      this,
    );
    replay = _is.ColumnBool(
      'replay',
      this,
    );
    fromName = _is.ColumnString(
      'fromName',
      this,
    );
    toName = _is.ColumnString(
      'toName',
      this,
    );
    concession = _is.ColumnString(
      'concession',
      this,
    );
    plannedGoKm = _is.ColumnDouble(
      'plannedGoKm',
      this,
    );
    plannedBackKm = _is.ColumnDouble(
      'plannedBackKm',
      this,
    );
    chainHead = _is.ColumnString(
      'chainHead',
      this,
    );
    lastSeq = _is.ColumnInt(
      'lastSeq',
      this,
    );
    lastT = _is.ColumnInt(
      'lastT',
      this,
    );
    startedAt = _is.ColumnDateTime(
      'startedAt',
      this,
      hasDefault: true,
    );
    lastSeenAt = _is.ColumnDateTime(
      'lastSeenAt',
      this,
      hasDefault: true,
    );
    sealedAt = _is.ColumnDateTime(
      'sealedAt',
      this,
    );
    receiptText = _is.ColumnString(
      'receiptText',
      this,
    );
    signature = _is.ColumnString(
      'signature',
      this,
    );
    total = _is.ColumnDouble(
      'total',
      this,
    );
    kmDriven = _is.ColumnDouble(
      'kmDriven',
      this,
    );
    kmBilled = _is.ColumnDouble(
      'kmBilled',
      this,
    );
    capSaved = _is.ColumnDouble(
      'capSaved',
      this,
    );
    notes = _is.ColumnSerializable<List<String>>(
      'notes',
      this,
    );
  }

  late final TripUpdateTable updateTable;

  /// Random, and the only way to open the receipt.
  late final _is.ColumnString token;

  /// The short number printed on the receipt.
  late final _is.ColumnString receiptNo;

  late final _is.ColumnInt vehicleId;

  late final _is.ColumnInt deviceId;

  late final _is.ColumnString cardId;

  /// running, closing or sealed.
  late final _is.ColumnString state;

  /// True for a real road played with a simulated GPS signal.
  late final _is.ColumnBool replay;

  late final _is.ColumnString fromName;

  late final _is.ColumnString toName;

  late final _is.ColumnString concession;

  /// Road km between the two places when the trip was opened, if they were known.
  late final _is.ColumnDouble plannedGoKm;

  late final _is.ColumnDouble plannedBackKm;

  /// The SHA-256 chain so far.
  late final _is.ColumnString chainHead;

  late final _is.ColumnInt lastSeq;

  /// The phone's clock at the last event, in Unix seconds. It may not run backwards.
  late final _is.ColumnInt lastT;

  late final _is.ColumnDateTime startedAt;

  late final _is.ColumnDateTime lastSeenAt;

  late final _is.ColumnDateTime sealedAt;

  /// The receipt exactly as the phone signed it.
  late final _is.ColumnString receiptText;

  late final _is.ColumnString signature;

  late final _is.ColumnDouble total;

  late final _is.ColumnDouble kmDriven;

  late final _is.ColumnDouble kmBilled;

  /// Rupees the route cap took off this trip.
  late final _is.ColumnDouble capSaved;

  late final _is.ColumnSerializable<List<String>> notes;

  @override
  List<_is.Column> get columns => [
    id,
    token,
    receiptNo,
    vehicleId,
    deviceId,
    cardId,
    state,
    replay,
    fromName,
    toName,
    concession,
    plannedGoKm,
    plannedBackKm,
    chainHead,
    lastSeq,
    lastT,
    startedAt,
    lastSeenAt,
    sealedAt,
    receiptText,
    signature,
    total,
    kmDriven,
    kmBilled,
    capSaved,
    notes,
  ];
}

class TripInclude extends _is.IncludeObject {
  TripInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Trip.t;
}

class TripIncludeList extends _is.IncludeList {
  TripIncludeList._({
    _is.WhereExpressionBuilder<TripTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Trip.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Trip.t;
}

class TripRepository {
  const TripRepository._();

  /// Returns a list of [Trip]s matching the given query parameters.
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
  Future<List<Trip>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripTable>? orderBy,
    _is.OrderByListBuilder<TripTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Trip>(
      where: where?.call(Trip.t),
      orderBy: orderBy?.call(Trip.t),
      orderByList: orderByList?.call(Trip.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Trip]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Trip.t`.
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
  _ida.Stream<List<Trip>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripTable>? orderBy,
    _is.OrderByListBuilder<TripTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Trip>(
      where: where?.call(Trip.t),
      orderBy: orderBy?.call(Trip.t),
      orderByList: orderByList?.call(Trip.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Trip] matching the given query parameters.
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
  Future<Trip?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripTable>? where,
    int? offset,
    _is.OrderByBuilder<TripTable>? orderBy,
    _is.OrderByListBuilder<TripTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Trip>(
      where: where?.call(Trip.t),
      orderBy: orderBy?.call(Trip.t),
      orderByList: orderByList?.call(Trip.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Trip] by its [id] or null if no such row exists.
  Future<Trip?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Trip>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Trip]s in the list and returns the inserted rows.
  ///
  /// The returned [Trip]s will have their `id` fields set.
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
  Future<List<Trip>> insert(
    _is.DatabaseSession session,
    List<Trip> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Trip>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Trip] and returns the inserted row.
  ///
  /// The returned [Trip] will have its `id` field set.
  Future<Trip> insertRow(
    _is.DatabaseSession session,
    Trip row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Trip>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Trip]s in the list and returns the resulting rows.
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
  /// The returned [Trip]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Trip>> upsert(
    _is.DatabaseSession session,
    List<Trip> rows, {
    required _is.ColumnSelections<TripTable> conflictColumns,
    _is.ColumnSelections<TripTable>? updateColumns,
    _is.WhereExpressionBuilder<TripTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Trip>(
      rows,
      conflictColumns: conflictColumns(Trip.t),
      updateColumns: updateColumns?.call(Trip.t),
      updateWhere: updateWhere?.call(Trip.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Trip] and returns the resulting row.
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
  /// The returned [Trip] will have its `id` field set.
  Future<Trip?> upsertRow(
    _is.DatabaseSession session,
    Trip row, {
    required _is.ColumnSelections<TripTable> conflictColumns,
    _is.ColumnSelections<TripTable>? updateColumns,
    _is.WhereExpressionBuilder<TripTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Trip>(
      row,
      conflictColumns: conflictColumns(Trip.t),
      updateColumns: updateColumns?.call(Trip.t),
      updateWhere: updateWhere?.call(Trip.t),
      transaction: transaction,
    );
  }

  /// Updates all [Trip]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Trip>> update(
    _is.DatabaseSession session,
    List<Trip> rows, {
    _is.ColumnSelections<TripTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Trip>(
      rows,
      columns: columns?.call(Trip.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Trip]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Trip> updateRow(
    _is.DatabaseSession session,
    Trip row, {
    _is.ColumnSelections<TripTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Trip>(
      row,
      columns: columns?.call(Trip.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Trip] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Trip?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<TripUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Trip>(
      id,
      columnValues: columnValues(Trip.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Trip]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Trip>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<TripUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<TripTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TripTable>? orderBy,
    _is.OrderByListBuilder<TripTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Trip>(
      columnValues: columnValues(Trip.t.updateTable),
      where: where(Trip.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Trip.t),
      orderByList: orderByList?.call(Trip.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Trip]s in the list and returns the deleted rows.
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
  Future<List<Trip>> delete(
    _is.DatabaseSession session,
    List<Trip> rows, {
    _is.OrderByBuilder<TripTable>? orderBy,
    _is.OrderByListBuilder<TripTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Trip>(
      rows,
      orderBy: orderBy?.call(Trip.t),
      orderByList: orderByList?.call(Trip.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Trip].
  Future<Trip> deleteRow(
    _is.DatabaseSession session,
    Trip row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Trip>(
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
  Future<List<Trip>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TripTable> where,
    _is.OrderByBuilder<TripTable>? orderBy,
    _is.OrderByListBuilder<TripTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Trip>(
      where: where(Trip.t),
      orderBy: orderBy?.call(Trip.t),
      orderByList: orderByList?.call(Trip.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TripTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Trip>(
      where: where?.call(Trip.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Trip] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TripTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Trip>(
      where: where(Trip.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
