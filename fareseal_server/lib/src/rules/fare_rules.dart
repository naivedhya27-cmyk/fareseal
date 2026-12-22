/// FareSeal's meter rules, with no server code in them.
///
/// Every function here has a twin in `web/static/js/rules.js` (the phone) and
/// both are tested against the answers of the original R engine, so three
/// programs have to agree on a fare before anyone signs it.
library;

import 'dart:math' as math;

/// A leg may run up to 10% over the fastest road route. The km beyond that
/// are not billed.
const double legTolerance = 0.10;

/// Rounds to [digits] decimals: the nearest candidate wins and an exact tie
/// goes to the even digit.
double roundTo(double x, int digits) {
  if (x == 0 || x.isNaN || x.isInfinite) return x;
  if (x < 0) return -roundTo(-x, digits);
  final p = math.pow(10, digits).toDouble();
  final x10 = p * x;
  final i10 = x10.floorToDouble();
  final down = i10 / p;
  final up = x10.ceilToDouble() / p;
  final toUp = up - x;
  final toDown = x - down;
  final odd = i10 % 2 == 1;
  return (toUp < toDown || (odd && toUp == toDown)) ? up : down;
}

/// One row of a government fare card. A null means the card does not say.
class FareCard {
  const FareCard({
    required this.id,
    required this.region,
    required this.regionCode,
    required this.authority,
    required this.vehicleClass,
    required this.baseFare,
    required this.baseKm,
    required this.perKm,
    required this.waitPerHour,
    required this.countsReturn,
    required this.url,
    required this.quote,
    this.freeWaitMinutes,
    this.oxygenPerHour,
    this.cancerChildPerKmOff,
    this.bplPercent = 0,
    this.dayCharge,
    this.dayExtra,
    this.dayKm,
  });

  factory FareCard.fromJson(Map<String, dynamic> j) {
    double? n(String k) => (j[k] as num?)?.toDouble();
    return FareCard(
      id: j['id'] as String,
      region: j['region'] as String,
      regionCode: j['source'] as String,
      authority: j['authority'] as String,
      vehicleClass: j['class'] as String,
      baseFare: n('base_fare')!,
      baseKm: n('base_km')!,
      perKm: n('per_km')!,
      waitPerHour: n('wait_hr') ?? 0,
      freeWaitMinutes: n('free_wait_min'),
      oxygenPerHour: n('oxygen_hr'),
      cancerChildPerKmOff: n('conc_cancer_child_km'),
      bplPercent: n('bpl_pct') ?? 0,
      dayCharge: n('day_charge'),
      dayExtra: n('day_extra'),
      dayKm: n('day_km'),
      countsReturn: j['km_with_return'] == true,
      url: j['url'] as String,
      quote: j['quote'] as String,
    );
  }

  final String id;
  final String region;
  final String regionCode;
  final String authority;
  final String vehicleClass;
  final double baseFare;
  final double baseKm;
  final double perKm;
  final double waitPerHour;
  final double? freeWaitMinutes;
  final double? oxygenPerHour;
  final double? cancerChildPerKmOff;
  final double bplPercent;
  final double? dayCharge;
  final double? dayExtra;
  final double? dayKm;
  final bool countsReturn;
  final String url;
  final String quote;
}

/// The concessions a card may give.
const concessions = {'none', 'cancer_or_child', 'bpl'};

/// Notes a fare can carry. The code goes in the sealed receipt, and each
/// screen words it in its own language.
abstract final class FareNote {
  static const noCancerChild = 'no_cancer_child_concession';
  static const noBpl = 'no_bpl_concession';
  static const waitingNotBilled = 'waiting_no_free_period';
  static const oxygenNotBilled = 'oxygen_no_rate';
  static const dayPackage = 'day_package';
  static const roadUnknown = 'road_distance_unknown';
  static const routeCapped = 'route_capped';
  static const gpsGap = 'gps_gap';
  static const replay = 'replay';
}

/// A priced trip, line by line.
class Fare {
  const Fare({
    required this.km,
    required this.extraKm,
    required this.rate,
    required this.base,
    required this.kmCharge,
    required this.wait,
    required this.oxygen,
    required this.discount,
    required this.total,
    required this.notes,
  });

  final double km;
  final double extraKm;
  final double rate;
  final double base;
  final double kmCharge;
  final double wait;
  final double oxygen;
  final double discount;
  final double total;
  final List<String> notes;
}

/// Prices one trip on one card. Distances are in km, times in minutes.
Fare priceTrip(
  FareCard card, {
  required double kmGo,
  required double kmBack,
  double waitMinutes = 0,
  double oxygenMinutes = 0,
  String concession = 'none',
}) {
  if ([kmGo, kmBack, waitMinutes, oxygenMinutes].any((v) => !(v >= 0))) {
    throw ArgumentError('negative or missing input');
  }
  if (!concessions.contains(concession)) {
    throw ArgumentError('unknown concession: $concession');
  }
  final notes = <String>[];

  // The meter reads to 100 m.
  final km = roundTo(kmGo + (card.countsReturn ? kmBack : 0), 1);
  final extra = math.max(0.0, roundTo(km - card.baseKm, 1));
  var rate = card.perKm;
  if (concession == 'cancer_or_child') {
    final off = card.cancerChildPerKmOff;
    if (off == null) {
      notes.add(FareNote.noCancerChild);
    } else {
      rate -= off;
    }
  }
  final kmCharge = roundTo(extra * rate, 2);

  var wait = 0.0;
  if (waitMinutes > 0) {
    final free = card.freeWaitMinutes;
    if (free == null) {
      notes.add(FareNote.waitingNotBilled);
    } else {
      wait = roundTo(
        math.max(0.0, waitMinutes - free) / 60 * card.waitPerHour,
        2,
      );
    }
  }

  var oxygen = 0.0;
  if (oxygenMinutes > 0) {
    final hourly = card.oxygenPerHour;
    if (hourly == null) {
      notes.add(FareNote.oxygenNotBilled);
    } else {
      oxygen = roundTo(oxygenMinutes / 60 * hourly, 2);
    }
  }

  final gross = card.baseFare + kmCharge + wait + oxygen;
  var discount = 0.0;
  if (concession == 'bpl') {
    if (card.bplPercent > 0) {
      discount = roundTo(gross * card.bplPercent / 100, 2);
    } else {
      notes.add(FareNote.noBpl);
    }
  }

  var total = roundTo(gross - discount, 2);
  final day = card.dayCharge;
  if (day != null && km <= card.dayKm!) {
    final package = day + card.dayExtra!;
    if (total > package) {
      total = package;
      notes.add(FareNote.dayPackage);
    }
  }
  return Fare(
    km: km,
    extraKm: extra,
    rate: rate,
    base: card.baseFare,
    kmCharge: kmCharge,
    wait: wait,
    oxygen: oxygen,
    discount: discount,
    total: total,
    notes: notes,
  );
}

/// A driven leg after the cap.
class CappedLeg {
  const CappedLeg(this.billed, this.capped, this.excess);
  final double billed;
  final bool capped;
  final double excess;
}

/// Bills a driven leg up to the fastest road route plus [tolerance].
CappedLeg capLeg(
  double drivenKm,
  double roadKm, {
  double tolerance = legTolerance,
}) {
  final limit = roundTo(roadKm * (1 + tolerance), 3);
  return CappedLeg(
    roundTo(math.min(drivenKm, limit), 3),
    drivenKm > limit,
    roundTo(math.max(0.0, drivenKm - limit), 3),
  );
}

/// One GPS fix.
class Fix {
  const Fix(this.lon, this.lat);
  final double lon;
  final double lat;
}

const double _earthRadius = 6378137;
const double _metresPerDegree = 111320;
double _rad(double degrees) => degrees * math.pi / 180;

/// Straight distance between two fixes, in metres.
double metresBetween(Fix a, Fix b) {
  final dLat = _rad(b.lat) - _rad(a.lat);
  final dLon = _rad(b.lon) - _rad(a.lon);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(_rad(a.lat)) *
          math.cos(_rad(b.lat)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * math.atan2(math.sqrt(h), math.sqrt(1 - h)) * _earthRadius;
}

/// The km a naive meter reads: every jump between fixes added up, GPS noise
/// included.
double naiveKm(List<Fix> track) {
  var metres = 0.0;
  for (var i = 1; i < track.length; i++) {
    metres += metresBetween(track[i - 1], track[i]);
  }
  return metres / 1000;
}

/// The km FareSeal reads: a 5-fix moving average, then a fix counts only once
/// it is 25 m from the last counted one, so standing still adds nothing.
double meterKm(List<Fix> track, {int window = 5, double step = 25}) {
  if (track.length < 2) return 0;
  var points = track;
  if (track.length > window) {
    final half = window ~/ 2;
    points = [track.first];
    for (var i = half; i < track.length - half; i++) {
      var lon = 0.0;
      var lat = 0.0;
      for (var k = i - half; k <= i + half; k++) {
        lon += track[k].lon / window;
        lat += track[k].lat / window;
      }
      points.add(Fix(lon, lat));
    }
    points.add(track.last);
  }
  final counted = <Fix>[points.first];
  for (var i = 1; i < points.length; i++) {
    final last = counted.last;
    final dx =
        (points[i].lon - last.lon) *
        _metresPerDegree *
        math.cos(_rad(last.lat));
    final dy = (points[i].lat - last.lat) * _metresPerDegree;
    final isEnd = i == points.length - 1;
    if (isEnd || dx * dx + dy * dy >= step * step) counted.add(points[i]);
  }
  return naiveKm(counted);
}

/// A UPI payment link with the amount fixed at the sealed fare. 4119 is the
/// merchant category for ambulance services.
String upiLink({
  required String payeeId,
  required String payeeName,
  required String reference,
  required double amount,
  required String note,
}) =>
    'upi://pay?pa=$payeeId&pn=${Uri.encodeComponent(payeeName)}&mc=4119'
    '&tr=$reference&tn=${Uri.encodeComponent(note)}'
    '&am=${amount.toStringAsFixed(2)}&cu=INR';
