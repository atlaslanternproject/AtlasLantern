// Riquadro di registrazione: username, email, password e conferma.
// L'username si controlla con UsernameRules prima di creare l'account.
// "Rimani connesso" (stesso componente del login) si salva prima di email e Google.
// Nota: file sopra le 200 righe, da dividere nella tappa Uniformità (U5).
// Dopo la registrazione naviga il router (verso la verifica dell'email).
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_palette.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:atlaslantern_flutter/features/auth/providers/auth_controller.dart';
import 'package:atlaslantern_flutter/features/profile/domain/username_rules.dart';
import 'package:atlaslantern_flutter/features/profile/presentation/username_error_text.dart';
import 'package:atlaslantern_flutter/app/app_routes.dart';
import '../../../../core/storage/remember_me_storage.dart';
import 'remember_me_checkbox.dart';
import '../../../../core/widgets/buttons/atlas_discord_button.dart';
import '../../../../core/widgets/buttons/atlas_google_button.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/common/atlas_divider.dart';
import '../../../../core/widgets/inputs/atlas_password_field.dart';
import '../../../../core/widgets/inputs/atlas_text_field.dart';
class RegisterCard extends ConsumerStatefulWidget {
  const RegisterCard({
    super.key,
  });
  @override
  ConsumerState<RegisterCard> createState() => _RegisterCardState();
}
class _RegisterCardState extends ConsumerState<RegisterCard> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  String? registerError;
  bool rememberMe = false;
  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return AtlasCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Crea il tuo account",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: context.atlas.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          AtlasTextField(
            hintText: "Username",
            controller: usernameController,
            prefixIcon: Icons.person_outline,
            onChanged: (_) {
              setState(() {
                registerError = null;
              });
            },
          ),
          const SizedBox(height: 16),
          AtlasTextField(
            hintText: "Email",
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
            onChanged: (_) {
              setState(() {
                registerError = null;
              });
            },
          ),
          const SizedBox(height: 16),
          AtlasPasswordField(
            hintText: "Password",
            controller: passwordController,
          ),
          const SizedBox(height: 16),
          AtlasPasswordField(
           hintText: "Conferma password",
            controller: confirmPasswordController,
          ),
          RememberMeCheckbox(
            value: rememberMe,
            onChanged: (value) => setState(() => rememberMe = value),
          ),
          const SizedBox(height: 8),
          if (registerError != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.atlas.errorBase.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: context.atlas.error.withValues(alpha: 0.40),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: context.atlas.error,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      registerError!,
                      style: TextStyle(
                        color: context.atlas.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          AtlasPrimaryButton(
            text: "Registrati",
            onPressed: () async {
              setState(() {
                registerError = null;
              });
              if (usernameController.text.trim().isEmpty ||
                  emailController.text.trim().isEmpty ||
                  passwordController.text.isEmpty ||
                  confirmPasswordController.text.isEmpty) {
                setState(() {
                  registerError =
                      "⚠️ Compila tutti i campi richiesti.";
                });
                return;
              }
              if (passwordController.text !=
                  confirmPasswordController.text) {
                setState(() {
                  registerError =
                      "⚠️ Le due parole segrete non coincidono.";
                });
                return;
              }
              // Username controllato PRIMA di creare l'account.
              final usernameProblem =
                  UsernameRules.check(usernameController.text);
              if (usernameProblem != null) {
                setState(() {
                  registerError =
                      "⚠️ ${usernameErrorText(usernameProblem)}";
                });
                return;
              }
              try {
                await RememberMeStorage.save(rememberMe);
                // Dopo la registrazione il router porta alla verifica dell'email.
                await ref
                    .read(authControllerProvider)
                    .register(
                      username: usernameController.text,
                      email: emailController.text,
                      password: passwordController.text,
                    );
              } on FirebaseAuthException catch (e) {
                debugPrint(
                  "ERRORE REGISTER: ${e.code}",
                );
                if (!context.mounted) return;
                setState(() {
                  registerError = switch (e.code) {
                    'email-already-in-use' =>
                      "⚠️ Un avventuriero è già registrato con questa pergamena.",
                    'weak-password' =>
                      "⚠️ La parola segreta è troppo debole.",
                    'invalid-email' =>
                      "⚠️ Il corvo non riesce a raggiungere questo indirizzo.",
                    _ =>
                      "⚠️ Impossibile completare la registrazione.",
                  };
                });
              } catch (e) {
                // Errori non di Firebase Auth (es. rete): solo il tipo nel log.
                debugPrint("ERRORE REGISTER: ${e.runtimeType}");
                if (!context.mounted) return;
                setState(() {
                  registerError =
                      "⚠️ Impossibile completare la registrazione.";
                });
              }
            },
          ),
          const SizedBox(height: 20),
          const AtlasDivider(),
          const SizedBox(height: 20),
          AtlasGoogleButton(
            onPressed: () async {
              await RememberMeStorage.save(rememberMe);
              if (!context.mounted) return;
              context.go(AppRoutes.googleAuth);
            },
          ),
          const SizedBox(height: 12),
          // Senza onPressed mostra "Funzionalità in arrivo".
          const AtlasDiscordButton(),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              context.go('/');
            },
            child: const Text(
              "Hai già un account? Accedi",
            ),
          ),
        ],
      ),
    );
  }
}