// Pagina di accesso con Google: apre la scelta dell'account e mostra l'attesa.
// Dopo l'accesso il router porta da solo a Home o a "Crea username":
// qui niente letture da Firestore e niente dati personali nei log.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_palette.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/features/auth/providers/auth_controller.dart';

class GoogleAuth extends ConsumerStatefulWidget {
  const GoogleAuth({super.key});

  @override
  ConsumerState<GoogleAuth> createState() => _GoogleAuthState();
}

class _GoogleAuthState extends ConsumerState<GoogleAuth> {
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _login());
  }

  Future<void> _login() async {
    setState(() => error = null);
    try {
      final credential =
          await ref.read(authControllerProvider).loginWithGoogle();
      if (!mounted) return;
      // Finestra di Google chiusa senza scegliere: si torna al login.
      if (credential == null) context.go(AppRoutes.login);
    } on FirebaseAuthException catch (e) {
      debugPrint("GOOGLE AUTH ERROR: ${e.code}");
      if (!mounted) return;
      setState(() {
        // Sul web il browser può bloccare la finestra: "Riprova" è un clic, quindi funziona.
        error = e.code == 'popup-blocked'
            ? "Il browser ha bloccato la finestra di Google. Premi Riprova."
            : "Impossibile completare l'accesso con Google.";
      });
    } catch (e) {
      debugPrint("GOOGLE AUTH ERROR: ${e.runtimeType}");
      if (!mounted) return;
      setState(() {
        error = "Impossibile completare l'accesso con Google.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: error == null
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 24),
                  Text(
                    "Accesso con Google...",
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: context.atlas.errorBase,
                  ),
                  const SizedBox(height: 16),
                  Text(error!),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    // Prima era sempre disattivato (onPressed: null).
                    onPressed: _login,
                    child: const Text("Riprova"),
                  ),
                ],
              ),
      ),
    );
  }
}
