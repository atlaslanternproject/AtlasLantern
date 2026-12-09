// Elenco di una categoria e carta aperta (Q11-3): carte e elenco, apertura a schermo
// intero, ‹ › e scorrimento tra le voci, Preferito, voci aperte negli "aperti di recente",
// e l'ingresso con i numeri delle categorie ("in arrivo" dove non ci sono dati).
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_category.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/category_page.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/compendium_home_page.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/entry_card.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/entry_row.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_choices_providers.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'browse_test.dart' show all;

Future<ProviderContainer> _pump(
  WidgetTester t,
  Widget page, {
  double text = 1,
}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = const Size(412, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        compendiumProvider.overrideWith(
          (ref) async => CompendiumData([
            CompendiumPack(
              pack: 'spells',
              source: EntrySource.srd52,
              version: 1,
              entries: all,
            ),
          ]),
        ),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(text)),
          child: child!,
        ),
        home: page,
      ),
    ),
  );
  await t.pumpAndSettle();
  return ProviderScope.containerOf(t.element(find.byWidget(page)));
}

void main() {
  testWidgets(
    'carte ed elenco; carta aperta con ‹ ›, scorrimento e Preferito',
    (t) async {
      final c = await _pump(
        t,
        const CategoryPage(category: CompendiumCategory.spells),
      );
      expect(find.byType(EntryCard), findsNWidgets(5));
      await t.tap(find.byKey(const Key('compendium-view')));
      await t.pumpAndSettle();
      expect(find.byType(EntryRow), findsNWidgets(5));
      await t.tap(
        find.byType(EntryRow).first,
      ); // ordine per livello: il trucchetto
      await t.pumpAndSettle();
      expect(find.text('Chiudi · 1 di 5'), findsOneWidget);
      await t.tap(find.byKey(const Key('viewer-next')));
      await t.pumpAndSettle();
      expect(find.text('Chiudi · 2 di 5'), findsOneWidget);
      await t.drag(find.byType(PageView), const Offset(-300, 0));
      await t.pumpAndSettle();
      expect(find.text('Chiudi · 3 di 5'), findsOneWidget);
      await t.tap(find.byKey(const Key('viewer-prev')));
      await t.pumpAndSettle();
      expect(find.text('Chiudi · 2 di 5'), findsOneWidget);
      await t.tap(find.byKey(const Key('viewer-favorite')));
      await t.pumpAndSettle();
      expect(c.read(compendiumChoicesProvider).favorites, {
        'SPL001',
      }); // 2ª per livello: Allarme
      await t.tap(find.byKey(const Key('viewer-close')));
      await t.pumpAndSettle();
      expect(find.text('Chiudi · 2 di 5'), findsNothing);
      expect(c.read(compendiumHistoryProvider).recent.take(3), [
        'SPL001',
        'SPL055',
        'CAN006',
      ]);
      // Le scelte restano salvate: elenco e preferito.
      expect(c.read(compendiumChoicesProvider).grid, isFalse);
    },
  );

  testWidgets(
    'testo al 200%: carte della misura predefinita, niente trabocchi (prove del 09/12/2026)',
    (t) async {
      await _pump(
        t,
        const CategoryPage(category: CompendiumCategory.spells),
        text: 2,
      );
      await t.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await t.pumpAndSettle();
      final sizes = t.widgetList(find.byType(EntryCard)).map((w) => t.getSize(find.byWidget(w))).toSet();
      expect(sizes.length, 1); // tutte uguali
      expect(sizes.single.width, lessThanOrEqualTo(entryCardExtent));
      expect(sizes.single.height, entryCardHeight);
    },
  );

  testWidgets(
    'ingresso: numeri dai pacchetti, "In arrivo" dove non ci sono voci, ricerca',
    (t) async {
      await _pump(t, const CompendiumHomePage());
      expect(find.text('Incantesimi'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(
        find.text('In arrivo'),
        findsNWidgets(CompendiumCategory.values.length - 1),
      );
      await t.enterText(find.byType(TextField), 'fireball');
      await t.pumpAndSettle();
      expect(find.text('Palla di fuoco'), findsOneWidget);
    },
  );
}
