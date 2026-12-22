// Preferenze sull'account (A7, 04/12/2026): cosa va nel documento (navigazione no),
// prima volta = carica le scelte del dispositivo, account esistente = vince l'account,
// più modifiche di fila = una scrittura, lettura fallita = nessuna scrittura,
// cambio da un altro dispositivo = arriva subito e non si riscrive (G6, 08/12/2026).
// Se fallisce: domain/account_preferences.dart, data/account_preferences_sync.dart.
import 'dart:async';
import 'package:atlaslantern_flutter/core/dice/dice_mode.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/features/settings/domain/account_preferences.dart';
import 'package:atlaslantern_flutter/features/settings/domain/appearance_settings.dart';
import 'package:atlaslantern_flutter/features/settings/domain/gameplay_settings.dart';
import 'package:atlaslantern_flutter/features/settings/domain/notification_settings.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/appearance_provider.dart';
import 'package:atlaslantern_flutter/features/settings/provider/language_provider.dart';
import 'package:atlaslantern_flutter/features/settings/provider/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRemote implements PreferencesRemote {
  _FakeRemote([this.saved, this.fail = false]);
  Map<String, dynamic>? saved;
  final bool fail;
  int writes = 0;
  final live = StreamController<Map<String, dynamic>>.broadcast();

  @override
  Stream<Map<String, dynamic>> changes(String uid) => live.stream;

  @override
  Future<Map<String, dynamic>?> read(String uid) async {
    if (fail) throw Exception('offline');
    return saved;
  }

  @override
  Future<void> write(String uid, Map<String, Object> data) async {
    writes++;
    saved = data;
  }
}

ProviderContainer _start(_FakeRemote remote) {
  final c = ProviderContainer(overrides: [
    preferencesUidProvider.overrideWithValue('u1'),
    preferencesRemoteProvider.overrideWithValue(remote),
  ]);
  addTearDown(c.dispose);
  c.listen(accountPreferencesSyncProvider, (_, _) {});
  return c;
}

void _setTheme(ProviderContainer c, String mode) {
  final a = c.read(appearanceProvider);
  c.read(appearanceProvider.notifier).update(a.copyWith(themeMode: mode));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('il documento non contiene la navigazione', () {
    const p = AccountPreferences(
      appearance: AppearanceSettings(),
      language: 'it',
      regional: RegionalSettings(),
      gameplay: GameplaySettings(),
      notifications: NotificationSettings(),
      diceMode: DiceMode.automatic,
    );
    final map = p.toMap();
    expect((map['appearance']! as Map).containsKey('navigation'), isFalse);
    final back = AccountPreferences.fromMap(map, localNavigation: 'rail');
    expect(back.appearance.navigation, 'rail');
    expect(back.diceMode, DiceMode.automatic);
    expect(AccountPreferences.fromMap({'appearance': 3}, localNavigation: 'rail').language, '');
  });

  testWidgets('prima volta: carica sull\'account le scelte del dispositivo', (tester) async {
    final remote = _FakeRemote();
    _start(remote);
    await tester.pump();
    expect(remote.writes, 1);
    expect(remote.saved!['language'], isNotNull);
  });

  testWidgets('account esistente: le sue scelte sostituiscono quelle locali', (tester) async {
    final remote = _FakeRemote({
      'appearance': {'themeMode': 'light'},
      'language': 'it',
      'diceMode': 'automatic',
    });
    final c = _start(remote);
    await tester.pump();
    expect(c.read(appearanceProvider).themeMode, 'light');
    expect(c.read(languageProvider).languageCode, 'it');
    expect(c.read(settingsControllerProvider), DiceMode.automatic);
    await tester.pump(preferencesWriteDelay * 2);
    expect(remote.writes, 0); // ciò che arriva dall'account non si riscrive
  });

  testWidgets('più modifiche di fila: una sola scrittura dopo l\'attesa', (tester) async {
    final remote = _FakeRemote({'language': 'en'});
    final c = _start(remote);
    await tester.pump();
    _setTheme(c, 'light');
    _setTheme(c, 'system');
    await tester.pump(const Duration(seconds: 1));
    expect(remote.writes, 0);
    await tester.pump(preferencesWriteDelay);
    expect(remote.writes, 1);
    expect((remote.saved!['appearance'] as Map)['themeMode'], 'system');
  });

  testWidgets('cambio da un altro dispositivo: arriva qui e non si riscrive', (tester) async {
    final remote = _FakeRemote({'appearance': {'themeMode': 'dark'}, 'language': 'it'});
    final c = _start(remote);
    await tester.pump();
    expect(c.read(appearanceProvider).themeMode, 'dark');
    remote.live.add({'appearance': {'themeMode': 'light'}, 'language': 'it'});
    await tester.pump();
    expect(c.read(appearanceProvider).themeMode, 'light');
    await tester.pump(preferencesWriteDelay * 2);
    expect(remote.writes, 0);
  });

  testWidgets('modifica locale in attesa: il cambio da fuori non la cancella', (tester) async {
    final remote = _FakeRemote({'appearance': {'themeMode': 'dark'}, 'language': 'it'});
    final c = _start(remote);
    await tester.pump();
    _setTheme(c, 'system');
    remote.live.add({'appearance': {'themeMode': 'light'}, 'language': 'it'});
    await tester.pump();
    expect(c.read(appearanceProvider).themeMode, 'system');
    await tester.pump(preferencesWriteDelay * 2);
    expect((remote.saved!['appearance'] as Map)['themeMode'], 'system');
  });

  testWidgets('lettura fallita: nessuna scrittura (l\'account non si sovrascrive)', (tester) async {
    final remote = _FakeRemote(null, true);
    final c = _start(remote);
    await tester.pump();
    _setTheme(c, 'light');
    await tester.pump(preferencesWriteDelay * 2);
    expect(remote.writes, 0);
  });
}
