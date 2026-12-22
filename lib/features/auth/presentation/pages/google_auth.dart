// Pagina di accesso con Google: apre la scelta dell'account e mostra l'attesa.
// Computer e app: finestra di Google (popup / google_sign_in).
// Sito da telefono: si va alla pagina di Google (google_web_mode.dart). Il ritorno si
// legge all'avvio (google_redirect_startup.dart); un errore lo mostra il riquadro di
// accesso. Una chiave sul dispositivo ricorda "partito verso Google".
// Dopo l'accesso il router porta da solo a Home o a "Crea username":
// qui niente letture da Firestore e niente dati personali nei log.
// In caso di errore: riquadro unico (AtlasErrorBox) con il CODICE tecnico (es. auth/...).
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/features/auth/data/google_web_mode.dart';
import 'package:atlaslantern_flutter/features/auth/providers/auth_controller.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../core/widgets/brand/atlas_loader.dart';

class GoogleAuth extends ConsumerStatefulWidget {
  const GoogleAuth({super.key});

  @override
  ConsumerState<GoogleAuth> createState() => _GoogleAuthState();
}

class _GoogleAuthState extends ConsumerState<GoogleAuth> {
  String? error;
  String? errorCode; // codice tecnico mostrato nel riquadro di errore

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _login());
  }

  Future<void> _login() async {
    setState(() => error = null);
    try {
      if (googleUsesRedirect) {
        await _loginWithRedirect();
        return;
      }
      final credential =
          await ref.read(authControllerProvider).loginWithGoogle();
      if (!mounted) return;
      // Finestra di Google chiusa senza scegliere: si torna al login.
      if (credential == null) context.go(AppRoutes.login);
    } catch (e) {
      _showError(e);
    }
  }

  /// Sito da telefono: andata verso Google (il ritorno si legge all'avvio).
  Future<void> _loginWithRedirect() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(googleRedirectPendingKey, true);
    try {
      await ref.read(authControllerProvider).startGoogleRedirect();
    } catch (_) {
      await prefs.remove(googleRedirectPendingKey); // non è partito: niente da aspettare
      rethrow;
    }
  }

  void _showError(Object e) {
    final code = e is FirebaseException ? 'auth/${e.code}' : e.runtimeType.toString();
    debugPrint('GOOGLE AUTH ERROR: $code');
    if (!mounted) return;
    setState(() {
      // Sul web il browser può bloccare la finestra: "Riprova" è un clic, quindi funziona.
      errorCode = code;
      error = code == 'auth/popup-blocked'
          ? context.l10n.googleAuthBlocked
          : context.l10n.googleAuthFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AtlasSpacing.lg),
          child: error == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AtlasLoader(),
                    const SizedBox(height: AtlasSpacing.lg),
                    Text(context.l10n.googleAuthInProgress, style: AtlasText.lead),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AtlasLayout.formMaxWidth),
                      child: AtlasErrorBox(message: error!, code: errorCode),
                    ),
                    const SizedBox(height: AtlasSpacing.lg),
                    ElevatedButton(
                      onPressed: _login,
                      child: Text(context.l10n.commonRetry),
                    ),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.login),
                      child: Text(context.l10n.commonBack),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
