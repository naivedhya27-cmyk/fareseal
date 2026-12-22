// A real road, played as if the phone were on it: one simulated fix a second
// with 5 m of GPS noise. The noise is worked out from the step, so a road
// always plays the same.
import { metresBetween } from './rules.js';

/** The long road on the front page: what the meter reads on it, how long the
 * fastest road is, and the fastest road back. A test plays it to check. */
export const EXAMPLE = { driven: 40.811, road: 27.221, back: 28.309 };

function noise(step) {
  let a = (step * 2654435761) >>> 0;
  const next = () => {
    a = (a + 0x6D2B79F5) >>> 0;
    let x = Math.imul(a ^ (a >>> 15), 1 | a);
    x = (x + Math.imul(x ^ (x >>> 7), 61 | x)) ^ x;
    return ((x ^ (x >>> 14)) >>> 0) / 4294967296;
  };
  const r = 5 * Math.sqrt(-2 * Math.log(1 - next()));
  const turn = 2 * Math.PI * next();
  return [r * Math.cos(turn), r * Math.sin(turn)];
}

const six = (v) => Math.round(v * 1e6) / 1e6;

export class Road {
  constructor({ line, minutes }) {
    this.line = line;
    this.upTo = [0];
    for (let i = 1; i < line.length; i++) this.upTo.push(this.upTo[i - 1] + metresBetween(line[i - 1], line[i]));
    this.steps = Math.round(minutes * 60);
  }

  /** What the phone would report after that many seconds of driving. */
  fix(step) {
    const [lon, lat] = this.at(step);
    return { lat: six(lat), lon: six(lon), acc: 5 };
  }

  at(step) {
    if (step <= 0) return this.line[0];
    if (step >= this.steps) return this.line[this.line.length - 1];
    const m = (step / this.steps) * this.upTo[this.upTo.length - 1];
    let i = 1;
    while (this.upTo[i] < m) i++;
    const share = (m - this.upTo[i - 1]) / (this.upTo[i] - this.upTo[i - 1] || 1);
    const [a, b] = [this.line[i - 1], this.line[i]];
    const [east, north] = noise(step);
    const lat = a[1] + (b[1] - a[1]) * share;
    return [
      a[0] + (b[0] - a[0]) * share + east / (111320 * Math.cos((lat * Math.PI) / 180)),
      lat + north / 111320,
    ];
  }
}
