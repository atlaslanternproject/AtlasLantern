// Traduzioni non ufficiali (22/12/2026, decisione del proprietario): Furtività (ABL005) e
// Sopravvivenza (ABL017) mancano nell'SRD 5.2.1 italiano; il loro testo italiano è nostro
// e la carta aperta lo dice. Nessuna voce SRD resta senza testo italiano.
// Se fallisce: tool/compendium/source/rules.json (data.unofficialText) o entry_view.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_view.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations_en.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations_it.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<CompendiumEntry> _entries(String file) => CompendiumPack.fromJson(
      jsonDecode(File('assets/compendium/$file').readAsStringSync()) as Map<String, Object?>,
    ).entries;

Future<void> _show(WidgetTester t, CompendiumEntry e, String lang) async {
  SharedPreferences.setMockInitialValues({});
  await t.pumpWidget(ProviderScope(
    child: MaterialApp(
      theme: buildAppTheme(),
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: EntryView(entry: e))),
    ),
  ));
  await t.pumpAndSettle();
}

void main() {
  final rules = _entries('rules_srd.json');
  final stealth = rules.firstWhere((e) => e.id == 'ABL005');

  test('tutte le voci SRD hanno il testo italiano', () {
    for (final f in ['rules_srd.json', 'objects_srd.json', 'spells_srd.json', 'conditions_srd.json']) {
      for (final e in _entries(f)) {
        expect(e.textIn('it'), isNotNull, reason: e.id);
      }
    }
  });

  test('solo Furtività e Sopravvivenza sono segnate come traduzione non ufficiale', () {
    final marked = [for (final e in rules) if (e.data['unofficialText'] != null) e.id];
    expect(marked, ['ABL005', 'ABL017']);
  });

  testWidgets('in italiano la carta dice "traduzione non ufficiale"', (t) async {
    await _show(t, stealth, 'it');
    expect(find.textContaining('Passare inosservati', findRichText: true), findsOneWidget);
    expect(find.text(AppLocalizationsIt().compUnofficialText), findsOneWidget);
  });

  testWidgets('in inglese testo SRD, nessuna dicitura', (t) async {
    await _show(t, stealth, 'en');
    expect(find.text(AppLocalizationsEn().compUnofficialText), findsNothing);
  });
}
