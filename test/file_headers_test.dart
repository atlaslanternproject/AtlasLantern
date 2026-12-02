// Regola 2 di CLAUDE.md: ogni file Dart dell'app inizia con un'intestazione
// in italiano (commento) che dice cosa fa. Uniformità, sotto-passo 6.
// Se fallisce: aggiungi in cima al file indicato una riga "// ..." che lo descrive.
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tutti i file in lib/ hanno l\'intestazione', () {
    final missing = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        // generati da flutter gen-l10n: non si scrivono a mano
        .where((f) => !f.uri.pathSegments.last.startsWith('app_localizations'))
        .where((f) => !f.readAsStringSync().trimLeft().startsWith('//'))
        .map((f) => f.path)
        .toList();
    expect(missing, isEmpty);
  });
}
