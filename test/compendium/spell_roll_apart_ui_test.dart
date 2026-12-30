// "Tira dalla carta", tiri a parte (30/12/2026): Coltello di ghiaccio mostra il colpo nel
// totale e l'esplosione a parte, con il tiro salvezza su Destrezza e "nessun danno";
// Resistenza dice "da sottrarre ai danni subiti". Scheda con materiali lunghi a 320 px e testo al 200%. Se fallisce: presentation/spell/spell_roll_result.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_view.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/dice/dice_mode.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/features/settings/provider/dev_mode_provider.dart';
import 'package:atlaslantern_flutter/features/settings/provider/settings_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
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

Future<void> _pump(WidgetTester t, String spellId, {double width = 412, double scale = 1}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = Size(width, 1400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final data = _data();
  final c = ProviderContainer(overrides: [
    compendiumProvider.overrideWith((ref) async => data),
    preferencesUidProvider.overrideWithValue('u1'),
  ]);
  addTearDown(c.dispose);
  c.read(devModeProvider.notifier).enable();
  await c.read(settingsControllerProvider.notifier).setDiceMode(DiceMode.automatic);
  await t.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildAppTheme(light: false),
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
      home: Scaffold(body: SingleChildScrollView(child: EntryView(entry: data.byId[spellId]!))),
    ),
  ));
  await t.pumpAndSettle();
}

void main() {
  late AppLocalizations l;
  setUpAll(() async => l = await AppLocalizations.delegate.load(const Locale('it')));

  testWidgets('Coltello di ghiaccio: colpo nel totale, esplosione a parte con il tiro salvezza', (t) async {
    await _pump(t, 'SPL013');
    final damage = find.byKey(const Key('spell-roll-damage'));
    await t.ensureVisible(damage);
    await t.tap(damage);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('spell-roll-apart')), findsOneWidget);
    expect(find.text(l.spellRollNote('explosion')), findsOneWidget);
    expect(find.text(l.spellRollSaveNone), findsOneWidget);
    expect(find.textContaining('Destrezza'), findsWidgets);
  });

  testWidgets('Resistenza: dado da sottrarre ai danni subiti', (t) async {
    await _pump(t, 'CAN024');
    final b = find.byKey(const Key('spell-roll-bonus'));
    await t.ensureVisible(b);
    await t.tap(b);
    await t.pumpAndSettle();
    expect(find.textContaining(l.spellRollLabel('damage_taken')), findsOneWidget);
  });

  testWidgets('Scrigno segreto: materiali lunghi in italiano a 320 px con testo al 200%', (t) async {
    await _pump(t, 'SPL213', width: 320, scale: 2);
    expect(t.takeException(), isNull);
    expect(find.textContaining('uno scrigno che misura 90 x 60 x 60 centimetri', findRichText: true), findsWidgets);
    expect(find.textContaining('finché non viene dissolto', findRichText: true), findsWidgets);
  });
}
