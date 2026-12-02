// Pagina di accesso con Google: apre la scelta dell'account e mostra l'attesa.
// Dopo l'accesso il router porta da solo a Home o a "Crea username":
// qui niente letture da Firestore e niente dati personali nei log.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/l10n/l10n_extension.dart';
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
            ? context.l10n.googleAuthBlocked
            : context.l10n.googleAuthFailed;
      });
    } catch (e) {
      debugPrint("GOOGLE AUTH ERROR: ${e.runtimeType}");
      if (!mounted) return;
      setState(() {
        error = context.l10n.googleAuthFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: error == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: AtlasSpacing.lg),
                  Text(
                    context.l10n.googleAuthInProgress,
                    style: AtlasText.lead,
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
                  const SizedBox(height: AtlasSpacing.md),
                  Text(error!),
                  const SizedBox(height: AtlasSpacing.lg),
                  ElevatedButton(
                    // Prima era sempre disattivato (onPressed: null).
                    onPressed: _login,
                    child: Text(context.l10n.commonRetry),
                  ),
                ],
              ),
      ),
    );
  }
}
