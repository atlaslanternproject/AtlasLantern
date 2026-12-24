// Elenco delle pagine e collegamento con l'unico punto che decide l'accesso.
// La decisione è in features/auth/access/access_rules.dart (accessRedirect):
// qui NON vanno aggiunti controlli di accesso né letture da Firestore.
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/access/access_rules.dart';
import '../features/auth/presentation/pages/auth_page.dart';
import '../features/auth/presentation/pages/create_username_page.dart';
import '../features/auth/presentation/pages/google_auth.dart';
import '../features/auth/presentation/pages/loading_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/auth/presentation/pages/verify_email_page.dart';
import '../features/auth/providers/access_provider.dart';
import '../features/home/presentation/pages/home_page.dart';
import 'app_routes.dart';
import 'character_routes.dart';
import 'compendium_routes.dart';
import 'main_shell.dart';
import 'settings_routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Quando lo stato di accesso cambia, il router ricontrolla la pagina attuale.
  final status = ValueNotifier<AccessStatus>(ref.read(accessStatusProvider));
  ref.listen(accessStatusProvider, (_, next) => status.value = next);

  final router = GoRouter(
    initialLocation: AppRoutes.loading,
    refreshListenable: status,
    redirect: (context, state) =>
        accessRedirect(status.value, state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const AuthPage(),
      ),
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) => const LoadingPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => const VerifyEmailPage(),
      ),
      GoRoute(
        path: AppRoutes.googleAuth,
        builder: (context, state) => const GoogleAuth(),
      ),
      GoRoute(
        path: AppRoutes.createUsername,
        builder: (context, state) => const CreateUsernamePage(),
      ),
      // Pagine dopo l'accesso dentro la cornice comune con la navigazione
      // (main_shell.dart): su tablet e computer la barra laterale resta sempre.
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) =>
            MainShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomePage(),
          ),
          // Sottopagine delle impostazioni: settings_routes.dart.
          ...settingsRoutes,
          // Categorie del compendio: compendium_routes.dart (Q11-3).
          ...compendiumRoutes,
          // Scheda del personaggio: character_routes.dart (F5.3).
          ...characterRoutes,
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    status.dispose();
  });
  return router;
});
