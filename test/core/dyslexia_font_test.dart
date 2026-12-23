// Carattere ad alta leggibilità (Lexend) caricato solo quando è acceso (23/12/2026, prima
// apertura del sito): lib/core/theme/dyslexia_font_loader.dart. Il sito non lo scarica più
// all'avvio (non è tra i caratteri di pubspec), ma i file ci sono e restano nella copia
// senza connessione. La prova nel browser vero è in test/web_offline/chrome.test.mjs.
import 'dart:io';

import 'package:atlaslantern_flutter/core/offline/site_offline.dart';
import 'package:atlaslantern_flutter/core/theme/dyslexia_font_loader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Lexend non è tra i caratteri caricati all\'avvio, ma i suoi file sono nell\'app', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, isNot(contains('- family: Lexend')));
    for (final f in dyslexiaFontFiles) {
      expect(File(f).existsSync(), isTrue, reason: f);
      expect(pubspec, contains('- $f'), reason: 'manca tra gli asset: $f');
    }
    // Nella copia del sito anche per chi non l'ha mai acceso.
    expect(offlineAssetKeys(dyslexiaFontFiles), dyslexiaFontFiles);
  });

  test('si carica una volta sola, senza errori', () async {
    await loadDyslexiaFont();
    await loadDyslexiaFont(); // seconda volta: stessa registrazione
  });
}
