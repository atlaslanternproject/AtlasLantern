// Segno "Fuori dall'SRD" (30/12/2026): c'è sulle voci con fonte privata (carta, riga, ricerca,
// voce aperta) e nella frase per i lettori di schermo; manca sulle voci SRD (e quindi per gli
// ospiti, che vedono solo quelle). 320 px e testo al 200%. Voci finte, niente file.
// Se fallisce: core/widgets/feedback/atlas_new_badge.dart, browse/entry_labels.dart.
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_view.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:atlaslantern_flutter/compendium/domain/global_search.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/entry_card.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/entry_row.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/search/presentation/search_result_card.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

CompendiumEntry _spell(String id, EntrySource source) => CompendiumEntry(
      id: id, slug: 'spell.$id', type: 'spell', source: source, status: EntryStatus.approvata, version: 1,
      name: {'it': 'Incantesimo di prova dal nome lungo', 'en': 'Test'}, text: const {}, links: const [],
      data: const {'level': 3, 'school': 'evocation', 'components': ['v', 's', 'm']},
    );

Widget _app(Widget child, {required bool light}) => MaterialApp(
      theme: buildAppTheme(light: light),
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)), child: c!),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  late AppLocalizations l;
  setUpAll(() async => l = await AppLocalizations.delegate.load(const Locale('it')));
  final badge = find.byKey(const Key('outside-srd-badge'));

  for (final light in [false, true]) {
    for (final source in [EntrySource.privato, EntrySource.srd52]) {
      final private = source == EntrySource.privato;
      testWidgets('${private ? 'privata' : 'SRD'}, tema ${light ? 'chiaro' : 'scuro'}, 320 px, testo 200%', (t) async {
        t.view.physicalSize = const Size(320, 1600);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final e = _spell('SPL900', source);
        await t.pumpWidget(_app(Column(children: [
          SizedBox(
            width: entryCardExtent,
            height: entryCardHeight,
            child: EntryCard(entry: e, favorite: true, isNew: true, onTap: () {}),
          ),
          EntryRow(entry: e, favorite: true, isNew: true, onTap: () {}),
          SearchResultCard(group: SearchGroup.library, results: [SearchResult(e)], onOpen: (_) {}),
        ]), light: light));
        await t.pump();
        expect(t.takeException(), isNull, reason: 'niente testo che esce');
        expect(badge, private ? findsNWidgets(3) : findsNothing);
        if (private) expect(find.text(l.compOutsideSrd), findsNWidgets(3));
            // La frase per i lettori di schermo lo dice (carta, riga e risultato della ricerca).
        final spoken = find.bySemanticsLabel(RegExp(l.compOutsideSrd));
        expect(spoken, private ? findsAtLeastNWidgets(2) : findsNothing);
      });
    }
  }

  for (final source in [EntrySource.privato, EntrySource.srd52]) {
    testWidgets('voce aperta ${source.name}: segno solo se privata, 320 px, testo 200%', (t) async {
      t.view.physicalSize = const Size(320, 1600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final pack = CompendiumPack.fromJson({
        'pack': 'rules', 'source': source.name, 'version': 1,
        'entries': [
          {'id': 'REG900', 'slug': 'rule.prova', 'type': 'rule', 'source': source.name, 'status': 'approvata', 'version': 1,
           'name': {'it': 'Regola di prova', 'en': 'Test rule'}, 'text': {'it': 'Testo di prova.', 'en': 'Test text.'}},
        ],
      });
      final data = CompendiumData([pack]);
      await t.pumpWidget(ProviderScope(
        overrides: [compendiumProvider.overrideWith((ref) async => data), preferencesUidProvider.overrideWithValue(null)],
        child: _app(EntryView(entry: data.byId['REG900']!), light: false),
      ));
      await t.pump();
      expect(t.takeException(), isNull);
      expect(badge, source == EntrySource.privato ? findsOneWidget : findsNothing);
    });
  }
}
