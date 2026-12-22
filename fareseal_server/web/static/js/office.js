// What the transport office works through: detours, reports, unsealed trips.
import { $, api, el, km1, rupees, say, when } from './ui.js';

const FLAGS = {
  route_capped: ['Detour, not billed', 'red'],
  gps_gap: ['Gap in the GPS', 'amber'],
  road_distance_unknown: ['Road not compared', 'amber'],
  oxygen_no_rate: ['Oxygen not on the card', ''],
  waiting_no_free_period: ['Waiting not billed', ''],
  no_cancer_child_concession: ['Concession not on the card', ''],
  no_bpl_concession: ['Concession not on the card', ''],
  day_package: ['Day rate', ''],
  replay: ['Replay', ''],
};
const SERIOUS = ['route_capped', 'gps_gap', 'road_distance_unknown'];

let office;
const VIEWS = {
  all: ['All trips', () => office.trips],
  flagged: ['Flagged', () => office.trips.filter((r) => r.notes.some((n) => SERIOUS.includes(n)))],
  asked: ['Asked for more', () => office.trips.filter((r) => r.asked !== null)],
  open: ['Never sealed', () => office.open],
};

function row(r) {
  return el('tr', {},
    el('td', {}, r.sealed ? when(r.sealed) : el('span', { class: 'tag red' }, `Started ${when(r.started)}`), el('br'), el('span', { class: 'small soft' }, r.receipt)),
    el('td', {}, el('span', { class: 'plate' }, r.vehicle), el('br'), el('span', { class: 'small soft' }, r.operator ?? r.class)),
    el('td', {}, r.from, el('br'), el('span', { class: 'soft' }, `to ${r.to}`)),
    el('td', { class: 'num' }, r.km_driven === null ? '' : km1(r.km_driven)),
    el('td', { class: 'num' }, r.km_billed === null ? '' : km1(r.km_billed)),
    el('td', { class: 'num' }, r.total === null ? '' : rupees(r.total)),
    el('td', { class: 'num' }, r.asked === null ? '' : el('strong', {}, rupees(r.asked))),
    el('td', {}, ...r.notes.map((n) => el('span', { class: `tag ${FLAGS[n]?.[1] ?? ''}` }, FLAGS[n]?.[0] ?? n))));
}

function view(name) {
  for (const b of $('filters').children) b.setAttribute('aria-selected', String(b.value === name));
  const rows = VIEWS[name][1]();
  $('rows').replaceChildren(...rows.map(row));
  $('empty').hidden = rows.length > 0;
}

$('signout').onclick = async () => {
  await api('/signout', {}).catch(() => {});
  location.assign('/');
};

try {
  office = await api('/office');
  $('masked').hidden = !office.masked;
  const tile = (value, label) => el('div', {}, el('b', {}, value), label);
  const count = (n) => n.toLocaleString('en-IN');
  const replays = office.sealed - office.live;
  $('tiles').append(
    tile(count(office.sealed), `sealed ${office.sealed === 1 ? 'trip' : 'trips'}${replays ? `, ${count(replays)} of them replayed with simulated GPS` : ''}`),
    tile(rupees(Math.round(office.billed)), 'in sealed fares'),
    tile(rupees(Math.round(office.cap_saved)), 'of detours kept off the bills'),
    tile(count(office.reports), `${office.reports === 1 ? 'overcharge' : 'overcharges'} reported${office.reports ? `, ${rupees(Math.round(office.over_asked))} above the fare` : ''}`),
  );
  $('filters').append(...Object.entries(VIEWS).map(([name, [label, rows]]) => el('button', {
    type: 'button', value: name, onclick: () => view(name),
  }, `${label} (${rows().length})`)));
  view('all');
} catch (e) {
  if (e.status === 401) location.assign('/#enter');
  else if (e.status === 403) location.assign('/meter');
  else say($('trouble'), e.message);
}
