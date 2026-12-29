// NOMI CHE SI TOCCANO e MISURE nei testi (29/12/2026, Parte 7).
// - confronto: parole intere, nome più lungo prima, forme delle condizioni, uno per paragrafo,
//   mai verso la voce stessa;
// - scheda vera: Blocca persone → "paralizzato" apre Paralizzato; niente collegamenti nel grassetto;
// - una voce che chi guarda non vede resta testo normale;
// - con Torre > Lingua su piedi, "1,5 metri" diventa "5 piedi" (il testo salvato non cambia).
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/text_links.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_view.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/format/atlas_formats.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/regional_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

CompendiumData _data() {
  final m = jsonDecode(File('assets/compendium/manifest.json').readAsStringSync())['packs'] as Map;
  return CompendiumData([
    for (final v in m.values)
      CompendiumPack.fromJson(jsonDecode(File('assets/compendium/${(v as Map)['file']}').readAsStringSync()) as Map<String, Object?>),
  ]);
}

/// Pezzi di testo con un collegamento (TextSpan con recognizer) nella schermata.
List<TextSpan> _links(WidgetTester t) => [
      for (final r in t.widgetList<RichText>(find.byType(RichText)))
        ...() {
          final out = <TextSpan>[];
          r.text.visitChildren((s) {
            if (s is TextSpan && s.recognizer != null) out.add(s);
            return true;
          });
          return out;
        }(),
    ];

void main() {
  test('confronto: parole intere, più lungo prima, forme, uno per paragrafo, non sé stessa', () {
    final targets = [
      LinkTarget('CND009', linkForms('Paralizzato', condition: true)),
      LinkTarget('SPL001', ['Palla di fuoco']),
      LinkTarget('SPL002', ['Palla']),
      LinkTarget('SPL003', ['Privo di sensi', ...linkForms('Privo di sensi', condition: true)]),
    ];
    final p = linkify('Resta paralizzata. Palla di fuoco, poi palla; paralizzati. Priva di sensi; ipalla.', targets);
    expect([for (final x in p) if (x.id != null) '${x.id}:${x.text}'],
        ['CND009:paralizzata', 'SPL001:Palla di fuoco', 'SPL002:palla', 'SPL003:Priva di sensi']);
    expect(linkedIds('Palla di fuoco', targets, selfId: 'SPL001'), {'SPL002'});
  });

  final data = _data();
  Future<void> pump(WidgetTester t, String id, {bool feet = false, bool hide = false}) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(412, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final shown = hide ? CompendiumData([for (final p in data.packs) if (p.pack != 'conditions') p]) : data;
    final c = ProviderContainer(overrides: [
      compendiumProvider.overrideWith((ref) async => shown),
      preferencesUidProvider.overrideWithValue('u1'),
      if (feet) initialRegionalProvider.overrideWithValue(const RegionalSettings(lengthUnit: lengthFeet, weightUnit: weightPounds)),
    ]);
    addTearDown(c.dispose);
    await t.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: EntryView(entry: data.byId[id]!))),
      ),
    ));
    await t.pumpAndSettle();
  }

  testWidgets('Blocca persone: "paralizzato" si tocca (apre Paralizzato)', (t) async {
    await pump(t, 'SPL074');
    final links = _links(t);
    expect(links.map((s) => s.text), ['paralizzato']);
    expect(links.single.recognizer, isA<TapGestureRecognizer>());
    expect(links.single.semanticsLabel, contains('paralizzato'));
    expect(data.byId['SPL074']!.links, contains('CND009')); // Paralizzato
  });

  testWidgets('voce che chi guarda non vede: testo normale', (t) async {
    await pump(t, 'SPL074', hide: true);
    expect(_links(t), isEmpty);
  });

  testWidgets('piedi: "1,5 metri" diventa "5 piedi" solo a schermo', (t) async {
    await pump(t, 'CAN002', feet: true);
    expect(find.textContaining('5 piedi', findRichText: true), findsWidgets);
    expect(find.textContaining('1,5 metri', findRichText: true), findsNothing);
    expect(data.byId['CAN002']!.textIn('it'), contains('1,5 metri'));
  });
}
