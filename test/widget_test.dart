// Test di avvio dell'app SENZA Firebase: lo stato di accesso è finto ("senza accesso").
// Controlla che il router mostri la pagina di login.
// Se fallisce: controllare lib/app/router.dart e lib/features/auth/access/access_rules.dart.
import 'package:atlaslantern_flutter/app/app.dart';
import 'package:atlaslantern_flutter/features/auth/access/access_rules.dart';
import 'package:atlaslantern_flutter/features/auth/presentation/widgets/login_card.dart';
import 'package:atlaslantern_flutter/features/auth/providers/access_provider.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('senza accesso l\'app mostra il login', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accessStatusProvider.overrideWithValue(AccessStatus.signedOut),
          preferencesUidProvider.overrideWithValue(null),
        ],
        child: const AtlasLanternApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginCard), findsOneWidget);
  });
}
