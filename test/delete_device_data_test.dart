// Eliminazione dell'account (04/12/2026): oltre al server si cancellano anche le
// preferenze e lo storico dei tiri sul dispositivo. Se fallisce: settings_reset.dart.
import 'package:atlaslantern_flutter/core/dice/dice_roll_result.dart';
import 'package:atlaslantern_flutter/core/dice/dice_type.dart';
import 'package:atlaslantern_flutter/features/settings/domain/appearance_settings.dart';
import 'package:atlaslantern_flutter/features/settings/domain/roll_history_entry.dart';
import 'package:atlaslantern_flutter/features/settings/provider/appearance_provider.dart';
import 'package:atlaslantern_flutter/features/settings/provider/roll_history_provider.dart';
import 'package:atlaslantern_flutter/features/settings/provider/settings_reset.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('dopo l\'eliminazione: preferenze predefinite e storico vuoto', () async {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await c.read(appearanceProvider.notifier)
        .update(const AppearanceSettings(themeMode: 'light', highContrast: true));
    await c.read(rollHistoryProvider.notifier).add(RollHistoryEntry(
        result: const DiceRollResult(diceType: DiceType.d20, naturalRoll: 7, modifier: 0, total: 7),
        physical: false,
        at: DateTime(2026, 12, 4)));
    await clearDeviceDataAfterDeletion(c);
    expect(c.read(appearanceProvider).themeMode, 'dark');
    expect(c.read(appearanceProvider).highContrast, isFalse);
    expect(c.read(rollHistoryProvider), isEmpty);
  });
}
