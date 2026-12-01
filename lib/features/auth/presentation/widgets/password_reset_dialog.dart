// Dialogo "Recupera password": invia l'email per reimpostare la password.
// Gli errori si vedono sotto il campo (prima finivano solo nei log).
// Aspetto invariato rispetto a prima; testi da spostare nei file .arb (Localizzazione).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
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
        const SnackBar(
          // Con la protezione dall'enumerazione delle email Firebase non dice se
          // l'email esiste: il messaggio deve valere in entrambi i casi.
          content: Text(
            "📜 Se l'email è registrata, ti abbiamo inviato una pergamena per recuperare la password. Controlla anche lo spam.",
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      debugPrint("RESET PASSWORD ERRORE: ${e.code}");
      if (!mounted) return;
      setState(() {
        error = switch (e.code) {
          'invalid-email' || 'missing-email' =>
            'Questa email non sembra valida.',
          'too-many-requests' =>
            'Troppi tentativi. Riprova tra qualche minuto.',
          _ => 'Invio non riuscito. Riprova.',
        };
      });
    } catch (e) {
      debugPrint("RESET PASSWORD ERRORE: ${e.runtimeType}");
      if (!mounted) return;
      setState(() => error = 'Invio non riuscito. Riprova.');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Recupera password"),
      content: TextField(
        controller: emailController,
        keyboardType: TextInputType.emailAddress,
        onChanged: (_) => setState(() => error = null),
        decoration: InputDecoration(
          hintText: "Inserisci Email ",
          errorText: error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Annulla"),
        ),
        TextButton(
          onPressed: sending ? null : _send,
          child: const Text("Continua"),
        ),
      ],
    );
  }
}
