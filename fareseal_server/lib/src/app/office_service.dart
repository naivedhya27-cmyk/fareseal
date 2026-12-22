import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../rules/receipt.dart';
import 'accounts.dart';
import 'app_data.dart';
import 'meter_service.dart';

/// What the transport office sees: fares, flags and families' reports, never
/// a GPS track. The track opens only with the receipt link the family holds.
abstract final class OfficeService {
  static const _rows = 300;

  /// A trip opened longer ago than this and never sealed is listed.
  static const _overdue = Duration(hours: 3);

  static Future<Map<String, Object?>> overview(
    Session session,
    Vehicle viewer,
  ) async {
    final trips = await Trip.db.find(
      session,
      where: (t) => t.state.equals(TripState.sealed),
      orderBy: (t) => t.sealedAt.desc(),
      limit: _rows,
    );
    final open = await Trip.db.find(
      session,
      where: (t) =>
          t.state.notEquals(TripState.sealed) &
          (t.lastSeenAt < DateTime.now().toUtc().subtract(_overdue)),
      orderBy: (t) => t.startedAt.desc(),
      limit: _rows,
    );
    final reports = {
      for (final r in await OverchargeReport.db.find(
        session,
        where: (t) => t.tripId.inSet({for (final t in trips) t.id!}),
      ))
        r.tripId: r.asked,
    };
    final vehicles = {
      for (final v in await Vehicle.db.find(
        session,
        where: (t) => t.id.inSet({
          for (final t in [...trips, ...open]) t.vehicleId,
        }),
      ))
        v.id!: v,
    };
    final masked = viewer.role != Role.authority;

    Map<String, Object?> row(Trip t) {
      final card = AppData.instance.cards[t.cardId];
      final v = vehicles[t.vehicleId];
      final asked = reports[t.id];
      return {
        'receipt': t.receiptNo,
        'vehicle': v == null ? '' : (masked ? maskPlate(v.regNo) : v.regNo),
        'operator': masked ? null : v?.operatorName,
        'region': card?.regionCode,
        'class': card?.vehicleClass,
        'from': t.fromName,
        'to': t.toName,
        'started': indiaTime(t.startedAt),
        'sealed': t.sealedAt == null ? null : indiaTime(t.sealedAt!),
        'km_driven': t.kmDriven,
        'km_billed': t.kmBilled,
        'total': t.total,
        'cap_saved': t.capSaved ?? 0,
        'asked': asked,
        'notes': t.notes,
        'replay': t.replay,
      };
    }

    double sum(Iterable<double?> xs) => xs.fold(0, (a, b) => a + (b ?? 0));
    final real = trips.where((t) => !t.replay);
    return {
      'masked': masked,
      'sealed': trips.length,
      'live': real.length,
      'billed': sum(trips.map((t) => t.total)),
      'cap_saved': sum(trips.map((t) => t.capSaved)),
      'reports': reports.length,
      'over_asked': sum([
        for (final t in trips)
          if (reports[t.id] != null) reports[t.id]! - t.total!,
      ]),
      'trips': [for (final t in trips) row(t)],
      'open': [for (final t in open) row(t)],
    };
  }

  /// KL01AB1234 becomes KL01····34.
  static String maskPlate(String plate) => plate.length < 7
      ? '····'
      : '${plate.substring(0, 4)}····${plate.substring(plate.length - 2)}';

  /// The same rows for a spreadsheet.
  static Future<String> csv(Session session, Vehicle viewer) async {
    final o = await overview(session, viewer);
    const columns = [
      'receipt',
      'vehicle',
      'operator',
      'region',
      'class',
      'from',
      'to',
      'started',
      'sealed',
      'km_driven',
      'km_billed',
      'total',
      'cap_saved',
      'asked',
      'notes',
      'replay',
    ];
    String cell(Object? v) {
      var s = v is List ? v.join(' ') : '${v ?? ''}';
      // A cell that starts like a formula is made plain text.
      if (RegExp(r'^[=+\-@\t]').hasMatch(s) && v is! num) s = "'$s";
      return '"${s.replaceAll('"', '""')}"';
    }

    return [
      columns.join(','),
      for (final r in o['trips']! as List)
        columns.map((c) => cell((r as Map)[c])).join(','),
    ].join('\r\n');
  }
}
