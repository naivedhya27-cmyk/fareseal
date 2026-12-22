// The family's page. During the drive it is the meter; afterwards it is the
// receipt, which this phone checks for itself.
import { capLeg, checkBody, fareOfBody, readLog } from './rules.js';
import { chainAll, deviceCode, fromBase64, sha256Hex, signatureHolds } from './seal.js';
import { $, api, Digits, drawTrack, el, km1, km2, rupees, svg, when } from './ui.js';
import { LANGUAGES, speak, t, wanted } from './words.js';

const token = location.pathname.split('/')[2];
const REFRESH = 8000;
const REPLAY_REFRESH = 1000; // a replay runs at 60 times the speed

let data = null; // what the server sent
let text = null; // the receipt on show: the real one, or the reader's change
let cardsText;
let cards;
let checked = null;

async function verify() {
  const b = JSON.parse(text);
  const card = cards.find((c) => c.id === b.tariff_id);
  const key = fromBase64(data.key);
  const events = data.lines.map((l) => JSON.parse(l));
  const sums = checkBody(b, card, events);
  const signature = await signatureHolds(text, data.signature, key);
  return {
    signature: signature ?? (text === data.text && data.server.signature ? 'ask' : false),
    card: Boolean(card) && b.tariff_sha256 === await sha256Hex(cardsText) && b.device === await deviceCode(key),
    cap: sums.cap,
    sum: sums.fare,
    payment: sums.payment,
    log: sums.km && b.chain_head === await chainAll(b.device, data.lines),
    again: card ? fareOfBody(b, card).total : null,
    reading: readLog(events),
  };
}

function mark(good) {
  return svg('svg', { viewBox: '0 0 48 48', 'aria-hidden': 'true' },
    svg('path', { d: 'M24 2l5 4 6-1 3 6 6 3-1 6 4 5-4 5 1 6-6 3-3 6-6-1-5 4-5-4-6 1-3-6-6-3 1-6-4-5 4-5-1-6 6-3 3-6 6 1z', fill: good ? '#14613a' : '#c4122e' }),
    svg('path', { d: good ? 'M15 25l6 6 12-13' : 'M17 17l14 14M31 17L17 31', fill: 'none', stroke: '#fff', 'stroke-width': 4 }));
}

function bill(b, card) {
  const f = b.fare;
  const line = (label, amount) => el('div', {}, el('span', {}, label), el('span', {}, amount));
  return el('div', { class: 'bill' },
    line(t('base', { km: card.base_km }), rupees(f.base)),
    f.extra_km > 0 ? line(t('extra', { km: km1(f.extra_km), rate: f.rate }), rupees(f.km_charge)) : null,
    b.wait_min > 0 ? line(t('waited', { min: b.wait_min }), rupees(f.wait)) : null,
    b.oxygen_min > 0 ? line(t('oxygen_line', { min: b.oxygen_min }), rupees(f.oxygen)) : null,
    f.discount > 0 ? line(t('discount'), `−${rupees(f.discount)}`) : null,
    b.flags.includes('day_package') ? line(t('day'), rupees(f.total)) : null,
    el('div', { class: 'total' }, el('span', {}, t('total')), el('span', {}, rupees(f.total))));
}

function paper(b, card) {
  const row = (key, value) => [el('dt', {}, t(key)), el('dd', {}, value)];
  const road = b.km_go_road;
  return el('article', { class: 'paper' },
    el('h1', {}, t('title')),
    el('p', { class: 'no' }, b.receipt),
    el('dl', {},
      ...row('date', when(b.issued_at)), ...row('vehicle', b.vehicle), ...row('operator', b.operator),
      ...row('class', b.class), ...row('from', b.boarding.name), ...row('to', b.drop.name)),
    el('hr'),
    bill(b, card),
    el('hr'),
    el('div', { class: 'why' },
      el('p', {}, road === null
        ? t('way_unknown', { driven: km2(b.km_go_driven) })
        : t('way', { driven: km2(b.km_go_driven), road: km2(road) })),
      b.unbilled_km > 0 ? el('p', {}, t('capped', { billed: km2(b.km_go_billed) })) : null,
      el('p', {}, t('back', { km: km2(b.km_back_billed) })),
      el('p', {}, `${t('source')}: ${b.authority}. `, el('a', { href: b.card_source, target: '_blank', rel: 'noreferrer' }, new URL(b.card_source).hostname))));
}

function payment(b) {
  const code = el('img', { src: `/api/receipts/${token}/upi.svg`, alt: t('pay_scan'), width: 240, height: 240 });
  const total = rupees(b.fare.total);
  if (b.replay) {
    return el('section', { class: 'pay' },
      el('p', { class: 'note warn' }, t('replay')), code, el('p', { class: 'soft' }, t('pay_replay', { total })));
  }
  return el('section', { class: 'pay' },
    el('h2', {}, t('pay')),
    el('p', { class: 'amount' }, total),
    code,
    el('p', {}, t('pay_scan')),
    el('a', { class: 'button go', href: b.upi }, t('pay_button')),
    el('p', { class: 'soft' }, t('pay_cash')));
}

function checks() {
  const lines = data.lines.length.toLocaleString('en-IN');
  const total = checked.again === null ? '' : rupees(checked.again);
  return el('section', { class: 'stack' },
    el('h2', {}, t('checks')),
    el('ul', { class: 'checks' }, ...['signature', 'card', 'cap', 'sum', 'payment', 'log'].map((name) => {
      const state = checked[name];
      const verdict = state === 'ask' ? 'ask' : state ? 'yes' : 'no';
      return el('li', { class: verdict === 'no' ? 'no' : 'yes' }, el('b', {}, t(name)), el('span', {}, t(`${name}_${verdict}`, { lines, total })));
    })));
}

function cheat(b) {
  const real = text === data.text;
  const form = el('form', {
    class: 'box-plain noprint',
    onsubmit: (event) => {
      event.preventDefault();
      const amount = Number(event.target.elements.amount?.value);
      if (real) {
        const changed = JSON.parse(data.text);
        changed.fare.total = amount;
        text = JSON.stringify(changed);
      } else text = data.text;
      show().then(() => scrollTo({ top: 0, behavior: 'smooth' }));
    },
  }, el('h3', {}, t('cheat')));
  if (real) {
    form.append(el('p', {}, t('cheat_more')), el('div', { class: 'row' },
      el('label', { class: 'grow' }, t('cheat_label'), el('input', {
        name: 'amount', type: 'number', inputmode: 'numeric', min: 1, max: 999999, required: true, value: Math.round(b.fare.total) + 500,
      })),
      el('button', { class: 'plain' }, t('cheat_button'))));
  } else form.append(el('button', { class: 'go' }, t('cheat_back')));
  return form;
}

function askedMore(b) {
  const box = el('form', { class: 'box-plain noprint' }, el('h3', {}, t('asked')));
  const done = (asked) => box.replaceChildren(el('h3', {}, t('asked')),
    el('p', { class: 'note good' }, t('asked_done', { asked: rupees(asked), total: rupees(b.fare.total) })));
  if (data.asked !== null) return done(data.asked), box;
  const wrong = el('p', { class: 'note bad', role: 'alert', hidden: true });
  box.append(
    el('div', { class: 'row' },
      el('label', { class: 'grow' }, t('asked_label'), el('input', {
        name: 'asked', type: 'number', inputmode: 'numeric', min: Math.floor(b.fare.total) + 1, max: 1000000, required: true,
      })),
      el('button', { class: 'plain' }, t('asked_button'))),
    wrong, el('p', { class: 'small soft' }, t('asked_more')));
  box.addEventListener('submit', async (event) => {
    event.preventDefault();
    const asked = Number(box.elements.asked.value);
    try {
      await api(`/receipts/${token}/report`, { asked });
      data.asked = asked;
      done(asked);
    } catch (e) {
      wrong.textContent = e.message;
      wrong.hidden = false;
    }
  });
  return box;
}

function keep() {
  const copy = el('button', {
    class: 'plain',
    type: 'button',
    onclick: async () => {
      await navigator.clipboard.writeText(location.href);
      copy.textContent = t('copied');
    },
  }, t('copy'));
  return el('section', { class: 'box-plain noprint' },
    el('h3', {}, t('keep')),
    el('div', { class: 'qr' },
      el('img', { src: `/api/receipts/${token}/link.svg`, alt: t('copy'), width: 132, height: 132 }),
      el('div', { class: 'stack' }, el('p', { class: 'small' }, t('keep_more')),
        el('div', { class: 'row' }, copy, el('button', { class: 'plain', type: 'button', onclick: () => print() }, t('print'))))));
}

async function show() {
  checked = await verify();
  const b = JSON.parse(text);
  const card = cards.find((c) => c.id === b.tariff_id);
  const good = ['signature', 'card', 'cap', 'sum', 'payment', 'log'].every((k) => checked[k]);
  document.title = `${rupees(b.fare.total)} · ${t('title')}`;
  $('main').replaceChildren(
    el('div', { class: `verdict ${good ? '' : 'bad'}`, role: 'status' }, mark(good),
      el('strong', {}, t(good ? 'good' : 'broken')), el('span', {}, t(good ? 'good_more' : 'broken_more'))),
    paper(b, card),
    good ? payment(b) : '',
    checks(),
    cheat(b),
    el('section', { class: 'stack' }, el('h2', {}, t('route')), el('div', { class: 'track' }, drawTrack(checked.reading.track, checked.reading.stops))),
    askedMore(JSON.parse(data.text)),
    keep(),
  );
}

// The meter during the drive

let dials = null;
function meter(live) {
  if (!dials) {
    const dial = (key, count, big) => {
      const host = el('div');
      const caption = el('span', {}, t(key));
      const digits = new Digits(host, count, t(key));
      return { box: el('div', { class: 'dial' }, caption, host), digits, big };
    };
    dials = {
      fare: dial('fare', 7),
      km: dial('km', 4),
      wait: dial('wait', 3),
      oxygen: dial('oxygen', 3),
      seen: el('p', { class: 'line' }),
      cap: el('p', { class: 'note', hidden: true }),
    };
    const card = cards.find((c) => c.id === live.card);
    $('main').replaceChildren(
      el('h1', {}, t('live')),
      el('section', { class: 'box' },
        el('div', { class: 'head' }, el('span', { class: 'plate' }, live.vehicle), el('span', { class: 'class' }, card.class)),
        dials.fare.box, el('div', { class: 'dials' }, dials.km.box, dials.wait.box, dials.oxygen.box), dials.seen),
      dials.cap,
      el('dl', { class: 'pair' }, el('dt', {}, t('from')), el('dd', {}, live.from), el('dt', {}, t('to')), el('dd', {}, live.to)),
      el('p', {}, t('live_more')),
      live.replay ? el('p', { class: 'note warn' }, t('replay')) : '',
    );
  }
  const billed = live.road_km === null ? live.km : capLeg(live.km, live.road_km).billed;
  dials.cap.hidden = billed >= live.km;
  dials.cap.textContent = t('capped', { billed: km1(billed) });
  dials.fare.digits.show(live.fare.total.toFixed(2));
  dials.km.digits.show(live.km.toFixed(1));
  dials.wait.digits.show(String(live.wait_min));
  dials.oxygen.digits.show(String(live.oxygen_min));
  dials.seen.textContent = t('seen', { time: when(live.seen) });
}

function message(key, kind = '') {
  dials = null;
  $('main').replaceChildren(el('p', { class: `note ${kind}`, role: 'alert' }, t(key)));
}

let timer;
async function load() {
  clearTimeout(timer);
  try {
    if (!cards) {
      cardsText = await (await fetch('/api/cards')).text();
      cards = JSON.parse(cardsText);
    }
    data = await api(`/receipts/${token}`);
    if (!data.live) {
      text = data.text;
      return await show();
    }
    meter(data.live);
  } catch (e) {
    if (e.status === 404) return message('none', 'bad');
    if (!data) message('offline', 'warn');
  }
  timer = setTimeout(() => (document.hidden ? 0 : load()), data?.live?.replay ? REPLAY_REFRESH : REFRESH);
}
document.addEventListener('visibilitychange', () => {
  if (!document.hidden && !data?.text) load();
});

const choice = $('language');
choice.append(...Object.entries(LANGUAGES).map(([code, name]) => el('option', { value: code }, name)));
choice.value = speak(wanted());
choice.onchange = () => {
  speak(choice.value);
  localStorage.setItem('fareseal-language', choice.value);
  dials = null;
  if (data?.text) show();
  else load();
};
document.querySelector('[data-t]').textContent = t('loading');
load();
