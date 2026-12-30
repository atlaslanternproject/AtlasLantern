// "Tira dalla carta" (24/12/2026), regole del proprietario:
// - i 339 incantesimi restano approvati e visibili (anche agli ospiti), i dati di tiro
//   non sono voci della Biblioteca;
// - finché i dati non sono approvati i pulsanti si vedono SOLO in modalità sviluppatore;
//   approvati, li vedono tutti (ospiti compresi);
// - modificatore scritto a mano (avviso se manca), critico solo con tiro per colpire,
//   risultato spiegato e "non si applica a nessuno"; 320 px, tema scuro e chiaro.
// - 28/12/2026: i pulsanti seguono Torre > Gameplay; su Manuale si scrive il totale dei dadi veri.
// Se fallisce: providers/spell_action_providers.dart, presentation/spell/.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_view.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/dice/dice_mode.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/features/settings/provider/dev_mode_provider.dart';
import 'package:atlaslantern_flutter/features/settings/provider/settings_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:atlaslantern_flutter/rules/incantesimi/spell_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pacchetti veri (dal 24/12/2026 i dati di tiro sono approvati); con [draftActions] i dati
/// di tiro tornano bozze, per provare la regola "prima dell'approvazione solo sviluppatore".
CompendiumData _data({bool draftActions = false}) {
  final m = jsonDecode(File('assets/compendium/manifest.json').readAsStringSync())['packs'] as Map;
  return CompendiumData([
    for (final v in m.values)
      () {
        final p = CompendiumPack.fromJson(
            jsonDecode(File('assets/compendium/${(v as Map)['file']}').readAsStringSync()) as Map<String, Object?>);
        if (!draftActions || p.pack != 'spell_actions') return p;
        return CompendiumPack(pack: p.pack, source: p.source, version: p.version, attribution: p.attribution,
            entries: [for (final e in p.entries) e.copyWith(status: EntryStatus.bozza)]);
      }(),
  ]);
}

Future<ProviderContainer> _pump(WidgetTester t, String spellId,
    {String? uid = 'u1', bool dev = false, bool draft = false, bool light = false, double width = 412, DiceMode mode = DiceMode.automatic}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = Size(width, 1400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final data = _data(draftActions: draft);
  final c = ProviderContainer(overrides: [
    compendiumProvider.overrideWith((ref) async => data),
    preferencesUidProvider.overrideWithValue(uid),
  ]);
  addTearDown(c.dispose);
  if (dev) c.read(devModeProvider.notifier).enable();
  await c.read(settingsControllerProvider.notifier).setDiceMode(mode);
  await t.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildAppTheme(light: light),
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: EntryView(entry: data.byId[spellId]!))),
    ),
  ));
  await t.pumpAndSettle();
  return c;
}

final _damage = find.byKey(const Key('spell-roll-damage'));

void main() {
  late AppLocalizations l;
  setUpAll(() async => l = await AppLocalizations.delegate.load(const Locale('it')));

  test('Biblioteca: 339 incantesimi approvati anche per gli ospiti, nessun dato di tiro fra le voci', () async {
    final c = ProviderContainer(overrides: [
      compendiumProvider.overrideWith((ref) async => _data()),
      preferencesUidProvider.overrideWithValue(null),
    ]);
    addTearDown(c.dispose);
    await c.read(compendiumProvider.future);
    final visible = c.read(visibleCompendiumProvider).value!;
    expect(visible.where((e) => e.type == 'spell').length, 339);
    expect(visible.where((e) => e.type == spellActionType), isEmpty);
  });

  testWidgets('dati da approvare: niente pulsanti per ospiti e utenti, sì in modalità sviluppatore', (t) async {
    await _pump(t, 'SPL162', uid: null, draft: true);
    expect(_damage, findsNothing);
    await _pump(t, 'SPL162', draft: true);
    expect(_damage, findsNothing);
    await _pump(t, 'SPL162', dev: true, draft: true);
    expect(_damage, findsOneWidget);
    expect(find.text(l.spellRollDraft), findsOneWidget);
  });

  testWidgets('dati approvati (24/12/2026): i pulsanti li vedono ospiti e utenti', (t) async {
    await _pump(t, 'SPL162', uid: null);
    expect(_damage, findsOneWidget);
    expect(find.text(l.spellRollDraft), findsNothing);
    await _pump(t, 'SPL017');
    expect(find.byKey(const Key('spell-roll-heal')), findsOneWidget);
  });

  testWidgets('Palla di fuoco: niente critico, risultato con la metà e "non si applica"', (t) async {
    await _pump(t, 'SPL162', dev: true);
    expect(find.byKey(const Key('spell-roll-critical')), findsNothing);
    await t.ensureVisible(_damage);
    await t.tap(_damage);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('spell-roll-result')), findsOneWidget);
    expect(find.textContaining('Fuoco: '), findsOneWidget);
    expect(find.textContaining('metà, per difetto'), findsOneWidget);
    expect(find.text(l.spellRollNotApplied), findsOneWidget);
  });

  // 29/12/2026 (Parte 6): solo tiro salvezza (niente pulsanti), dado da sommare, tipo a scelta.
  testWidgets('Blocca persone: solo il tiro salvezza, nessun pulsante', (t) async {
    await _pump(t, 'SPL074');
    expect(find.byKey(const Key('spell-roll-save-only')), findsOneWidget);
    expect(find.text(l.spellRollNoDice), findsOneWidget);
    expect(_damage, findsNothing);
    expect(find.byKey(const Key('spell-roll-level')), findsNothing);
  });

  testWidgets('Benedizione: Tira il dado dà un 1d4 da sommare', (t) async {
    await _pump(t, 'SPL007');
    final b = find.byKey(const Key('spell-roll-bonus'));
    expect(t.getSize(b).height, greaterThanOrEqualTo(48));
    await t.ensureVisible(b);
    await t.tap(b);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('spell-roll-result')), findsOneWidget);
    expect(find.textContaining(l.spellKindBonus), findsWidgets);
  });

  testWidgets('Globo cromatico: danni del tipo scelto', (t) async {
    await _pump(t, 'SPL025');
    await t.ensureVisible(_damage);
    await t.tap(_damage);
    await t.pumpAndSettle();
    expect(find.textContaining('del tipo scelto'), findsWidgets);
  });

  testWidgets('Cura ferite: senza modificatore avvisa e non tira', (t) async {
    await _pump(t, 'SPL017', dev: true);
    await t.ensureVisible(find.byKey(const Key('spell-roll-heal')));
    await t.tap(find.byKey(const Key('spell-roll-heal')));
    await t.pumpAndSettle();
    expect(find.text(l.spellRollModMissing), findsOneWidget);
    expect(find.byKey(const Key('spell-roll-result')), findsNothing);
    await t.tap(find.text(l.commonUnderstood));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('spell-roll-mod')), '3');
    await t.tap(find.byKey(const Key('spell-roll-heal')));
    await t.pumpAndSettle();
    expect(find.textContaining('+ 3 mod.'), findsOneWidget);
  });

  testWidgets('Raggio rovente: un critico per ogni raggio; Dardo incantato senza critico', (t) async {
    await _pump(t, 'SPL107', dev: true, width: 320);
    expect(find.byKey(const Key('spell-roll-critical')), findsNothing);
    expect(find.byKey(const Key('spell-roll-crit-2')), findsOneWidget);
    expect(t.getSize(find.byKey(const Key('spell-roll-crit-0'))).height, greaterThanOrEqualTo(48));
    await t.ensureVisible(find.byKey(const Key('spell-roll-crit-1')));
    await t.tap(find.byKey(const Key('spell-roll-crit-1')));
    await t.pumpAndSettle();
    await t.ensureVisible(_damage);
    await t.tap(_damage);
    await t.pumpAndSettle();
    expect(find.text('${l.spellRollInstance(2)} · ${l.spellRollCriticalShort}'), findsOneWidget);
    expect(find.byKey(const Key('spell-roll-result')), findsOneWidget);
    expect(t.takeException(), isNull);
    await _pump(t, 'SPL018', dev: true);
    expect(find.byKey(const Key('spell-roll-crit-0')), findsNothing);
    expect(find.byKey(const Key('spell-roll-critical')), findsNothing);
  });

  testWidgets('Sortilegio: critico sui danni aggiunti al colpo; Parola del potere uccidere: quando si tira', (t) async {
    await _pump(t, 'SPL059', dev: true);
    expect(find.byKey(const Key('spell-roll-critical')), findsOneWidget);
    await _pump(t, 'SPL350', dev: true, width: 320);
    expect(find.text(l.spellTrigger('hp_over_100')), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('Manuale (Torre > Gameplay): si scrive il totale di 8d6 e Atlas fa il resto', (t) async {
    await _pump(t, 'SPL162', mode: DiceMode.manual);
    await t.ensureVisible(_damage);
    await t.tap(_damage);
    await t.pumpAndSettle();
    expect(find.text('Scrivi il totale di 8d6'), findsOneWidget);
    await t.enterText(find.byType(TextField).last, '49');
    await t.tap(find.text(l.commonConfirm));
    await t.pumpAndSettle();
    expect(find.text('Il totale di 8d6 va da 8 a 48'), findsOneWidget);
    await t.enterText(find.byType(TextField).last, '30');
    await t.tap(find.text(l.commonConfirm));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('spell-roll-result')), findsOneWidget);
    expect(find.textContaining('30 (8d6, dadi veri)'), findsOneWidget);
    expect(find.text('Totale: 30'), findsOneWidget);
  });

  for (final light in [false, true]) {
    testWidgets('320 px, tema ${light ? 'chiaro' : 'scuro'}: Dardo di fuoco con critico e livello del personaggio', (t) async {
      await _pump(t, 'CAN005', dev: true, light: light, width: 320);
      expect(t.takeException(), isNull);
      expect(find.byKey(const Key('spell-roll-critical')), findsOneWidget);
      expect(find.text(l.spellRollCharLevel), findsOneWidget);
      expect(t.getSize(_damage).height, greaterThanOrEqualTo(48));
      await t.ensureVisible(_damage);
      await t.tap(_damage);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.textContaining('Totale: '), findsOneWidget);
    });
  }
}
