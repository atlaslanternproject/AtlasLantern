// Controllo delle Novità (gira con flutter test): la versione di pubspec.yaml
// deve essere la prima voce di assets/changelog/changelog.json, con testi IT ed EN.
// Se fallisce dopo aver cambiato versione: aggiungere la voce in cima al file.
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final version = RegExp(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)',
          multiLine: true)
      .firstMatch(pubspec);
  final changelog =
      jsonDecode(File('assets/changelog/changelog.json').readAsStringSync())
          as Map<String, dynamic>;
  final versions = (changelog['versions'] as List).cast<Map<String, dynamic>>();

  test('pubspec ha una versione con il numero di build', () {
    expect(version, isNotNull, reason: 'formato atteso: 0.3.0+2');
  });

  test('la versione di pubspec è la prima voce delle Novità', () {
    expect(versions, isNotEmpty);
    expect(versions.first['version'], version!.group(1));
  });

  test('ogni voce ha data, testi IT ed EN, e le versioni non si ripetono', () {
    final seen = <String>{};
    for (final v in versions) {
      final name = v['version'] as String;
      expect(seen.add(name), isTrue, reason: 'versione ripetuta: $name');
      expect(v['date'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')), reason: name);
      for (final lang in ['it', 'en']) {
        final lines = (v[lang] as List?)?.cast<String>() ?? const [];
        expect(lines, isNotEmpty, reason: '$name: manca $lang');
        expect(lines.every((l) => l.trim().isNotEmpty), isTrue,
            reason: '$name: riga vuota in $lang');
      }
    }
  });
}
