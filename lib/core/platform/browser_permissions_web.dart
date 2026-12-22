// Sito: chiede al browser lo stato di un permesso con navigator.permissions.query
// (dart:js_interop, nessuna dipendenza nuova). Non chiede MAI il permesso:
// legge solo lo stato. Se il browser non lo sa dire: null.
import 'dart:js_interop';

extension type _Query._(JSObject _) implements JSObject {
  external factory _Query({JSString name});
}

extension type _Status._(JSObject _) implements JSObject {
  external JSString get state;
}

@JS('navigator.permissions.query')
external JSPromise<_Status> _query(_Query q);

Future<String?> browserPermissionState(String name) async {
  try {
    final status = await _query(_Query(name: name.toJS)).toDart;
    return status.state.toDart;
  } catch (_) {
    return null; // es. Firefox non conosce "camera"
  }
}
