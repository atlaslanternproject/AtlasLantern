// UNICO punto che decide chi può vedere quale pagina.
// Solo logica pura (niente Firebase, niente widget): è coperta da test/access_rules_test.dart.
// Il router (lib/app/router.dart) chiama accessRedirect a ogni cambio di pagina
// e ogni volta che cambia lo stato di accesso.
import '../../../app/app_routes.dart';

/// In che punto dell'accesso si trova chi usa l'app.
enum AccessStatus {
  /// Stato ancora in caricamento (avvio, dopo il login).
  loading,

  /// Nessun accesso.
  signedOut,

  /// Accesso fatto, ma email non ancora verificata.
  emailNotVerified,

  /// Accesso fatto ed email verificata, ma manca l'username.
  needsUsername,

  /// Tutto a posto: può usare l'app.
  ready,
}

/// Pagine visibili senza accesso.
const Set<String> publicRoutes = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.googleAuth,
};

/// Biblioteca per gli OSPITI (22/12/2026): chi non ha fatto l'accesso può aprire
/// la Biblioteca (/compendium) e le sue categorie (/compendium/spells…), in sola lettura
/// e solo con i contenuti SRD approvati (compendium_providers.dart). Tutto il resto
/// (personaggi, dadi, impostazioni, revisione) porta all'accesso.
bool isGuestRoute(String location) =>
    location == AppRoutes.compendium || location.startsWith('${AppRoutes.compendium}/');

/// Pagine di passaggio: chi è "ready" non deve restarci.
const Set<String> _onboardingRoutes = {
  AppRoutes.loading,
  AppRoutes.verifyEmail,
  AppRoutes.createUsername,
};

/// Calcola lo stato dai dati dell'utente.
/// Ordine dei controlli: accesso → email verificata → username.
AccessStatus decideAccess({
  required bool signedIn,
  required bool emailVerified,
  required bool hasProfile,
}) {
  if (!signedIn) return AccessStatus.signedOut;
  if (!emailVerified) return AccessStatus.emailNotVerified;
  if (!hasProfile) return AccessStatus.needsUsername;
  return AccessStatus.ready;
}

/// Dove mandare l'utente: null = può restare su [location].
String? accessRedirect(AccessStatus status, String location) {
  String? onlyAllow(String route) => location == route ? null : route;

  switch (status) {
    case AccessStatus.loading:
      return onlyAllow(AppRoutes.loading);
    case AccessStatus.signedOut:
      return publicRoutes.contains(location) || isGuestRoute(location) ? null : AppRoutes.login;
    case AccessStatus.emailNotVerified:
      return onlyAllow(AppRoutes.verifyEmail);
    case AccessStatus.needsUsername:
      return onlyAllow(AppRoutes.createUsername);
    case AccessStatus.ready:
      final mustLeave = publicRoutes.contains(location) ||
          _onboardingRoutes.contains(location);
      return mustLeave ? AppRoutes.home : null;
  }
}
