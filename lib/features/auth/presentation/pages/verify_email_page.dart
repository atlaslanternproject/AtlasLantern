// Pagina "Verifica la tua email": "Ho verificato" ricontrolla, "Reinvia email" rimanda il link.
// Quando l'email risulta verificata il router porta avanti da solo (nessuna navigazione qui).
// 04/12/2026 (prove del proprietario: "l'email non arriva"):
// - mostra a CHI è stata mandata ("Abbiamo inviato un'email a x@y.it");
// - "Hai sbagliato indirizzo? Cambialo": stesso modulo di Account (ChangeEmailForm) in
//   un pop-up; il link arriva al nuovo indirizzo;
// - ogni errore di Firebase si vede nel riquadro unico con il CODICE (anche quello
//   dell'invio alla registrazione: verificationSendError);
// - stile Atlas: AtlasCard come il login, icona set_verifica_email nel blu del tema.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/layout/atlas_entry_page.dart';
import '../../../../core/widgets/layout/atlas_hero.dart';
import '../../../settings/presentation/widgets/account/change_email_form.dart';
import '../../providers/access_provider.dart';
import '../../providers/auth_controller.dart';

/// Dimensione dell'icona in cima (come l'immagine della pagina di accesso).
const double _iconSize = 64;

class VerifyEmailPage extends ConsumerStatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  ConsumerState<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends ConsumerState<VerifyEmailPage> {
  String? verifyError;
  String? verifyCode; // codice tecnico mostrato nel riquadro
  bool verifyInfo = false; // true = avviso (email reinviata), non errore

  @override
  void initState() {
    super.initState();
    // Invio della verifica fallito alla registrazione: lo si dice subito, con il codice.
    final code = verificationSendError;
    if (code != null) {
      verificationSendError = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _setMessage(context.l10n.verifyFailed, code: code);
      });
    }
  }

  void _setMessage(String message, {String? code, bool info = false}) => setState(() {
        verifyError = message;
        verifyCode = code;
        verifyInfo = info;
      });

  Future<void> checkVerification() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await user.reload();
    } catch (e) {
      // Dopo un cambio email Firebase chiude l'accesso: si rientra con il nuovo indirizzo.
      if (e is FirebaseAuthException && e.code == 'user-token-expired') {
        if (mounted) await showAtlasMessage(context, context.l10n.verifySignInAgain);
        await ref.read(authControllerProvider).logout();
        return;
      }
      _showError(e); // es. senza rete
      return;
    }
    if (FirebaseAuth.instance.currentUser?.emailVerified ?? false) {
      // Riascolta l'utente: il router vede l'email verificata e porta avanti.
      ref.invalidate(userChangesProvider);
    } else if (mounted) {
      _setMessage(context.l10n.verifyNotYet);
    }
  }

  Future<void> resendEmail() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await user.sendEmailVerification();
    } catch (e) {
      _showError(e);
      return;
    }
    if (mounted) _setMessage(context.l10n.verifyResent, info: true);
  }

  /// Messaggio a schermo per gli errori; nel log solo il codice.
  void _showError(Object e) {
    final code = e is FirebaseAuthException ? e.code : e.runtimeType.toString();
    debugPrint('ERRORE VERIFICA EMAIL: $code');
    if (!mounted) return;
    _setMessage(
      code == 'too-many-requests' ? context.l10n.verifyTooMany : context.l10n.verifyFailed,
      code: e is FirebaseAuthException ? 'auth/$code' : code,
    );
  }

  /// "Hai sbagliato indirizzo? Cambialo": modulo di Account in un pop-up.
  Future<void> _changeEmail(String? current) => showAtlasPopup<void>(
        context,
        (popupContext) => AtlasPopup(
          title: popupContext.l10n.verifyChangeTitle,
          content: ChangeEmailForm(currentEmail: current, hasPassword: true),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(popupContext),
              child: Text(popupContext.l10n.commonCancel),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final email = ref.watch(userChangesProvider).value?.email ??
        FirebaseAuth.instance.currentUser?.email;
    final body = AtlasText.body.copyWith(color: context.atlas.textSecondary);
    return AtlasEntryPage(
      heroAsset: AtlasHero.login,
      child: AtlasCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: AtlasIcon(AtlasIcons.setVerifyEmail,
                  color: context.atlas.emblemLine, size: _iconSize),
            ),
            const SizedBox(height: AtlasSpacing.md),
            Text(
              l10n.verifyTitle,
              textAlign: TextAlign.center,
              style: AtlasText.cardTitle.withTitleFont(context).copyWith(color: context.atlas.textPrimary),
            ),
            const SizedBox(height: AtlasSpacing.md),
            Text(l10n.verifySentTo(email ?? '—'), textAlign: TextAlign.center, style: body),
            const SizedBox(height: AtlasSpacing.sm),
            Text(l10n.verifyBody, textAlign: TextAlign.center, style: body),
            TextButton(
              onPressed: () => _changeEmail(email),
              child: Text(l10n.verifyWrongAddress, textAlign: TextAlign.center),
            ),
            const SizedBox(height: AtlasSpacing.sm),
            if (verifyError != null) ...[
              AtlasErrorBox(message: verifyError!, code: verifyCode, info: verifyInfo),
              const SizedBox(height: AtlasSpacing.md),
            ],
            AtlasPrimaryButton(text: l10n.verifyDone, onPressed: checkVerification),
            const SizedBox(height: AtlasSpacing.sm2),
            TextButton(onPressed: resendEmail, child: Text(l10n.verifyResend)),
            // Via d'uscita: il router tiene qui chi non ha verificato l'email.
            TextButton(
              onPressed: () => ref.read(authControllerProvider).logout(),
              child: Text(l10n.commonExit),
            ),
          ],
        ),
      ),
    );
  }
}
