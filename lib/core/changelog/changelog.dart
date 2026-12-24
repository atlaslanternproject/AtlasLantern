// Novità dell'app per versione, lette dall'unico file assets/changelog/changelog.json
// (IT/EN, la più recente in alto), come in AmaterasuTrip.
// Servono all'elenco in Impostazioni > Informazioni e al pannello "Cosa c'è di nuovo".
// A ogni sotto-passo si aggiunge una voce (controllato da test/changelog_test.dart).
// "lucien" (24/12/2026): la versione merita il fumetto di Lucien? Se manca: sì per le versioni
// con funzioni nuove (CORREZIONE 0, es. 0.89.0), no per correzioni e ritocchi (0.89.1).
// false scritto a mano = contenuto non ancora visibile a chi usa l'app (es. voci da approvare).
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChangelogEntry {
  const ChangelogEntry({
    required this.version,
    required this.date,
    required this.lines,
    this.lucien = true,
  });

  final String version;
  final String date;

  /// Righe per lingua: {'it': [...], 'en': [...]}.
  final Map<String, List<String>> lines;

  /// true = le Novità di questa versione le presenta Lucien nel fumetto.
  final bool lucien;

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
      lucien: v['lucien'] as bool? ?? isFeatureVersion(v['version'] as String),
    );
  }).toList();
}

/// Versione con funzioni nuove (regola delle versioni: CORREZIONE a 0).
bool isFeatureVersion(String version) => version.split('.').length == 3 && version.split('.')[2] == '0';

const String changelogAsset = 'assets/changelog/changelog.json';

final changelogProvider = FutureProvider<List<ChangelogEntry>>((ref) async {
  return parseChangelog(await rootBundle.loadString(changelogAsset));
});
