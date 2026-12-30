// CONTROLLO DEL "100%" (29/12/2026, Parte 9): nessuna voce PUBBLICA può perdere testo italiano,
// dati, icona (scura e chiara, mai la riserva) o collegamenti alle voci che nomina; il file delle
// regole senza schermata è aggiornato; le regole senza inglese si contano a parte; la pagina
// "Cosa manca" mostra i numeri. Se fallisce il primo test: la voce indicata ha perso qualcosa.
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/completeness.dart';
import 'package:atlaslantern_flutter/compendium/domain/entry_icon_ref.dart';
import 'package:atlaslantern_flutter/compendium/domain/rules_usage.dart';
import 'package:atlaslantern_flutter/compendium/presentation/review/missing_page.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/compendium/providers/missing_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/item_icon.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/spell_icon.dart';
import 'package:atlaslantern_flutter/features/auth/providers/guest_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../tool/rules_usage.dart' show rulesUsageJson;
import '../creation/creation_helpers.dart' show loadCompendium;

/// Icona vera: file scuro e chiaro (come iconCheck dell'app, ma sui file).
bool _fileIcon(CompendiumEntry e) {
  final r = entryIconRef(e);
  return switch (r.kind) {
    EntryIconKind.damage => true,
    EntryIconKind.spell => [false, true].every((l) => File(spellIconAsset(r.id, light: l)).existsSync()),
    EntryIconKind.item => [false, true].every((l) => File(itemIconAsset(r.id, light: l)).existsSync()),
  };
}

void main() {
  late CompendiumData data;
  setUpAll(() async => data = await loadCompendium());

  test('nessuna voce pubblica perde testo, dati, icona o collegamenti', () {
    final all = data.byId.values.where((e) => e.source == EntrySource.srd52).toList();
    expect(all.length, greaterThan(1200));
    final report = checkCompleteness(all, hasIcon: _fileIcon);
    const kept = {Need.text, Need.data, Need.icon, Need.links};
    final lost = [
      for (final c in report.chapters)
        for (final g in c.gaps)
          if (g.missing.intersection(kept).isNotEmpty)
            '${g.entry.id}: ${g.missing.intersection(kept).map((n) => n.name)}',
    ];
    expect(lost, isEmpty);
  });

  // 30/12/2026: scritto l'inglese di REG001–067 dall'SRD 5.2.1 → nessuna regola senza inglese.
  test('regole senza testo inglese contate a parte (0, non bloccano il 100%)', () {
    final report = checkCompleteness(data.byId.values.toList(), hasIcon: _fileIcon);
    expect(report.rulesWithoutEnglish, isEmpty);
    final rules = report.chapters.firstWhere((c) => c.chapter == 'rules');
    expect(rules.gaps.where((g) => g.entry.type == 'rule' && g.missing.contains(Need.text)), isEmpty);
  });

  test('il file delle regole senza schermata è aggiornato (dart run tool/rules_usage.dart)', () {
    expect(File(rulesUsageAsset).readAsStringSync().replaceAll('\r\n', '\n'), rulesUsageJson());
    expect(parseRulesUsage(rulesUsageJson()).length, greaterThanOrEqualTo(118));
  });

  for (final (size, text) in [(const Size(412, 2000), 1.0), (const Size(320, 2000), 2.0)]) {
    testWidgets('pagina Cosa manca: totale, capitoli e regole (${size.width.round()} px, testo x$text)', (t) async {
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            isGuestProvider.overrideWithValue(false),
            compendiumProvider.overrideWith((ref) async => data),
            assetListProvider.overrideWith((ref) async => const {}),
            rulesUsageProvider.overrideWith((ref) async => const {'REG001': true, 'REG072': false}),
          ],
          child: MaterialApp(
            theme: buildAppTheme(),
            locale: const Locale('it'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)),
              child: child!,
            ),
            home: const MissingPage(),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byKey(const Key('missing-total')), findsOneWidget);
      expect(find.byKey(const Key('missing-spells')), findsOneWidget);
      await t.scrollUntilVisible(find.byKey(const Key('missing-rules-unused')), 300);
      expect(find.textContaining('1 su 2'), findsOneWidget);
      await t.scrollUntilVisible(find.byKey(const Key('missing-rules-english')), 300);
      expect(find.textContaining('0:'), findsOneWidget);
      expect(find.byKey(const Key('missing-later')), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
