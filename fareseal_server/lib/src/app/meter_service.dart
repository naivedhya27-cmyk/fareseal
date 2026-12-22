import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../rules/fare_rules.dart';
import '../rules/receipt.dart';
import '../rules/seal.dart';
import '../rules/trip_log_reader.dart';
import 'accounts.dart';
import 'api_error.dart';
import 'app_data.dart';
import 'road_service.dart';

abstract final class TripState {
  static const running = 'running';
  static const closing = 'closing';
  static const sealed = 'sealed';
}

/// A place as the phone sends it.
class Spot {
  const Spot(this.name, this.at);
  final String name;
  final Fix? at;

  static Spot parse(Object? j) {
    if (j is! Map) throw badInput('A place is missing.');
    final name = (j['name'] as Object?)?.toString().trim() ?? '';
    if (name.isEmpty || name.length > 120) throw badInput('Name the place.');
    final lat = j['lat'];
    final lon = j['lon'];
    if (lat == null && lon == null) return Spot(name, null);
    if (lat is! num || lon is! num || lat.abs() > 90 || lon.abs() > 180) {
      throw badInput('That place has no proper position.');
    }
    return Spot(name, Fix(lon.toDouble(), lat.toDouble()));
  }
}

/// The meter: open a trip, take its events, close it and seal it.
abstract final class MeterService {
  static const maxLinesPerCall = 600;

  static FareCard cardOf(Vehicle vehicle) =>
      AppData.instance.cards[vehicle.cardId] ?? (throw notYours);

  /// Registers this phone's public key. The signature proves that the phone
  /// holds the private half.
  static Future<MeterDevice> addDevice(
    Session session,
    Vehicle vehicle, {
    required String publicKey,
    required String proof,
  }) async {
    final List<int> key;
    try {
      key = base64.decode(publicKey);
    } on FormatException {
      throw badInput('The key is not base64.');
    }
    final holds = await signatureHolds(
      text: 'FareSeal device|${vehicle.regNo}',
      signatureBase64: proof,
      publicKey: key,
    );
    if (!holds) {
      throw const ApiError(
        400,
        'bad_key',
        'The phone could not prove its key.',
      );
    }
    final code = deviceCode(key);
    await MeterDevice.db.insert(session, [
      MeterDevice(
        vehicleId: vehicle.id!,
        code: code,
        publicKey: base64.encode(key),
      ),
    ], ignoreConflicts: true);
    final device = await MeterDevice.db.findFirstRow(
      session,
      where: (t) => t.code.equals(code),
    );
    if (device == null || device.vehicleId != vehicle.id) throw notYours;
    return device;
  }

  /// Road km and the fare to expect, before anyone boards.
  static Future<Map<String, Object?>> quote(
    Session session,
    Vehicle vehicle, {
    required Spot from,
    required Spot to,
    required String concession,
  }) async {
    if (!concessions.contains(concession)) {
      throw badInput('Unknown concession.');
    }
    final card = cardOf(vehicle);
    final a = from.at;
    final b = to.at;
    if (a == null || b == null) return {'road': null};
    final go = await RoadService.km(session, [a, b]);
    final back = go == null ? null : await RoadService.km(session, [b, a]);
    if (go == null || back == null) return {'road': null};
    Fare at(double km) =>
        priceTrip(card, kmGo: km, kmBack: back, concession: concession);
    final fair = at(go);
    return {
      'road': {'go': tidy(go), 'back': tidy(back)},
      'fare': fareJson(fair),
      'most': tidy(at(roundTo(go * (1 + legTolerance), 3)).total),
    };
  }

  static Map<String, Object?> fareJson(Fare f) => {
    'km': tidy(f.km),
    'extra_km': tidy(f.extraKm),
    'rate': tidy(f.rate),
    'base': tidy(f.base),
    'km_charge': tidy(f.kmCharge),
    'wait': tidy(f.wait),
    'oxygen': tidy(f.oxygen),
    'discount': tidy(f.discount),
    'total': tidy(f.total),
    'notes': f.notes,
  };

  /// Opens a trip and writes its first event.
  static Future<(Trip, String)> open(
    Session session,
    Vehicle vehicle, {
    required MeterDevice device,
    required Spot from,
    required Spot to,
    required String concession,
    String? replayId,
  }) async {
    if (!concessions.contains(concession)) {
      throw badInput('Unknown concession.');
    }
    final card = cardOf(vehicle);
    var start = from;
    var end = to;
    if (replayId != null) {
      final replay = AppData.instance.replays[replayId];
      if (replay == null) throw notFound;
      start = Spot.parse(replay.json['from']);
      end = Spot.parse(replay.json['to']);
      await _rememberReplay(session, replay, start, end);
    }
    final a = start.at;
    final b = end.at;
    final known = a != null && b != null;
    final go = known ? await RoadService.km(session, [a, b]) : null;
    final back = known ? await RoadService.km(session, [b, a]) : null;

    final now = DateTime.now().toUtc();
    final token = randomToken();
    final receiptNo = _receiptNo(card, now);
    final t = now.millisecondsSinceEpoch ~/ 1000;
    final line = jsonEncode({
      'seq': 0,
      'type': EventType.board,
      't': t,
      'trip': token,
      'receipt': receiptNo,
      'device': device.code,
      'vehicle': vehicle.regNo,
      'card': card.id,
      'card_sha256': AppData.instance.cardsSha,
      'concession': concession,
      'from': start.name,
      'to': end.name,
      'road_km_go': go == null ? null : tidy(go),
      'road_km_back': back == null ? null : tidy(back),
      'replay': replayId != null,
    });
    final trip = await session.db.transaction((tx) async {
      final row = await Trip.db.insertRow(
        session,
        Trip(
          token: token,
          receiptNo: receiptNo,
          vehicleId: vehicle.id!,
          deviceId: device.id!,
          cardId: card.id,
          state: TripState.running,
          replay: replayId != null,
          fromName: start.name,
          toName: end.name,
          concession: concession,
          plannedGoKm: go,
          plannedBackKm: back,
          chainHead: chainNext(chainStart(device.code), line),
          lastSeq: 0,
          lastT: t,
          notes: const [],
        ),
        transaction: tx,
      );
      await TripLog.db.insertRow(
        session,
        TripLog(tripId: row.id!, firstSeq: 0, lastSeq: 0, lines: line),
        transaction: tx,
      );
      return row;
    });
    return (trip, line);
  }

  static Future<void> _rememberReplay(
    Session session,
    Replay replay,
    Spot start,
    Spot end,
  ) async {
    double n(String k) => (replay.json[k] as num).toDouble();
    await RoadService.remember(
      session,
      [start.at!, end.at!],
      n('road_km_go'),
      n('road_min_go'),
    );
    await RoadService.remember(
      session,
      [end.at!, start.at!],
      n('road_km_back'),
      n('road_min_back'),
    );
  }

  static String _receiptNo(FareCard card, DateTime now) {
    final day = indiaTime(now).substring(2, 10).replaceAll('-', '');
    final tail = randomToken(8)
        .toUpperCase()
        .replaceAll(RegExp('[^A-Z2-9]'), '')
        .replaceAll(RegExp('[IO]'), '')
        .padRight(5, 'X')
        .substring(0, 5);
    return 'FS${card.regionCode}$day$tail';
  }

  static Future<Trip> _own(
    Session session,
    Vehicle vehicle,
    String token, {
    Transaction? tx,
  }) async {
    final trip = await Trip.db.findFirstRow(
      session,
      where: (t) => t.token.equals(token) & t.vehicleId.equals(vehicle.id!),
      transaction: tx,
      lockMode: tx == null ? null : LockMode.forUpdate,
    );
    return trip ?? (throw notFound);
  }

  /// Takes the next events. A batch that was already taken is answered again
  /// without being stored twice, so a phone with a weak signal can simply
  /// send it once more.
  static Future<Trip> addEvents(
    Session session,
    Vehicle vehicle,
    String token,
    List<Object?> raw,
  ) async {
    if (raw.isEmpty || raw.length > maxLinesPerCall) {
      throw badInput('Send 1 to $maxLinesPerCall events.');
    }
    return session.db.transaction((tx) async {
      final trip = await _own(session, vehicle, token, tx: tx);
      if (trip.state != TripState.running) {
        throw const ApiError(409, 'trip_closed', 'This trip is closed.');
      }
      final lines = <String>[];
      var seq = trip.lastSeq;
      var t = trip.lastT;
      for (final item in raw) {
        if (item is! String || item.contains('\n')) {
          throw badInput('An event is one line of text.');
        }
        final TripEvent e;
        try {
          e = TripEvent.parse(item);
        } on LogProblem catch (p) {
          throw badInput(p.message);
        }
        if (e.type == EventType.board) throw badInput('Only one start.');
        if (e.seq <= trip.lastSeq) continue;
        if (e.seq != seq + 1) {
          throw const ApiError(409, 'gap_in_log', 'Events are missing.');
        }
        if (e.t < t) throw badInput('The clock ran backwards.');
        seq = e.seq;
        t = e.t;
        lines.add(item);
      }
      if (lines.isEmpty) return trip;
      await TripLog.db.insertRow(
        session,
        TripLog(
          tripId: trip.id!,
          firstSeq: trip.lastSeq + 1,
          lastSeq: seq,
          lines: lines.join('\n'),
        ),
        transaction: tx,
      );
      return Trip.db.updateRow(
        session,
        trip
          ..chainHead = chainAll(trip.chainHead, lines)
          ..lastSeq = seq
          ..lastT = t
          ..lastSeenAt = DateTime.now().toUtc(),
        transaction: tx,
      );
    });
  }

  static Future<List<String>> lines(Session session, Trip trip) async {
    final parts = await TripLog.db.find(
      session,
      where: (t) => t.tripId.equals(trip.id!),
      orderBy: (t) => t.firstSeq,
    );
    return [for (final p in parts) ...p.lines.split('\n')];
  }

  /// Prices the trip from its own log and returns the text to sign.
  static Future<String> close(
    Session session,
    Vehicle vehicle,
    String token, {
    required String head,
    required int lastSeq,
  }) async {
    final trip = await _own(session, vehicle, token);
    if (trip.state != TripState.running) return trip.receiptText!;
    if (trip.lastSeq != lastSeq || trip.chainHead != head) {
      throw const ApiError(409, 'gap_in_log', 'Events are missing.');
    }
    final log = await lines(session, trip);
    final events = [for (final l in log) TripEvent.parse(l)];
    final reading = readLog(events);
    if (reading.track.length < 2) {
      throw const ApiError(409, 'no_gps', 'The trip has no GPS track.');
    }
    final device = await MeterDevice.db.findById(session, trip.deviceId);
    final now = DateTime.now().toUtc();
    final draft = writeReceipt(
      card: cardOf(vehicle),
      cardSha: AppData.instance.cardsSha,
      reading: reading,
      road: await _roadFor(session, trip, reading),
      receiptNo: trip.receiptNo,
      device: device!.code,
      issuedAt: now,
      vehicle: vehicle.regNo,
      operatorName: vehicle.operatorName,
      upiId: vehicle.upiId,
      fromName: trip.fromName,
      toName: trip.toName,
      concession: trip.concession,
      events: log.length,
      chainHead: head,
      replay: trip.replay,
      // A phone cannot have waited longer than the trip has been open.
      waitLimitMinutes: trip.replay
          ? null
          : now.difference(trip.startedAt).inMinutes + 1,
    );
    await Trip.db.updateRow(
      session,
      trip
        ..state = TripState.closing
        ..receiptText = draft.text
        ..total = draft.fare.total
        ..kmDriven = reading.kmDriven
        ..kmBilled = draft.leg.billed
        ..capSaved = draft.capSaved
        ..notes = (jsonDecode(draft.text)['flags'] as List).cast<String>()
        ..lastSeenAt = now,
    );
    return draft.text;
  }

  /// The road km the cap compares with: from where the trip really began,
  /// through every stop where the ambulance waited, to where it really ended.
  static Future<RoadKm> _roadFor(
    Session session,
    Trip trip,
    TripReading reading,
  ) async {
    final a = reading.start!;
    final b = reading.end!;
    final go =
        await RoadService.km(session, [a, ...reading.stops, b]) ??
        trip.plannedGoKm;
    final back = await RoadService.km(session, [b, a]) ?? trip.plannedBackKm;
    return RoadKm(go: go, back: back);
  }

  /// Takes the phone's signature and seals the receipt if every check holds.
  static Future<Trip> seal(
    Session session,
    Vehicle vehicle,
    String token,
    String signature,
  ) async {
    final trip = await _own(session, vehicle, token);
    if (trip.state == TripState.sealed) return trip;
    if (trip.state != TripState.closing) {
      throw const ApiError(409, 'not_closed', 'End the trip first.');
    }
    final device = await MeterDevice.db.findById(session, trip.deviceId);
    final verdict = await checkReceipt(
      text: trip.receiptText!,
      signature: signature,
      publicKey: base64.decode(device!.publicKey),
      card: AppData.instance.cards[trip.cardId],
      cardSha: AppData.instance.cardsSha,
      lines: await lines(session, trip),
    );
    if (!verdict.intact) {
      throw ApiError(400, 'seal_refused', 'Checks: ${verdict.toJson()}');
    }
    return Trip.db.updateRow(
      session,
      trip
        ..state = TripState.sealed
        ..signature = signature
        ..sealedAt = DateTime.now().toUtc(),
    );
  }

  /// The trip behind a family's link, whatever its state.
  static Future<Trip> linkedTrip(Session session, String token) async {
    final trip = await Trip.db.findFirstRow(
      session,
      where: (t) => t.token.equals(token),
    );
    return trip ?? (throw notFound);
  }

  static Future<Trip> sealedTrip(Session session, String token) async {
    final trip = await linkedTrip(session, token);
    return trip.state == TripState.sealed ? trip : throw notFound;
  }

  /// The fare if a running trip ended where the ambulance is now. The way back
  /// is counted as far as it has come, and never beyond the planned road.
  static Fare fareSoFar(Trip trip, FareCard card, TripReading reading) {
    final driven = reading.kmDriven;
    final planned = trip.plannedGoKm;
    final back = trip.plannedBackKm;
    return priceTrip(
      card,
      kmGo: planned == null ? driven : capLeg(driven, planned).billed,
      kmBack: back == null || driven < back ? driven : back,
      waitMinutes: reading.waitMinutes.toDouble(),
      oxygenMinutes: reading.oxygenMinutes.toDouble(),
      concession: trip.concession,
    );
  }

  /// What the family sees on their own phone during the drive.
  static Future<Map<String, Object?>> live(Session session, Trip trip) async {
    final vehicle = await Vehicle.db.findById(session, trip.vehicleId);
    final card = AppData.instance.cards[trip.cardId]!;
    final reading = readLog([
      for (final l in await lines(session, trip)) TripEvent.parse(l),
    ]);
    return {
      'vehicle': vehicle!.regNo,
      'operator': vehicle.operatorName,
      'card': card.id,
      'receipt': trip.receiptNo,
      'from': trip.fromName,
      'to': trip.toName,
      'started': indiaTime(trip.startedAt),
      'seen': indiaTime(trip.lastSeenAt),
      'km': tidy(reading.kmDriven),
      'road_km': trip.plannedGoKm == null ? null : tidy(trip.plannedGoKm!),
      'wait_min': reading.waitMinutes,
      'oxygen_min': reading.oxygenMinutes,
      'fare': fareJson(fareSoFar(trip, card, reading)),
      'replay': trip.replay,
    };
  }

  static Future<ReceiptVerdict> verdict(Session session, Trip trip) async {
    final device = await MeterDevice.db.findById(session, trip.deviceId);
    return checkReceipt(
      text: trip.receiptText!,
      signature: trip.signature!,
      publicKey: base64.decode(device!.publicKey),
      card: AppData.instance.cards[trip.cardId],
      cardSha: AppData.instance.cardsSha,
      lines: await lines(session, trip),
    );
  }

  /// Notes what the crew asked for, if it is more than the sealed fare.
  static Future<void> report(
    Session session,
    String token,
    Object? asked,
  ) async {
    final trip = await sealedTrip(session, token);
    if (asked is! num || asked <= trip.total! || asked > 1000000) {
      throw const ApiError(
        400,
        'not_more',
        'Give the amount you were asked for, if it was more than the fare.',
      );
    }
    final known = await OverchargeReport.db.findFirstRow(
      session,
      where: (t) => t.tripId.equals(trip.id!),
    );
    if (known == null) {
      await OverchargeReport.db.insert(session, [
        OverchargeReport(tripId: trip.id!, asked: asked.toDouble()),
      ], ignoreConflicts: true);
    } else {
      await OverchargeReport.db.updateRow(
        session,
        known..asked = asked.toDouble(),
      );
    }
  }
}
