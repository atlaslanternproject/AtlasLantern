import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:atlaslantern_flutter/features/auth/providers/auth_controller.dart';
import '../../../../core/widgets/buttons/atlas_discord_button.dart';
import '../../../../core/widgets/buttons/atlas_google_button.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/common/atlas_divider.dart';
import '../../../../core/widgets/inputs/atlas_password_field.dart';
import '../../../../core/widgets/inputs/atlas_text_field.dart';
class LoginCard extends ConsumerStatefulWidget {
  const LoginCard({
    super.key,
  });
  @override
  ConsumerState<LoginCard> createState() => _LoginCardState();
}
class _LoginCardState extends ConsumerState<LoginCard> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  String? loginError;
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return AtlasCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Bentornato',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          AtlasTextField(
            hintText: 'Immettere Email o Username',
            controller: emailController,
            prefixIcon: Icons.person_outline,
            onChanged: (_) {
              setState(() {
                loginError = null;
              });
            },
          ),
          const SizedBox(height: 16),
          AtlasPasswordField(
            hintText: 'Password',
            controller: passwordController,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {},
              child: const Text(
                'Password dimenticata?',
              ),
            ),
          ),
          if (loginError != null) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.redAccent.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.redAccent,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      loginError!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          AtlasPrimaryButton(
            text: 'Accedi',
            onPressed: () async {
              setState(() {
                loginError = null;
              });
              try {
                 final credential = await ref
                    .read(authControllerProvider)
                    .loginWithEmailorUsername(
                      identifier: emailController.text.trim(),
                      password: passwordController.text,
                    );
                  final user = credential.user;
                  await user?.reload();
                  final refreshedUser =
                      FirebaseAuth.instance.currentUser;
                  if (!context.mounted) return;
                  if (refreshedUser != null &&
                      !refreshedUser.emailVerified) {
                    context.go('/home');
                  } else {
                    context.go('/verify-email');
                  }
              } on FirebaseAuthException catch (e) {
                debugPrint(
                  "ERRORE LOGIN: ${e.code}",
                );
                if (!context.mounted) return;
                setState(() {
                  loginError = switch (e.code) {
                    'user-not-found' =>
                      '⚠️ Nessun avventuriero trovato con queste credenziali.',
                    'wrong-password' =>
                      '⚠️ La parola segreta non apre la porta della taverna.',
                    'invalid-email' =>
                      '⚠️ Questa email non sembra una pergamena valida.',
                    _ =>
                      '⚠️ Accesso negato. Riprova.',
                  };
                });
              }
            },
          ),
          const SizedBox(height: 20),
          const AtlasDivider(),
          const SizedBox(height: 20),
                    AtlasGoogleButton(
            onPressed: () async {
              try {
                await ref
                    .read(authControllerProvider)
                    .loginWithGoogle();
                final user = FirebaseAuth.instance.currentUser;
                debugPrint("LOGIN GOOGLE OK");
                debugPrint(
                  "User: ${user?.displayName}, Email: ${user?.email}, UID: ${user?.uid}",
                );
                if (!context.mounted) return;
                context.go('/home');
              } on FirebaseAuthException catch (e) {
                debugPrint(
                  "ERRORE LOGIN GOOGLE: ${e.code}",
                );
                if (!context.mounted) return;
                setState(() {
                  loginError = switch (e.code) {
                    'account-exists-with-different-credential' =>
                      '⚠️ Questo account è già associato a un altro metodo di accesso.',
                    'invalid-credential' =>
                      '⚠️ Credenziali non valide. Riprova.',
                    _ =>
                      '⚠️ Accesso negato. Riprova.',
                  };
                });
              }
            },
          ),
          const SizedBox(height: 12),
          AtlasDiscordButton(
            onPressed: () {},
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () {
              context.go('/register');
            },
            child: const Text(
              "Non hai un account? Registrati",
            ),
          ),
        ],
      ),
    );
  }
}