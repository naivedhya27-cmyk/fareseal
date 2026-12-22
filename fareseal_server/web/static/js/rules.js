// FareSeal's meter rules on the phone. Twin of lib/src/rules in the server:
// the phone works the fare out for itself and signs only if both agree.

export const LEG_TOLERANCE = 0.10;
export const WORST_ACCURACY = 50;
export const WAIT_RADIUS = 150;
const GAP_SECONDS = 120;
const GAP_METRES = 1000;

/** The nearest candidate wins, an exact tie goes to the even digit. */
export function roundTo(x, digits) {
  if (x === 0 || !Number.isFinite(x)) return x;
  if (x < 0) return -roundTo(-x, digits);
  const p = 10 ** digits;
  const x10 = p * x;
  const i10 = Math.floor(x10);
  const down = i10 / p;
  const up = Math.ceil(x10) / p;
  const toUp = up - x;
  const toDown = x - down;
  return toUp < toDown || (i10 % 2 === 1 && toUp === toDown) ? up : down;
}

const has = (v) => v !== null && v !== undefined;

/** Prices one trip on one row of the fare card (km and minutes). */
export function priceTrip(card, { kmGo, kmBack, wait = 0, oxygen = 0, concession = 'none' }) {
  if (![kmGo, kmBack, wait, oxygen].every((v) => v >= 0)) throw new Error('bad input');
  if (!['none', 'cancer_or_child', 'bpl'].includes(concession)) throw new Error('bad concession');
  const notes = [];
  const km = roundTo(kmGo + (card.km_with_return ? kmBack : 0), 1);
  const extra = Math.max(0, roundTo(km - card.base_km, 1));
  let rate = card.per_km;
  if (concession === 'cancer_or_child') {
    if (has(card.conc_cancer_child_km)) rate -= card.conc_cancer_child_km;
    else notes.push('no_cancer_child_concession');
  }
  const kmCharge = roundTo(extra * rate, 2);
  let waitCharge = 0;
  if (wait > 0) {
    if (has(card.free_wait_min)) {
      waitCharge = roundTo((Math.max(0, wait - card.free_wait_min) / 60) * card.wait_hr, 2);
    } else notes.push('waiting_no_free_period');
  }
  let oxygenCharge = 0;
  if (oxygen > 0) {
    if (has(card.oxygen_hr)) oxygenCharge = roundTo((oxygen / 60) * card.oxygen_hr, 2);
    else notes.push('oxygen_no_rate');
  }
  const gross = card.base_fare + kmCharge + waitCharge + oxygenCharge;
  let discount = 0;
  if (concession === 'bpl') {
    if (card.bpl_pct > 0) discount = roundTo((gross * card.bpl_pct) / 100, 2);
    else notes.push('no_bpl_concession');
  }
  let total = roundTo(gross - discount, 2);
  if (has(card.day_charge) && km <= card.day_km) {
    const day = card.day_charge + card.day_extra;
    if (total > day) {
      total = day;
      notes.push('day_package');
    }
  }
  return {
    km, extraKm: extra, rate, base: card.base_fare, kmCharge,
    wait: waitCharge, oxygen: oxygenCharge, discount, total, notes,
  };
}

/** Bills a driven leg up to the fastest road plus 10%. */
export function capLeg(driven, road, tolerance = LEG_TOLERANCE) {
  const limit = roundTo(road * (1 + tolerance), 3);
  return {
    billed: roundTo(Math.min(driven, limit), 3),
    capped: driven > limit,
    excess: roundTo(Math.max(0, driven - limit), 3),
  };
}

const rad = (d) => (d * Math.PI) / 180;

/** Metres between two [lon, lat] points. */
export function metresBetween(a, b) {
  const h = Math.sin((rad(b[1]) - rad(a[1])) / 2) ** 2
    + Math.cos(rad(a[1])) * Math.cos(rad(b[1])) * Math.sin((rad(b[0]) - rad(a[0])) / 2) ** 2;
  return 2 * Math.atan2(Math.sqrt(h), Math.sqrt(1 - h)) * 6378137;
}

export function naiveKm(track) {
  let m = 0;
  for (let i = 1; i < track.length; i++) m += metresBetween(track[i - 1], track[i]);
  return m / 1000;
}

/** A 5-fix moving average, then a fix counts once it is 25 m from the last. */
export function meterKm(track, window = 5, step = 25) {
  if (track.length < 2) return 0;
  let points = track;
  if (track.length > window) {
    const half = Math.floor(window / 2);
    points = [track[0]];
    for (let i = half; i < track.length - half; i++) {
      let lon = 0;
      let lat = 0;
      for (let k = i - half; k <= i + half; k++) {
        lon += track[k][0] / window;
        lat += track[k][1] / window;
      }
      points.push([lon, lat]);
    }
    points.push(track[track.length - 1]);
  }
  const counted = [points[0]];
  for (let i = 1; i < points.length; i++) {
    const last = counted[counted.length - 1];
    const dx = (points[i][0] - last[0]) * 111320 * Math.cos(rad(last[1]));
    const dy = (points[i][1] - last[1]) * 111320;
    if (i === points.length - 1 || dx * dx + dy * dy >= step * step) counted.push(points[i]);
  }
  return naiveKm(counted);
}

/** Km, waiting and oxygen from a list of events (already parsed). */
export function readLog(events) {
  const track = [];
  const stops = [];
  let waitSeconds = 0;
  let oxygenSeconds = 0;
  let waitFrom = null;
  let waitAt = null;
  let oxygenFrom = null;
  let lastFix = null;
  let hasGap = false;
  const endWait = (t) => {
    if (waitFrom === null) return;
    const s = Math.max(0, t - waitFrom);
    waitSeconds += s;
    if (s >= 300 && waitAt) stops.push(waitAt);
    waitFrom = null;
    waitAt = null;
  };
  for (const e of events) {
    if (e.type === 'fix') {
      if ((e.acc ?? 0) > WORST_ACCURACY) continue;
      const here = [e.lon, e.lat];
      if (waitFrom !== null) {
        waitAt ??= here;
        if (metresBetween(waitAt, here) > WAIT_RADIUS) endWait(e.t);
      }
      if (lastFix !== null && e.t - lastFix > GAP_SECONDS
        && metresBetween(track[track.length - 1], here) > GAP_METRES) hasGap = true;
      lastFix = e.t;
      track.push(here);
    } else if (e.type === 'wait') {
      if (waitFrom === null) {
        waitFrom = e.t;
        waitAt = track.length ? track[track.length - 1] : null;
      }
    } else if (e.type === 'go') {
      endWait(e.t);
    } else if (e.type === 'o2on') {
      oxygenFrom ??= e.t;
    } else if (e.type === 'o2off' && oxygenFrom !== null) {
      oxygenSeconds += Math.max(0, e.t - oxygenFrom);
      oxygenFrom = null;
    }
  }
  const last = events.length ? events[events.length - 1].t : 0;
  const waiting = waitFrom !== null;
  endWait(last);
  if (oxygenFrom !== null) oxygenSeconds += Math.max(0, last - oxygenFrom);
  return {
    kmDriven: roundTo(meterKm(track), 3),
    kmNaive: roundTo(naiveKm(track), 3),
    waitMinutes: Math.floor(waitSeconds / 60),
    oxygenMinutes: Math.floor(oxygenSeconds / 60),
    waiting,
    onOxygen: oxygenFrom !== null,
    track,
    stops,
    hasGap,
  };
}

/** The fare of a receipt body worked out again from its own figures. */
export function fareOfBody(body, card) {
  return priceTrip(card, {
    kmGo: body.km_go_billed,
    kmBack: body.km_back_billed,
    wait: body.wait_min,
    oxygen: body.oxygen_min,
    concession: body.concession,
  });
}

const same = (a, b) => Math.abs(a - b) < 0.0005;

/** The checks that need no key: cap, fare, payment link and the log's km. */
export function checkBody(body, card, events) {
  const road = body.km_go_road;
  const cap = road === null
    ? same(body.km_go_billed, body.km_go_driven)
    : same(body.km_go_billed, capLeg(body.km_go_driven, road).billed);
  const total = body.fare.total;
  const asked = Number(new URLSearchParams(body.upi.split('?')[1]).get('am'));
  const read = readLog(events);
  return {
    cap,
    fare: Boolean(card) && same(fareOfBody(body, card).total, total),
    payment: same(asked, total),
    km: events.length === body.events && same(read.kmDriven, body.km_go_driven)
      && read.waitMinutes >= body.wait_min && read.oxygenMinutes === body.oxygen_min,
  };
}
