// Riquadro di registrazione: username, email, password e conferma.
// Ogni errore compare SOTTO il suo campo (08/12/2026: prima un riquadro comune in
// fondo faceva sembrare che l'errore dell'username venisse dalla password).
// Controllo dei campi in domain/register_form_check.dart; la password accetta
// qualunque carattere. Gli errori di Firebase vanno sotto il campo giusto (email
// già usata → email, password debole → password); gli altri nel riquadro comune.
// Suggerimenti di autocompletamento (username nuovo, email, password nuova) dentro
// un AutofillGroup: il browser non mette la password nel campo sbagliato.
// "Rimani connesso" si salva prima della registrazione. Dopo naviga il router.
// Parte bassa (Google, Discord, "Hai già un account?") in register_social_footer.dart.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../core/widgets/inputs/atlas_password_field.dart';
import '../../../../core/widgets/inputs/atlas_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../profile/presentation/username_error_text.dart';
import '../../data/remember_me_choice.dart';
import '../../domain/register_form_check.dart';
import '../../providers/auth_controller.dart';
import 'register_social_footer.dart';
import 'remember_me_checkbox.dart';

class RegisterCard extends ConsumerStatefulWidget {
  const RegisterCard({super.key});

  @override
  ConsumerState<RegisterCard> createState() => _RegisterCardState();
}

class _RegisterCardState extends ConsumerState<RegisterCard> {
  final _c = {for (final f in RegisterField.values) f: TextEditingController()};
  Map<RegisterField, String> _fieldErrors = {};
  String? _error; // errori senza un campo (rete, server)
  String? _errorCode; // codice tecnico mostrato nel riquadro di errore
  bool _rememberMe = false;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _text(AppLocalizations l10n, RegisterProblem p) => switch (p) {
        RegisterEmpty() => l10n.authErrorFieldEmpty,
        RegisterMismatch() => l10n.authErrorPasswordsMismatch,
        RegisterUsername(:final error) => usernameErrorText(l10n, error),
      };

  /// Toglie l'errore del campo appena si scrive.
  void _edited(RegisterField f) {
    if (_fieldErrors.containsKey(f) || _error != null) {
      setState(() {
        _fieldErrors = {..._fieldErrors}..remove(f);
        _error = null;
      });
    }
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final problems = checkRegisterForm(
      username: _c[RegisterField.username]!.text,
      email: _c[RegisterField.email]!.text,
      password: _c[RegisterField.password]!.text,
      confirm: _c[RegisterField.confirm]!.text,
    );
    setState(() {
      _fieldErrors = {for (final e in problems.entries) e.key: _text(l10n, e.value)};
      _error = null;
      _errorCode = null;
    });
    if (problems.isNotEmpty) return;
    try {
      await saveRememberMeChoice(_rememberMe);
      await ref.read(authControllerProvider).register(
            username: _c[RegisterField.username]!.text,
            email: _c[RegisterField.email]!.text,
            password: _c[RegisterField.password]!.text,
          );
    } on FirebaseAuthException catch (e) {
      debugPrint('ERRORE REGISTER: ${e.code}'); // solo il codice, mai i dati
      if (!mounted) return;
      final (field, text) = switch (e.code) {
        'email-already-in-use' => (RegisterField.email, l10n.authErrorEmailInUse),
        'invalid-email' => (RegisterField.email, l10n.authErrorRavenLost),
        'weak-password' => (RegisterField.password, l10n.authErrorWeakPassword),
        _ => (null, l10n.authErrorRegisterFailed),
      };
      setState(() {
        if (field != null) {
          _fieldErrors = {field: text};
        } else {
          _error = text;
          _errorCode = 'auth/${e.code}';
        }
      });
    } catch (e) {
      // Errori non di Firebase Auth (es. rete): solo il tipo nel log.
      debugPrint('ERRORE REGISTER: ${e.runtimeType}');
      if (!mounted) return;
      setState(() {
        _error = l10n.authErrorRegisterFailed;
        _errorCode = e.runtimeType.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gap = SizedBox(height: AtlasSpacing.md);
    return AtlasCard(
      child: AutofillGroup(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l10n.authCreateAccount,
              style: AtlasText.cardTitle.withTitleFont(context).copyWith(color: context.atlas.textPrimary)),
          const SizedBox(height: AtlasSpacing.lg),
          AtlasTextField(
            key: const ValueKey('register-username'),
            hintText: l10n.authUsername,
            controller: _c[RegisterField.username],
            prefixIcon: Icons.person_outline,
            autofillHints: const [AutofillHints.newUsername],
            errorText: _fieldErrors[RegisterField.username],
            onChanged: (_) => _edited(RegisterField.username),
          ),
          gap,
          AtlasTextField(
            key: const ValueKey('register-email'),
            hintText: l10n.authEmail,
            controller: _c[RegisterField.email],
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
            autofillHints: const [AutofillHints.email],
            errorText: _fieldErrors[RegisterField.email],
            onChanged: (_) => _edited(RegisterField.email),
          ),
          gap,
          AtlasPasswordField(
            key: const ValueKey('register-password'),
            hintText: l10n.authPassword,
            controller: _c[RegisterField.password],
            autofillHints: const [AutofillHints.newPassword],
            errorText: _fieldErrors[RegisterField.password],
            onChanged: (_) => _edited(RegisterField.password),
          ),
          gap,
          AtlasPasswordField(
            key: const ValueKey('register-confirm'),
            hintText: l10n.authConfirmPassword,
            controller: _c[RegisterField.confirm],
            autofillHints: const [AutofillHints.newPassword],
            errorText: _fieldErrors[RegisterField.confirm],
            onChanged: (_) => _edited(RegisterField.confirm),
          ),
          RememberMeCheckbox(value: _rememberMe, onChanged: (v) => setState(() => _rememberMe = v)),
          const SizedBox(height: AtlasSpacing.sm),
          if (_error != null) ...[AtlasErrorBox(message: _error!, code: _errorCode), gap],
          AtlasPrimaryButton(text: l10n.authSignUp, onPressed: _submit),
          // Google, Discord e "Hai già un account?": register_social_footer.dart.
          RegisterSocialFooter(rememberMe: _rememberMe),
        ]),
      ),
    );
  }
}
