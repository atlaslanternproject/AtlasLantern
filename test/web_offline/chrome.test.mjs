// Prove del SITO SENZA CONNESSIONE in Chrome (tappa-sito-offline, 23/12/2026), sul sito
// compilato (flutter build web) servito in locale: non pubblica niente, non entra con
// nessun account. Passi: prima visita con la rete; riapertura senza rete (accesso,
// Biblioteca SRD con icone e caratteri, nessun file mancante); telefono da 320 px senza
// rete; passaggio a una versione nuova (nessuno resta su quella vecchia); copia del sito
// senza dati privati né dell'account; spegnimento da remoto. 23/12/2026: la copia parte
// solo dopo l'apertura del sito; dadi senza rete (il visore 3D risponde subito, il
// modello 3D manca subito: niente attese infinite).
// Uso: flutter build web --no-web-resources-cdn, poi in test/web_offline: npm install e
// npm test. Variabili: CHROME (percorso di Chrome), FOTO (cartella per le foto, facoltativa).
import assert from 'node:assert/strict';
import { cpSync, existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { extname, join, normalize } from 'node:path';
import { chromium } from 'playwright-core';

const BUILD = new URL('../../build/web/', import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1');
const CHROME = process.env.CHROME || 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const FOTO = process.env.FOTO;
assert.ok(existsSync(join(BUILD, 'atlas_sw.js')), 'manca build/web: lanciare prima flutter build web');

// Tre versioni del sito: quella compilata (v1), una "nuova" (v2) e una con l'interruttore spento (v3).
const work = mkdtempSync(join(tmpdir(), 'atlas-offline-'));
const v1 = join(work, 'v1'), v2 = join(work, 'v2'), v3 = join(work, 'v3');
for (const d of [v1, v2, v3]) cpSync(BUILD, d, { recursive: true });
const ver = JSON.parse(readFileSync(join(v1, 'version.json'), 'utf8'));
const build1 = String(ver.build_number), build2 = String(Number(ver.build_number) + 1);
for (const d of [v2, v3]) {
  writeFileSync(join(d, 'version.json'), JSON.stringify({ ...ver, build_number: build2 }));
  const idx = join(d, 'index.html');
  writeFileSync(idx, readFileSync(idx, 'utf8').replace('<head>', `<head>\n  <meta name="atlas-prova" content="${build2}">`));
}
const off = join(v3, 'atlas_offline.js');
writeFileSync(off, readFileSync(off, 'utf8').replace('var ATLAS_OFFLINE_ENABLED = true;', 'var ATLAS_OFFLINE_ENABLED = false;'));

const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json',
  '.wasm': 'application/wasm', '.png': 'image/png', '.svg': 'image/svg+xml', '.ttf': 'font/ttf', '.otf': 'font/otf',
  '.glb': 'model/gltf-binary', '.frag': 'application/octet-stream', '.bin': 'application/octet-stream' };
let root = v1;
const server = createServer((req, res) => {
  let path = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  if (path === '/') path = '/index.html';
  const file = normalize(join(root, path));
  if (!file.startsWith(root) || !existsSync(file)) { res.writeHead(404); res.end(); return; }
  res.writeHead(200, { 'Content-Type': TYPES[extname(file)] || 'application/octet-stream', 'Cache-Control': 'no-cache' });
  res.end(readFileSync(file));
});
await new Promise((r) => server.listen(0, '127.0.0.1', r));
const SITE = `http://localhost:${server.address().port}`;

let passed = 0;
const ok = (name, cond, info = '') => { assert.ok(cond, `${name} ${info}`); passed++; console.log('OK ', name, info); };

async function screenText(page) {
  await page.evaluate(() => { const p = document.querySelector('flt-semantics-placeholder'); if (p) p.click(); });
  await page.waitForTimeout(1200);
  return page.evaluate(() => {
    const out = [];
    for (const e of document.querySelectorAll('flt-semantics, flt-semantics *')) {
      const l = e.getAttribute('aria-label'); if (l) out.push(l);
      for (const n of e.childNodes) if (n.nodeType === 3 && n.textContent.trim()) out.push(n.textContent.trim());
    }
    return out.join(' | ');
  });
}
async function open(page, path, wait = 9000) {
  await page.goto(SITE + path).catch(() => {});
  await page.waitForTimeout(wait);
  return screenText(page);
}
const status = (page) => page.evaluate(() => window.atlasOfflineStatus && window.atlasOfflineStatus());
async function waitCopy(page, build, ms = 90000) {
  const end = Date.now() + ms;
  while (Date.now() < end) {
    const s = await status(page).catch(() => null);
    if (s && s.build === build && s.files.includes('/assets/assets/compendium/spells_srd.json')) return s;
    await page.waitForTimeout(1500);
  }
  throw new Error(`copia della build ${build} non pronta`);
}
const shot = (page, name) => FOTO ? page.screenshot({ path: join(FOTO, `offline_${name}.png`) }) : null;

const browser = await chromium.launch({ executablePath: CHROME, headless: true });
const ctx = await browser.newContext({ viewport: { width: 412, height: 900 } });
const failed = [];
// Solo i file che la PAGINA non ha ricevuto: i tentativi del service worker di andare in rete
// (che senza rete falliscono, poi usa la copia) non contano.
ctx.on('requestfailed', (r) => { if (r.url().startsWith(SITE) && !r.serviceWorker()) failed.push(r.url()); });
// Richieste del service worker (la copia del sito), con l'ora.
const swRequests = [];
// Caratteri chiesti a Google (prima del 23/12/2026 il motore ci prendeva Roboto).
const fontsGoogle = [];
ctx.on('request', (r) => { if (r.url().startsWith('https://fonts.gstatic.com/')) fontsGoogle.push(r.url()); });
// Visore 3D dei dadi chiesto dalla PAGINA (non dalla copia del service worker).
const viewerByPage = [];
// Lexend (alta leggibilità) chiesto dalla PAGINA: solo se l'impostazione è accesa.
const lexendByPage = [];
ctx.on('request', (r) => { if (r.url().includes('/fonts/lexend/Lexend-') && !r.serviceWorker()) lexendByPage.push(r.url()); });
ctx.on('request', (r) => { if (r.url().includes('model-viewer.min.js') && !r.serviceWorker()) viewerByPage.push(r.url()); });
ctx.on('request', (r) => { if (r.serviceWorker()) swRequests.push(Date.now()); });
const page = await ctx.newPage();
try {
  // 1. Prima visita con la rete: prima si apre il sito, poi si scarica la copia.
  await page.goto(SITE + '/');
  await page.waitForSelector('flt-semantics-placeholder', { state: 'attached', timeout: 60000 });
  const shown = Date.now();
  let t = await open(page, '/', 12000);
  ok('prima visita: la pagina di accesso si apre', t.includes('Bentornato'));
  ok('prima visita: nessun carattere scaricato da Google (fonts.gstatic.com)', !fontsGoogle.length, fontsGoogle.join(' '));
  ok('prima visita: il visore 3D dei dadi non si scarica all\'apertura', !viewerByPage.length, viewerByPage.join(' '));
  ok('prima visita: Lexend non si scarica (alta leggibilità spenta)', !lexendByPage.length, lexendByPage.join(' '));
  // Come fa l'app al primo dado 3D (model_viewer_script_web.dart): un dado già sulla pagina si
  // attiva quando lo script arriva dopo.
  const upgraded = await page.evaluate(async () => {
    const box = document.createElement('div');
    box.innerHTML = '<model-viewer id="prova-dado"></model-viewer>';
    document.body.appendChild(box);
    const before = !!customElements.get('model-viewer');
    const s = document.createElement('script');
    s.type = 'module'; s.src = 'assets/packages/model_viewer_plus/assets/model-viewer.min.js';
    document.head.appendChild(s);
    await customElements.whenDefined('model-viewer');
    const ok = typeof document.getElementById('prova-dado').cameraOrbit !== 'undefined';
    box.remove();
    return { before, ok };
  });
  ok('visore 3D caricato dopo: il dado già sulla pagina si attiva', !upgraded.before && upgraded.ok, JSON.stringify(upgraded));
  ok('prima visita: la copia si scarica solo dopo l\'apertura del sito',
    swRequests.length > 0 && swRequests.every((x) => x > shown), `(${swRequests.length} file copiati, il primo ${swRequests[0] - shown} ms dopo l'apertura)`);
  const copy = await waitCopy(page, build1);
  ok('prima visita: copia pronta (Biblioteca SRD, icone, caratteri)',
    copy.files.some((f) => f.startsWith('/canvaskit/')) && copy.files.includes('/main.dart.js') &&
    copy.files.some((f) => f.startsWith('/assets/assets/icons/')) && copy.files.some((f) => f.startsWith('/assets/assets/fonts/')),
    `(${copy.files.length} file)`);
  const space = await page.evaluate(async () => {
    let bytes = 0;
    for (const name of await caches.keys()) {
      const c = await caches.open(name);
      for (const k of await c.keys()) bytes += (await (await c.match(k)).arrayBuffer()).byteLength;
    }
    const est = navigator.storage && navigator.storage.estimate ? await navigator.storage.estimate() : {};
    return { bytes, usage: est.usage || 0 };
  });
  console.log(`   spazio della copia del sito: ${(space.bytes / 1048576).toFixed(1)} MB (tutto il sito sul dispositivo: ${(space.usage / 1048576).toFixed(1)} MB)`);

  // 2. Copia senza dati privati né dell'account.
  const urls = await page.evaluate(async () => (await (await caches.open('atlas-sito-v1')).keys()).map((k) => k.url));
  const mine = urls.filter((u) => u.startsWith(SITE));
  const others = urls.filter((u) => !u.startsWith(SITE));
  ok('copia: dal nostro sito solo file pubblici (niente "privato", niente /__/ di accesso)',
    mine.every((u) => !/privat/i.test(decodeURIComponent(u)) && !new URL(u).pathname.startsWith('/__/')),
    mine.filter((u) => /privat|\/__\//i.test(u)).join(' '));
  ok('copia: da altri indirizzi solo le librerie di Firebase per il web (niente dati, niente Storage)',
    others.every((u) => /^https:\/\/www\.gstatic\.com\/firebasejs\/\d+\.\d+\.\d+\/firebase-[a-z-]+\.js$/.test(u)), others.join(' '));

  // 3. Riapertura senza rete.
  await ctx.setOffline(true);
  failed.length = 0;
  t = await open(page, '/', 12000);
  ok('senza rete: il sito si apre (pagina di accesso)', t.includes('Bentornato'));
  t = await open(page, '/#/compendium');
  // 23/12/2026: equipaggiamento approvato → Oggetti 175 (87 + 88), Regole 110.
  // 23/12/2026 (v0.87.0): approvate anche dotazioni (7) e lingue (19) → Oggetti 182, Regole 129.
  // 24/12/2026 (v0.89.0): approvati talenti (17), background (4) e REG051-055 → Regole 134.
  // 24/12/2026 (v0.92.1): approvati REG056-064 → Regole 143; specie e dati di tiro approvati.
  // 26/12/2026 (v0.98.0): approvati classi, sottoclassi e REG065-067 → Regole 146, Classi 24.
  ok('senza rete: Biblioteca SRD da ospite (339 incantesimi, 182 oggetti, 146 regole, 17 talenti, 4 background)', t.includes('339') && t.includes('182') && t.includes('146') && t.includes('17') && t.includes('Sei ospite'), t.slice(0, 300));
  // Specie: approvate il 24/12/2026 (v0.92.1) → l'ospite le vede anche senza rete.
  ok('ospite: Specie con le voci (9 voci)', t.includes('Specie, 9 voci'), t.slice(0, 300));
  // Classi: approvate il 26/12/2026 (v0.98.0) → l'ospite le vede anche senza rete. Dal 28/12/2026
  // (mockup) la categoria ha solo le 12 classi: le sottoclassi si aprono dalla loro classe.
  ok('ospite: Classi con le voci (12 voci)', t.includes('Classi, 12 voci'), t.slice(0, 300));
  await shot(page, '1_biblioteca_senza_rete');
  t = await open(page, '/#/compendium/items');
  ok('senza rete: categoria Oggetti con le sue voci', t.includes('Ampolla') || t.includes('Barile'));
  await shot(page, '2_oggetti_senza_rete');
  // Equipaggiamento approvato (v0.85.0): pacchetti e icone nella copia, voci visibili all'ospite.
  const equip = await page.evaluate(async () => {
    const packs = await Promise.all(['tools', 'weapons', 'armor'].map((p) =>
      fetch(`assets/assets/compendium/${p}_srd.json`).then((r) => r.json())
        .then((j) => [j.entries.length, j.entries.every((e) => e.status === 'approvata' && e.source === 'srd52')], () => [0, false])));
    const icons = await Promise.all(['items/WPP001', 'items/WPM008', 'items_light/WPP001', 'items_light/WPM008', 'items/WPN028', 'items_light/ARM013']
      .map((i) => fetch(`assets/assets/models/${i}.png`).then((r) => r.ok, () => false)));
    return { packs, icons };
  });
  ok('senza rete: strumenti, armi e armature approvati (SRD) e icone scure e chiare nella copia',
    JSON.stringify(equip.packs) === '[[37,true],[56,true],[13,true]]' && equip.icons.every(Boolean), JSON.stringify(equip));
  // Dotazioni e lingue: approvate il 23/12/2026 (v0.87.0), visibili all'ospite; le lingue
  // hanno un'icona sola (LNG000), scura e chiara.
  const drafts = await page.evaluate(async () => {
    const get = (p) => fetch(`assets/assets/compendium/${p}_srd.json`).then((r) => r.json());
    const [objs, langs] = await Promise.all([get('objects'), get('languages')]);
    const packs = objs.entries.filter((e) => e.data.category === 'pack');
    const icons = await Promise.all(['items_light/OBJ034', 'items/LNG000', 'items_light/LNG000']
      .map((i) => fetch(`assets/assets/models/${i}.png`).then((r) => r.ok, () => false)));
    const icon = icons.every(Boolean);
    return [packs.length, packs.every((e) => e.status === 'approvata'), langs.entries.length, langs.entries.every((e) => e.status === 'approvata'), icon];
  });
  ok('senza rete: 7 dotazioni e 19 lingue nella copia, tutte approvate, icona delle lingue scura e chiara', JSON.stringify(drafts) === '[7,true,19,true,true]', JSON.stringify(drafts));
  // Talenti (17) e background (4): approvati il 24/12/2026 (v0.89.0), visibili all'ospite, solo SRD.
  const origins = await page.evaluate(async () => {
    const get = (p) => fetch(`assets/assets/compendium/${p}_srd.json`).then((r) => r.json());
    const [f, b] = await Promise.all([get('feats'), get('backgrounds')]);
    const fine = (j) => j.entries.every((e) => e.status === 'approvata' && e.source === 'srd52');
    return [f.entries.length, fine(f), b.entries.length, fine(b)];
  });
  ok('senza rete: 17 talenti e 4 background nella copia, tutti approvati e SRD', JSON.stringify(origins) === '[17,true,4,true]', JSON.stringify(origins));
  // Dati di tiro degli incantesimi (24/12/2026): nella copia, solo SRD; gli incantesimi restano 339 approvati.
  const acts = await page.evaluate(async () => {
    const get = (p) => fetch(`assets/assets/compendium/${p}_srd.json`).then((r) => r.json());
    const [a, s] = await Promise.all([get('spell_actions'), get('spells')]);
    return [a.entries.length, a.entries.every((e) => e.source === 'srd52' && e.type === 'spell_action' && e.status === 'approvata'), s.entries.length, s.entries.every((e) => e.status === 'approvata')];
  });
  ok('senza rete: 80 dati di tiro approvati nella copia (solo SRD), 339 incantesimi approvati', JSON.stringify(acts) === '[80,true,339,true]', JSON.stringify(acts));
  // I pulsanti "Tira danni"/"Tira cura" da ospite sono provati in test/compendium/spell_roll_ui_test.dart.
  // Tabelle vere (24/12/2026, v0.93.0): nella copia le tabelle hanno righe intere e Teletrasporto 5 colonne.
  const tabs = await page.evaluate(async () => {
    const j = await fetch('assets/assets/compendium/spells_srd.json').then((r) => r.json());
    const cells = (l) => l.trim().replace(/^\|/, '').replace(/\|$/, '').split('|').length;
    let bad = 0;
    for (const e of j.entries) for (const t of Object.values(e.text || {})) {
      let first = null;
      for (const l of t.split('\n')) {
        if (!l.startsWith('|')) { first = null; continue; }
        if (first === null) first = cells(l); else if (cells(l) !== first) bad++;
      }
    }
    const tele = j.entries.find((e) => e.id === 'SPL322').text.it.split('\n').find((l) => l.includes('Familiarità') && l.startsWith('|'));
    return [bad, cells(tele)];
  });
  ok('senza rete: tabelle con righe intere, Teletrasporto con 5 colonne', JSON.stringify(tabs) === '[0,5]', JSON.stringify(tabs));
  // Specie: nella copia, solo SRD, approvate; icone SPC scure e chiare.
  const species = await page.evaluate(async () => {
    const j = await fetch('assets/assets/compendium/species_srd.json').then((r) => r.json());
    const icons = await Promise.all(['items/SPC002', 'items_light/SPC010'].map((i) => fetch(`assets/assets/models/${i}.png`).then((r) => r.ok, () => false)));
    return [j.entries.length, j.entries.every((e) => e.source === 'srd52' && e.status === 'approvata'), icons.every(Boolean)];
  });
  ok('senza rete: 9 specie nella copia, solo SRD, approvate, icone scure e chiare', JSON.stringify(species) === '[9,true,true]', JSON.stringify(species));
  t = await open(page, '/#/compendium/feats');
  ok('ospite: Talenti con le voci (Abile, 17 voci)', t.includes('Abile') && t.includes('17 voci'), t.slice(0, 200));
  t = await open(page, '/#/compendium/backgrounds');
  ok('ospite: Background con le voci (Accolito, 4 voci)', t.includes('Accolito') && t.includes('4 voci'), t.slice(0, 200));
  t = await open(page, '/#/compendium/rules');
  // L'elenco mostra solo le prime carte: il numero dice che lingue e REG051-055 ci sono (110 + 19 + 5).
  ok('ospite: lingue e regole approvate fra le Regole (146 voci)', t.includes('146 voci'), t.slice(0, 200));
  // Classi e sottoclassi senza rete (26/12/2026): elenco, icone SCL scure e chiare e icona
  // di riserva (scura e chiara) nella copia.
  t = await open(page, '/#/compendium/classes');
  ok('senza rete: Classi con le voci (Barbaro, 12 voci)', t.includes('Barbaro') && t.includes('12 voci'), t.slice(0, 200));
  await shot(page, '3_classi_senza_rete');
  const cls = await page.evaluate(async () => {
    const j = await fetch('assets/assets/compendium/classes_srd.json').then((r) => r.json());
    const files = ['items/SCL001', 'items_light/SCL001', 'items/SCL012', 'items_light/SCL012', 'items/fallback', 'items_light/fallback'];
    const icons = await Promise.all(files.map((i) => fetch('assets/assets/models/' + i + '.png').then((r) => r.ok, () => false)));
    return [j.entries.length, j.entries.every((e) => e.source === 'srd52' && e.status === 'approvata'), icons.every(Boolean)];
  });
  ok('senza rete: 24 classi e sottoclassi nella copia, approvate, icone SCL e di riserva scure e chiare', JSON.stringify(cls) === '[24,true,true]', JSON.stringify(cls));
  ok('senza rete: nessun file del sito mancante (icone, caratteri, motore)', failed.length === 0, failed.slice(0, 5).join(' '));
  // Dadi senza rete: il visore 3D ha i suoi file (altrimenti rotellina infinita), il modello
  // 3D del dado manca ma risponde subito (il tiro dà il risultato dopo l'animazione).
  const dice = await page.evaluate(async () => {
    const base = 'assets/packages/model_viewer_plus/assets/';
    const viewer = await Promise.all(['template.html', 'model-viewer.min.js'].map((f) => fetch(base + f).then((r) => r.ok, () => false)));
    const t0 = performance.now();
    const model = await fetch('assets/assets/models/dice/d20.glb').then((r) => r.ok, () => false);
    return { viewer, model, ms: performance.now() - t0 };
  });
  ok('dadi senza rete: visore 3D pronto, modello 3D assente senza attese',
    dice.viewer.every(Boolean) && !dice.model && dice.ms < 3000, JSON.stringify(dice));

  // Alta leggibilità accesa (preferenza sul dispositivo) e senza rete: Lexend arriva dalla copia.
  const lex = await ctx.newPage();
  await lex.addInitScript(() => localStorage.setItem('flutter.appearance.v1', JSON.stringify(JSON.stringify({ dyslexiaFont: true }))));
  lexendByPage.length = 0;
  t = await open(lex, '/');
  ok('senza rete con alta leggibilità: Lexend dalla copia e pagina aperta',
    t.includes('Bentornato') && lexendByPage.length === 2 && !failed.some((u) => u.includes('Lexend')), lexendByPage.length + ' file');
  await shot(lex, '4_alta_leggibilita_senza_rete');
  await lex.evaluate(() => localStorage.removeItem('flutter.appearance.v1'));
  await lex.close();

  // 4. Telefono da 320 px senza rete.
  const small = await ctx.newPage();
  await small.setViewportSize({ width: 320, height: 700 });
  t = await open(small, '/#/compendium');
  ok('320 px senza rete: Biblioteca aperta', t.includes('339'));
  await shot(small, '3_biblioteca_320_senza_rete');
  await small.close();

  // 5. Versione nuova pubblicata: con la rete si passa subito alla nuova, poi anche senza rete.
  await ctx.setOffline(false);
  root = v2;
  t = await open(page, '/', 12000);
  const meta = () => page.evaluate(() => document.querySelector('meta[name="atlas-prova"]')?.content || null);
  ok('versione nuova: con la rete si apre subito la nuova', (await meta()) === build2);
  const copy2 = await waitCopy(page, build2);
  ok('versione nuova: la copia si rifà con la build nuova', copy2.build === build2);
  await ctx.setOffline(true);
  t = await open(page, '/', 12000);
  ok('versione nuova: anche senza rete si apre la nuova, non la vecchia', (await meta()) === build2 && t.includes('Bentornato'));

  // 6. Spegnimento da remoto (nuova pubblicazione con ATLAS_OFFLINE_ENABLED = false).
  await ctx.setOffline(false);
  root = v3;
  await open(page, '/', 12000);
  const left = await page.evaluate(async () => ({
    regs: (await navigator.serviceWorker.getRegistrations()).length,
    caches: (await caches.keys()).filter((n) => n.startsWith('atlas-')).length,
  }));
  ok('spegnimento da remoto: service worker e copia del sito tolti', left.regs === 0 && left.caches === 0, JSON.stringify(left));
} finally {
  await browser.close();
  server.close();
  rmSync(work, { recursive: true, force: true });
}
console.log(`\nsito senza connessione in Chrome: ${passed} prove superate`);
