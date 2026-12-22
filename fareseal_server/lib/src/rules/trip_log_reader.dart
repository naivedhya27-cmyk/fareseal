/// Reads a trip's event log: km driven, minutes waited, minutes of oxygen.
///
/// Twin of `readLog` in `web/static/js/rules.js`.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'fare_rules.dart';

/// The kinds of event a phone may write. `board` is written by the server.
abstract final class EventType {
  static const board = 'board';
  static const fix = 'fix';
  static const wait = 'wait';
  static const go = 'go';
  static const oxygenOn = 'o2on';
  static const oxygenOff = 'o2off';
  static const drop = 'drop';
  static const all = {board, fix, wait, go, oxygenOn, oxygenOff, drop};
}

/// A fix less exact than this is logged but not measured.
const double worstAccuracy = 50;

/// Waiting ends by itself once the ambulance is this far from where it stopped.
const double waitRadius = 150;

/// A silence longer than this, with the ambulance far away after it, is noted.
const int gapSeconds = 120;
const double gapMetres = 1000;

class LogProblem implements Exception {
  const LogProblem(this.message);
  final String message;
  @override
  String toString() => message;
}

/// One event, checked.
class TripEvent {
  const TripEvent(this.seq, this.type, this.t, this.fix, this.accuracy);

  final int seq;
  final String type;

  /// Unix seconds on the phone's own clock.
  final int t;
  final Fix? fix;
  final double? accuracy;

  /// Reads one line, refusing anything a phone would not write.
  static TripEvent parse(String line) {
    if (line.length > 1200) throw const LogProblem('line too long');
    final Object? j;
    try {
      j = jsonDecode(line);
    } on FormatException {
      throw const LogProblem('a line is not JSON');
    }
    if (j is! Map<String, dynamic>) throw const LogProblem('not an event');
    final seq = j['seq'];
    final type = j['type'];
    final t = j['t'];
    if (seq is! int || seq < 0) throw const LogProblem('bad seq');
    if (type is! String || !EventType.all.contains(type)) {
      throw const LogProblem('unknown event');
    }
    if (t is! int || t < 1577836800 || t > 4102444800) {
      throw const LogProblem('bad time');
    }
    if (type != EventType.fix) return TripEvent(seq, type, t, null, null);
    final lat = j['lat'];
    final lon = j['lon'];
    final acc = j['acc'];
    if (lat is! num || lon is! num || lat.abs() > 90 || lon.abs() > 180) {
      throw const LogProblem('bad position');
    }
    if (acc != null && (acc is! num || acc < 0)) {
      throw const LogProblem('bad accuracy');
    }
    return TripEvent(
      seq,
      type,
      t,
      Fix(lon.toDouble(), lat.toDouble()),
      (acc as num?)?.toDouble(),
    );
  }
}

/// What a log says about the trip.
class TripReading {
  const TripReading({
    required this.kmDriven,
    required this.kmNaive,
    required this.waitMinutes,
    required this.oxygenMinutes,
    required this.start,
    required this.end,
    required this.stops,
    required this.track,
    required this.seconds,
    required this.hasGap,
  });

  final double kmDriven;
  final double kmNaive;
  final int waitMinutes;
  final int oxygenMinutes;
  final Fix? start;
  final Fix? end;

  /// Where the ambulance waited for at least five minutes on the way.
  final List<Fix> stops;
  final List<Fix> track;
  final int seconds;
  final bool hasGap;
}

/// Reads [events] in order. Waiting and oxygen are counted in whole minutes,
/// rounded down.
TripReading readLog(List<TripEvent> events) {
  final track = <Fix>[];
  final stops = <Fix>[];
  var waitSeconds = 0;
  var oxygenSeconds = 0;
  int? waitFrom;
  Fix? waitAt;
  int? oxygenFrom;
  int? lastFixTime;
  var hasGap = false;

  void endWait(int t) {
    final from = waitFrom;
    if (from == null) return;
    final seconds = math.max(0, t - from);
    waitSeconds += seconds;
    if (seconds >= 300 && waitAt != null) stops.add(waitAt!);
    waitFrom = null;
    waitAt = null;
  }

  for (final e in events) {
    switch (e.type) {
      case EventType.fix:
        if ((e.accuracy ?? 0) > worstAccuracy) continue;
        final here = e.fix!;
        if (waitFrom != null) {
          waitAt ??= here;
          if (metresBetween(waitAt!, here) > waitRadius) endWait(e.t);
        }
        if (lastFixTime != null &&
            e.t - lastFixTime > gapSeconds &&
            metresBetween(track.last, here) > gapMetres) {
          hasGap = true;
        }
        lastFixTime = e.t;
        track.add(here);
      case EventType.wait:
        if (waitFrom == null) {
          waitFrom = e.t;
          waitAt = track.isEmpty ? null : track.last;
        }
      case EventType.go:
        endWait(e.t);
      case EventType.oxygenOn:
        oxygenFrom ??= e.t;
      case EventType.oxygenOff:
        if (oxygenFrom != null) {
          oxygenSeconds += math.max(0, e.t - oxygenFrom);
          oxygenFrom = null;
        }
    }
  }
  final last = events.isEmpty ? 0 : events.last.t;
  endWait(last);
  if (oxygenFrom != null) oxygenSeconds += math.max(0, last - oxygenFrom);

  return TripReading(
    kmDriven: roundTo(meterKm(track), 3),
    kmNaive: roundTo(naiveKm(track), 3),
    waitMinutes: waitSeconds ~/ 60,
    oxygenMinutes: oxygenSeconds ~/ 60,
    start: track.isEmpty ? null : track.first,
    end: track.isEmpty ? null : track.last,
    stops: stops,
    track: track,
    seconds: events.isEmpty ? 0 : last - events.first.t,
    hasGap: hasGap,
  );
}
