// The front page: sign in, register, and the public fare cards.
import { EXAMPLE } from './road.js';
import { capLeg, priceTrip } from './rules.js';
import { $, api, Digits, el, km1, rupees, say } from './ui.js';

const REGIONS = { KL: 'Kerala', PN: 'Pune, Pimpri-Chinchwad and Baramati' };
const door = (account) => (account.role === 'crew' ? '/meter' : '/office');

function pick(tab) {
  const isNew = tab === 'new';
  $('tab-in').setAttribute('aria-selected', String(!isNew));
  $('tab-new').setAttribute('aria-selected', String(isNew));
  $('form-in').hidden = isNew;
  $('form-new').hidden = !isNew;
  say($('trouble'), '');
}
$('tab-in').onclick = () => pick('in');
$('tab-new').onclick = () => pick('new');

for (const [id, path] of [['form-in', '/signin'], ['form-new', '/register']]) {
  const form = $(id);
  form.addEventListener('submit', async (event) => {
    event.preventDefault();
    const button = form.querySelector('button');
    button.disabled = true;
    say($('trouble'), '');
    try {
      const { agree, ...fields } = Object.fromEntries(new FormData(form));
      location.assign(door(await api(path, fields)));
    } catch (e) {
      say($('trouble'), e.message);
      button.disabled = false;
    }
  });
}

$('signout').onclick = async () => {
  await api('/signout', {}).catch(() => {});
  location.reload();
};

api('/me').then(({ account }) => {
  if (!account) return;
  $('inside-plate').textContent = account.reg_no;
  const go = $('inside-go');
  go.href = door(account);
  go.textContent = account.role === 'crew' ? 'Open the meter' : 'Open the office page';
  $('inside').hidden = false;
  $('outside').hidden = true;
}).catch(() => {});

function table(region, cards) {
  const some = (key) => cards.some((c) => c[key] !== null);
  const oxygen = some('oxygen_hr');
  const head = ['Vehicle', 'Minimum fare', 'It covers', 'Each km after', 'Waiting, per hour'];
  if (oxygen) head.push('Oxygen, per hour');
  const free = cards[0].free_wait_min;
  const cell = (i, ...content) => el('td', { class: 'num', 'data-l': head[i] }, ...content);
  return el('div', { class: 'scroll' }, el('table', { class: 'fares' },
    el('caption', {}, el('h3', {}, REGIONS[region]), el('span', { class: 'small' },
      `${cards[0].authority}. `, el('a', { href: cards[0].url, rel: 'noreferrer', target: '_blank' }, 'Source'))),
    el('thead', {}, el('tr', {}, ...head.map((h, i) => el('th', { scope: 'col', class: i ? 'num' : null }, h)))),
    el('tbody', {}, ...cards.map((c) => el('tr', {},
      el('th', { scope: 'row' }, c.class),
      cell(1, rupees(c.base_fare)),
      cell(2, `${c.base_km} km`),
      cell(3, rupees(c.per_km)),
      cell(4, rupees(c.wait_hr), c.free_wait_min && c.free_wait_min !== free ? ` after ${c.free_wait_min} min` : ''),
      oxygen ? cell(5, c.oxygen_hr === null ? 'not on the card' : rupees(c.oxygen_hr)) : null))),
  ), free ? el('p', { class: 'small soft' }, `Waiting is free for the first ${free / 60} hours.`) : null);
}

api('/cards').then((cards) => {
  const select = document.querySelector('[name=card]');
  select.append(el('option', { value: '' }, 'Pick one'));
  for (const region of Object.keys(REGIONS)) {
    const own = cards.filter((c) => c.source === region);
    select.append(el('optgroup', { label: REGIONS[region] }, ...own.map((c) => el('option', { value: c.id }, c.class))));
    $('tables').append(table(region, own));
  }

  // The figures of the picture above: the same trip on both roads.
  const card = cards.find((c) => c.id === 'IN-KL-A-NONAC');
  const { driven, road, back } = EXAMPLE;
  const { billed } = capLeg(driven, road);
  const long = priceTrip(card, { kmGo: driven, kmBack: back }).total;
  const fair = priceTrip(card, { kmGo: billed, kmBack: back }).total;
  $('two-roads').append(
    el('p', {}, `The fastest road is ${km1(road)} km. This driver went ${km1(driven)} km.`),
    el('p', {}, 'Priced on the km driven: ', el('s', {}, rupees(long))),
    el('p', {}, 'Sealed by the meter:', el('br'), el('span', { class: 'big' }, rupees(fair))),
    el('p', {}, `FareSeal allows 10% over the fastest road, for traffic and closed streets. Anything beyond ${km1(billed)} km is not billed, and the transport office sees the flag.`),
    el('p', { class: 'small' }, `${card.class}, Kerala card, ${km1(back)} km for the way back included.`),
  );
  $('hero-class').textContent = card.class;
  new Digits($('hero-fare'), 7, 'Fare in rupees').show(fair.toFixed(2));
}).catch(() => {});

new Digits($('hero-km'), 4, 'Kilometres').show(EXAMPLE.driven.toFixed(1));
new Digits($('hero-wait'), 3, 'Minutes waited').show('0');
new Digits($('hero-oxygen'), 3, 'Minutes of oxygen').show('0');
