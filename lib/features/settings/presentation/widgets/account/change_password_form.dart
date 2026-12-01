// Modulo "Cambia password" dentro la card Password (come AmaterasuTrip):
// password attuale + nuova + conferma; prima un nuovo accesso, poi la nuova.
// Sotto: "Password dimenticata?" invia l'email di recupero all'indirizzo dell'account.
// Regole dei controlli in domain/account_access.dart.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../../core/widgets/inputs/atlas_password_field.dart';
import '../../../../auth/providers/auth_controller.dart';
import '../../../domain/account_access.dart';

class ChangePasswordForm extends ConsumerStatefulWidget {
  const ChangePasswordForm({super.key, required this.email});
  final String email;

  @override
  ConsumerState<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends ConsumerState<ChangePasswordForm> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  PasswordChangeError? _error;
  bool _saving = false;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String _message(PasswordChangeError e) {
    final l10n = context.l10n;
    return switch (e) {
      PasswordChangeError.wrongCurrent => l10n.accountPasswordWrong,
      PasswordChangeError.weak => l10n.accountPasswordWeak,
      PasswordChangeError.mismatch => l10n.accountPasswordMismatch,
      PasswordChangeError.tooManyRequests => l10n.accountPasswordTooMany,
      PasswordChangeError.other => l10n.accountPasswordGenericError,
    };
  }

  Future<void> _save() async {
    final problem = checkNewPassword(_new.text, _confirm.text);
    if (problem != null) return setState(() => _error = problem);
    final messenger = ScaffoldMessenger.of(context);
    final done = context.l10n.accountPasswordChanged;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider).changePassword(
            currentPassword: _current.text,
            newPassword: _new.text,
          );
      for (final c in [_current, _new, _confirm]) {
        c.clear();
      }
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on FirebaseAuthException catch (e) {
      debugPrint('CAMBIO PASSWORD ERRORE: ${e.code}');
      if (mounted) setState(() => _error = passwordErrorFromCode(e.code));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _sendReset() async {
    final messenger = ScaffoldMessenger.of(context);
    final sent = context.l10n.accountPasswordResetSent;
    await ref
        .read(authControllerProvider)
        .sendPasswordReset(email: widget.email)
        .catchError((Object e) => debugPrint('RESET ERRORE: ${e.runtimeType}'));
    messenger.showSnackBar(SnackBar(content: Text(sent)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtlasPasswordField(
          hintText: l10n.accountPasswordCurrent,
          controller: _current,
        ),
        const SizedBox(height: AtlasSpacing.sm),
        AtlasPasswordField(hintText: l10n.accountPasswordNew, controller: _new),
        const SizedBox(height: AtlasSpacing.sm),
        AtlasPasswordField(
          hintText: l10n.accountPasswordConfirm,
          controller: _confirm,
        ),
        if (_error != null) ...[
          const SizedBox(height: AtlasSpacing.sm),
          Text(_message(_error!), style: TextStyle(color: context.atlas.error)),
        ],
        const SizedBox(height: AtlasSpacing.md),
        AtlasPrimaryButton(
          text: l10n.accountPasswordSave,
          loading: _saving,
          onPressed: _save,
        ),
        TextButton(
          onPressed: _sendReset,
          child: Text(l10n.accountPasswordResetLink),
        ),
      ],
    );
  }
}
