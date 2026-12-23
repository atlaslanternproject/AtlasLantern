// MISURA DELLA PRIMA APERTURA del sito (tappa-prima-apertura, 23/12/2026): quanto tempo
// passa e quanti dati si scaricano prima della pagina di accesso, alla prima visita (niente
// copie salvate), con una linea da telefono simulata e un processore rallentato.
// Non entra con nessun account e non pubblica niente.
// - Senza SITE: misura build/web (flutter build web --no-web-resources-cdn) servito in locale
//   e compresso come fa Firebase Hosting (brotli se il browser lo accetta, altrimenti gzip).
// - SITE=https://atlaslantern.web.app: misura il sito vero.
// Variabili: MBIT (velocità, predefinita 1.6 = "4G debole"), LAT (ritardo ms, 150),
// CPU (rallentamento, 4 = telefono medio), RUNS (ripetizioni, 3), CHROME (percorso),
// BUILD (altra cartella compilata, per confrontare due versioni nelle stesse condizioni).
// I tempi partono dalla richiesta della pagina (si esclude l'avvio di Chrome).
import { existsSync, readFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { extname, join, normalize } from 'node:path';
import { brotliCompressSync, constants, gzipSync } from 'node:zlib';
import { chromium } from 'playwright-core';

const MBIT = Number(process.env.MBIT || 1.6), LAT = Number(process.env.LAT || 150);
const CPU = Number(process.env.CPU || 4), RUNS = Number(process.env.RUNS || 3);
const CHROME = process.env.CHROME || 'C:/Program Files/Google/Chrome/Application/chrome.exe';
// BUILD: cartella del sito compilato da misurare (predefinita build/web), es. per confrontare due versioni.
const BUILD = process.env.BUILD || new URL('../../build/web/', import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1');

let SITE = process.env.SITE, server = null;
if (!SITE) {
  if (!existsSync(join(BUILD, 'index.html'))) throw new Error('manca build/web: lanciare prima flutter build web');
  const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json',
    '.wasm': 'application/wasm', '.png': 'image/png', '.ttf': 'font/ttf', '.otf': 'font/otf', '.woff2': 'font/woff2' };
  const NO_GZIP = new Set(['.png', '.woff2', '.glb', '.jpg', '.webp']);
  const zipped = new Map();
  server = createServer((req, res) => {
    let path = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    if (path === '/') path = '/index.html';
    const file = normalize(join(BUILD, path));
    if (!file.startsWith(normalize(BUILD)) || !existsSync(file)) { res.writeHead(404); res.end(); return; }
    const ext = extname(file);
    const headers = { 'Content-Type': TYPES[ext] || 'application/octet-stream', 'Cache-Control': 'no-cache' };
    let body = readFileSync(file);
    const accept = req.headers['accept-encoding'] || '';
    const enc = NO_GZIP.has(ext) ? null : /\bbr\b/.test(accept) ? 'br' : /gzip/.test(accept) ? 'gzip' : null;
    if (enc) {
      const k = enc + file;
      if (!zipped.has(k)) zipped.set(k, enc === 'br'
        ? brotliCompressSync(body, { params: { [constants.BROTLI_PARAM_QUALITY]: 11 } }) : gzipSync(body));
      body = zipped.get(k);
      headers['Content-Encoding'] = enc;
    }
    res.writeHead(200, headers);
    res.end(body);
  });
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  SITE = `http://localhost:${server.address().port}`;
}

const browser = await chromium.launch({ executablePath: CHROME, headless: true });
async function measure(warmup = false) {
  const ctx = await browser.newContext({ viewport: { width: 412, height: 900 } });
  const page = await ctx.newPage();
  const hosts = new Set();
  let bytes = 0;
  page.on('requestfinished', async (r) => {
    hosts.add(new URL(r.url()).host);
    const s = await r.sizes().catch(() => null);
    if (s) bytes += s.responseBodySize + s.responseHeadersSize;
  });
  // Ora della prima immagine dell'app (evento di Flutter), nell'orologio della pagina.
  await page.addInitScript(() => window.addEventListener('flutter-first-frame', () => { window.__firstFrame = performance.now(); }));
  const cdp = await ctx.newCDPSession(page);
  await cdp.send('Network.enable');
  if (!warmup) await cdp.send('Network.emulateNetworkConditions', { offline: false, latency: LAT,
    downloadThroughput: MBIT * 1e6 / 8, uploadThroughput: 0.75e6 / 8 });
  if (!warmup) await cdp.send('Emulation.setCPUThrottlingRate', { rate: CPU });
  await page.goto(SITE + '/', { timeout: 0, waitUntil: 'commit' });
  await page.waitForFunction(() => window.__firstFrame, null, { timeout: 240000, polling: 200 });
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  // Pagina di accesso pronta = c'è il pulsante "Entra" nell'albero dell'accessibilità.
  await page.waitForFunction(() => [...document.querySelectorAll('flt-semantics, flt-semantics *')]
    .some((e) => /Bentornato/.test(e.getAttribute('aria-label') || '') || /Bentornato/.test(e.textContent || '')),
  null, { timeout: 240000, polling: 200 });
  const login = await page.evaluate(() => performance.now());
  const r = await page.evaluate(() => ({ start: performance.getEntriesByType('navigation')[0].requestStart, first: window.__firstFrame }));
  const out = { first: (r.first - r.start) / 1000, login: (login - r.start) / 1000, mb: bytes / 1048576, hosts: [...hosts].sort() };
  await ctx.close();
  return out;
}
try {
  console.log(`Prima apertura di ${process.env.SITE || BUILD + ' in locale'}: ${MBIT} Mbit/s, ${LAT} ms, CPU x${CPU}`);
  // In locale: una prima visita veloce, non contata, per preparare i file compressi.
  if (!process.env.SITE) await measure(true);
  const all = [];
  for (let i = 0; i < RUNS; i++) {
    const m = await measure();
    all.push(m);
    console.log(`  prova ${i + 1}: prima immagine ${m.first.toFixed(1)} s, pagina di accesso ${m.login.toFixed(1)} s, scaricati ${m.mb.toFixed(2)} MB`);
  }
  const avg = (k) => all.reduce((a, m) => a + m[k], 0) / all.length;
  console.log(`MEDIA: prima immagine ${avg('first').toFixed(1)} s, pagina di accesso ${avg('login').toFixed(1)} s, scaricati ${avg('mb').toFixed(2)} MB`);
  console.log(`indirizzi contattati: ${all[0].hosts.join(', ')}`);
} finally {
  await browser.close();
  if (server) server.close();
}
