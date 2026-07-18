import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:atlaslantern_flutter/features/profile/providers/user_provider.dart';
class CreateUsernamePage extends ConsumerStatefulWidget {
  const CreateUsernamePage({
    super.key,
  });
  @override
  ConsumerState<CreateUsernamePage> createState() =>
      _CreateUsernamePageState();
}
class _CreateUsernamePageState
    extends ConsumerState<CreateUsernamePage> {
  final usernameController =
      TextEditingController();
  String? error;
  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Crea Username',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Text(
              'Scegli il tuo nome avventuriero',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller:
                  usernameController,
              decoration: InputDecoration(
                hintText:
                    'Username',
                errorText:
                    error,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              child:
                  const Text(
                    'Continua',
                  ),
              onPressed: () async {
                final username =
                    usernameController.text.trim();
                if (username.isEmpty) {
                  setState(() {
                    error =
                        'Inserisci un username';
                  });
                  return;
                }
                final user =
                    FirebaseAuth.instance.currentUser;
                debugPrint(
                  'USERNAME CREATO: $username',
                );
                debugPrint(
                  'USER FIREBASE: ${user?.uid}',
                );
                if (!context.mounted) {
                  return;
                }
              try {
                await ref
                    .read(userRepositoryProvider)
                    .createUsername(
                      username: username,
                    );
                if (!context.mounted) return;
                context.go('/home');
              } catch (e) {
                setState(() {
                  if (e.toString().contains(
                    'Username già in uso',
                  )) {
                    error =
                      'Questo username è già in uso. Scegline un altro.';
                  } else {
                      error =
                        'Errore durante la creazione dello username.';
                  }
                });
              }
              },
            ),
          ],
        ),
      ),
    );
  }
}