// "Esporta i miei dati" (03/12/2026): il file è JSON leggibile, le date diventano
// testo, le preferenze salvate come testo JSON si vedono già aperte, e il nome
// del file contiene la data.
import 'dart:convert';
import 'package:atlaslantern_flutter/features/settings/data/data_export.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nome del file con la data', () {
    expect(dataExportFileName(DateTime(2026, 12, 3, 21)), 'atlaslantern-dati-2026-12-03.json');
  });

  test('contenuto: account, profilo e dispositivo', () {
    final text = buildDataExport(
      now: DateTime.utc(2026, 12, 3),
      appVersion: '0.33.0',
      account: {'email': 'a@b.it', 'createdAt': DateTime.utc(2026, 1, 1)},
      profile: {'username': 'Thorin', 'createdAt': Timestamp.fromDate(DateTime.utc(2026, 2, 1))},
      device: {'appearance.v1': '{"texture":"stone"}', 'app_language': 'it'},
    );
    final json = jsonDecode(text) as Map<String, dynamic>;
    expect(json['appVersion'], '0.33.0');
    expect(json['account']['createdAt'], '2026-01-01T00:00:00.000Z');
    expect(json['profile']['username'], 'Thorin');
    expect(json['profile']['createdAt'], '2026-02-01T00:00:00.000Z');
    expect(json['device']['appearance.v1'], {'texture': 'stone'});
    expect(json['device']['app_language'], 'it');
  });

  test('senza accesso: account e profilo vuoti', () {
    final json = jsonDecode(buildDataExport(
      now: DateTime.utc(2026, 12, 3),
      appVersion: '0.33.0',
      device: const {},
    )) as Map<String, dynamic>;
    expect(json['account'], isNull);
    expect(json['profile'], isNull);
    expect(json['characters'], isEmpty);
  });

  test('F5.2: i personaggi entrano nel file, con le date leggibili', () {
    final json = jsonDecode(buildDataExport(
      now: DateTime.utc(2026, 12, 22),
      appVersion: '0.76.0',
      device: const {},
      characters: [
        {'id': 'pg1', 'base': {'name': 'Lucien'}, 'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 12, 22))},
      ],
    )) as Map<String, dynamic>;
    expect(json['characters'][0]['base']['name'], 'Lucien');
    expect(json['characters'][0]['updatedAt'], '2026-12-22T00:00:00.000Z');
  });
}
