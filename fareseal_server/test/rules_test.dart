import 'dart:convert';
import 'dart:io';

import 'package:fareseal_server/src/rules/fare_rules.dart';
import 'package:fareseal_server/src/rules/seal.dart';
import 'package:test/test.dart';

/// The fixtures are the answers of FareSeal's first engine, written in R.
/// This port has to give the same ones.
dynamic fixture(String name) =>
    jsonDecode(File('test/fixtures/$name').readAsStringSync());

final cards = {
  for (final j in jsonDecode(File('assets/cards.json').readAsStringSync()))
    j['id'] as String: FareCard.fromJson(j as Map<String, dynamic>),
};

double d(Object? v) => (v as num).toDouble();

void main() {
  group('Fares worked out by hand from the printed cards', () {
    Fare fare(
      String card,
      double go,
      double back, {
      double wait = 0,
      double oxygen = 0,
      String concession = 'none',
    }) => priceTrip(
      cards[card]!,
      kmGo: go,
      kmBack: back,
      waitMinutes: wait,
      oxygenMinutes: oxygen,
      concession: concession,
    );

    test('Kerala ICU, 13 km each way: 2,500 + 6 km at 50', () {
      expect(fare('IN-KL-D', 13, 13).total, 2800);
    });
    test('the same trip for a BPL family: 20% off', () {
      expect(fare('IN-KL-D', 13, 13, concession: 'bpl').total, 2240);
    });
    test('the same trip for a child: 2 rupees a km off', () {
      expect(
        fare('IN-KL-D', 13, 13, concession: 'cancer_or_child').total,
        2788,
      );
    });
    test('Kerala A-level non-A/C under 20 km is the minimum fare', () {
      expect(fare('IN-KL-A-NONAC', 5, 5).total, 600);
    });
    test('Kerala ICU waiting starts after the first hour', () {
      expect(fare('IN-KL-D', 5, 5, wait: 90).total, 2675);
    });
    test('no free period on the card: waiting is noted, not billed', () {
      final f = fare('IN-KL-A-NONAC', 5, 5, wait: 30);
      expect(f.total, 600);
      expect(f.notes, [FareNote.waitingNotBilled]);
    });
    test('oxygen by the hour', () {
      expect(fare('IN-KL-A-AC', 5, 5, oxygen: 30).total, 900);
    });
    test('a BPL discount only where the card gives one', () {
      final f = fare('IN-KL-B', 15, 15, concession: 'bpl');
      expect(f.total, 1300);
      expect(f.notes, [FareNote.noBpl]);
    });
    test('Pune Maruti van, 20 km each way', () {
      expect(fare('IN-MH-PUNE-MARUTI', 20, 20).total, 940);
    });
    test('Pune: the day package is billed when it is lower', () {
      final f = fare('IN-MH-PUNE-MARUTI', 150, 150);
      expect(f.total, 5000);
      expect(f.notes, [FareNote.dayPackage]);
    });
    test('Pune ICU waiting starts after two hours', () {
      expect(fare('IN-MH-PUNE-ICU', 5, 5, wait: 150).total, 2625);
    });
    test('bad input is refused, not priced', () {
      expect(() => fare('IN-KL-D', -1, 5), throwsArgumentError);
      expect(() => fare('IN-KL-D', double.nan, 5), throwsArgumentError);
      expect(
        () => fare('IN-KL-D', 5, 5, concession: 'vip'),
        throwsArgumentError,
      );
    });
  });

  test('900 fares match the R engine to the paisa', () {
    final rows = fixture('price_grid.json') as List;
    expect(rows, hasLength(900));
    for (final r in rows) {
      final f = priceTrip(
        cards[r['id']]!,
        kmGo: d(r['km_go']),
        kmBack: d(r['km_back']),
        waitMinutes: d(r['wait']),
        oxygenMinutes: d(r['oxy']),
        concession: r['conc'] as String,
      );
      final why = jsonEncode(r);
      expect(f.extraKm, closeTo(d(r['extra_km']), 1e-9), reason: why);
      expect(f.kmCharge, closeTo(d(r['km_charge']), 1e-6), reason: why);
      expect(f.wait, closeTo(d(r['wait_c']), 1e-6), reason: why);
      expect(f.oxygen, closeTo(d(r['oxy_c']), 1e-6), reason: why);
      expect(f.discount, closeTo(d(r['disc']), 1e-6), reason: why);
      expect(f.total, closeTo(d(r['total']), 1e-6), reason: why);
      expect(f.notes.length, r['n_flags'], reason: why);
    }
  });

  test('200 real-road trips: honest, padded and capped fares match', () {
    final rows = fixture('priced.json') as List;
    expect(rows, hasLength(200));
    for (final r in rows) {
      final card = cards[r['class_id']]!;
      final go = d(r['km_go']);
      final back = d(r['km_back']);
      double total(double km) => priceTrip(card, kmGo: km, kmBack: back).total;
      final leg = capLeg(d(r['km_padded_go']), go);
      final why = jsonEncode(r);
      expect(total(go), closeTo(d(r['fare_honest']), 1e-6), reason: why);
      expect(
        total(d(r['km_padded_go'])),
        closeTo(d(r['fare_padded']), 1e-6),
        reason: why,
      );
      expect(leg.capped, r['capped'], reason: why);
      expect(leg.billed, closeTo(d(r['km_billed_go']), 1e-9), reason: why);
      expect(
        total(leg.billed),
        closeTo(d(r['fare_fareseal']), 1e-6),
        reason: why,
      );
    }
  });

  test('a padded leg is billed up to 10% over the road route', () {
    final long = capLeg(12, 10);
    expect([long.billed, long.capped, long.excess], [11, true, 1]);
    final fair = capLeg(10.5, 10);
    expect([fair.billed, fair.capped, fair.excess], [10.5, false, 0]);
  });

  test('GPS km match the R meter on clean and noisy tracks', () {
    final tracks = fixture('gps.json') as List;
    expect(tracks, hasLength(8));
    for (final t in tracks) {
      final track = [for (final p in t['pts']) Fix(d(p[0]), d(p[1]))];
      expect(naiveKm(track), closeTo(d(t['naive_km']), 1e-6));
      expect(meterKm(track), closeTo(d(t['meter_km']), 1e-6));
    }
  });

  test('a parked ambulance does not run up the meter', () {
    final parked = [
      for (var i = 0; i < 600; i++)
        Fix(76.94 + (i.isEven ? 4e-5 : -4e-5), 8.51 + (i % 3 - 1) * 4e-5),
    ];
    expect(naiveKm(parked), greaterThan(4));
    expect(meterKm(parked), lessThan(0.03));
  });

  group('A receipt signed by the R meter', () {
    final text = File('test/fixtures/receipt_KL.json').readAsStringSync();
    final receipt = jsonDecode(text) as Map<String, dynamic>;
    final start = text.indexOf('"body":') + 7;
    final body = text.substring(start, text.lastIndexOf(',"sig":'));
    final pem = File('test/fixtures/device_demo_pub.pem').readAsLinesSync();
    final der = base64.decode(pem.where((l) => !l.startsWith('-')).join());
    final key = der.sublist(der.length - 32);

    test('its signature holds here', () async {
      expect(
        await signatureHolds(
          text: body,
          signatureBase64: receipt['sig'] as String,
          publicKey: key,
        ),
        isTrue,
      );
    });

    test('one changed digit breaks it', () async {
      expect(body, contains('"total":4390'));
      expect(
        await signatureHolds(
          text: body.replaceFirst('"total":4390', '"total":4930'),
          signatureBase64: receipt['sig'] as String,
          publicKey: key,
        ),
        isFalse,
      );
    });

    test('a malformed signature is a failed check, not a crash', () async {
      for (final bad in [
        '',
        'x',
        '%%%%',
        base64.encode([1, 2, 3]),
      ]) {
        expect(
          await signatureHolds(
            text: body,
            signatureBase64: bad,
            publicKey: key,
          ),
          isFalse,
        );
      }
    });

    test('its 2,183 events chain to the sealed head and give its km', () {
      final lines = File('test/fixtures/events_KL.jsonl').readAsLinesSync();
      final b = receipt['body'] as Map<String, dynamic>;
      expect(lines, hasLength(b['events'] as int));
      expect(
        chainAll(chainStart(b['device'] as String), lines),
        b['chain_head'],
      );
      final track = [
        for (final e in lines.map(jsonDecode))
          if (e['type'] == 'fix') Fix(d(e['lon']), d(e['lat'])),
      ];
      expect(roundTo(meterKm(track), 3), b['km_go_driven']);
    });

    test('removing one event changes the head', () {
      final lines = File('test/fixtures/events_KL.jsonl').readAsLinesSync();
      final b = receipt['body'] as Map<String, dynamic>;
      lines.removeAt(1000);
      expect(
        chainAll(chainStart(b['device'] as String), lines),
        isNot(b['chain_head']),
      );
    });

    test('the payment link carries the sealed amount', () {
      final b = receipt['body'] as Map<String, dynamic>;
      expect(
        upiLink(
          payeeId: 'demo@fareseal',
          payeeName: 'FareSeal test payee',
          reference: b['receipt'] as String,
          amount: d(b['fare']['total']),
          note: 'Ambulance ${b['receipt']}',
        ),
        b['upi'],
      );
    });
  });
}
