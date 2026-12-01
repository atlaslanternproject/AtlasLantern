// Pagina "Verifica la tua email": "Ho verificato" ricontrolla, "Reinvia email" rimanda il link.
// Quando l'email risulta verificata il router porta avanti da solo (nessuna navigazione qui).
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_palette.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/layout/atlas_background.dart';
import '../../../../core/widgets/layout/atlas_hero.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../providers/access_provider.dart';
import '../../providers/auth_controller.dart';
class VerifyEmailPage extends ConsumerStatefulWidget {
  const VerifyEmailPage({
    super.key,
  });
  @override
  ConsumerState<VerifyEmailPage> createState() =>
      _VerifyEmailPageState();
}
class _VerifyEmailPageState
    extends ConsumerState<VerifyEmailPage> {
  String? verifyError;
  Future<void> checkVerification() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }
    try {
      await user.reload();
    } catch (e) {
      // Es. senza rete: prima l'errore non si vedeva.
      _showError(e);
      return;
    }
    final updatedUser =
        FirebaseAuth.instance.currentUser;
    if (updatedUser?.emailVerified ?? false) {
      // Riascolta l'utente: il router vede l'email verificata e porta avanti.
      ref.invalidate(userChangesProvider);
    } else {
      if (!mounted) return;
      setState(() {
        verifyError =
            "⚠️ La pergamena non risulta ancora firmata. Controlla la tua email.";
      });
    }
  }
  Future<void> resendEmail() async {
    final user =
        FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }
    try {
      await user.sendEmailVerification();
    } catch (e) {
      _showError(e);
      return;
    }
    if (!mounted) return;
    setState(() {
      verifyError =
          "📜 Nuova pergamena inviata. Controlla la tua casella email.";
    });
  }
  /// Messaggio a schermo per gli errori; nel log solo il codice.
  void _showError(Object e) {
    final code = e is FirebaseAuthException ? e.code : e.runtimeType.toString();
    debugPrint("ERRORE VERIFICA EMAIL: $code");
    if (!mounted) return;
    setState(() {
      verifyError = code == 'too-many-requests'
          ? "⚠️ Troppi tentativi. Riprova tra qualche minuto."
          : "⚠️ Operazione non riuscita. Controlla la connessione e riprova.";
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AtlasBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const AtlasHero(),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: context.atlas.panelSurface,
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.mark_email_read_outlined,
                          color: context.atlas.warning,
                          size: 72,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          "Verifica il tuo indirizzo email",
                          textAlign:
                              TextAlign.center,
                          style: TextStyle(
                            color: context.atlas.textPrimary,
                            fontSize: 26,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          "Abbiamo inviato una email di verifica al tuo indirizzo.\n\nAprila e conferma il tuo account prima di entrare nella Taverna.",
                          textAlign:
                              TextAlign.center,
                          style: TextStyle(
                            color: context.atlas.textSecondary,
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (verifyError != null) ...[
                          Container(
                            padding:
                                const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: context.atlas.errorBase.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius:
                                  BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    context.atlas.error.withValues(
                                      alpha: 0.40,
                                    ),
                              ),
                            ),
                            child: Text(
                              verifyError!,
                              style:
                                  TextStyle(
                                    color: context.atlas.textPrimary,
                                  ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        AtlasPrimaryButton(
                          text:
                              "Ho verificato",
                          onPressed:
                              checkVerification,
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed:
                              resendEmail,
                          child: const Text(
                            "Reinvia email",
                          ),
                        ),
                        // Via d'uscita (es. email sbagliata): il router
                        // tiene qui chi non ha verificato l'email.
                        TextButton(
                          onPressed: () =>
                              ref.read(authControllerProvider).logout(),
                          child: const Text(
                            "Esci",
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}