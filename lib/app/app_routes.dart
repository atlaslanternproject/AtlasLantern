// Percorsi delle pagine dell'app, scritti in un solo posto.
// Se si aggiunge una pagina: aggiungerla qui, in router.dart
// e, se serve, nelle liste di access_rules.dart.
class AppRoutes {
  const AppRoutes._();

  static const String login = '/';
  static const String register = '/register';
  static const String googleAuth = '/google-auth';
  static const String loading = '/loading';
  static const String verifyEmail = '/verify-email';
  static const String createUsername = '/create-username';
  static const String home = '/home';
  static const String gameplaySettings = '/settings/gameplay';
  static const String languageSettings = '/settings/language';
}
