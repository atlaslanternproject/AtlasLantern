// Biblioteca, comandi nell'intestazione (22/12/2026): Cerca (campo al posto del titolo, "x"
// per chiudere, solo nella sottopagina, nome IT/EN senza maiuscole e accenti, insieme a filtri
// e ordinamento), Filtri con il numerino e la riga dei filtri attivi, "nessun risultato" di
// Lucien, nomi per il lettore di schermo, "Ordina: …" scritto sul computer, menu ⋮.
// Se fallisce: category_page.dart, category_header_actions.dart o compendium_browse.dart.
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_browse.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_category.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_choices.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/entry_filters.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/category_header_actions.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/category_page.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/entry_card.dart';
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
  WidgetTester t, {
  Size size = const Size(412, 900),
  CompendiumCategory category = CompendiumCategory.spells,
}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final page = CategoryPage(category: category);
  await t.pumpWidget(ProviderScope(
    overrides: [
      compendiumProvider.overrideWith(
        (ref) async => CompendiumData([CompendiumPack(pack: 'spells', source: EntrySource.srd52, version: 1, entries: all)]),
      ),
    ],
    child: MaterialApp(
      theme: buildAppTheme(),
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: page,
    ),
  ));
  await t.pumpAndSettle();
  return ProviderScope.containerOf(t.element(find.byType(CategoryPage)));
}

List<String> _names(WidgetTester t) =>
    [for (final c in t.widgetList<EntryCard>(find.byType(EntryCard))) c.entry.name['it']!];

void main() {
  group('ricerca nella sottopagina (solo Dart)', () {
    const choices = CompendiumChoices();
    const history = CompendiumHistory();
    List<String> found(String q, {EntryFilters f = const EntryFilters()}) => [
          for (final e in browseEntries(all, CompendiumCategory.spells, choices.copyWith(filters: f), history,
              lang: 'it', query: q))
            e.id,
        ];

    test('nome italiano o inglese, senza maiuscole e accenti', () {
      expect(found('PALLA'), ['SPL162']);
      expect(found('fireball'), ['SPL162']);
      expect(found('deflagrazióne'), ['CAN006']); // accento in più: trovato lo stesso
      expect(found(''), hasLength(all.length));
    });

    test('insieme ai filtri', () {
      expect(found('l', f: const EntryFilters(school: 'abjuration')).toSet(), {'SPL055', 'SPL001'});
      expect(found('palla', f: const EntryFilters(school: 'abjuration')), isEmpty);
    });
  });

  test('menu ⋮ solo se il titolo non ci sta; "Ordina: …" scritto solo fuori dal telefono', () {
    ({bool compact, bool sortLabel}) l(double w, double screen, double title) => categoryHeaderLayout(
          width: w, screenWidth: screen, titleWidth: title, sortLabelWidth: 150, searching: false);
    expect(l(358, 390, 100).compact, isFalse); // titolo corto: 4 icone
    expect(l(358, 390, 185).compact, isTrue); // "Incantesimi": menu ⋮
    expect(l(358, 390, 100).sortLabel, isFalse); // telefono: solo icone
    expect(l(840, 1400, 185), (compact: false, sortLabel: true)); // computer
  });

  testWidgets('lente: campo al posto del titolo, cerca mentre scrivo, "x" chiude', (t) async {
    await _pump(t);
    expect(find.text('Incantesimi'), findsOneWidget);
    await t.tap(find.byKey(const Key('compendium-search')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('category-search-field')), findsOneWidget);
    expect(find.text('Incantesimi'), findsNothing); // il campo ha preso il posto del titolo
    await t.enterText(find.byType(TextField), 'scu');
    await t.pumpAndSettle();
    expect(_names(t), ['Scudo']);
    await t.enterText(find.byType(TextField), 'zzzz');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('search-empty')), findsOneWidget); // Lucien, il messaggio di sempre
    await t.tap(find.byKey(const Key('search-close')));
    await t.pumpAndSettle();
    expect(find.text('Incantesimi'), findsOneWidget);
    expect(find.byType(EntryCard), findsNWidgets(all.length));
  });

  testWidgets('filtri: numerino, riga dei filtri attivi e "Togli i filtri"', (t) async {
    final c = await _pump(t);
    expect(find.byKey(const Key('active-filters')), findsNothing);
    final n = c.read(compendiumChoicesProvider.notifier);
    n.update(c.read(compendiumChoicesProvider).copyWith(filters: const EntryFilters(school: 'abjuration', level: 1)));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('compendium-filters')), matching: find.text('2')), findsOneWidget);
    expect(find.byKey(const Key('active-filters')), findsOneWidget);
    await t.tap(find.byKey(const Key('filter-clear')));
    await t.pumpAndSettle();
    expect(c.read(compendiumChoicesProvider).filters.active, 0);
    expect(find.byKey(const Key('active-filters')), findsNothing);
  });

  testWidgets('pop-up Filtri: la scelta vale subito', (t) async {
    final c = await _pump(t);
    await t.tap(find.byKey(const Key('compendium-filters')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('filter-level')).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Livello 1').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Fatto').last);
    await t.pumpAndSettle();
    expect(c.read(compendiumChoicesProvider).filters.level, 1);
    expect(_names(t).toSet(), {'Scudo', 'Allarme'});
  });

  testWidgets('lettore di schermo: ogni comando ha un nome', (t) async {
    final h = t.ensureSemantics();
    await _pump(t); // telefono: Ordina e vista nel menu ⋮
    expect(find.byTooltip('Cerca in Incantesimi'), findsOneWidget);
    expect(find.byTooltip('Filtri'), findsOneWidget);
    expect(find.bySemanticsLabel('Altre azioni: ordina e vista'), findsOneWidget);
    // Sul computer: carte/elenco con il suo nome, Ordina con la scritta.
    await _pump(t, size: const Size(1400, 900), category: CompendiumCategory.rules);
    expect(find.byTooltip('Passa all\'elenco'), findsOneWidget);
    expect(find.textContaining('Ordina: '), findsOneWidget);
    h.dispose();
  });

  testWidgets('computer: "Ordina: …" scritto, quattro comandi da 48 px', (t) async {
    // Regole: titolo corto (nei test le lettere sono blocchi larghi, "Incantesimi" non lascerebbe spazio).
    await _pump(t, size: const Size(1400, 900), category: CompendiumCategory.rules);
    expect(find.byKey(const Key('compendium-more')), findsNothing);
    expect(find.textContaining('Ordina: '), findsOneWidget);
    for (final k in ['compendium-search', 'compendium-filters', 'compendium-sort', 'compendium-view']) {
      expect(t.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(48), reason: k);
    }
  });
}
