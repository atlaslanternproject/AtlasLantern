// Aiuto comune ai test delle fondamenta (F1, 09/12/2026): legge le voci di un tipo dal
// pacchetto vero (assets/compendium/rules_srd.json o conditions_srd.json).
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

List<CompendiumEntry> packEntries(String file, String type) =>
    CompendiumPack.fromJson(jsonDecode(File('assets/compendium/$file').readAsStringSync()) as Map<String, Object?>)
        .entries
        .where((e) => e.type == type)
        .toList();

/// Testi dell'app in una lingua (per confrontare i nomi nelle traduzioni con i dati).
Future<AppLocalizations> l10nFor(String lang) => AppLocalizations.delegate.load(Locale(lang));

/// ID di un pacchetto vero (vuoto se il pacchetto non c'è ancora).
Set<String> packIds(String file) {
  final f = File('assets/compendium/$file');
  if (!f.existsSync()) return const {};
  return {
    for (final e in CompendiumPack.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, Object?>).entries) e.id,
  };
}
