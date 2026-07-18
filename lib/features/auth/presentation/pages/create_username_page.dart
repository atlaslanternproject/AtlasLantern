import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
class CreateUsernamePage extends StatefulWidget {
  const CreateUsernamePage({
    super.key,
  });
  @override
  State<CreateUsernamePage> createState() =>
      _CreateUsernamePageState();
}
class _CreateUsernamePageState
    extends State<CreateUsernamePage> {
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
              onPressed: () {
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
                context.go('/home');
              },
            ),
          ],
        ),
      ),
    );
  }
}