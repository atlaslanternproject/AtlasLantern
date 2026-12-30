// CREAZIONE — aspetto come nei disegni (30/12/2026): panorama nei temi e negli stili, tendina da
// fare aperta e segnalata sul telefono, strade due per due e lingue in tre colonne sul computer,
// ogni mossa dei Pronti con la sua riga, una sola caratteristica in oro per il Guerriero.
import 'dart:convert';
import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_options.dart';
import 'package:atlaslantern_flutter/features/creation/presentation/creation_panorama.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'creation_helpers.dart';

const _pc = Size(1440, 1000);

Map<String, Object> _draft(Map<String, Object?> d) => {creationDraftKey: jsonEncode(d)};

void main() {
  late CompendiumData data;
  setUpAll(() async => data = await loadCompendium());

  for (final (style, light) in [(null, false), (null, true), ('warlock', false), ('warlock', true)]) {
    testWidgets('panorama: ${style ?? 'base'} ${light ? 'chiaro' : 'scuro'}, 88 sul telefono e 190 sul computer', (t) async {
      final prefs = _draft({'classId': 'CLS007', 'speciesId': 'SPE009'});
      await pumpCreation(t, data, prefs: prefs, light: light, style: style);
      expect(t.getSize(find.byType(CreationPanorama)).height, 88);
      await tapKey(t, 'creation-step-3');
      expect(find.byType(CreationPanorama), findsNothing, reason: 'sul telefono solo Classe e Riepilogo');
      await pumpCreation(t, data, prefs: prefs, light: light, style: style, size: _pc);
      expect(t.getSize(find.byType(CreationPanorama)).height, 190);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('telefono: scelta da fare aperta; fatta e riaperta la pagina, chiusa', (t) async {
    await pumpCreation(t, data, prefs: _draft({'classId': 'CLS007'}));
    expect(find.byKey(const Key('creation-skill-ABL003')), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await pumpCreation(t, data, prefs: _draft({'classId': 'CLS007', 'classSkills': ['ABL003', 'ABL010']}));
    expect(find.byKey(const Key('creation-skill-ABL003')), findsNothing, reason: 'scelta già fatta: riga chiusa');
    expect(find.byKey(const Key('creation-detail-CLS007')), findsOneWidget);
    expect(find.text('2 di 2'), findsOneWidget);
  });

  testWidgets('computer: strade due per due; lingue in tre colonne con il riquadro a destra', (t) async {
    await pumpCreation(t, data, start: AppRoutes.creation, size: _pc);
    Offset at(String k) => t.getTopLeft(find.byKey(Key(k)));
    expect(at('creation-method-guided').dy, at('creation-method-quick').dy);
    expect(at('creation-method-random').dy, at('creation-method-ready').dy);
    expect(at('creation-method-random').dx, at('creation-method-guided').dx);
    await pumpCreation(t, data, prefs: _draft({'step': 3}), size: _pc);
    final chips = [for (final e in find.byWidgetPredicate((w) => w.key is ValueKey<String> && RegExp(r'^creation-language-LNG').hasMatch((w.key! as ValueKey<String>).value)).evaluate()) t.getTopLeft(find.byWidget(e.widget)).dx];
    expect(chips.toSet().length, 3);
    expect(at('creation-language-roll').dx, greaterThan(chips.reduce((a, b) => a > b ? a : b)));
  });

  test('ogni classe, background e specie SRD ha la presentazione in italiano e in inglese', () {
    for (final e in data.byId.values.where((e) => RegExp(r'^(CLS|BCK|SPC)').hasMatch(e.id))) {
      expect(e.introIn('it'), isNotNull, reason: e.id);
      expect(e.introIn('en'), isNotNull, reason: e.id);
    }
  });

  testWidgets('la presentazione sta nel riquadro della scelta', (t) async {
    await pumpCreation(t, data, prefs: _draft({'classId': 'CLS007'}));
    expect(find.text(data.byId['CLS007']!.introIn('it')!), findsOneWidget);
  });

  test('Guerriero: in oro solo la più alta; classi con due primarie obbligatorie: tutte e due', () {
    final fighter = data.byId['CLS005']!;
    expect(classPrimary(fighter).length, 2);
    final a = classPrimary(fighter);
    expect(playedPrimary(fighter, {a[0]: 17, a[1]: 13}), [a[0]]);
    expect(playedPrimary(fighter, {a[0]: 13, a[1]: 17}), [a[1]]);
    expect(playedPrimary(data.byId['CLS009']!, const {}).length, 2);
  });

  for (final lang in ['it', 'en']) {
    test('righe delle mosse ($lang): 17 mosse senza numeri hanno la loro spiegazione', () async {
      final l10n = await AppLocalizations.delegate.load(Locale(lang));
      const ids = ['001_1', '001_3', '002_1', '003_1', '005_2', '005_3', '006_2', '006_3', '007_1', '008_2', '008_3', '009_2', '009_3', '010_1', '011_1', '012_1', '012_2'];
      for (final id in ids) {
        expect(l10n.creationReadyMoveNote('CLS$id'), isNotEmpty, reason: id);
      }
    });
  }
}
