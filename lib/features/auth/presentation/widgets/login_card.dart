// Riquadro di accesso: email + password, "Rimani connesso", recupero password,
// pulsanti Google/Discord e collegamento alla registrazione.
// L'accesso è solo con email (Decisione A). Dopo il login naviga il router.
// Il dialogo "Recupera password" è in password_reset_dialog.dart.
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
import '../../../../core/storage/remember_me_storage.dart';
import '../../../../app/app_routes.dart';
import 'password_reset_dialog.dart';
class LoginCard extends ConsumerStatefulWidget {
  const LoginCard({super.key});
  @override
  ConsumerState<LoginCard> createState() => _LoginCardState();
}
class _LoginCardState extends ConsumerState<LoginCard> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  String? loginError;
  bool rememberMe = false;
  bool loading = false;
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
  Future<void> login() async {
    if (loading) return;
    setState(() {
      loading = true;
      loginError = null;
    });
    try {
      await RememberMeStorage.save(rememberMe);
      // Dopo il login la pagina giusta (Home o verifica email) la sceglie il router.
      await ref.read(authControllerProvider).login(
            email: emailController.text,
            password: passwordController.text,
          );
    } on FirebaseAuthException catch (e) {
      // Solo il codice d'errore nel log, mai l'email.
      debugPrint("ERRORE LOGIN: ${e.code}");
      if (!mounted) return;
      setState(() {
        loginError = switch (e.code) {
          // Firebase oggi usa soprattutto 'invalid-credential' per email o password sbagliate.
          'invalid-credential' || 'user-not-found' =>
            'Nessun avventuriero trovato con queste credenziali.',
          'wrong-password' =>
            'La parola segreta non apre la porta della taverna.',
          'invalid-email' =>
            'Questa email non sembra valida.',
          _ =>
            'Accesso negato. Riprova.',
        };
      });
    } catch (e) {
      // Errori non di Firebase Auth (es. rete): prima non venivano mostrati.
      debugPrint("ERRORE LOGIN: ${e.runtimeType}");
      if (!mounted) return;
      setState(() {
        loginError = 'Accesso negato. Riprova.';
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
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
            hintText: 'Email',
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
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
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => showPasswordResetDialog(context),
              child: const Text(
                "Password dimenticata?",
              ),
            ),
          ),
          Row(
            children: [
              Checkbox(
                value: rememberMe,
                onChanged: (value) {
                  setState(() {
                    rememberMe = value ?? false;
                  });
                },
              ),
              const Text(
                'Rimani connesso',
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          if (loginError != null)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                loginError!,
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          const SizedBox(height: 16),
          AtlasPrimaryButton(
            text: loading
                ? 'Accesso...'
                : 'Accedi',
            onPressed: loading
                ? null
                : login,
          ),
          const SizedBox(height: 20),
          const AtlasDivider(),
          const SizedBox(height: 20),
          AtlasGoogleButton(
            onPressed: () async {
              // "Rimani connesso" vale anche per Google (prima non veniva salvato).
              await RememberMeStorage.save(rememberMe);
              if (!context.mounted) return;
              context.go(AppRoutes.googleAuth);
            },
          ),
          const SizedBox(height: 12),
          const AtlasDiscordButton(),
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