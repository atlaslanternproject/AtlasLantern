// Modulo "Cambia email" dentro la card Email (03/12/2026): nuova email + password
// attuale; Firebase manda un link al NUOVO indirizzo e l'email cambia solo dopo.
// Senza password (solo Google): invito ad aggiungerla in "Metodi di accesso".
// Controlli in domain/account_access.dart (checkNewEmail, accountMethodErrorFromCode).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/inputs/atlas_password_field.dart';
import '../../../../../core/widgets/inputs/atlas_text_field.dart';
import '../../../../auth/providers/auth_provider.dart';
import '../../../domain/account_access.dart';
import 'account_method_message.dart';

class ChangeEmailForm extends ConsumerStatefulWidget {
  const ChangeEmailForm({super.key, required this.currentEmail, required this.hasPassword});
  final String? currentEmail;
  final bool hasPassword;

  @override
  ConsumerState<ChangeEmailForm> createState() => _ChangeEmailFormState();
}

class _ChangeEmailFormState extends ConsumerState<ChangeEmailForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  AccountMethodError? _error;
  String? _code;
  bool _saving = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _show(AccountMethodError error, String? code) => setState(() {
        _error = error;
        _code = code;
      });

  Future<void> _save() async {
    final problem = checkNewEmail(_email.text, widget.currentEmail);
    if (problem != null) return _show(problem, null);
    final sent = context.l10n.accountEmailChangeSent(_email.text.trim());
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(accountMethodsRepositoryProvider)
          .changeEmail(newEmail: _email.text, password: _password.text);
      _password.clear();
      if (mounted) await showAtlasMessage(context, sent);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        _show(accountMethodErrorFromCode(e.code), 'auth/${e.code}');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!widget.hasPassword) {
      return AtlasErrorBox(message: l10n.accountEmailNeedsPassword, info: true);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtlasTextField(
          controller: _email,
          hintText: l10n.accountEmailNew,
          prefixIcon: Icons.alternate_email,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: AtlasSpacing.sm),
        AtlasPasswordField(hintText: l10n.accountPasswordCurrent, controller: _password),
        if (_error != null) ...[
          const SizedBox(height: AtlasSpacing.sm),
          AtlasErrorBox(message: accountMethodMessage(context, _error!), code: _code),
        ],
        const SizedBox(height: AtlasSpacing.md),
        AtlasPrimaryButton(text: l10n.accountEmailChange, loading: _saving, onPressed: _save),
      ],
    );
  }
}
