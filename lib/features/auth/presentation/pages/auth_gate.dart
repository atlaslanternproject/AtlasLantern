import 'package:flutter/material.dart';
import '../../providers/auth_provider.dart';
import 'login_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {

        if (user == null) {
          return const LoginPage();
        }

        return const Scaffold(
          body: Center(
            child: Text(
              'AtlasLantern Home',
            ),
          ),
        );
      },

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
    );
  }
}