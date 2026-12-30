// Riquadri di CA, PF e Velocità (30/12/2026): nessuna parola spezzata e al massimo due righe nella
// fila, a 320, 360 e 390 px, testo al 100% e al 200%, IT e EN, con voci finte lunghe e con tutte le
// creature pubbliche. L'etichetta "Fuori dall'SRD" si legge intera nelle carte a tre colonne.
// Se fallisce: core/widgets/cards/atlas_stat_tiles.dart, browse/entry_card.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/monster.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/entry_card.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/cards/atlas_card.dart';
import 'package:atlaslantern_flutter/core/widgets/cards/atlas_stat_tiles.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _long = [
  ('13 più il modificatore di Saggezza', '5 + cinque volte il livello del personaggio', '9 m, nuotare 9 m, volare 18 m (fluttuare)'),
  ('13 plus your Wisdom modifier', '5 + five times your character level', '30 ft., Swim 30 ft., Fly 60 ft. (hover)'),
  ('12', '7 (2d6)', '9 m, scalare 9 m'),
  ('18', '45', '12 m'),
];

/// Le righe disegnate non cominciano mai a metà di una parola (dopo un trattino si può andare a capo).
void checkWords(WidgetTester t, String why) {
  for (final r in t.renderObjectList<RenderParagraph>(find.descendant(of: find.byType(AtlasStatTiles), matching: find.byType(RichText)))) {
    final text = r.text.toPlainText();
    for (final m in RegExp(r'[^\s-]+-?').allMatches(text)) {
      final boxes = r.getBoxesForSelection(TextSelection(baseOffset: m.start, extentOffset: m.end));
      expect(boxes.map((b) => b.top.round()).toSet().length, 1, reason: '$why: "${m[0]}" spezzata in "$text"');
    }
  }
}

Future<void> _pump(WidgetTester t, Widget child, {required double width, required double scale, String lang = 'it'}) async {
  t.view.physicalSize = Size(width, 1600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: buildAppTheme(),
    locale: Locale(lang),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    home: Scaffold(body: SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(16), child: child))),
  ));
}

/// Caratteri veri dell'app: quello finto dei test è molto più largo e le misure non varrebbero.
Future<void> _loadFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final f in jsonDecode(await rootBundle.loadString('FontManifest.json')) as List) {
    final loader = FontLoader('${(f as Map)['family']}');
    for (final x in f['fonts'] as List) {
      loader.addFont(rootBundle.load('${(x as Map)['asset']}'));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);
  final monsters = [
    for (final e in (jsonDecode(File('assets/compendium/monsters_srd.json').readAsStringSync()) as Map)['entries'] as List)
      CompendiumEntry.fromJson(e as Map<String, Object?>),
  ];

  for (final width in [320.0, 360.0, 390.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('${width.toInt()} px, testo ${(scale * 100).toInt()}%: nessuna parola spezzata, valori lunghi a tutta larghezza', (t) async {
        for (final lang in ['it', 'en']) {
          final values = {
            ..._long,
            for (final e in monsters)
              ('${e.data['ca']}', e.data['dadiVita'] == null ? '${e.data['pf']}' : '${e.data['pf']} (${e.data['dadiVita']})', '${monsterField(e, 'velocita', lang)}'),
          };
          for (final (ac, hp, speed) in values) {
            await _pump(t, AtlasStatTiles(tiles: [(value: ac, label: 'CA'), (value: hp, label: 'PF'), (value: speed, label: lang == 'it' ? 'Velocità' : 'Speed')]),
                width: width, scale: scale, lang: lang);
            expect(t.takeException(), isNull);
            checkWords(t, '$width $scale');
          }
        }
        // Valori corti: tre in fila, alti uguali.
        await _pump(t, const AtlasStatTiles(tiles: [(value: '18', label: 'CA'), (value: '45', label: 'PF'), (value: '9 m', label: 'Vel.')]), width: width, scale: scale);
        final sizes = [for (final e in find.byType(AtlasCard).evaluate()) e.size!];
        expect(sizes.map((s) => s.height).toSet().length, 1);
        expect(sizes.first.width, lessThan(width / 2.5));
      });

      testWidgets('${width.toInt()} px, testo ${(scale * 100).toInt()}%: "Fuori dall\'SRD" intera nella carta, icona visibile', (t) async {
        final cell = width - 32;
        final columns = (cell / (entryCardExtent + 8)).ceil();
        for (final (lang, parts) in [('it', ['v', 's', 'm']), ('en', ['v', 's', 'm']), ('it', <String>[])]) {
          final e = CompendiumEntry(
            id: 'SPL900', slug: 'spell.prova', type: 'spell', source: EntrySource.privato, status: EntryStatus.approvata, version: 1,
            name: const {'it': 'Incantesimo di prova dal nome lungo', 'en': 'Test spell with a long name'}, text: const {}, links: const [],
            data: {'level': 3, 'school': 'evocation', 'components': parts},
          );
          await _pump(t, SizedBox(width: (cell - 8 * (columns - 1)) / columns, height: entryCardHeight, child: EntryCard(entry: e, favorite: true, isNew: true, onTap: () {})),
              width: width, scale: scale, lang: lang);
          expect(t.takeException(), isNull);
          final badge = find.byKey(const Key('outside-srd-badge'));
          final text = t.renderObject<RenderParagraph>(find.descendant(of: badge, matching: find.byType(RichText)));
          expect(text.didExceedMaxLines, isFalse, reason: 'etichetta tagliata');
          expect(t.getRect(badge).bottom, lessThanOrEqualTo(t.getRect(find.byType(EntryCard)).bottom));
        }
      });
    }
  }
}
