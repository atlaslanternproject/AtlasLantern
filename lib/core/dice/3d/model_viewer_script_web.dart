// Visore 3D sul sito: aggiunge una volta sola alla pagina lo script di model-viewer
// (<script type="module">, come era in index.html). I dadi già sulla schermata si
// mostrano appena lo script è arrivato (il browser "aggiorna" gli elementi model-viewer).
// Se i dadi 3D non compaiono: controllare nella pagina che ci sia lo script con questo id.
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;

import 'model_viewer_script.dart' show modelViewerScriptAsset;

const String _scriptId = 'atlas-model-viewer';
bool _added = false;

void ensureModelViewerScript() {
  if (_added) return;
  _added = true;
  try {
    final document = globalContext['document'] as JSObject;
    if (document.callMethod<JSAny?>('getElementById'.toJS, _scriptId.toJS) != null) return;
    final script = document.callMethod<JSObject>('createElement'.toJS, 'script'.toJS);
    script['id'] = _scriptId.toJS;
    script['type'] = 'module'.toJS;
    script['src'] = ui_web.assetManager.getAssetUrl(modelViewerScriptAsset).toJS;
    (document['head'] as JSObject).callMethod<JSAny?>('appendChild'.toJS, script);
  } catch (_) {
    _added = false; // si riprova al prossimo dado
  }
}
