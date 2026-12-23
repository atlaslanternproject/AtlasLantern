// AtlasLantern — SITO SENZA CONNESSIONE, lato pagina (tappa-sito-offline, 23/12/2026).
// - Registra il nostro service worker (atlas_sw.js) SOLO DOPO che il sito si è aperto
//   (quando l'app chiama atlasOfflinePrecache, 3 secondi dopo la prima schermata): prima
//   scaricava i file principali una seconda volta mentre il sito si apriva (misurato:
//   apertura da 24 a 30 secondi su una linea da 10 Mbit/s). updateViaCache: 'none' =
//   niente copie vecchie del service worker. Se l'app non chiama: 30 s dopo il caricamento.
// - SPEGNIMENTO DA REMOTO: mettere ATLAS_OFFLINE_ENABLED = false e pubblicare. Alla prima
//   apertura con la rete la pagina toglie il service worker e cancella la copia del sito;
//   da lì il sito funziona come prima (solo con la rete). Per riaccenderlo: true e pubblicare.
// - window.atlasOfflinePrecache(build, urls): la chiama l'app (lib/core/offline/) dopo
//   l'avvio con i file da tenere pronti; qui si aggiungono i file che la pagina ha davvero
//   caricato (es. la variante del motore grafico usata da questo browser).
// - window.atlasOfflineStatus(): per le prove (build della copia ed elenco dei file).
var ATLAS_OFFLINE_ENABLED = true;

(function () {
  if (!('serviceWorker' in navigator)) return;
  var sw = navigator.serviceWorker;

  function deleteCopies() {
    if (!window.caches) return Promise.resolve();
    return caches.keys().then(function (names) {
      return Promise.all(names.filter(function (n) { return n.indexOf('atlas-') === 0; })
        .map(function (n) { return caches.delete(n); }));
    });
  }

  // Spegnimento: il service worker che serve ancora questa pagina smette subito di copiare,
  // poi si toglie e si cancella la copia (anche alla fine del caricamento, per sicurezza).
  function clearAll() {
    if (sw.controller) sw.controller.postMessage({ type: 'off' });
    var done = sw.getRegistrations().then(function (regs) {
      return Promise.all(regs.map(function (r) { return r.unregister(); }));
    }).then(deleteCopies);
    window.addEventListener('load', function () { setTimeout(deleteCopies, 3000); });
    return done;
  }

  if (!ATLAS_OFFLINE_ENABLED) {
    window.atlasOfflineReady = clearAll().then(function () { return 'off'; });
    window.atlasOfflinePrecache = function () {};
    return;
  }

  var registering = null;
  function register() {
    if (!registering) {
      registering = sw.register('atlas_sw.js', { updateViaCache: 'none' }).catch(function (e) {
        console.warn('Sito senza connessione non disponibile:', e);
      });
    }
    return registering;
  }
  // Riserva: se l'app non chiama atlasOfflinePrecache (es. si è fermata), si registra lo stesso.
  window.addEventListener('load', function () { setTimeout(register, 30000); });

  // File caricati dalla pagina (motore grafico, codice, caratteri, librerie di Firebase):
  // il service worker tiene solo quelli permessi (isCacheable in atlas_sw.js).
  function usedFiles() {
    var out = [location.origin + '/'];
    (performance.getEntriesByType('resource') || []).forEach(function (e) {
      if (e.name.indexOf(location.origin + '/') === 0 || e.name.indexOf('https://www.gstatic.com/firebasejs/') === 0) {
        out.push(e.name.split('?')[0]);
      }
    });
    return out;
  }

  function send(message) {
    return register().then(function () { return sw.ready; }).then(function (reg) {
      if (reg.active) reg.active.postMessage(message);
    });
  }

  window.atlasOfflinePrecache = function (build, urls) {
    var list = [];
    try { list = JSON.parse(urls); } catch (_) {}
    send({ type: 'precache', build: String(build), urls: list, used: usedFiles() });
  };

  window.atlasOfflineStatus = function () {
    return new Promise(function (resolve) {
      function onMessage(e) {
        if (e.data && e.data.type === 'status') { sw.removeEventListener('message', onMessage); resolve(e.data); }
      }
      sw.addEventListener('message', onMessage);
      send({ type: 'status' });
    });
  };
})();
