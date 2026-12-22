// Uscita ed eliminazione dell'account (prove del 09/12/2026): i dati del dispositivo si
// cancellano e l'app riparte pulita, così il prossimo account non vede niente del precedente.
// Se fallisce: core/storage/device_wipe.dart, app/restartable_app.dart, auth_controller.dart.
import 'package:atlaslantern_flutter/app/restartable_app.dart';
import 'package:atlaslantern_flutter/app/startup_overrides.dart';
import 'package:atlaslantern_flutter/compendium/data/review_store.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_choices_providers.dart';
import 'package:atlaslantern_flutter/core/storage/device_wipe.dart';
import 'package:atlaslantern_flutter/features/auth/data/repositories/auth_repository.dart';
import 'package:atlaslantern_flutter/features/auth/providers/auth_controller.dart';
import 'package:atlaslantern_flutter/features/profile/data/repositories/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends Fake implements AuthRepository {
  int signOuts = 0;
  @override
  Future<void> signOut() async => signOuts++;
}

class _Users extends Fake implements UserRepository {}

const _saved = {
  'appearance.theme': 'light',
  'compendium.favorites': '["SPL001"]',
  'achievements.unlocked': '["first_roll"]',
  'rememberMe': true,
  reviewStoreKey: '{}',
};

void main() {
  test('la pulizia cancella tutto tranne le revisioni da riportare', () async {
    SharedPreferences.setMockInitialValues(Map.of(_saved));
    await wipeDeviceData();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {reviewStoreKey});
  });

  test('uscita: prima si esce, poi si pulisce il dispositivo', () async {
    SharedPreferences.setMockInitialValues(Map.of(_saved));
    final auth = _Auth();
    var wiped = false;
    final c = AuthController(auth, _Users(), afterSignOut: () async {
      expect(auth.signOuts, 1);
      await wipeDeviceData();
      wiped = true;
    });
    await c.logout();
    expect(wiped, isTrue);
    expect((await SharedPreferences.getInstance()).getKeys(), {reviewStoreKey});
  });

  testWidgets('riavvio: lo stato in memoria riparte da zero (preferiti vuoti)', (t) async {
    SharedPreferences.setMockInitialValues({});
    final overrides = await t.runAsync(loadStartupOverrides);
    late WidgetRef ref;
    await t.pumpWidget(RestartableApp(
      overrides: overrides!,
      child: Consumer(builder: (context, r, _) {
        ref = r;
        final n = r.watch(compendiumChoicesProvider).favorites.length;
        return Text('$n', textDirection: TextDirection.ltr);
      }),
    ));
    ref.read(compendiumChoicesProvider.notifier).toggleFavorite('SPL001');
    await t.pump();
    expect(find.text('1'), findsOneWidget);
    await t.runAsync(() async {
      await wipeDeviceData();
      await ref.read(appRestartProvider)();
    });
    await t.pump();
    expect(find.text('0'), findsOneWidget);
  });
}
