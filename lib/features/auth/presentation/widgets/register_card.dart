// Riquadro di registrazione: username, email, password e conferma.
// L'username si controlla con UsernameRules prima di creare l'account.
// "Rimani connesso" (stesso componente del login) si salva prima di email e Google.
// Nota: file sopra le 200 righe, da dividere nella tappa Uniformità (U5).
// Dopo la registrazione naviga il router (verso la verifica dell'email).
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/l10n/l10n_extension.dart';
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
            context.l10n.authCreateAccount,
            style: AtlasText.cardTitle.copyWith(
              color: context.atlas.textPrimary,
            ),
          ),
          const SizedBox(height: AtlasSpacing.lg),
          AtlasTextField(
            hintText: context.l10n.authUsername,
            controller: usernameController,
            prefixIcon: Icons.person_outline,
            onChanged: (_) {
              setState(() {
                registerError = null;
              });
            },
          ),
          const SizedBox(height: AtlasSpacing.md),
          AtlasTextField(
            hintText: context.l10n.authEmail,
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
            onChanged: (_) {
              setState(() {
                registerError = null;
              });
            },
          ),
          const SizedBox(height: AtlasSpacing.md),
          AtlasPasswordField(
            hintText: context.l10n.authPassword,
            controller: passwordController,
          ),
          const SizedBox(height: AtlasSpacing.md),
          AtlasPasswordField(
           hintText: context.l10n.authConfirmPassword,
            controller: confirmPasswordController,
          ),
          RememberMeCheckbox(
            value: rememberMe,
            onChanged: (value) => setState(() => rememberMe = value),
          ),
          const SizedBox(height: AtlasSpacing.sm),
          if (registerError != null) ...[
            Container(
              padding: const EdgeInsets.all(AtlasSpacing.sm2),
              decoration: BoxDecoration(
                color: context.atlas.errorBase.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AtlasRadius.md),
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
                  const SizedBox(width: AtlasSpacing.sm),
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
            const SizedBox(height: AtlasSpacing.md),
          ],
          AtlasPrimaryButton(
            text: context.l10n.authSignUp,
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
                      context.l10n.authErrorFillAll;
                });
                return;
              }
              if (passwordController.text !=
                  confirmPasswordController.text) {
                setState(() {
                  registerError =
                      context.l10n.authErrorPasswordsMismatch;
                });
                return;
              }
              // Username controllato PRIMA di creare l'account.
              final usernameProblem =
                  UsernameRules.check(usernameController.text);
              if (usernameProblem != null) {
                setState(() {
                  registerError =
                      "⚠️ ${usernameErrorText(context.l10n, usernameProblem)}";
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
                      context.l10n.authErrorEmailInUse,
                    'weak-password' =>
                      context.l10n.authErrorWeakPassword,
                    'invalid-email' =>
                      context.l10n.authErrorRavenLost,
                    _ =>
                      context.l10n.authErrorRegisterFailed,
                  };
                });
              } catch (e) {
                // Errori non di Firebase Auth (es. rete): solo il tipo nel log.
                debugPrint("ERRORE REGISTER: ${e.runtimeType}");
                if (!context.mounted) return;
                setState(() {
                  registerError =
                      context.l10n.authErrorRegisterFailed;
                });
              }
            },
          ),
          const SizedBox(height: AtlasSpacing.lg),
          const AtlasDivider(),
          const SizedBox(height: AtlasSpacing.lg),
          AtlasGoogleButton(
            onPressed: () async {
              await RememberMeStorage.save(rememberMe);
              if (!context.mounted) return;
              context.go(AppRoutes.googleAuth);
            },
          ),
          const SizedBox(height: AtlasSpacing.sm2),
          // Senza onPressed mostra "Funzionalità in arrivo".
          const AtlasDiscordButton(),
          const SizedBox(height: AtlasSpacing.md),
          TextButton(
            onPressed: () {
              context.go('/');
            },
            child: Text(
              context.l10n.authHaveAccount,
            ),
          ),
        ],
      ),
    );
  }
}