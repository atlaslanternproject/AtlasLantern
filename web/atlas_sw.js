// AtlasLantern — SITO SENZA CONNESSIONE (tappa-sito-offline, 23/12/2026).
// Service worker NOSTRO (quello di Flutter è deprecato e si cancella da solo).
// - Con la rete: ogni file arriva SEMPRE dal sito ("prima la rete") e la copia sul
//   dispositivo si aggiorna: chi apre il sito ha sempre l'ultima versione pubblicata.
// - Senza rete (o rete che non risponde entro NAV_TIMEOUT_MS): si usa la copia.
// - Cosa si copia: SOLO file pubblici del nostro sito, da un elenco di percorsi permessi
//   (isCacheable). Unica eccezione: le librerie di Firebase per il web (codice pubblico di
//   Google su www.gstatic.com/firebasejs/<versione>/, senza dati dell'account): senza,
//   l'app non parte. Mai altri indirizzi (dati di Firestore, Storage col pacchetto privato,
//   accesso), mai /__/ (accesso con Google), mai richieste diverse da GET.
// - L'app (lib/core/offline/) manda l'elenco dei file da tenere pronti (Biblioteca SRD,
//   icone, caratteri) con il numero di build: a ogni build nuova la copia si rifà da capo
//   e i file che non servono più si tolgono.
// - Spegnimento da remoto: ATLAS_OFFLINE_ENABLED = false in atlas_offline.js + nuova
//   pubblicazione (la pagina toglie questo service worker e la copia).
// Se qualcosa non va: cambiare le costanti qui sotto. Prove: test/web_offline/.

/** Nome della copia (cambiarlo SOLO se cambia il formato: la vecchia si butta). */
const CACHE = 'atlas-sito-v1';
/** Chiave interna con la build della copia (non è un file vero del sito). */
const META = '/__atlas_meta__';
/** Quanto aspettare la pagina dalla rete prima di usare la copia (rete che non risponde). */
const NAV_TIMEOUT_MS = 6000;
/** Dopo un'apertura dalla copia, per quanto usare subito la copia anche per gli altri file
 *  (si azzera appena una pagina arriva di nuovo dalla rete: mai versioni mescolate). */
const OFFLINE_GRACE_MS = 60000;
/** File del guscio dell'app, copiati appena il service worker si installa. */
const SHELL = ['./', 'index.html', 'flutter_bootstrap.js', 'flutter.js', 'main.dart.js', 'manifest.json',
  'favicon.png', 'version.json', 'atlas_offline.js', 'icons/Icon-192.png'];

/** Percorsi che si possono copiare (tutto il resto passa e basta). */
const ALLOWED = [/^\/$/, /^\/index\.html$/, /^\/flutter_bootstrap\.js$/, /^\/flutter\.js$/, /^\/main\.dart\.js$/,
  /^\/manifest\.json$/, /^\/favicon\.png$/, /^\/version\.json$/, /^\/atlas_offline\.js$/, /^\/icons\/[^/]+$/,
  /^\/canvaskit\/.+\.(js|wasm)$/, /^\/assets\/.+$/];

/** Librerie di Firebase per il web (solo questi file, con la versione nel percorso). */
const FIREBASE_SDK = /^https:\/\/www\.gstatic\.com\/firebasejs\/\d+\.\d+\.\d+\/firebase-[a-z-]+\.js$/;

/** true = [url] (stringa) con [method] e l'origine [origin] del sito si può copiare. */
function isCacheable(url, method, origin) {
  if (method !== 'GET') return false;
  let u;
  try { u = new URL(url); } catch (_) { return false; }
  if (u.origin !== origin) return FIREBASE_SDK.test(u.origin + u.pathname) && !u.search; // il resto: mai
  const path = decodeURIComponent(u.pathname);
  if (path.startsWith('/__/')) return false; // pagine di accesso di Firebase
  if (/privat/i.test(path)) return false; // per sicurezza: niente che si chiami "privato"
  if (path.endsWith('.symbols') || path === '/flutter_service_worker.js' || path === '/atlas_sw.js') return false;
  return ALLOWED.some((r) => r.test(path));
}

/** Chiave nella copia: senza "?..." (version.json?t=123 è sempre lo stesso file). */
function cacheKey(url) {
  const u = new URL(url);
  return u.origin + (u.pathname === '/index.html' ? '/' : u.pathname);
}

// Per le prove con node (test/web_offline/sw_rules.test.mjs).
self.AtlasSwRules = { isCacheable, cacheKey, CACHE, SHELL };

let offlineUntil = 0;
/** true = spento da remoto (messaggio 'off' da atlas_offline.js): non copia più niente. */
let disabled = false;

async function save(key, response) {
  if (disabled) return;
  if (!response || response.status !== 200 || (response.type !== 'basic' && response.type !== 'cors')) return;
  const cache = await caches.open(CACHE);
  await cache.put(key, response);
}

async function fromCache(key) {
  const cache = await caches.open(CACHE);
  return cache.match(key, { ignoreSearch: true });
}

function withTimeout(promise, ms) {
  return new Promise((resolve, reject) => {
    const t = setTimeout(() => reject(new Error('timeout')), ms);
    promise.then((v) => { clearTimeout(t); resolve(v); }, (e) => { clearTimeout(t); reject(e); });
  });
}

async function networkFirst(request, key, timeout) {
  try {
    const net = fetch(request);
    const res = await (timeout ? withTimeout(net, timeout) : net);
    // Pagina arrivata dalla rete: da qui anche gli altri file dalla rete (stessa versione).
    if (request.mode === 'navigate') offlineUntil = 0;
    save(key, res.clone()).catch(() => {});
    return res;
  } catch (e) {
    const cached = await fromCache(key);
    if (cached) {
      offlineUntil = Date.now() + OFFLINE_GRACE_MS;
      return cached;
    }
    throw e;
  }
}

async function cacheFirst(request, key) {
  const cached = await fromCache(key);
  return cached || fetch(request);
}

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(addAll(SHELL.map((p) => new URL(p, self.registration.scope).href)));
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith('atlas-') && name !== CACHE) await caches.delete(name);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (disabled || req.headers.has('range')) return;
  if (!isCacheable(req.url, req.method, self.location.origin)) return;
  const navigate = req.mode === 'navigate';
  const key = navigate ? self.location.origin + '/' : cacheKey(req.url);
  if (!navigate && Date.now() < offlineUntil) {
    event.respondWith(cacheFirst(req, key));
  } else {
    event.respondWith(networkFirst(req, key, navigate ? NAV_TIMEOUT_MS : 0));
  }
});

/** Copia [urls] (se si possono copiare) dalla rete; quelli che non arrivano restano come sono. */
async function addAll(urls) {
  const cache = await caches.open(CACHE);
  const list = urls.filter((u) => isCacheable(u, 'GET', self.location.origin));
  let i = 0;
  async function worker() {
    while (i < list.length) {
      const url = list[i++];
      try {
        const res = await fetch(url, { cache: 'no-cache' });
        if (res.status === 200 && (res.type === 'basic' || res.type === 'cors')) await cache.put(cacheKey(url), res);
      } catch (_) { /* senza rete: si riprova alla prossima apertura */ }
    }
  }
  // Due file alla volta: la copia si scarica piano, senza togliere la rete a chi usa il
  // sito (se la copia è troppo lenta: aggiungere un numero qui).
  await Promise.all([1, 2].map(worker));
}

/** Elenco dell'app per la build [build]: se la build è cambiata si rifà tutta la copia. */
async function precache(build, urls, used) {
  const cache = await caches.open(CACHE);
  const meta = await cache.match(META);
  const old = meta ? (await meta.json()).build : null;
  const assets = urls.map((u) => new URL(u, self.registration.scope).href);
  if (old === build) {
    // Stessa build: copia solo quello che manca (es. prima visita interrotta).
    const missing = [];
    for (const u of [...assets, ...used]) if (!(await cache.match(cacheKey(u)))) missing.push(u);
    await addAll(missing);
    return;
  }
  await addAll([...SHELL.map((p) => new URL(p, self.registration.scope).href), ...used, ...assets]);
  // Via i file della Biblioteca e delle icone che la build nuova non usa più.
  const keep = new Set([...assets, ...used].map(cacheKey));
  for (const req of await cache.keys()) {
    const path = new URL(req.url).pathname;
    if (path.startsWith('/assets/') && !keep.has(cacheKey(req.url))) await cache.delete(req);
  }
  await cache.put(META, new Response(JSON.stringify({ build, at: Date.now() })));
}

self.addEventListener('message', (event) => {
  const data = event.data || {};
  if (data.type === 'off') {
    disabled = true;
    event.waitUntil(caches.keys().then((names) =>
      Promise.all(names.filter((n) => n.startsWith('atlas-')).map((n) => caches.delete(n)))));
  } else if (disabled) {
    // spento: niente copie
  } else if (data.type === 'precache') {
    event.waitUntil(precache(String(data.build), data.urls || [], data.used || []).then(
      () => event.source && event.source.postMessage({ type: 'precache-done', build: String(data.build) })));
  } else if (data.type === 'status') {
    event.waitUntil((async () => {
      const cache = await caches.open(CACHE);
      const meta = await cache.match(META);
      const keys = await cache.keys();
      event.source.postMessage({
        type: 'status', build: meta ? (await meta.json()).build : null,
        files: keys.filter((k) => !k.url.endsWith(META)).map((k) => new URL(k.url).pathname),
      });
    })());
  }
});
