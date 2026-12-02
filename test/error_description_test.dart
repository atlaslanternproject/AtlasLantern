// I log degli errori tecnici mostrano codice e messaggio, non il nome compresso del tipo.
// Se fallisce: lib/core/utils/error_description.dart.
import 'package:atlaslantern_flutter/core/utils/error_description.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('errore Firebase: plugin, codice e messaggio', () {
    final e = FirebaseException(
        plugin: 'firebase_storage', code: 'unauthorized', message: 'Permesso negato');
    expect(describeError(e), 'firebase/firebase_storage unauthorized: Permesso negato');
  });

  test('plugin mancante: messaggio leggibile', () {
    final e = MissingPluginException('No implementation found for pickImage');
    expect(describeError(e), contains('plugin mancante'));
    expect(describeError(e), contains('pickImage'));
  });

  test('errore di piattaforma: codice e messaggio', () {
    final e = PlatformException(code: 'no_permission', message: 'Galleria negata');
    expect(describeError(e), 'piattaforma no_permission: Galleria negata');
  });
}
