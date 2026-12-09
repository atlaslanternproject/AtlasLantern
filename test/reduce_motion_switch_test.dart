// "Riduci animazioni" (prove del 09/12/2026): comanda SOLO l'interruttore dell'app.
// Con le animazioni spente in Windows o nel browser, ma l'interruttore spento, gli sfondi e
// le animazioni dell'app vanno; con l'interruttore acceso si fermano.
// Se fallisce: lib/app/app.dart (builder del MaterialApp).
import 'package:atlaslantern_flutter/app/app.dart';
import 'package:atlaslantern_flutter/features/auth/access/access_rules.dart';
import 'package:atlaslantern_flutter/features/auth/presentation/widgets/login_card.dart';
import 'package:atlaslantern_flutter/features/auth/providers/access_provider.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/features/settings/domain/appearance_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/appearance_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final appSwitch in [false, true]) {
    testWidgets('sistema senza animazioni, interruttore ${appSwitch ? 'acceso' : 'spento'}', (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await t.pumpWidget(ProviderScope(
        overrides: [
          accessStatusProvider.overrideWithValue(AccessStatus.signedOut),
          preferencesUidProvider.overrideWithValue(null),
          initialAppearanceProvider.overrideWithValue(AppearanceSettings(reduceMotion: appSwitch)),
        ],
        child: const AtlasLanternApp(),
      ));
      await t.pumpAndSettle();
      final ctx = t.element(find.byType(LoginCard));
      expect(MediaQuery.disableAnimationsOf(ctx), appSwitch);
    });
  }
}
