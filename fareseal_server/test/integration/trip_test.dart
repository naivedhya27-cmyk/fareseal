import 'dart:convert';
import 'dart:math' as math;

import 'package:cryptography/cryptography.dart';
import 'package:fareseal_server/src/app/accounts.dart';
import 'package:fareseal_server/src/app/api_error.dart';
import 'package:fareseal_server/src/app/app_data.dart';
import 'package:fareseal_server/src/app/meter_service.dart';
import 'package:fareseal_server/src/app/office_service.dart';
import 'package:fareseal_server/src/app/road_service.dart';
import 'package:fareseal_server/src/generated/protocol.dart';
import 'package:fareseal_server/src/rules/fare_rules.dart';
import 'package:fareseal_server/src/rules/seal.dart';
import 'package:serverpod/serverpod.dart' hide Order;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

/// A phone as the meter page is one: it has a key, writes the log and signs.
class Phone {
  Phone._(this._pair, this.publicKey);

  static Future<Phone> make() async {
    final pair = await Ed25519().newKeyPair();
    return Phone._(pair, base64.encode((await pair.extractPublicKey()).bytes));
  }

  final SimpleKeyPair _pair;
  final String publicKey;
  final lines = <String>[];
  var t = 0;

  String get code => deviceCode(base64.decode(publicKey));
  String get head => chainAll(chainStart(code), lines);
  int get lastSeq => lines.length - 1;

  Future<String> sign(String text) async => base64.encode(
    (await Ed25519().sign(utf8.encode(text), keyPair: _pair)).bytes,
  );

  void begin(String first) {
    lines.add(first);
    t = jsonDecode(first)['t'] as int;
  }

  void add(String type, {int after = 0, Fix? at}) {
    t += after;
    lines.add(
      jsonEncode({
        'seq': lines.length,
        'type': type,
        't': t,
        if (at != null) ...{'lat': at.lat, 'lon': at.lon, 'acc': 5},
      }),
    );
  }

  /// Drives in straight pieces through [way], one fix every ten seconds.
  void drive(List<Fix> way, {double metresPerSecond = 15}) {
    add('fix', after: 1, at: way.first);
    for (var i = 1; i < way.length; i++) {
      final a = way[i - 1];
      final b = way[i];
      final steps = math.max(
        1,
        (metresBetween(a, b) / (10 * metresPerSecond)).round(),
      );
      for (var k = 1; k <= steps; k++) {
        add(
          'fix',
          after: 10,
          at: Fix(
            a.lon + (b.lon - a.lon) * k / steps,
            a.lat + (b.lat - a.lat) * k / steps,
          ),
        );
      }
    }
  }
}

const home = Fix(76.90, 8.50);
const north = Fix(76.95, 8.70);
const hospital = Fix(77.00, 8.50);

void main() {
  withServerpod('A trip', (sessionBuilder, endpoints) {
    late Session session;
    late Vehicle vehicle;
    late Phone phone;
    late MeterDevice device;

    /// The "fastest road" of these tests: the straight line plus a fifth.
    Future<(double, double)?> straight(Session _, List<Fix> way) async {
      var m = 0.0;
      for (var i = 1; i < way.length; i++) {
        m += metresBetween(way[i - 1], way[i]);
      }
      return (roundTo(m * 1.2 / 1000, 3), 20.0);
    }

    Future<Vehicle> register(String plate, {String card = 'IN-KL-A-NONAC'}) =>
        Accounts.register(
          session,
          regNo: plate,
          cardId: card,
          operatorName: 'Test Ambulances',
          upiId: 'test@upi',
          pin: '482915',
        );

    Future<MeterDevice> pair(Vehicle v, Phone p) async =>
        MeterService.addDevice(
          session,
          v,
          publicKey: p.publicKey,
          proof: await p.sign('FareSeal device|${v.regNo}'),
        );

    Future<Trip> open({String concession = 'none', Spot? to}) async {
      final (trip, line) = await MeterService.open(
        session,
        vehicle,
        device: device,
        from: const Spot('Home', home),
        to: to ?? const Spot('Hospital', hospital),
        concession: concession,
      );
      phone.begin(line);
      return trip;
    }

    Future<Trip> send(Trip trip, {int from = 1}) => MeterService.addEvents(
      session,
      vehicle,
      trip.token,
      phone.lines.skip(from).toList(),
    );

    Future<String> close(Trip trip) => MeterService.close(
      session,
      vehicle,
      trip.token,
      head: phone.head,
      lastSeq: phone.lastSeq,
    );

    Matcher refuses(String code) =>
        throwsA(isA<ApiError>().having((e) => e.code, 'code', code));

    setUp(() async {
      Pins.memory = 64; // The real setting takes a second for every account.
      RoadService.source = straight;
      session = sessionBuilder.build();
      vehicle = await register('KL 01 AB 1234');
      phone = await Phone.make();
      device = await pair(vehicle, phone);
    });

    test('from boarding to the sealed receipt', () async {
      final trip = await open();
      phone.drive([home, hospital]);
      phone.add('drop');
      await send(trip);
      final text = await close(trip);
      final b = jsonDecode(text) as Map<String, dynamic>;
      expect(b['flags'], isEmpty);
      expect(b['km_go_driven'], closeTo(11.0, 0.1));
      expect(b['km_go_billed'], b['km_go_driven']);
      expect(b['chain_head'], phone.head);
      expect(b['events'], phone.lines.length);

      final sealed = await MeterService.seal(
        session,
        vehicle,
        trip.token,
        await phone.sign(text),
      );
      expect(sealed.state, TripState.sealed);
      expect(
        (await MeterService.verdict(session, sealed)).toJson().values,
        everyElement(isTrue),
      );
      final check = await endpoints.receipt.check(sessionBuilder, trip.token);
      expect(check!.intact, isTrue);
      expect(check.total, sealed.total);
      expect(check.vehicle, 'KL01AB1234');
    });

    test('a detour is driven but not billed', () async {
      final trip = await open();
      phone.drive([home, north, hospital]);
      phone.add('drop');
      await send(trip);
      final b = jsonDecode(await close(trip)) as Map<String, dynamic>;
      final road = (b['km_go_road'] as num).toDouble();
      expect(b['km_go_driven'], greaterThan(40));
      expect(b['km_go_billed'], roundTo(road * 1.1, 3));
      expect(b['flags'], contains('route_capped'));
      final saved = await Trip.db.findById(session, trip.id!);
      final perKm = AppData.instance.cards['IN-KL-A-NONAC']!.perKm;
      expect(
        saved!.capSaved,
        closeTo((b['unbilled_km'] as num) * perKm, perKm * 0.1),
      );
    });

    test('a long stop on the way becomes part of the fastest road', () async {
      final trip = await open();
      phone.drive([home, north]);
      phone.add('wait', after: 1);
      phone.add('fix', after: 600, at: north);
      phone.add('go', after: 1);
      phone.drive([north, hospital]);
      phone.add('drop');
      await send(trip);
      final b = jsonDecode(await close(trip)) as Map<String, dynamic>;
      expect(b['flags'], isNot(contains('route_capped')));
      expect(b['km_go_billed'], b['km_go_driven']);
    });

    test('a phone cannot wait longer than the trip has been open', () async {
      final trip = await open();
      phone.drive([home, hospital]);
      phone.add('wait', after: 1);
      phone.add('go', after: 7200);
      phone.add('drop');
      await send(trip);
      final b = jsonDecode(await close(trip)) as Map<String, dynamic>;
      expect(b['wait_min'], lessThanOrEqualTo(1));
    });

    test('a batch sent twice is stored once, a gap is refused', () async {
      final trip = await open();
      phone.drive([home, hospital]);
      final half = phone.lines.length ~/ 2;
      final first = phone.lines.sublist(1, half);
      await MeterService.addEvents(session, vehicle, trip.token, first);
      final again = await MeterService.addEvents(
        session,
        vehicle,
        trip.token,
        first,
      );
      expect(again.lastSeq, half - 1);
      await expectLater(
        MeterService.addEvents(
          session,
          vehicle,
          trip.token,
          phone.lines.sublist(half + 1),
        ),
        refuses('gap_in_log'),
      );
      final all = await send(trip);
      expect(all.chainHead, phone.head);
      expect(await MeterService.lines(session, all), phone.lines);
    });

    test('nothing is sealed with a changed text, key or log', () async {
      final trip = await open();
      phone.drive([home, hospital]);
      phone.add('drop');
      await send(trip);
      await expectLater(
        MeterService.close(
          session,
          vehicle,
          trip.token,
          head: phone.head.replaceFirst(RegExp('^.'), 'x'),
          lastSeq: phone.lastSeq,
        ),
        refuses('gap_in_log'),
      );
      final text = await close(trip);
      final dearer = text.replaceFirst('"total":', '"total":1');
      final other = await Phone.make();
      for (final signature in [
        await phone.sign(dearer),
        await other.sign(text),
        'AAAA',
        'not base64!',
      ]) {
        await expectLater(
          MeterService.seal(session, vehicle, trip.token, signature),
          refuses('seal_refused'),
        );
      }
      await expectLater(send(trip), refuses('trip_closed'));
      await expectLater(
        MeterService.sealedTrip(session, trip.token),
        refuses('not_found'),
      );
    });

    test('one crew cannot touch another crew\'s trip or phone', () async {
      final trip = await open();
      final stranger = await register('KL 07 CD 5678');
      await expectLater(
        MeterService.addEvents(session, stranger, trip.token, ['{}']),
        refuses('not_found'),
      );
      await expectLater(pair(stranger, phone), refuses('not_allowed'));
      await expectLater(
        MeterService.addDevice(
          session,
          stranger,
          publicKey: (await Phone.make()).publicKey,
          proof: await phone.sign('FareSeal device|${stranger.regNo}'),
        ),
        refuses('bad_key'),
      );
    });

    test('the family follows the running trip', () async {
      final trip = await open();
      final start = await MeterService.live(session, trip);
      expect(start['km'], 0);
      expect((start['fare']! as Map)['total'], 600);
      phone.drive([home, north, hospital]);
      final later = await MeterService.live(session, await send(trip));
      final text = await close(trip);
      expect(
        (later['fare']! as Map)['total'],
        closeTo((jsonDecode(text)['fare'] as Map)['total'] as num, 5),
      );
    });

    test('without a road answer the trip still seals, with a note', () async {
      RoadService.source = (_, _) async => null;
      final trip = await open(to: const Spot('Not decided', null));
      phone.drive([home, const Fix(76.93, 8.55)]);
      phone.add('drop');
      await send(trip);
      final text = await close(trip);
      final b = jsonDecode(text) as Map<String, dynamic>;
      expect(b['km_go_road'], isNull);
      expect(b['flags'], contains('road_distance_unknown'));
      final sealed = await MeterService.seal(
        session,
        vehicle,
        trip.token,
        await phone.sign(text),
      );
      expect(sealed.state, TripState.sealed);
    });

    test('the office sees fares and reports, not the road', () async {
      final trip = await open();
      phone.drive([home, north, hospital]);
      phone.add('drop');
      await send(trip);
      final text = await close(trip);
      final sealed = await MeterService.seal(
        session,
        vehicle,
        trip.token,
        await phone.sign(text),
      );
      await expectLater(
        MeterService.report(session, trip.token, sealed.total),
        refuses('not_more'),
      );
      await MeterService.report(session, trip.token, 5000);
      await MeterService.report(session, trip.token, 4500);

      await Accounts.ensureAuthority(session, id: 'RTA', pin: '482913');
      await Accounts.ensureAuthority(
        session,
        id: 'RTADEMO',
        pin: '264807',
        role: Role.viewer,
      );
      final rta = await Accounts.signIn(session, regNo: 'rta', pin: '482913');
      final full = await OfficeService.overview(session, rta);
      expect(full['sealed'], 1);
      expect(full['reports'], 1);
      expect(full['over_asked'], closeTo(4500 - sealed.total!, 0.001));
      expect(((full['trips']! as List).single as Map)['vehicle'], 'KL01AB1234');
      expect(jsonEncode(full), isNot(contains(trip.token)));
      expect(jsonEncode(full), isNot(contains('"lat"')));

      final demo = await Accounts.signIn(
        session,
        regNo: 'RTADEMO',
        pin: '264807',
      );
      final masked = await OfficeService.csv(session, demo);
      expect(masked, contains('KL01····34'));
      expect(masked, isNot(contains('KL01AB1234')));
    });

    test(
      'five wrong PINs lock the vehicle, and erasing takes it all',
      () async {
        for (var i = 0; i < 5; i++) {
          await expectLater(
            Accounts.signIn(session, regNo: 'KL01AB1234', pin: '111112'),
            refuses('wrong_pin'),
          );
        }
        await expectLater(
          Accounts.signIn(session, regNo: 'KL01AB1234', pin: '482915'),
          refuses('locked'),
        );
        await open();
        final token = await Accounts.openSession(session, vehicle);
        expect((await Accounts.bySession(session, token))!.id, vehicle.id);
        await Accounts.erase(session, vehicle);
        expect(await Accounts.bySession(session, token), isNull);
        expect(await Trip.db.count(session), 0);
        expect(await TripLog.db.count(session), 0);
        expect(await MeterDevice.db.count(session), 0);
      },
    );

    test('wrong PINs do not lock the account that many people share', () async {
      await Accounts.ensureAuthority(
        session,
        id: 'RTADEMO',
        pin: '264807',
        role: Role.viewer,
      );
      Future<Vehicle> look(String pin) =>
          Accounts.signIn(session, regNo: 'RTADEMO', pin: pin);
      for (var i = 0; i < 6; i++) {
        await expectLater(look('111112'), refuses('wrong_pin'));
      }
      expect((await look('264807')).role, Role.viewer);
    });

    test('weak PINs, wrong plates and taken plates are refused', () async {
      Future<void> tryOut({
        String plate = 'MH12DE1433',
        String card = 'IN-MH-PUNE-ICU',
        String upi = 'a.b@okaxis',
        String pin = '739204',
      }) => Accounts.register(
        session,
        regNo: plate,
        cardId: card,
        operatorName: 'Pune Ambulances',
        upiId: upi,
        pin: pin,
      );
      await expectLater(tryOut(plate: 'HELLO'), refuses('bad_plate'));
      await expectLater(tryOut(card: 'IN-XX'), refuses('bad_card'));
      await expectLater(tryOut(upi: 'nobody'), refuses('bad_upi'));
      for (final pin in ['123456', '000000', '987654', '12345', 'abcdef']) {
        await expectLater(tryOut(pin: pin), refuses('weak_pin'));
      }
      await expectLater(tryOut(plate: 'kl-01-ab-1234'), refuses('plate_taken'));
      await tryOut();
    });
  });
}
