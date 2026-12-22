// Parti di base che non avevano un test diretto (08/12/2026): "Rimani connesso",
// modalità di tiro salvata, servizio dei dadi (valori sempre nel dado, totale =
// naturale + modificatore), scelta del dado.
// Se fallisce: remember_me_storage.dart, user_settings_repository.dart,
// dice_service.dart, dice_type_provider.dart.
import 'package:atlaslantern_flutter/core/dice/dice_mode.dart';
import 'package:atlaslantern_flutter/core/dice/dice_service.dart';
import 'package:atlaslantern_flutter/core/dice/dice_type.dart';
import 'package:atlaslantern_flutter/core/dice/dice_type_provider.dart';
import 'package:atlaslantern_flutter/core/storage/remember_me_storage.dart';
import 'package:atlaslantern_flutter/features/settings/data/local_settings_storage.dart';
import 'package:atlaslantern_flutter/features/settings/data/user_settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Rimani connesso: spento di base, si salva e si cancella', () async {
    expect(await RememberMeStorage.load(), isFalse);
    await RememberMeStorage.save(true);
    expect(await RememberMeStorage.load(), isTrue);
    await RememberMeStorage.clear();
    expect(await RememberMeStorage.load(), isFalse);
  });

  test('modalità di tiro: manuale di base, automatica salvata, valore rotto = manuale', () async {
    final repo = UserSettingsRepository(LocalSettingsStorage());
    expect(await repo.getDiceMode(), DiceMode.manual);
    await repo.saveDiceMode(DiceMode.automatic);
    expect(await repo.getDiceMode(), DiceMode.automatic);
    SharedPreferences.setMockInitialValues({'flutter.dice_mode': 'xyz'});
    expect(await UserSettingsRepository(LocalSettingsStorage()).getDiceMode(), DiceMode.manual);
  });

  test('dadi: ogni tiro è fra 1 e le facce, totale = naturale + modificatore', () {
    final service = DiceService();
    for (final type in DiceType.values) {
      final seen = <int>{};
      for (var i = 0; i < 400; i++) {
        final mod = i % 11 - 5;
        final r = service.roll(type, modifier: mod);
        expect(r.naturalRoll, inInclusiveRange(1, type.sides), reason: type.name);
        expect(r.total, r.naturalRoll + mod);
        expect(r.diceType, type);
        seen.add(r.naturalRoll);
      }
      // Fino al d20, con 400 tiri escono tutte le facce (errore trascurabile);
      // per il d100 servirebbero troppi tiri: basta che i valori siano vari.
      if (type.sides <= 20) {
        expect(seen.length, type.sides, reason: '${type.name}: facce uscite $seen');
      } else {
        expect(seen.length, greaterThan(90));
      }
    }
  });

  test('scelta del dado: d20 di base, poi quello scelto', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(diceTypeProvider), DiceType.d20);
    c.read(diceTypeProvider.notifier).select(DiceType.d6);
    expect(c.read(diceTypeProvider), DiceType.d6);
  });

  test('facce dei dadi: d3 d4 d6 d8 d10 d12 d20 d100', () {
    expect(DiceType.values.map((t) => t.sides).toList()..sort(), [3, 4, 6, 8, 10, 12, 20, 100]);
  });
}
