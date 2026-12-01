// Test dell'unico punto che decide l'accesso alle pagine (senza Firebase).
// Se un test fallisce: controllare lib/features/auth/access/access_rules.dart.
import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/features/auth/access/access_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('decideAccess', () {
    test('ordine: accesso → email → username', () {
      expect(
        decideAccess(signedIn: false, emailVerified: true, hasProfile: true),
        AccessStatus.signedOut,
      );
      expect(
        decideAccess(signedIn: true, emailVerified: false, hasProfile: true),
        AccessStatus.emailNotVerified,
      );
      expect(
        decideAccess(signedIn: true, emailVerified: true, hasProfile: false),
        AccessStatus.needsUsername,
      );
      expect(
        decideAccess(signedIn: true, emailVerified: true, hasProfile: true),
        AccessStatus.ready,
      );
    });
  });

  group('accessRedirect', () {
    test('in caricamento si resta sulla pagina di attesa', () {
      expect(accessRedirect(AccessStatus.loading, AppRoutes.home),
          AppRoutes.loading);
      expect(accessRedirect(AccessStatus.loading, AppRoutes.loading), isNull);
    });

    test('senza accesso solo pagine pubbliche', () {
      for (final route in publicRoutes) {
        expect(accessRedirect(AccessStatus.signedOut, route), isNull,
            reason: route);
      }
      for (final route in [
        AppRoutes.home,
        AppRoutes.gameplaySettings,
        AppRoutes.createUsername,
        AppRoutes.verifyEmail,
        AppRoutes.loading,
      ]) {
        expect(accessRedirect(AccessStatus.signedOut, route), AppRoutes.login,
            reason: route);
      }
    });

    test('email non verificata: solo la pagina di verifica', () {
      expect(accessRedirect(AccessStatus.emailNotVerified, AppRoutes.home),
          AppRoutes.verifyEmail);
      expect(
          accessRedirect(AccessStatus.emailNotVerified, AppRoutes.verifyEmail),
          isNull);
    });

    test('senza username: solo la pagina crea username', () {
      expect(accessRedirect(AccessStatus.needsUsername, AppRoutes.home),
          AppRoutes.createUsername);
      expect(
          accessRedirect(AccessStatus.needsUsername, AppRoutes.createUsername),
          isNull);
    });

    test('pronto: via da login e pagine di passaggio, resto libero', () {
      for (final route in [
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.googleAuth,
        AppRoutes.loading,
        AppRoutes.verifyEmail,
        AppRoutes.createUsername,
      ]) {
        expect(accessRedirect(AccessStatus.ready, route), AppRoutes.home,
            reason: route);
      }
      expect(accessRedirect(AccessStatus.ready, AppRoutes.home), isNull);
      expect(accessRedirect(AccessStatus.ready, AppRoutes.gameplaySettings),
          isNull);
    });
  });
}
