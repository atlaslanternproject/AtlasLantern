// Script del visore 3D dei dadi (model-viewer) caricato SOLO quando serve (23/12/2026,
// prima apertura del sito): prima stava in web/index.html e si scaricava a ogni apertura
// (210 KB, circa 1 secondo su una linea lenta) anche per chi non apriva mai i dadi.
// Ora lo aggiunge alla pagina il primo dado 3D che compare (dice_3d_viewer.dart).
// Su telefono non serve (il visore usa un'altra strada): non fa niente.
// Senza rete lo script resta nella copia del sito (lib/core/offline/site_offline.dart).
export 'model_viewer_script_stub.dart' if (dart.library.js_interop) 'model_viewer_script_web.dart';

/// Percorso dello script tra gli asset (stesso file che prima era in index.html).
const String modelViewerScriptAsset = 'packages/model_viewer_plus/assets/model-viewer.min.js';
