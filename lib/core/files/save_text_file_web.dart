// Sito (vedi save_text_file.dart): crea un file in memoria e lo fa scaricare al
// browser con un collegamento temporaneo. dart:js_interop, nessuna dipendenza nuova.
import 'dart:js_interop';

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSString> parts, _BlobOptions options);
}

extension type _BlobOptions._(JSObject _) implements JSObject {
  external factory _BlobOptions({JSString type});
}

extension type _Anchor._(JSObject _) implements JSObject {
  external set href(JSString value);
  external set download(JSString value);
  external void click();
}

@JS('URL.createObjectURL')
external JSString _createUrl(_Blob blob);

@JS('URL.revokeObjectURL')
external void _revokeUrl(JSString url);

@JS('document.createElement')
external _Anchor _createElement(JSString tag);

@JS('navigator.onLine')
external bool get _onLine;

Future<String?> saveTextFile(String name, String content) async {
  final blob = _Blob([content.toJS].toJS, _BlobOptions(type: 'application/json'.toJS));
  final url = _createUrl(blob);
  final a = _createElement('a'.toJS)
    ..href = url
    ..download = name.toJS;
  a.click();
  _revokeUrl(url);
  return name;
}

bool? isOnline() => _onLine;
