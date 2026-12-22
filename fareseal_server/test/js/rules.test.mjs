// The phone's rules against the same answers the server is tested with.
// Run in fareseal_server: node --test test/js/
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { EXAMPLE, Road } from '../../web/static/js/road.js';
import {
  capLeg, checkBody, meterKm, naiveKm, priceTrip, readLog, roundTo,
} from '../../web/static/js/rules.js';

const json = (name) => JSON.parse(readFileSync(new URL(`../fixtures/${name}`, import.meta.url), 'utf8'));
const cards = new Map(
  JSON.parse(readFileSync(new URL('../../assets/cards.json', import.meta.url), 'utf8')).map((c) => [c.id, c]),
);
const near = (a, b, why, by = 1e-6) => assert.ok(Math.abs(a - b) < by, `${a} is not ${b}: ${why}`);

test('900 fares match the R engine to the paisa', () => {
  const rows = json('price_grid.json');
  assert.equal(rows.length, 900);
  for (const r of rows) {
    const f = priceTrip(cards.get(r.id), {
      kmGo: r.km_go, kmBack: r.km_back, wait: r.wait, oxygen: r.oxy, concession: r.conc,
    });
    const why = JSON.stringify(r);
    near(f.total, r.total, why);
    near(f.kmCharge, r.km_charge, why);
    near(f.wait, r.wait_c, why);
    near(f.oxygen, r.oxy_c, why);
    near(f.discount, r.disc, why);
    assert.equal(f.notes.length, r.n_flags, why);
  }
});

test('200 real-road trips: honest, padded and capped fares match', () => {
  const rows = json('priced.json');
  assert.equal(rows.length, 200);
  for (const r of rows) {
    const card = cards.get(r.class_id);
    const total = (km) => priceTrip(card, { kmGo: km, kmBack: r.km_back }).total;
    const leg = capLeg(r.km_padded_go, r.km_go);
    const why = JSON.stringify(r);
    near(total(r.km_go), r.fare_honest, why);
    near(total(r.km_padded_go), r.fare_padded, why);
    near(total(leg.billed), r.fare_fareseal, why);
    assert.equal(leg.capped, r.capped, why);
  }
});

test('GPS km match the R meter', () => {
  for (const t of json('gps.json')) {
    near(naiveKm(t.pts), t.naive_km, t.trip);
    near(meterKm(t.pts), t.meter_km, t.trip);
  }
});

test('a replayed road reads close to its length, never more than 1% over', () => {
  const roads = JSON.parse(readFileSync(new URL('../../assets/replays.json', import.meta.url), 'utf8'));
  for (const spec of roads) {
    const road = new Road(spec);
    const events = Array.from({ length: road.steps + 1 }, (_, t) => ({ type: 'fix', t, ...road.fix(t) }));
    const { kmDriven } = readLog(events);
    const share = kmDriven / naiveKm(spec.line);
    assert.ok(share > 0.96 && share < 1.01, `${spec.id}: ${kmDriven} km read, ${share}`);
    if (spec.id === 'kl-long') near(kmDriven, EXAMPLE.driven, 'the example on the front page');
  }
});

test('the receipt signed in R passes the four sums, and fails when changed', () => {
  const receipt = json('receipt_KL.json').body;
  const events = readFileSync(new URL('../fixtures/events_KL.jsonl', import.meta.url), 'utf8')
    .trim().split('\n').map((l) => ({ t: 0, ...JSON.parse(l) }));
  const card = cards.get(receipt.tariff_id);
  assert.deepEqual(checkBody(receipt, card, events), { cap: true, fare: true, payment: true, km: true });
  const dearer = structuredClone(receipt);
  dearer.fare.total = 4930;
  assert.deepEqual(checkBody(dearer, card, events), { cap: true, fare: false, payment: false, km: true });
  const longer = structuredClone(receipt);
  longer.km_go_driven = 39.4;
  assert.deepEqual(checkBody(longer, card, events), { cap: false, fare: true, payment: true, km: false });
});

test('waiting ends by itself once the ambulance has driven off', () => {
  const at = (t, lat, type = 'fix') => ({ type, t, lat, lon: 76.94 });
  const events = [at(0, 8.5), at(10, 8.5), { type: 'wait', t: 20 }];
  for (let s = 30; s <= 900; s += 30) events.push(at(s, 8.5));
  events.push(at(910, 8.51), at(2000, 8.6), { type: 'drop', t: 2010 });
  const r = readLog(events);
  assert.equal(r.waitMinutes, 14);
  assert.equal(r.stops.length, 1);
  assert.equal(r.hasGap, true);
});

test('rounding goes to the even digit only on an exact tie', () => {
  assert.equal(roundTo(0.125, 2), 0.12);
  assert.equal(roundTo(0.375, 2), 0.38);
  assert.equal(roundTo(2.5, 0), 2);
  assert.equal(roundTo(-1.005, 2), -1);
});
