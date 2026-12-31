// Sito (vedi save_bytes_file.dart): un file in memoria e un collegamento temporaneo.
// dart:js_interop, nessuna dipendenza nuova.
import 'dart:js_interop';
import 'dart:typed_data';

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSUint8Array> parts, _BlobOptions options);
}

extension type _BlobOptions._(JSObject _) implements JSObject {
  external factory _BlobOptions({JSString type});
}

extension type _Anchor._(JSObject _) implements JSObject {
  external set href(JSString value);
  external set download(JSString value);
  external set target(JSString value);
  external void click();
}

@JS('URL.createObjectURL')
external JSString _createUrl(_Blob blob);

@JS('URL.revokeObjectURL')
external void _revokeUrl(JSString url);

@JS('document.createElement')
external _Anchor _createElement(JSString tag);

/// Dopo quanto si libera la memoria del file: il browser deve aver finito di leggerlo.
const Duration _keep = Duration(minutes: 5);

void _click(Uint8List bytes, String mime, void Function(_Anchor a) set) {
  final url = _createUrl(_Blob([bytes.toJS].toJS, _BlobOptions(type: mime.toJS)));
  final a = _createElement('a'.toJS)..href = url;
  set(a);
  a.click();
  Future<void>.delayed(_keep, () => _revokeUrl(url));
}

Future<String?> saveBytesFile(String name, Uint8List bytes, {required String mime}) async {
  _click(bytes, mime, (a) => a.download = name.toJS);
  return name;
}

const bool canOpenBytesFile = true;

/// Va chiamata da un tocco: altrimenti il browser blocca la scheda nuova.
void openBytesFile(Uint8List bytes, {required String mime}) => _click(bytes, mime, (a) => a.target = '_blank'.toJS);
