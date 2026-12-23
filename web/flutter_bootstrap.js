// AtlasLantern (tappa-sito-offline, 23/12/2026): avvio di Flutter SENZA il suo service
// worker (deprecato, si cancella da solo). Il sito senza connessione lo fa il nostro:
// atlas_offline.js + atlas_sw.js. Le due righe {{...}} le riempie flutter build web.
{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load();
