// SITO SENZA CONNESSIONE — parte solo per il sito (dart:js_interop, nessuna dipendenza nuova).
// Dopo l'avvio manda alla pagina (web/atlas_offline.js, atlasOfflinePrecache) la build e
// l'elenco dei file da tenere pronti. Se la pagina non ha la funzione (spenta da remoto) o
// qualcosa va storto: niente, il sito funziona come prima con la rete.
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;

import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'site_offline.dart' show offlineAssetKeys, offlineFixedUrls;

Future<void> startSiteOffline() async {
  try {
    if (!globalContext.has('atlasOfflinePrecache')) return;
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final urls = [
      ...offlineFixedUrls,
      for (final key in offlineAssetKeys(manifest.listAssets())) ui_web.assetManager.getAssetUrl(key),
    ];
    final build = (await PackageInfo.fromPlatform()).buildNumber;
    globalContext.callMethod('atlasOfflinePrecache'.toJS, build.toJS, jsonEncode(urls).toJS);
  } catch (_) {
    // Copia per il sito senza rete non riuscita: si riprova alla prossima apertura.
  }
}
