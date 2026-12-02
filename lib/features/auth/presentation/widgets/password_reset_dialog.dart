// Dialogo "Recupera password": invia l'email per reimpostare la password.
// Gli errori si vedono sotto il campo (prima finivano solo nei log).
// Aspetto invariato rispetto a prima; testi nei file di traduzione (auth…).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_controller.dart';

Future<void> showPasswordResetDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (_) => const _PasswordResetDialog(),
  );
}

class _PasswordResetDialog extends ConsumerStatefulWidget {
  const _PasswordResetDialog();

  @override
  ConsumerState<_PasswordResetDialog> createState() =>
      _PasswordResetDialogState();
}

class _PasswordResetDialogState extends ConsumerState<_PasswordResetDialog> {
  final emailController = TextEditingController();
  String? error;
  bool sending = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    // Preso prima di chiudere il dialogo: dopo il suo context non esiste più.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final sentText = context.l10n.authResetSent;
    setState(() {
      sending = true;
      error = null;
    });
    try {
      await ref
          .read(authControllerProvider)
          .sendPasswordReset(email: emailController.text);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          // Con la protezione dall'enumerazione delle email Firebase non dice se
          // l'email esiste: il messaggio deve valere in entrambi i casi.
          content: Text(sentText),
        ),
      );
    } on FirebaseAuthException catch (e) {
      debugPrint("RESET PASSWORD ERRORE: ${e.code}");
      if (!mounted) return;
      setState(() {
        error = switch (e.code) {
          'invalid-email' || 'missing-email' =>
            context.l10n.authErrorInvalidEmail,
          'too-many-requests' =>
            context.l10n.commonTooManyAttempts,
          _ => context.l10n.authResetFailed,
        };
      });
    } catch (e) {
      debugPrint("RESET PASSWORD ERRORE: ${e.runtimeType}");
      if (!mounted) return;
      setState(() => error = context.l10n.authResetFailed);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.authResetTitle),
      content: TextField(
        controller: emailController,
        keyboardType: TextInputType.emailAddress,
        onChanged: (_) => setState(() => error = null),
        decoration: InputDecoration(
          hintText: context.l10n.authResetHint,
          errorText: error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.commonCancel),
        ),
        TextButton(
          onPressed: sending ? null : _send,
          child: Text(context.l10n.commonContinue),
        ),
      ],
    );
  }
}
