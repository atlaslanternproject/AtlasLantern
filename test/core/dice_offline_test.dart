// DADI SENZA RETE (tappa-sito-offline, 23/12/2026). Il risultato del tiro dipende solo
// dal tempo dell'animazione (dice_roll_result_view.dart), mai dal caricamento del dado 3D;
// lo storico e i traguardi si salvano solo sul dispositivo (niente attese della rete).
// Il visore 3D però legge un suo file (template.html) prima di mostrarsi: se non è nella
// copia del sito, senza rete resta con la rotellina che gira per sempre. Qui si controlla
// che il visore sia nella copia e i modelli .glb no (11 MB); la prova nel browser vero
// senza rete è in test/web_offline/chrome.test.mjs ("dadi senza rete").
import 'dart:io';

import 'package:atlaslantern_flutter/core/dice/3d/model_viewer_script.dart';
import 'package:atlaslantern_flutter/core/offline/site_offline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('copia del sito: c\'è il visore 3D (template e script), non i modelli dei dadi', () {
    final keys = offlineAssetKeys([
      'assets/models/dice/d20.glb',
      'packages/model_viewer_plus/assets/template.html',
      'packages/model_viewer_plus/assets/model-viewer.min.js',
    ]);
    expect(keys, [
      'packages/model_viewer_plus/assets/model-viewer.min.js',
      'packages/model_viewer_plus/assets/template.html',
    ]);
    // Lo script del visore si carica al primo dado (non più all'apertura): deve stare nella
    // copia anche per chi non ha mai aperto i dadi, ed essere proprio quel file.
    expect(keys, contains(modelViewerScriptAsset));
    expect(File('web/index.html').readAsStringSync(), isNot(contains('model-viewer.min.js')));
  });
}
