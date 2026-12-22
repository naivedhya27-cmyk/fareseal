// Small helpers every page shares.

export const $ = (id) => document.getElementById(id);

export const rupees = (n) => `₹${n.toLocaleString('en-IN', {
  minimumFractionDigits: Number.isInteger(n) ? 0 : 2,
  maximumFractionDigits: 2,
})}`;

const km = (digits) => (n) => n.toLocaleString('en-IN', { minimumFractionDigits: digits, maximumFractionDigits: digits });
export const km1 = km(1);
export const km2 = km(2);

/** el('p', {class: 'soft'}, 'text', child) */
export function el(tag, props = {}, ...children) {
  const node = document.createElement(tag);
  for (const [k, v] of Object.entries(props)) {
    if (v === null || v === undefined || v === false) continue;
    if (k.startsWith('on')) node.addEventListener(k.slice(2), v);
    else node.setAttribute(k, v === true ? '' : v);
  }
  node.append(...children.filter((c) => c !== null && c !== undefined));
  return node;
}

/** 2026-12-22T20:30:00+05:30 as 22 Dec 2026, 8:30 pm */
export function when(text) {
  return new Date(text).toLocaleString('en-IN', {
    timeZone: 'Asia/Kolkata', day: 'numeric', month: 'short', year: 'numeric', hour: 'numeric', minute: '2-digit',
  });
}

export class ApiError extends Error {
  constructor(status, code, message) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

/** Asks the server. A lost connection has the code "offline". */
export async function api(path, body) {
  let response;
  try {
    response = await fetch(`/api${path}`, body === undefined ? {} : {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify(body),
    });
  } catch {
    throw new ApiError(0, 'offline', 'No connection. Try again in a moment.');
  }
  const data = await response.json().catch(() => null);
  if (!response.ok) {
    const gone = [502, 503, 504].includes(response.status);
    throw new ApiError(
      response.status,
      gone ? 'offline' : data?.error ?? 'server',
      data?.message ?? 'The server could not do that. Try again in a moment.',
    );
  }
  return data;
}

export function say(node, text, kind = 'bad') {
  node.className = `note ${kind}`;
  node.textContent = text ?? '';
  node.hidden = !text;
}

// The seven-segment display of the meter

const SHAPES = {
  a: '10,3 46,3 51,8 46,13 10,13 5,8',
  b: '52,10 57,15 57,41 52,46 47,41 47,15',
  c: '52,50 57,55 57,81 52,86 47,81 47,55',
  d: '10,83 46,83 51,88 46,93 10,93 5,88',
  e: '4,50 9,55 9,81 4,86 -1,81 -1,55',
  f: '4,10 9,15 9,41 4,46 -1,41 -1,15',
  g: '10,43 46,43 51,48 46,53 10,53 5,48',
};
const LIT = {
  0: 'abcdef', 1: 'bc', 2: 'abged', 3: 'abgcd', 4: 'fgbc', 5: 'afgcd', 6: 'afgedc', 7: 'abc', 8: 'abcdefg', 9: 'abcdfg', '-': 'g', ' ': '',
};
const NS = 'http://www.w3.org/2000/svg';
export function svg(tag, props, ...children) {
  const node = document.createElementNS(NS, tag);
  for (const [k, v] of Object.entries(props ?? {})) node.setAttribute(k, v);
  node.append(...children);
  return node;
}

export class Digits {
  constructor(host, count, label) {
    this.host = host;
    this.label = label;
    this.cells = [];
    const pitch = 74;
    const all = svg('g', { transform: 'translate(12 2) skewX(-6)' });
    for (let i = 0; i < count; i++) {
      const g = svg('g', { transform: `translate(${i * pitch + 8} 0)` });
      const cell = { dot: svg('circle', { cx: 65, cy: 90, r: 5 }) };
      for (const [name, points] of Object.entries(SHAPES)) g.append(cell[name] = svg('polygon', { points }));
      g.append(cell.dot);
      all.append(g);
      this.cells.push(cell);
    }
    host.classList.add('digits');
    host.setAttribute('role', 'img');
    host.replaceChildren(svg('svg', { viewBox: `0 0 ${count * pitch + 8} 100`, 'aria-hidden': 'true' }, all));
    this.show('');
  }

  /** Text such as 1366.00, set to the right. */
  show(text) {
    if (text === this.text) return;
    this.text = text;
    const marks = [];
    for (const ch of text) {
      if (ch === '.') marks[marks.length - 1].dot = true;
      else marks.push({ ch, dot: false });
    }
    while (marks.length < this.cells.length) marks.unshift({ ch: ' ', dot: false });
    this.cells.forEach((cell, i) => {
      const { ch, dot } = marks[marks.length - this.cells.length + i];
      const lit = LIT[ch] ?? '';
      for (const s of 'abcdefg') cell[s].classList.toggle('on', lit.includes(s));
      cell.dot.classList.toggle('on', dot);
    });
    this.host.setAttribute('aria-label', `${this.label}: ${text || 'off'}`);
  }
}

/** Draws a track of [lon, lat] points, with where it began, waited and ended. */
export function drawTrack(track, stops = [], { stroke = '#c4122e', ink = '#17191c' } = {}) {
  const W = 340;
  const H = 210;
  const pad = 18;
  const root = svg('svg', { viewBox: `0 0 ${W} ${H}`, role: 'img', 'aria-label': 'The way the ambulance went' });
  if (track.length < 2) return root;
  const squeeze = Math.cos((track[0][1] * Math.PI) / 180);
  let [x0, x1, y0, y1] = [Infinity, -Infinity, Infinity, -Infinity];
  for (const [lon, lat] of track) {
    x0 = Math.min(x0, lon * squeeze); x1 = Math.max(x1, lon * squeeze);
    y0 = Math.min(y0, lat); y1 = Math.max(y1, lat);
  }
  const scale = Math.min((W - 2 * pad) / Math.max(x1 - x0, 1e-4), (H - 2 * pad - 14) / Math.max(y1 - y0, 1e-4));
  const dx = (W - (x1 - x0) * scale) / 2;
  const dy = (H - 14 - (y1 - y0) * scale) / 2;
  const at = ([lon, lat]) => [dx + (lon * squeeze - x0) * scale, dy + (y1 - lat) * scale];
  const step = Math.max(1, Math.floor(track.length / 500));
  const shown = track.filter((_, i) => i % step === 0 || i === track.length - 1);
  const d = shown.map((p, i) => `${i ? 'L' : 'M'}${at(p).map((v) => v.toFixed(1)).join(' ')}`).join('');
  root.append(
    svg('path', { d, fill: 'none', stroke: '#fff', 'stroke-width': 7, 'stroke-linejoin': 'round', 'stroke-linecap': 'round', opacity: .8 }),
    svg('path', { d, fill: 'none', stroke, 'stroke-width': 3.2, 'stroke-linejoin': 'round', 'stroke-linecap': 'round' }),
  );
  const [sx, sy] = at(track[0]);
  const [ex, ey] = at(track[track.length - 1]);
  root.append(svg('circle', { cx: sx, cy: sy, r: 5.5, fill: '#fff', stroke: ink, 'stroke-width': 3 }));
  for (const p of stops) {
    const [x, y] = at(p);
    root.append(svg('rect', { x: x - 5, y: y - 5, width: 10, height: 10, fill: '#f0b429', stroke: ink, 'stroke-width': 2 }));
  }
  root.append(svg('path', { d: `M${ex - 6} ${ey}h12M${ex} ${ey - 6}v12`, stroke: ink, 'stroke-width': 4.5 }));
  // A bar of whole km, so the size of the detour can be judged.
  const perKm = scale / 111.32;
  const whole = [20, 10, 5, 2, 1, 0.5].find((k) => k * perKm < W * 0.4) ?? 0.5;
  const y = H - 9;
  root.append(
    svg('path', { d: `M${pad} ${y}h${(whole * perKm).toFixed(1)}`, stroke: ink, 'stroke-width': 2.5 }),
    svg('text', { x: pad + whole * perKm + 6, y: y + 4, 'font-size': 11, 'font-family': 'inherit', fill: ink }, `${whole} km`),
  );
  return root;
}
