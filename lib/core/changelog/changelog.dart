// Novità dell'app per versione, lette dall'unico file assets/changelog/changelog.json
// (IT/EN, la più recente in alto), come in AmaterasuTrip.
// Servono all'elenco in Impostazioni > Informazioni e al pannello "Cosa c'è di nuovo".
// A ogni sotto-passo si aggiunge una voce (controllato da test/changelog_test.dart).
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChangelogEntry {
  const ChangelogEntry({
    required this.version,
    required this.date,
    required this.lines,
  });

  final String version;
  final String date;

  /// Righe per lingua: {'it': [...], 'en': [...]}.
  final Map<String, List<String>> lines;

  /// Righe nella lingua [languageCode]; se manca, in inglese.
  List<String> linesFor(String languageCode) =>
      lines[languageCode] ?? lines['en'] ?? const [];
}

/// Legge il JSON delle Novità (separato dal caricamento per poterlo testare).
List<ChangelogEntry> parseChangelog(String json) {
  final data = jsonDecode(json) as Map<String, dynamic>;
  return (data['versions'] as List).cast<Map<String, dynamic>>().map((v) {
    return ChangelogEntry(
      version: v['version'] as String,
      date: v['date'] as String,
      lines: {
        for (final lang in ['it', 'en'])
          if (v[lang] is List) lang: (v[lang] as List).cast<String>(),
      },
    );
  }).toList();
}

const String changelogAsset = 'assets/changelog/changelog.json';

final changelogProvider = FutureProvider<List<ChangelogEntry>>((ref) async {
  return parseChangelog(await rootBundle.loadString(changelogAsset));
});
