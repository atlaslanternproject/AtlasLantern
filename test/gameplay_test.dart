// Impostazioni > Gameplay (03/12/2026): dettaglio del tiro sempre visibile,
// critico e fallimento con scritta (non solo colore), storico sul dispositivo
// (massimo 50, Cancella storico), scelte salvate con i predefiniti.
import 'package:atlaslantern_flutter/core/dice/dice_roll_format.dart';
import 'package:atlaslantern_flutter/core/dice/dice_roll_result.dart';
import 'package:atlaslantern_flutter/core/dice/dice_service.dart';
import 'package:atlaslantern_flutter/rules/advantage.dart';
import 'package:atlaslantern_flutter/core/dice/dice_type.dart';
import 'package:atlaslantern_flutter/core/dice/widgets/dice_roll_result_view.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/domain/gameplay_settings.dart';
import 'package:atlaslantern_flutter/features/settings/domain/roll_history_entry.dart';
import 'package:atlaslantern_flutter/features/settings/provider/roll_history_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

DiceRollResult _r(DiceType d, int n, int m) =>
    DiceRollResult(diceType: d, naturalRoll: n, modifier: m, total: n + m);

void main() {
  test('dettaglio: 14 + 5 = 19, 14 − 2 = 12, solo 14', () {
    expect(_r(DiceType.d20, 14, 5).detail, '14 + 5 = 19');
    expect(_r(DiceType.d20, 14, -2).detail, '14 − 2 = 12');
    expect(_r(DiceType.d20, 14, 0).detail, '14');
  });

  test('scelte di Gameplay: predefiniti e valori non validi', () {
    const g = GameplaySettings();
    expect(g.diceAnimation, GameplaySettings.animationFast2d);
    expect(GameplaySettings.fromMap({'diceAnimation': 'boh'}), g);
    final custom = g.copyWith(diceAnimation: '3d');
    // Il vecchio "confirmApply" salvato si ignora (conferma sempre attiva dal 04/12/2026).
    expect(GameplaySettings.fromMap({...custom.toMap(), 'confirmApply': false}), custom);
    expect(GameplaySettings.fromMap(custom.toMap()), custom);
  });

  test('voce dello storico: si salva, quelle sbagliate si scartano', () {
    final e = RollHistoryEntry(
        result: _r(DiceType.d8, 3, 2), physical: true, at: DateTime(2026, 12, 3, 20));
    final back = RollHistoryEntry.fromMap(e.toMap())!;
    expect(back.result.detail, '3 + 2 = 5');
    expect(back.physical, isTrue);
    expect(RollHistoryEntry.fromMap({'dice': 'd8', 'natural': 9, 'modifier': 0, 'at': 1}), isNull);
    expect(RollHistoryEntry.fromMap('rotto'), isNull);
  });

  test('storico: il più recente in cima, massimo 50, si cancella', () async {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final h = c.read(rollHistoryProvider.notifier);
    for (var i = 1; i <= 55; i++) {
      await h.add(RollHistoryEntry(
          result: _r(DiceType.d100, i, 0), physical: false, at: DateTime(2026, 12, 3)));
    }
    final list = c.read(rollHistoryProvider);
    expect(list.length, maxRollHistory);
    expect(list.first.result.naturalRoll, 55);
    await h.clear();
    expect(c.read(rollHistoryProvider), isEmpty);
  });

  Future<void> pumpView(WidgetTester tester, DiceRollResult r) => tester.pumpWidget(
        MediaQuery(
          // "Riduci animazioni": risultato subito, senza movimento.
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: appTheme,
            locale: const Locale('it'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: DiceRollResultView(result: r)),
          ),
        ),
      );

  testWidgets('critico: totale, dettaglio, icona e scritta', (tester) async {
    await pumpView(tester, _r(DiceType.d20, 20, 5));
    expect(find.text('25'), findsOneWidget);
    expect(find.text('d20: 20 + 5 = 25'), findsOneWidget);
    expect(find.text('Critico!'), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
  });

  testWidgets('fallimento critico con icona e scritta', (tester) async {
    await pumpView(tester, _r(DiceType.d20, 1, 3));
    expect(find.text('Fallimento critico'), findsOneWidget);
    expect(find.byIcon(Icons.heart_broken_outlined), findsOneWidget);
  });

  // Motore di base (08/12/2026): vantaggio, CD visibile e CD nascosta.
  testWidgets('vantaggio e CD: "Contro CD 15: Successo" con icona', (tester) async {
    await pumpView(tester, DiceService.fromDice(DiceType.d20, [4, 12],
        modifier: 3, mode: RollMode.advantage, dc: 15));
    expect(find.text('d20: [4, 12] → 12 + 3 = 15'), findsOneWidget);
    expect(find.text('Con vantaggio'), findsOneWidget);
    expect(find.text('Contro CD 15: Successo'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
  });

  testWidgets('CD nascosta: solo "Fallimento", senza il numero', (tester) async {
    await pumpView(tester, DiceService.fromDice(DiceType.d20, [5], dc: 15, dcHidden: true));
    expect(find.text('Fallimento'), findsOneWidget);
    expect(find.textContaining('15'), findsNothing);
    expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);
  });
}
