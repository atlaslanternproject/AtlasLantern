// Prove delle regole del service worker (web/atlas_sw.js), senza browser: cosa si può
// copiare sul dispositivo e cosa MAI (dati di Firebase, pacchetto privato, accesso).
// Uso: npm test (in test/web_offline). Se fallisce: isCacheable in web/atlas_sw.js.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import vm from 'node:vm';

const code = readFileSync(new URL('../../web/atlas_sw.js', import.meta.url), 'utf8');
const self = { addEventListener() {}, location: { origin: 'https://atlaslantern.web.app' } };
vm.runInNewContext(code, { self, URL, caches: {}, fetch() {}, Response: class {}, console });
const { isCacheable, cacheKey } = self.AtlasSwRules;
const site = 'https://atlaslantern.web.app';
const ok = (url, method = 'GET') => isCacheable(url, method, site);

let n = 0;
function check(name, fn) { fn(); n++; console.log('OK ', name); }

check('guscio dell\'app, motore grafico e file della Biblioteca SRD: sì', () => {
  for (const p of ['/', '/index.html', '/main.dart.js', '/flutter_bootstrap.js', '/version.json', '/atlas_offline.js',
    '/canvaskit/chromium/canvaskit.wasm', '/canvaskit/canvaskit.js', '/assets/assets/compendium/spells_srd.json',
    '/assets/assets/icons/set_cestino.png', '/assets/fonts/MaterialIcons-Regular.otf', '/icons/Icon-192.png']) {
    assert.equal(ok(site + p), true, p);
  }
});
check('librerie di Firebase per il web (codice pubblico con la versione): sì', () => {
  assert.equal(ok('https://www.gstatic.com/firebasejs/12.19.0/firebase-app.js'), true);
  assert.equal(ok('https://www.gstatic.com/firebasejs/12.19.0/firebase-firestore-pipelines.js'), true);
});
check('dati di Firebase, Storage (pacchetto privato), accesso, altri siti: MAI', () => {
  for (const u of [
    'https://firestore.googleapis.com/google.firestore.v1.Firestore/Listen/channel?x=1',
    'https://firebasestorage.googleapis.com/v0/b/atlaslantern-533e8.firebasestorage.app/o/compendium%2Fprivato%2Fmanifest.json?alt=media',
    'https://identitytoolkit.googleapis.com/v1/accounts:lookup',
    'https://securetoken.googleapis.com/v1/token',
    'https://atlaslantern-533e8.firebaseapp.com/__/auth/iframe',
    'https://www.gstatic.com/firebasejs/12.19.0/firebase-app.js?token=1',
    'https://www.gstatic.com/recaptcha/x.js',
    'https://example.com/assets/x.json',
  ]) assert.equal(ok(u), false, u);
});
check('sul nostro sito: niente /__/ (accesso con Google), niente "privato", niente file del service worker', () => {
  for (const p of ['/__/auth/handler', '/__/firebase/init.json', '/assets/assets/compendium/privato.spells.json',
    '/assets/privato/x.json', '/atlas_sw.js', '/flutter_service_worker.js', '/canvaskit/canvaskit.js.symbols',
    '/privacy/index.html', '/qualcosa.html']) {
    assert.equal(ok(site + p), false, p);
  }
});
check('solo GET', () => {
  assert.equal(ok(site + '/version.json', 'POST'), false);
});
check('chiave senza "?…": version.json?t=1 e ?t=2 sono lo stesso file; index.html = /', () => {
  assert.equal(cacheKey(site + '/version.json?t=1'), cacheKey(site + '/version.json?t=2'));
  assert.equal(cacheKey(site + '/index.html'), site + '/');
});
check('spegnimento da remoto: acceso di default e scritto in un punto solo', () => {
  const page = readFileSync(new URL('../../web/atlas_offline.js', import.meta.url), 'utf8');
  assert.match(page, /^var ATLAS_OFFLINE_ENABLED = true;$/m);
  const index = readFileSync(new URL('../../web/index.html', import.meta.url), 'utf8');
  const at = (s) => index.indexOf(`<script src="${s}"`);
  assert.ok(at('atlas_offline.js') > 0 && at('atlas_offline.js') < at('flutter_bootstrap.js'));
  const boot = readFileSync(new URL('../../web/flutter_bootstrap.js', import.meta.url), 'utf8');
  assert.doesNotMatch(boot, /serviceWorker/); // il service worker di Flutter non si registra
});
console.log(`\nregole del service worker: ${n} prove superate`);
