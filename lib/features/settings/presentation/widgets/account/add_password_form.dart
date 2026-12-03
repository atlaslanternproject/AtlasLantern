// "Aggiungi email e password" per chi entra solo con Google (03/12/2026):
// nuova password + conferma, collegata all'email dell'account.
// Controlli: checkNewPassword (domain/account_access.dart).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/inputs/atlas_password_field.dart';
import '../../../../auth/providers/auth_provider.dart';
import '../../../domain/account_access.dart';
import 'account_method_message.dart';

class AddPasswordForm extends ConsumerStatefulWidget {
  const AddPasswordForm({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  ConsumerState<AddPasswordForm> createState() => _AddPasswordFormState();
}

class _AddPasswordFormState extends ConsumerState<AddPasswordForm> {
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  String? _message;
  String? _code;
  bool _saving = false;

  @override
  void dispose() {
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final problem = checkNewPassword(_new.text, _confirm.text);
    if (problem != null) {
      return setState(() => _message = problem == PasswordChangeError.mismatch
          ? l10n.accountPasswordMismatch
          : l10n.accountPasswordWeak);
    }
    final done = l10n.accountMethodAdded(l10n.accountLinkedEmail);
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await ref.read(accountMethodsRepositoryProvider).linkPassword(_new.text);
      if (!mounted) return;
      await showAtlasMessage(context, done);
      widget.onDone();
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          _message = accountMethodMessage(context, accountMethodErrorFromCode(e.code));
          _code = 'auth/${e.code}';
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AtlasPasswordField(hintText: l10n.accountPasswordNew, controller: _new),
          const SizedBox(height: AtlasSpacing.sm),
          AtlasPasswordField(hintText: l10n.accountPasswordConfirm, controller: _confirm),
          if (_message != null) ...[
            const SizedBox(height: AtlasSpacing.sm),
            AtlasErrorBox(message: _message!, code: _code),
          ],
          const SizedBox(height: AtlasSpacing.sm),
          AtlasPrimaryButton(
            text: l10n.accountMethodAddPassword,
            loading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
