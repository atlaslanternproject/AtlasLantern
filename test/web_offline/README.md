# Prove del sito senza connessione

Prove del service worker di AtlasLantern (`web/atlas_sw.js`, `web/atlas_offline.js`), fuori dall'app Flutter.
Non pubblicano niente e non entrano con nessun account.

1. `flutter build web --no-web-resources-cdn` (dalla cartella dell'app).
2. In questa cartella: `npm install`, poi `npm test`.
   - `sw_rules.test.mjs`: cosa si può copiare sul dispositivo e cosa mai (senza browser).
   - `chrome.test.mjs`: Chrome vero sul sito compilato servito in locale: prima visita, riapertura senza rete,
     320 px, versione nuova, copia senza dati privati, spegnimento da remoto. Variabili: `CHROME` (percorso di
     Chrome), `FOTO` (cartella per le foto).

## Misura della prima apertura

`npm run misura` (dopo `flutter build web --no-web-resources-cdn`): tempo fino alla prima immagine e alla
pagina di accesso, e dati scaricati, alla prima visita con una linea "4G debole" simulata (1,6 Mbit/s, 150 ms)
e un processore rallentato come un telefono medio. Il sito compilato è servito in locale compresso come fa
Firebase Hosting. Per il sito vero: `SITE=https://atlaslantern.web.app npm run misura`.
Variabili: `MBIT`, `LAT`, `CPU`, `RUNS`, `CHROME`. I tempi variano di circa 1 secondo tra una prova e l'altra:
i dati scaricati invece sono sempre uguali.
