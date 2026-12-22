// The seal on the phone: a SHA-256 chain and an Ed25519 key that the browser
// itself guards. The private key is made here as non-extractable, so not even
// this page can read it, let alone send it.

const enc = new TextEncoder();

export const toBase64 = (buf) => {
  let s = '';
  for (const b of new Uint8Array(buf)) s += String.fromCharCode(b);
  return btoa(s);
};
export const fromBase64 = (text) => Uint8Array.from(atob(text), (c) => c.charCodeAt(0));
const hex = (bytes) => Array.from(bytes, (b) => b.toString(16).padStart(2, '0')).join('');

export const sha256Hex = async (text) => hex(new Uint8Array(await crypto.subtle.digest('SHA-256', enc.encode(text))));

export const chainStart = (device) => sha256Hex(`FareSeal|${device}`);
export const chainNext = (head, line) => sha256Hex(`${head}|${line}`);

export async function chainAll(device, lines) {
  let head = await chainStart(device);
  for (const line of lines) head = await chainNext(head, line);
  return head;
}

/** FS- and ten characters from the key's fingerprint, as on the receipt. */
export async function deviceCode(rawKey) {
  const d = new Uint8Array(await crypto.subtle.digest('SHA-256', rawKey));
  return `FS-${hex(d.slice(0, 5)).toUpperCase()}`;
}

/** True, false, or null where the browser does not know Ed25519. */
export async function signatureHolds(text, signature, rawKey) {
  let key;
  try {
    key = await crypto.subtle.importKey('raw', rawKey, 'Ed25519', false, ['verify']);
  } catch (e) {
    return e.name === 'NotSupportedError' ? null : false;
  }
  try {
    return await crypto.subtle.verify('Ed25519', key, fromBase64(signature), enc.encode(text));
  } catch {
    return false;
  }
}

export async function canSeal() {
  try {
    await crypto.subtle.generateKey('Ed25519', false, ['sign', 'verify']);
    return Boolean(window.indexedDB);
  } catch {
    return false;
  }
}

// On this phone: the keys, the trip that is running, and its log line by
// line, so that a dead battery or a closed tab loses nothing.

let opened;
function database() {
  opened ??= new Promise((resolve, reject) => {
    const r = indexedDB.open('fareseal', 1);
    r.onupgradeneeded = () => {
      for (const name of ['keys', 'trips', 'lines']) r.result.createObjectStore(name);
    };
    r.onsuccess = () => resolve(r.result);
    r.onerror = () => reject(r.error);
  });
  return opened;
}

async function run(store, mode, act) {
  const db = await database();
  return new Promise((resolve, reject) => {
    const tx = db.transaction(store, mode);
    const request = act(tx.objectStore(store));
    tx.oncomplete = () => resolve(request?.result);
    tx.onerror = () => reject(tx.error);
  });
}

const linesOf = (token) => IDBKeyRange.bound([token, 0], [token, Infinity]);
export const saveTrip = (vehicle, trip) => run('trips', 'readwrite', (s) => s.put(trip, vehicle));
export const loadTrip = (vehicle) => run('trips', 'readonly', (s) => s.get(vehicle));
export const loadLines = (token) => run('lines', 'readonly', (s) => s.getAll(linesOf(token)));
export const saveLines = (token, from, lines) => run('lines', 'readwrite', (s) => {
  lines.forEach((line, i) => s.put(line, [token, from + i]));
});
export async function dropTrip(vehicle, token) {
  await run('trips', 'readwrite', (s) => s.delete(vehicle));
  await run('lines', 'readwrite', (s) => s.delete(linesOf(token)));
}

/** This phone's key for a vehicle, made on first use. */
export async function phoneKey(vehicle) {
  let pair = await run('keys', 'readonly', (s) => s.get(vehicle));
  if (!pair) {
    pair = await crypto.subtle.generateKey('Ed25519', false, ['sign', 'verify']);
    await run('keys', 'readwrite', (s) => s.put(pair, vehicle));
  }
  const raw = await crypto.subtle.exportKey('raw', pair.publicKey);
  return {
    publicKey: toBase64(raw),
    code: await deviceCode(raw),
    sign: async (text) => toBase64(await crypto.subtle.sign('Ed25519', pair.privateKey, enc.encode(text))),
  };
}

export const forgetKey = (vehicle) => run('keys', 'readwrite', (s) => s.delete(vehicle));
