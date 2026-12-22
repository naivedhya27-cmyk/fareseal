/// Turns a finished trip into the text the phone signs, and checks such a
/// text again from nothing but itself, the card and the log.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'fare_rules.dart';
import 'seal.dart';
import 'trip_log_reader.dart';

/// 25.0 is written 25, so the text is the same in Dart, JavaScript and R.
num tidy(double v) => v == v.roundToDouble() && v.abs() < 9e15 ? v.toInt() : v;

/// The time in India, as 2026-12-22T20:30:00+05:30.
String indiaTime(DateTime at) {
  final t = at.toUtc().add(const Duration(hours: 5, minutes: 30));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)}'
      'T${two(t.hour)}:${two(t.minute)}:${two(t.second)}+05:30';
}

/// Road distances for the cap. A null means the routing service did not answer.
class RoadKm {
  const RoadKm({this.go, this.back});
  final double? go;
  final double? back;
}

/// The receipt before it is signed.
class ReceiptDraft {
  const ReceiptDraft(this.text, this.fare, this.leg, this.capSaved);

  /// The exact text to sign.
  final String text;
  final Fare fare;
  final CappedLeg leg;

  /// Rupees the route cap took off.
  final double capSaved;
}

/// Prices the trip and writes the receipt text.
ReceiptDraft writeReceipt({
  required FareCard card,
  required String cardSha,
  required TripReading reading,
  required RoadKm road,
  required String receiptNo,
  required String device,
  required DateTime issuedAt,
  required String vehicle,
  required String operatorName,
  required String upiId,
  required String fromName,
  required String toName,
  required String concession,
  required int events,
  required String chainHead,
  required bool replay,
  int? waitLimitMinutes,
}) {
  final notes = <String>[];
  final driven = reading.kmDriven;
  final CappedLeg leg;
  final double backKm;
  if (road.go != null) {
    leg = capLeg(driven, road.go!);
    backKm = road.back ?? leg.billed;
  } else {
    // Nothing to compare the route with: the driven km are billed as they are
    // and the transport office sees the note.
    leg = CappedLeg(driven, false, 0);
    backKm = driven;
  }
  if (road.go == null || road.back == null) notes.add(FareNote.roadUnknown);
  if (leg.capped) notes.add(FareNote.routeCapped);
  if (reading.hasGap) notes.add(FareNote.gpsGap);
  if (replay) notes.add(FareNote.replay);

  final wait = waitLimitMinutes == null
      ? reading.waitMinutes
      : math.min(reading.waitMinutes, waitLimitMinutes);

  Fare price(double go) => priceTrip(
    card,
    kmGo: go,
    kmBack: backKm,
    waitMinutes: wait.toDouble(),
    oxygenMinutes: reading.oxygenMinutes.toDouble(),
    concession: concession,
  );
  final fare = price(leg.billed);
  notes.insertAll(0, fare.notes);

  final body = <String, Object?>{
    'receipt': receiptNo,
    'device': device,
    'issued_at': indiaTime(issuedAt),
    'vehicle': vehicle,
    'operator': operatorName,
    'region': card.region,
    'authority': card.authority,
    'card_source': card.url,
    'tariff_id': card.id,
    'class': card.vehicleClass,
    'tariff_sha256': cardSha,
    'boarding': {'name': fromName},
    'drop': {'name': toName},
    'km_go_road': road.go == null ? null : tidy(road.go!),
    'km_go_driven': tidy(driven),
    'km_go_billed': tidy(leg.billed),
    'km_back_road': road.back == null ? null : tidy(road.back!),
    'km_back_driven': tidy(backKm),
    'km_back_billed': tidy(backKm),
    'wait_min': wait,
    'oxygen_min': reading.oxygenMinutes,
    'concession': concession,
    'fare': {
      'base': tidy(fare.base),
      'extra_km': tidy(fare.extraKm),
      'rate': tidy(fare.rate),
      'km_charge': tidy(fare.kmCharge),
      'wait': tidy(fare.wait),
      'oxygen': tidy(fare.oxygen),
      'discount': tidy(fare.discount),
      'total': tidy(fare.total),
    },
    'unbilled_km': tidy(leg.excess),
    'flags': notes,
    'upi': upiLink(
      payeeId: upiId,
      payeeName: operatorName,
      reference: receiptNo,
      amount: fare.total,
      note: 'Ambulance $receiptNo',
    ),
    'events': events,
    'chain_head': chainHead,
    'replay': replay,
  };
  return ReceiptDraft(
    jsonEncode(body),
    fare,
    leg,
    leg.capped ? roundTo(price(driven).total - fare.total, 2) : 0,
  );
}

/// The six checks anyone can run on a receipt.
class ReceiptVerdict {
  const ReceiptVerdict({
    required this.signature,
    required this.card,
    required this.cap,
    required this.fare,
    required this.payment,
    required this.log,
  });

  final bool signature;
  final bool card;
  final bool cap;
  final bool fare;
  final bool payment;
  final bool log;

  bool get intact => signature && card && cap && fare && payment && log;

  Map<String, bool> toJson() => {
    'signature': signature,
    'card': card,
    'cap': cap,
    'fare': fare,
    'payment': payment,
    'log': log,
  };
}

/// Checks [text] against its signature, the fare card and its own log.
Future<ReceiptVerdict> checkReceipt({
  required String text,
  required String signature,
  required List<int> publicKey,
  required FareCard? card,
  required String cardSha,
  required List<String> lines,
}) async {
  final signed = await signatureHolds(
    text: text,
    signatureBase64: signature,
    publicKey: publicKey,
  );
  var cardOk = false;
  var capOk = false;
  var fareOk = false;
  var paymentOk = false;
  var logOk = false;
  try {
    final b = jsonDecode(text) as Map<String, dynamic>;
    double n(String k) => (b[k] as num).toDouble();
    bool same(double a, double c) => (a - c).abs() < 0.0005;
    cardOk =
        card != null &&
        b['tariff_id'] == card.id &&
        b['tariff_sha256'] == cardSha &&
        b['device'] == deviceCode(publicKey);
    final road = (b['km_go_road'] as num?)?.toDouble();
    final billed = n('km_go_billed');
    capOk = road == null
        ? same(billed, n('km_go_driven'))
        : same(billed, capLeg(n('km_go_driven'), road).billed);
    final total = ((b['fare'] as Map)['total'] as num).toDouble();
    if (card != null) {
      final again = priceTrip(
        card,
        kmGo: billed,
        kmBack: n('km_back_billed'),
        waitMinutes: n('wait_min'),
        oxygenMinutes: n('oxygen_min'),
        concession: b['concession'] as String,
      );
      fareOk = same(again.total, total);
    }
    final asked = Uri.parse(b['upi'] as String).queryParameters['am'];
    paymentOk = asked != null && same(double.parse(asked), total);

    final reading = readLog([for (final l in lines) TripEvent.parse(l)]);
    logOk =
        lines.length == b['events'] &&
        chainAll(chainStart(b['device'] as String), lines) == b['chain_head'] &&
        same(reading.kmDriven, n('km_go_driven')) &&
        reading.waitMinutes >= n('wait_min') &&
        reading.oxygenMinutes == b['oxygen_min'];
  } on Object {
    // A receipt that cannot even be read fails the checks it did not reach.
  }
  return ReceiptVerdict(
    signature: signed,
    card: cardOk,
    cap: capOk,
    fare: fareOk,
    payment: paymentOk,
    log: logOk,
  );
}
