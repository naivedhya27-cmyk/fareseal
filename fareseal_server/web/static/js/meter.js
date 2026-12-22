// The meter in the driver's phone. It writes the log, shows the fare, and at
// the end signs the receipt, but only if its own sums agree with the server's.
import { Road } from './road.js';
import { capLeg, checkBody, priceTrip, readLog } from './rules.js';
import {
  canSeal, chainNext, chainStart, dropTrip, forgetKey, loadLines, loadTrip, phoneKey, saveLines, saveTrip, sha256Hex,
} from './seal.js';
import { $, api, Digits, drawTrack, el, km1, rupees, say, when } from './ui.js';

const UPLOAD_EVERY = 8000;
const LINES_PER_CALL = 500;
const REPLAY_SPEED = 60;
const REPLAY_UPLOAD_EVERY = 1000; // a minute of the road goes by in a second
const CONCESSIONS = { none: 'None', cancer_or_child: 'Cancer patient or child', bpl: 'Below poverty line family' };

const dials = {
  fare: new Digits($('fare'), 7, 'Fare in rupees'),
  km: new Digits($('km'), 4, 'Kilometres'),
  wait: new Digits($('wait'), 3, 'Minutes waited'),
  oxygen: new Digits($('oxygen'), 3, 'Minutes of oxygen'),
};

let account;
let card;
let cardsText;
let phone;
let trip = null;
let roads = [];
let watch = null;
let timers = [];
let lock = null;

const trouble = (text, kind) => say($('trouble'), text, kind);
const show = (...ids) => {
  for (const id of ['new', 'replays', 'ride', 'end', 'past', 'about']) $(id).hidden = !ids.includes(id);
};

/** The running trip: its log, and as much of the chain as has been worked out. */
class Trip {
  constructor(meta, lines) {
    this.meta = meta;
    this.lines = lines;
    this.events = lines.map((l) => JSON.parse(l));
    this.saved = 0;
    this.sent = 1;
    this.hashed = 0;
    this.head = null;
    this.played = this.t; // The clock of a replay.
  }

  /** The time of the last event. */
  get t() { return this.events[this.events.length - 1].t; }

  /** The time now: the phone's, the replay's, or the end of a stopped trip. */
  get now() {
    if (this.meta.state !== 'running') return this.t;
    return this.meta.replay ? this.played : Math.floor(Date.now() / 1000) + this.meta.offset;
  }

  add(type, extra = {}) {
    const e = { seq: this.lines.length, type, t: Math.max(this.t, this.now), ...extra };
    this.events.push(e);
    this.lines.push(JSON.stringify(e));
  }

  /** The trip as it stands now. */
  read() {
    return readLog([...this.events, { type: 'now', t: Math.max(this.t, this.now) }]);
  }

  async headAfter(count) {
    if (this.head === null || this.hashed > count) {
      this.head = await chainStart(phone.code);
      this.hashed = 0;
    }
    while (this.hashed < count) {
      this.head = await chainNext(this.head, this.lines[this.hashed]);
      this.hashed++;
    }
    return this.head;
  }

  async save() {
    const from = this.saved;
    this.saved = this.lines.length;
    if (from < this.saved) await saveLines(this.meta.token, from, this.lines.slice(from));
    await saveTrip(account.reg_no, this.meta);
  }

  /** Sends what the server does not have yet; one call at a time. */
  upload() {
    this.uploading ??= this.send().finally(() => { this.uploading = null; });
    return this.uploading;
  }

  async send(again = true) {
    while (this.sent < this.lines.length) {
      const batch = this.lines.slice(this.sent, this.sent + LINES_PER_CALL);
      const end = this.sent + batch.length;
      try {
        const answer = await api(`/trips/${this.meta.token}/events`, { lines: batch });
        if (answer.last_seq === end - 1 && answer.head !== await this.headAfter(end)) {
          throw new Error('The server\'s log differs from this phone\'s.');
        }
        this.sent = answer.last_seq + 1;
      } catch (e) {
        if (e.code !== 'gap_in_log' || !again) throw e;
        this.sent = (await api(`/trips/${this.meta.token}`)).last_seq + 1;
        return this.send(false);
      }
    }
  }
}

/** The fare if the trip ended here. The server's fareSoFar does the same. */
function fareSoFar(reading) {
  const { go, back, concession } = trip.meta;
  const driven = reading.kmDriven;
  return priceTrip(card, {
    kmGo: go === null ? driven : capLeg(driven, go).billed,
    kmBack: back === null ? driven : Math.min(driven, back),
    wait: reading.waitMinutes,
    oxygen: reading.oxygenMinutes,
    concession,
  });
}

function dash(reading) {
  dials.fare.show(fareSoFar(reading).total.toFixed(2));
  dials.km.show(reading.kmDriven.toFixed(1));
  dials.wait.show(String(reading.waitMinutes));
  dials.oxygen.show(String(reading.oxygenMinutes));
  const { go } = trip.meta;
  const billed = go === null ? reading.kmDriven : capLeg(reading.kmDriven, go).billed;
  $('cap').hidden = billed >= reading.kmDriven;
  $('cap').textContent = `The fastest road is ${km1(go ?? 0)} km. Anything beyond ${km1(billed)} km is not billed.`;
  const stopped = trip.meta.state !== 'running';
  const flag = $('flag');
  flag.textContent = stopped ? 'Stopped' : reading.waiting ? 'Waiting' : 'Hired';
  flag.className = `flag ${stopped || reading.waiting ? 'stopped' : 'hired'}`;
  $('b-wait').setAttribute('aria-pressed', String(reading.waiting));
  $('b-wait').textContent = reading.waiting ? 'Drive on' : 'Waiting';
  $('b-oxygen').setAttribute('aria-pressed', String(reading.onOxygen));
  $('b-oxygen').textContent = reading.onOxygen ? 'Oxygen off' : 'Oxygen on';
}

function sealLine() {
  const count = (n) => n.toLocaleString('en-IN');
  $('line').replaceChildren(
    el('b', {}, count(trip.lines.length)), ' log lines, ',
    trip.offline ? `${count(trip.lines.length - trip.sent)} wait on this phone for a signal` : 'each locked to the one before',
  );
}

function drawMap(reading) {
  $('track').replaceChildren(drawTrack(reading.track, reading.stops));
}

function refresh() {
  const reading = trip.read();
  trip.waiting = reading.waiting;
  dash(reading);
  sealLine();
  return reading;
}

async function sync() {
  try {
    await trip.save();
    await trip.upload();
    trip.offline = false;
    trouble('');
  } catch (e) {
    trip.offline = e.code === 'offline';
    if (e.status === 401) trouble('You are signed out. Sign in again in another tab; the meter keeps running.', 'warn');
    else if (!trip.offline) trouble(e.message);
  }
}

async function stayAwake() {
  try { lock = await navigator.wakeLock?.request('screen'); } catch { lock = null; }
}
document.addEventListener('visibilitychange', () => {
  if (document.visibilityState === 'visible' && trip?.meta.state === 'running') stayAwake();
});

function stopAll() {
  if (watch !== null) navigator.geolocation.clearWatch(watch);
  watch = null;
  timers.forEach(clearInterval);
  timers = [];
  lock?.release().catch(() => {});
  lock = null;
}

// A live trip

const six = (v) => Math.round(v * 1e6) / 1e6;
const position = () => new Promise((resolve, reject) => {
  if (!navigator.geolocation) reject(new Error('This phone gives no position.'));
  else {
    navigator.geolocation.getCurrentPosition(resolve, (e) => reject(new Error(e.code === 1
      ? 'FareSeal needs this phone\'s position to count the km. Allow it for this site and try again.'
      : 'No position yet. Step out from under the roof and try again.')), { enableHighAccuracy: true, timeout: 20000, maximumAge: 5000 });
  }
});

function drive() {
  let last = 0;
  watch = navigator.geolocation.watchPosition((p) => {
    if (trip.now - last < (trip.waiting ? 15 : 1)) return;
    last = trip.now;
    trip.add('fix', { lat: six(p.coords.latitude), lon: six(p.coords.longitude), acc: Math.round(p.coords.accuracy) });
  }, (e) => {
    if (e.code === 1) trouble('The position was switched off. The km are not being counted.');
  }, { enableHighAccuracy: true, maximumAge: 0, timeout: 60000 });
  timers.push(setInterval(refresh, 1000), setInterval(() => drawMap(trip.read()), 5000));
  refresh();
}

// A replay: a real road with a simulated GPS signal, at 60 times the speed.

function playOn() {
  const spec = roads.find((r) => r.id === trip.meta.replay);
  if (!spec) return trouble('This road is not available.');
  const road = new Road(spec);
  let quick = false;
  $('b-skip').hidden = trip.meta.step >= road.steps;
  $('b-skip').onclick = () => { quick = true; };
  const second = () => {
    if (!trip.waiting && trip.meta.step >= road.steps) return;
    trip.played++;
    if (trip.waiting) {
      if (trip.played % 15) return;
    } else trip.meta.step++;
    trip.add('fix', road.fix(trip.meta.step));
  };
  let count = 0;
  timers.push(setInterval(() => {
    const seconds = quick && !trip.waiting ? 200 : REPLAY_SPEED / 10;
    for (let i = 0; i < seconds; i++) second();
    const reading = refresh();
    if (count++ % 5 === 0) drawMap(reading);
    if (trip.meta.step >= road.steps && !trip.waiting && $('arrived').hidden) {
      $('b-skip').hidden = true;
      $('arrived').textContent = `Arrived at ${trip.meta.to}. End the trip to seal the fare.`;
      $('arrived').hidden = false;
      drawMap(reading);
    }
  }, 100));
  refresh();
}

function run() {
  show('ride');
  $('arrived').hidden = true;
  $('sure').hidden = true;
  $('b-skip').hidden = true;
  $('b-oxygen').hidden = card.oxygen_hr === null;
  $('b-wait').classList.toggle('all', card.oxygen_hr === null);
  $('family').src = `/api/receipts/${trip.meta.token}/link.svg`;
  drawMap(trip.read());
  stayAwake();
  if (trip.meta.replay) playOn();
  else drive();
  timers.push(setInterval(() => trip.save(), 2000), setInterval(sync, trip.meta.replay ? REPLAY_UPLOAD_EVERY : UPLOAD_EVERY));
  sync();
}

$('b-wait').onclick = () => {
  trip.add(trip.read().waiting ? 'go' : 'wait');
  refresh();
};
$('b-oxygen').onclick = () => {
  trip.add(trip.read().onOxygen ? 'o2off' : 'o2on');
  refresh();
};
$('b-end').onclick = () => { $('sure').hidden = false; $('b-yes').focus(); };
$('b-no').onclick = () => { $('sure').hidden = true; };
$('b-yes').onclick = () => {
  stopAll();
  trip.add('drop');
  trip.meta.state = 'stopped';
  seal();
};

// The end of a trip

function step(id, state) { $(id).className = state; }

/** Why this phone will not sign, or an empty list. */
async function objections(text, head) {
  const b = JSON.parse(text);
  const why = [];
  const sums = checkBody(b, card, trip.events);
  if (!sums.km) why.push('the km');
  if (!sums.cap) why.push('the route cap');
  if (!sums.fare) why.push('the fare');
  if (!sums.payment || new URL(b.upi).searchParams.get('pa') !== account.upi) why.push('the payment link');
  if (b.tariff_id !== card.id || b.tariff_sha256 !== await sha256Hex(cardsText)) why.push('the fare card');
  if (b.vehicle !== account.reg_no || b.device !== phone.code || b.chain_head !== head
    || b.receipt !== trip.meta.receipt || b.replay !== Boolean(trip.meta.replay)
    || b.concession !== trip.meta.concession) why.push('the details of the trip');
  return why;
}

async function seal() {
  show('end');
  const { token } = trip.meta;
  $('b-again').hidden = true;
  $('b-drop').hidden = true;
  ['s-log', 's-price', 's-check', 's-sign'].forEach((id) => step(id, ''));
  trouble('');
  refresh();
  try {
    step('s-log', 'now');
    await trip.save();
    await trip.upload();
    step('s-log', 'done');
    step('s-price', 'now');
    const head = await trip.headAfter(trip.lines.length);
    const { text } = await api(`/trips/${token}/close`, { head, last_seq: trip.lines.length - 1 });
    step('s-price', 'done');
    step('s-check', 'now');
    const why = await objections(text, head);
    if (why.length) throw new Error(`Not signed. The server and this phone do not agree on ${why.join(', ')}.`);
    step('s-check', 'done');
    step('s-sign', 'now');
    await api(`/trips/${token}/seal`, { signature: await phone.sign(text) });
    step('s-sign', 'done');
    await dropTrip(account.reg_no, token);
    location.assign(`/r/${token}`);
  } catch (e) {
    for (const id of ['s-log', 's-price', 's-check', 's-sign']) if ($(id).className === 'now') step(id, '');
    if (e.code === 'offline') {
      trouble('No signal. The trip is stopped and safe on this phone. It will be sealed when the signal is back.', 'warn');
      setTimeout(seal, 10000);
    } else {
      trouble(e.code === 'no_gps' ? 'The phone never got a position on this trip, so there is nothing to price.' : e.message);
      $('b-again').hidden = false;
      $('b-drop').hidden = false;
    }
  }
}
$('b-again').onclick = seal;
$('b-drop').onclick = async () => {
  await dropTrip(account.reg_no, trip.meta.token);
  trip = null;
  home();
};

// Starting a trip

const places = new Map();
let typing;
for (const name of ['from', 'to']) {
  $('new').elements[name].addEventListener('input', (event) => {
    clearTimeout(typing);
    const q = event.target.value.trim();
    if (places.has(q)) return quote();
    $('quote').hidden = true;
    if (q.length < 2) return;
    typing = setTimeout(async () => {
      const found = await api(`/places?q=${encodeURIComponent(q)}`).catch(() => []);
      for (const p of found) if (!places.has(p.name)) places.set(p.name, p);
      $(`${name}-list`).replaceChildren(...found.map((p) => el('option', { value: p.name })));
      if (places.has(event.target.value.trim())) quote();
    }, 250);
  });
}
$('new').elements.concession.onchange = () => quote();

const spot = (name) => {
  const text = $('new').elements[name].value.trim();
  return places.get(text) ?? { name: text };
};

let asked = 0;
async function quote() {
  const [from, to] = [spot('from'), spot('to')];
  if (from.lat === undefined || to.lat === undefined) return;
  const mine = ++asked;
  const box = $('quote');
  say(box, 'Asking for the road distance…', '');
  try {
    const q = await api('/quote', { from, to, concession: $('new').elements.concession.value });
    if (mine !== asked) return;
    if (!q.road) return say(box, 'The road distance is not known right now. The meter works without it.', 'warn');
    say(box, `About ${rupees(q.fare.total)} for ${km1(q.road.go)} km there and ${km1(q.road.back)} km back. `
      + `It cannot go above ${rupees(q.most)}, apart from waiting and oxygen.`, '');
  } catch (e) {
    if (mine === asked) say(box, e.message, 'warn');
  }
}

async function open(request, extra) {
  const answer = await api('/trips', { device: phone.code, ...request });
  const first = JSON.parse(answer.first);
  if (await chainNext(await chainStart(phone.code), answer.first) !== answer.head
    || first.vehicle !== account.reg_no || first.card !== card.id) throw new Error('The server opened a different trip.');
  trip = new Trip({
    token: answer.token,
    receipt: answer.receipt,
    from: answer.from,
    to: answer.to,
    go: first.road_km_go,
    back: first.road_km_back,
    concession: first.concession,
    offset: first.t - Math.floor(Date.now() / 1000),
    replay: null,
    step: -1,
    state: 'running',
    ...extra,
  }, [answer.first]);
  await trip.save();
  run();
}

$('new').addEventListener('submit', async (event) => {
  event.preventDefault();
  const button = event.target.querySelector('button');
  button.disabled = true;
  trouble('');
  try {
    const here = await position();
    const [from, to] = [spot('from'), spot('to')];
    if (from.lat === undefined) Object.assign(from, { lat: six(here.coords.latitude), lon: six(here.coords.longitude) });
    if (!to.name) to.name = 'Not decided at the start';
    await open({ from, to, concession: event.target.elements.concession.value });
  } catch (e) {
    trouble(e.message);
  }
  button.disabled = false;
});

$('play').onclick = async () => {
  $('play').disabled = true;
  trouble('');
  try {
    const id = $('replay').value;
    await open({ replay: id, concession: $('new').elements.concession.value }, { replay: id });
  } catch (e) {
    trouble(e.message);
  }
  $('play').disabled = false;
};

// Opening the page

async function home() {
  stopAll();
  show('new', 'replays', 'about');
  $('flag').textContent = 'For hire';
  $('flag').className = 'flag';
  dials.fare.show(card.base_fare.toFixed(2));
  dials.km.show('0.0');
  dials.wait.show('0');
  dials.oxygen.show('0');
  $('cap').hidden = true;
  $('line').textContent = `Minimum fare for ${card.base_km} km. This phone signs as ${phone.code}.`;
  const trips = await api('/trips').catch(() => []);
  if (trip) return;
  $('past').hidden = !trips.length;
  $('trips').replaceChildren(...trips.map((t) => el('li', {},
    el('span', {},
      t.state === 'sealed' ? el('a', { href: `/r/${t.token}` }, t.to) : t.to,
      el('br'), el('span', { class: 'small soft' }, `${when(t.started)}${t.replay ? ', replay' : ''}`)),
    el('span', { class: 'num' }, t.state === 'sealed' ? rupees(t.total) : 'not sealed'))));
}

$('signout').onclick = async () => {
  await api('/signout', {}).catch(() => {});
  localStorage.removeItem('fareseal');
  location.assign('/');
};
$('erase').addEventListener('submit', async (event) => {
  event.preventDefault();
  try {
    await api('/erase', { pin: event.target.elements.pin.value });
    await forgetKey(account.reg_no);
    localStorage.removeItem('fareseal');
    location.assign('/');
  } catch (e) {
    trouble(e.message);
    $('trouble').scrollIntoView({ block: 'center' });
  }
});

/** The account and the card; the last known ones if there is no signal. */
async function know() {
  try {
    const { account: me } = await api('/me');
    if (!me) return location.assign('/#enter');
    if (me.role !== 'crew') return location.assign('/office');
    const text = await (await fetch('/api/cards')).text();
    const known = { me, text, roads: await api('/replays') };
    localStorage.setItem('fareseal', JSON.stringify(known));
    return known;
  } catch (e) {
    const kept = JSON.parse(localStorage.getItem('fareseal') ?? 'null');
    if (e.code !== 'offline' || !kept) throw e;
    return kept;
  }
}

async function start() {
  if (!await canSeal()) {
    return trouble('This browser cannot make a seal. Use a current Chrome, Edge, Safari or Firefox, and not a private window.');
  }
  const known = await know();
  if (!known) return;
  account = known.me;
  roads = known.roads;
  cardsText = known.text;
  card = JSON.parse(cardsText).find((c) => c.id === account.card);
  phone = await phoneKey(account.reg_no);
  $('plate').textContent = account.reg_no;
  $('plate').hidden = false;
  $('class').textContent = card.class;
  $('about-text').textContent = `${account.operator}. Fares are paid to ${account.upi}. Class: ${card.class}.`;

  const offered = ['none', card.conc_cancer_child_km ? 'cancer_or_child' : null, card.bpl_pct ? 'bpl' : null].filter(Boolean);
  $('new').elements.concession.append(...offered.map((c) => el('option', { value: c }, CONCESSIONS[c])));
  $('concession-label').hidden = offered.length < 2;
  $('replay').append(...roads.map((r) => el('option', { value: r.id }, r.kind === 'direct'
    ? `The fastest road: ${r.from.name} to ${r.to.name}`
    : `The long road through ${r.through}: ${r.from.name} to ${r.to.name}`)));

  const kept = await loadTrip(account.reg_no);
  if (kept) {
    trip = new Trip(kept, await loadLines(kept.token));
    trip.saved = trip.lines.length;
    if (kept.state === 'running') run();
    else seal();
    return;
  }
  await api('/device', { key: phone.publicKey, proof: await phone.sign(`FareSeal device|${account.reg_no}`) });
  home();
}

// One tab at a time may write the log.
async function alone(mine) {
  if (!mine) return trouble('The meter is already open in another tab.', 'warn');
  await start().catch((e) => trouble(e.message));
  await new Promise(() => {}); // Keeps the lock while the page is open.
}
if (navigator.locks) navigator.locks.request('fareseal-meter', { ifAvailable: true }, alone);
else alone(true);

if ('serviceWorker' in navigator) navigator.serviceWorker.register('/sw.js').catch(() => {});
