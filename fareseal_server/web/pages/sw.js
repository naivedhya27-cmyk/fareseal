// Lets the meter open where there is no signal. It keeps the page and its
// files; it never touches the API.
const BASE = '/static/{{v}}/';
const CACHE = 'fareseal-{{v}}';
const FILES = [
  '/meter',
  ...['css/app.css', 'icon.svg', 'js/meter.js', 'js/rules.js', 'js/seal.js', 'js/ui.js',
    'fonts/barlow-400.woff2', 'fonts/barlow-500.woff2', 'fonts/barlow-600.woff2',
    'fonts/barlow-condensed-600.woff2', 'fonts/barlow-condensed-700.woff2'].map((f) => BASE + f),
];

self.addEventListener('install', (event) => {
  event.waitUntil(caches.open(CACHE).then((c) => c.addAll(FILES)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', (event) => {
  event.waitUntil(caches.keys()
    .then((names) => Promise.all(names.filter((n) => n !== CACHE).map((n) => caches.delete(n))))
    .then(() => self.clients.claim()));
});

async function freshOrKept(request) {
  const kept = caches.match('/meter');
  try {
    return await fetch(request, { signal: AbortSignal.timeout(6000) });
  } catch (e) {
    const page = await kept;
    if (page) return page;
    throw e;
  }
}

self.addEventListener('fetch', (event) => {
  const { request } = event;
  const url = new URL(request.url);
  if (request.method !== 'GET' || url.origin !== self.location.origin) return;
  if (url.pathname.startsWith(BASE)) {
    event.respondWith(caches.match(request).then((kept) => kept ?? fetch(request)));
  } else if (url.pathname === '/meter' && request.mode === 'navigate') {
    event.respondWith(freshOrKept(request));
  }
});
