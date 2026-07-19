import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/auth_provider.dart';
import 'auth_page.dart';
class AuthGate extends ConsumerWidget {
  const AuthGate({
    super.key,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () {
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
      error: (error, stack) {
        return Scaffold(
          body: Center(
            child: Text(
              error.toString(),
            ),
          ),
        );
      },
      data: (user) {
        debugPrint("USER FIREBASE: ${user?.email}");
        return FutureBuilder<SharedPreferences>(
          future: SharedPreferences.getInstance(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }
            final prefs = snapshot.data!;
            final rememberMe =
                prefs.getBool('remember_me') ?? false;
            debugPrint(
              "REMEMBER LETTO: $rememberMe",
            );
            /*
              Nessun utente Firebase
              -> login
            */
            if (user == null) {
              return const AuthPage();
            }
            /*
              Utente loggato:
              resta dentro.
              Remember me serve solo
              per il prossimo avvio.
            */
            return const Scaffold(
              body: Center(
                child: Text(
                  'AtlasLantern Home',
                ),
              ),
            );
          },
        );
      },
    );
  }
}