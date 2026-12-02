// Pagina "Crea username": per chi entra con Google o non ha ancora il nome.
// Regole del nome in features/profile/domain/username_rules.dart.
// Dopo il salvataggio il router porta da solo alla Home (nessuna navigazione qui).
// Aspetto da allineare ai componenti Atlas nella tappa Uniformità (U9).
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:atlaslantern_flutter/features/auth/providers/auth_controller.dart';
import 'package:atlaslantern_flutter/features/profile/domain/username_rules.dart';
import 'package:atlaslantern_flutter/features/profile/presentation/username_error_text.dart';
import 'package:atlaslantern_flutter/features/profile/providers/user_provider.dart';

class CreateUsernamePage extends ConsumerStatefulWidget {
  const CreateUsernamePage({super.key});

  @override
  ConsumerState<CreateUsernamePage> createState() =>
      _CreateUsernamePageState();
}

class _CreateUsernamePageState extends ConsumerState<CreateUsernamePage> {
  final usernameController = TextEditingController();
  String? error;
  bool loading = false;

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final username = usernameController.text;
    final problem = UsernameRules.check(username);
    if (problem != null) {
      setState(() => error = usernameErrorText(context.l10n, problem));
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await ref.read(userRepositoryProvider).createUsername(username: username);
    } on UsernameException catch (e) {
      if (!mounted) return;
      setState(() => error = usernameErrorText(context.l10n, e.error));
    } catch (e) {
      // Solo il tipo d'errore nel log, niente dati personali.
      debugPrint('ERRORE CREA USERNAME: ${e.runtimeType}');
      if (!mounted) return;
      setState(() => error = context.l10n.createUsernameSaveError);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.createUsernameTitle),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.l10n.createUsernameHeading,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: usernameController,
              maxLength: UsernameRules.maxLength,
              onChanged: (_) => setState(() => error = null),
              decoration: InputDecoration(
                hintText: context.l10n.authUsername,
                errorText: error,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              // Disattivato mentre salva: evita doppi invii.
              onPressed: loading ? null : _save,
              child: Text(context.l10n.commonContinue),
            ),
            // Via d'uscita: il router tiene qui chi non ha ancora l'username.
            TextButton(
              onPressed: () => ref.read(authControllerProvider).logout(),
              child: Text(context.l10n.commonExit),
            ),
          ],
        ),
      ),
    );
  }
}
