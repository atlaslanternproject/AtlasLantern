// GUARDIA DEL PACCHETTO PRIVATO (Questionario 9): i contenuti fuori SRD non devono
// MAI entrare nel repository, negli asset dell'app o sul sito (repository pubblico).
// Se questo test fallisce: togliere subito il file indicato (git rm --cached) e
// controllare .gitignore.
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('.gitignore blocca i file del pacchetto privato', () {
    final ignore = File('.gitignore').readAsStringSync();
    expect(ignore, contains('*_privato.json'));
    expect(ignore, contains('**/privato/'));
  });

  test('nessun file privato tra quelli del repository', () {
    final r = Process.runSync('git', ['ls-files']);
    expect(r.exitCode, 0);
    final files = (r.stdout as String).split('\n');
    final bad = files.where((f) => f.contains('_privato') || f.contains('/privato/') || f.startsWith('privato/'));
    expect(bad, isEmpty);
  });

  test('negli asset e nel sito nessuna voce con source privato', () {
    for (final dir in ['assets', 'web', 'tool/compendium']) {
      if (!Directory(dir).existsSync()) continue;
      for (final f in Directory(dir).listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.json')) continue;
        final text = f.readAsStringSync();
        expect(RegExp(r'"source"\s*:\s*"privato"').hasMatch(text), isFalse, reason: f.path);
      }
    }
  });
}
