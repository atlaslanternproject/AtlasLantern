// Riquadro di accesso: email + password, "Rimani connesso", recupero password,
// pulsanti Google/Discord e collegamento alla registrazione.
// L'accesso è solo con email (Decisione A). Dopo il login naviga il router.
// Il dialogo "Recupera password" è in password_reset_dialog.dart.
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:atlaslantern_flutter/features/auth/data/google_redirect_startup.dart';
import 'package:atlaslantern_flutter/features/auth/providers/auth_controller.dart';
import '../../../../core/widgets/buttons/atlas_discord_button.dart';
import '../../../../core/widgets/buttons/atlas_google_button.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../core/widgets/common/atlas_divider.dart';
import '../../../../core/widgets/inputs/atlas_password_field.dart';
import '../../../../core/widgets/inputs/atlas_text_field.dart';
import '../../../../core/storage/remember_me_storage.dart';
import '../../../../app/app_routes.dart';
import 'password_reset_dialog.dart';
import 'remember_me_checkbox.dart';
import '../../data/discord_oauth.dart';
import '../../data/discord_redirect_startup.dart';
import '../../data/discord_start.dart';
import '../discord_error_message.dart';
class LoginCard extends ConsumerStatefulWidget {
  const LoginCard({super.key});
  @override
  ConsumerState<LoginCard> createState() => _LoginCardState();
}
class _LoginCardState extends ConsumerState<LoginCard> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  String? loginError;
  String? loginErrorCode; // codice tecnico mostrato nel riquadro di errore
  bool rememberMe = false;
  bool loading = false;
  @override
  void initState() {
    super.initState();
    // Errore del ritorno da Google (sito da telefono), mostrato una volta sola.
    final code = pendingGoogleRedirectError;
    if (code != null) {
      pendingGoogleRedirectError = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            loginError = context.l10n.googleAuthFailed;
            loginErrorCode = code;
          });
        }
      });
    }
    // Stesso per il ritorno da Discord.
    final discordCode = pendingDiscordError;
    if (discordCode != null) {
      pendingDiscordError = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            loginError = discordErrorMessage(context, discordCode);
            loginErrorCode = discordCode;
          });
        }
      });
    }
  }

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
      loginErrorCode = null;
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
        loginErrorCode = 'auth/${e.code}';
        loginError = switch (e.code) {
          // Firebase oggi usa soprattutto 'invalid-credential' per email o password sbagliate.
          'invalid-credential' || 'user-not-found' =>
            context.l10n.authErrorNotFound,
          'wrong-password' =>
            context.l10n.authErrorWrongPassword,
          'invalid-email' =>
            context.l10n.authErrorInvalidEmail,
          'too-many-requests' =>
            context.l10n.commonTooManyAttempts,
          _ =>
            context.l10n.authErrorDenied,
        };
      });
    } catch (e) {
      // Errori non di Firebase Auth (es. rete): prima non venivano mostrati.
      debugPrint("ERRORE LOGIN: ${e.runtimeType}");
      if (!mounted) return;
      setState(() {
        loginError = context.l10n.authErrorDenied;
        loginErrorCode = e.runtimeType.toString();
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
          Text(
            context.l10n.authWelcomeBack,
            style: AtlasText.cardTitle.withTitleFont(context).copyWith(
              color: context.atlas.textPrimary,
            ),
          ),
          const SizedBox(height: AtlasSpacing.lg),
          AtlasTextField(
            hintText: context.l10n.authEmail,
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
            onChanged: (_) {
              setState(() {
                loginError = null;
              });
            },
          ),
          const SizedBox(height: AtlasSpacing.md),
          AtlasPasswordField(
            hintText: context.l10n.authPassword,
            controller: passwordController,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => showPasswordResetDialog(context),
              child: Text(
                context.l10n.authForgotPassword,
              ),
            ),
          ),
          RememberMeCheckbox(
            value: rememberMe,
            onChanged: (value) => setState(() => rememberMe = value),
          ),
          if (loginError != null)
            Padding(
              padding: const EdgeInsets.only(top: AtlasSpacing.sm),
              child: AtlasErrorBox(message: loginError!, code: loginErrorCode),
            ),
          const SizedBox(height: AtlasSpacing.md),
          AtlasPrimaryButton(
            text: loading
                ? context.l10n.authSigningIn
                : context.l10n.authSignIn,
            onPressed: loading
                ? null
                : login,
          ),
          const SizedBox(height: AtlasSpacing.lg),
          const AtlasDivider(),
          const SizedBox(height: AtlasSpacing.lg),
          AtlasGoogleButton(
            onPressed: () async {
              // "Rimani connesso" vale anche per Google (prima non veniva salvato).
              await RememberMeStorage.save(rememberMe);
              if (!context.mounted) return;
              context.go(AppRoutes.googleAuth);
            },
          ),
          const SizedBox(height: AtlasSpacing.sm2),
          AtlasDiscordButton(
            onPressed: discordAvailable
                ? () async {
                    await RememberMeStorage.save(rememberMe);
                    await startDiscord(DiscordMode.signin);
                  }
                : null,
          ),
          const SizedBox(height: AtlasSpacing.lg),
          TextButton(
            onPressed: () {
              context.go('/register');
            },
            child: Text(
              context.l10n.authNoAccount,
            ),
          ),
        ],
      ),
    );
  }
}