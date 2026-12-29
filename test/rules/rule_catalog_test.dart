// Catalogo delle regole (F2): ogni regola REG ha il suo file, il suo test con lo stesso
// nome, la sua voce nel compendio (stesso codice, cartella, file e pagina) e nessun file
// regNNN_*.dart resta fuori dall'elenco. I file raccolta contengono solo export.
// Regole senza calcolo (29/12/2026): solo la voce, con calc: false e il motivo; niente file.
import 'dart:io';
import 'package:atlaslantern_flutter/rules/base/rule_catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'fondamenta_helpers.dart';

/// Regole senza calcolo: solo la voce del compendio.
Set<String> _textOnly() => {for (final e in packEntries('rules_srd.json', 'rule')) if (e.data['calc'] == false) e.id};

void main() {
  test('codici REG001… in ordine, senza buchi né doppioni (con e senza calcolo)', () {
    final codes = [for (final r in allRules) r.code, ..._textOnly()]..sort();
    expect(codes, [for (var i = 1; i <= codes.length; i++) 'REG${i.toString().padLeft(3, '0')}']);
    expect({for (final r in allRules) r.code}.intersection(_textOnly()), isEmpty);
  });

  test('ogni regola ha file e test con lo stesso nome; nessun file fuori elenco', () {
    for (final r in allRules) {
      expect(File(r.sourcePath).existsSync(), isTrue, reason: r.sourcePath);
      expect(File(r.testPath).existsSync(), isTrue, reason: r.testPath);
      expect(r.file.startsWith('reg${r.code.substring(3)}_'), isTrue, reason: r.file);
    }
    final onDisk = Directory('lib/rules').listSync(recursive: true).whereType<File>()
        .map((f) => f.path.replaceAll(r'\', '/')).where((p) => RegExp(r'/reg\d{3}_[a-z0-9_]+\.dart$').hasMatch(p));
    expect(onDisk.toSet(), {for (final r in allRules) r.sourcePath});
  });

  test('voce del compendio uguale alla scheda (cartella, file, pagina, test)', () {
    final entries = {for (final e in packEntries('rules_srd.json', 'rule')) e.id: e};
    expect(entries.keys.toSet(), {for (final r in allRules) r.code, ..._textOnly()});
    for (final r in allRules) {
      final d = entries[r.code]!.data;
      expect([d['folder'], d['file'], d['page'], d['test']], [r.folder, r.file, r.srdPage, r.testPath], reason: r.code);
    }
  });

  test('rules.dart è solo una raccolta (export)', () {
    final code = File('lib/rules/rules.dart').readAsLinesSync().where((l) => l.trim().isNotEmpty && !l.startsWith('//'));
    expect(code.every((l) => l.startsWith('export ')), isTrue);
  });
}
