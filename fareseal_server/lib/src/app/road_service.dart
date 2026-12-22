import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../rules/fare_rules.dart';

/// Road distances from OSRM on OpenStreetMap data.
///
/// Answers are kept in the database, and new questions go out one at a time
/// with a second between them, as the public server asks.
abstract final class RoadService {
  /// A city that runs its own OSRM names it here.
  static final _host =
      Platform.environment['OSRM_HOST'] ?? 'router.project-osrm.org';
  static const _pause = Duration(milliseconds: 1100);
  static Future<void> _queue = Future.value();

  /// Who is asked for a road that is not in the database yet: km and minutes.
  /// Tests put their own answer here.
  static Future<(double, double)?> Function(Session, List<Fix>) source = _fetch;

  static String _key(List<Fix> points) => points
      .map((p) => '${p.lat.toStringAsFixed(4)},${p.lon.toStringAsFixed(4)}')
      .join(';');

  /// Km along the fastest road through [points] in order, or null if nobody
  /// can say right now.
  static Future<double?> km(Session session, List<Fix> points) async {
    if (points.length < 2) return null;
    final key = _key(points);
    final known = await RoadLeg.db.findFirstRow(
      session,
      where: (t) => t.points.equals(key),
    );
    if (known != null) return known.km;

    final answer = await _ask(session, points);
    if (answer == null) return null;
    await remember(session, points, answer.$1, answer.$2);
    return answer.$1;
  }

  /// Keeps a distance that is already known, such as a replay's.
  static Future<void> remember(
    Session session,
    List<Fix> points,
    double km,
    double minutes,
  ) => RoadLeg.db.insert(session, [
    RoadLeg(points: _key(points), km: km, minutes: minutes),
  ], ignoreConflicts: true);

  static Future<(double, double)?> _ask(Session session, List<Fix> points) {
    final done = Completer<(double, double)?>();
    _queue = _queue.then((_) async {
      done.complete(await source(session, points));
      await Future<void>.delayed(_pause);
    });
    return done.future;
  }

  static Future<(double, double)?> _fetch(
    Session session,
    List<Fix> points,
  ) async {
    final path = points
        .map((p) => '${p.lon.toStringAsFixed(6)},${p.lat.toStringAsFixed(6)}')
        .join(';');
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 5)
      ..userAgent = 'FareSeal/1.0 (ambulance fare meter prototype)';
    try {
      final request = await client.getUrl(
        Uri.https(_host, '/route/v1/driving/$path', {'overview': 'false'}),
      );
      final response = await request.close().timeout(
        const Duration(seconds: 8),
      );
      final text = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final j = jsonDecode(text) as Map<String, dynamic>;
      final route = (j['routes'] as List).first as Map<String, dynamic>;
      return (
        roundTo((route['distance'] as num) / 1000, 3),
        roundTo((route['duration'] as num) / 60, 2),
      );
    } on Object catch (e) {
      session.log('Road distance not available: $e', level: LogLevel.warning);
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
