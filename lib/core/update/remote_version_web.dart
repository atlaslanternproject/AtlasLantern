// Sito: legge il numero di build da version.json (scritto da flutter build web)
// con un parametro sempre diverso, così non arriva una copia vecchia dalla cache.
// Usa fetch del browser tramite dart:js_interop (nessuna dipendenza nuova).
// Se qualcosa va storto restituisce null: nessun avviso, nessun errore all'utente.
import 'dart:convert';
import 'dart:js_interop';

@JS('fetch')
external JSPromise<_Response> _fetch(JSString url);

@JS('location.reload')
external void _reload();

extension type _Response._(JSObject _) implements JSObject {
  external bool get ok;
  external JSPromise<JSString> text();
}

Future<int?> fetchDeployedBuild() async {
  try {
    final url = 'version.json?t=${DateTime.now().millisecondsSinceEpoch}';
    final response = await _fetch(url.toJS).toDart;
    if (!response.ok) return null;
    final body = (await response.text().toDart).toDart;
    final json = jsonDecode(body);
    if (json is! Map) return null;
    return int.tryParse('${json['build_number']}');
  } catch (_) {
    return null;
  }
}

void reloadPage() => _reload();
