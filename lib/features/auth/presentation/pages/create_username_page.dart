// Pagina "Crea username": per chi entra con Google o non ha ancora il nome.
// Stesso aspetto dell'accesso (approvato il 02/12/2026): immagine d'ingresso,
// riquadro AtlasCard con titolo 26 (AtlasText.cardTitle), campo, riquadro di errore
// unico (AtlasErrorBox), pulsante principale ed "Esci".
// Regole del nome in features/profile/domain/username_rules.dart.
// Dopo il salvataggio il router porta da solo alla Home (nessuna navigazione qui).
// 22/12/2026: se l'eliminazione dell'account si è fermata a metà su questo dispositivo, al
// posto del campo c'è InterruptedDeletionCard (finisci l'eliminazione o tieni l'account).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:atlaslantern_flutter/features/auth/providers/auth_controller.dart';
import 'package:atlaslantern_flutter/features/auth/presentation/widgets/interrupted_deletion_card.dart';
import 'package:atlaslantern_flutter/features/auth/providers/deletion_pending_provider.dart';
import 'package:atlaslantern_flutter/features/profile/domain/username_rules.dart';
import 'package:atlaslantern_flutter/features/profile/presentation/username_error_text.dart';
import 'package:atlaslantern_flutter/features/profile/providers/user_provider.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../core/widgets/inputs/atlas_text_field.dart';
import '../../../../core/widgets/layout/atlas_entry_page.dart';
import '../../../../core/widgets/layout/atlas_hero.dart';

class CreateUsernamePage extends ConsumerStatefulWidget {
  const CreateUsernamePage({super.key});

  @override
  ConsumerState<CreateUsernamePage> createState() => _CreateUsernamePageState();
}

class _CreateUsernamePageState extends ConsumerState<CreateUsernamePage> {
  final usernameController = TextEditingController();
  String? error;
  String? errorCode; // codice tecnico (solo per errori imprevisti)
  bool loading = false;

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (loading) return; // evita doppi invii
    final username = usernameController.text;
    final problem = UsernameRules.check(username);
    if (problem != null) {
      setState(() {
        error = usernameErrorText(context.l10n, problem);
        errorCode = null;
      });
      return;
    }
    setState(() {
      loading = true;
      error = null;
      errorCode = null;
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
      setState(() {
        error = context.l10n.createUsernameSaveError;
        errorCode = e.runtimeType.toString();
      });
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final interrupted = ref.watch(deletionPendingProvider).value ?? false;
    return AtlasEntryPage(
      heroAsset: AtlasHero.login,
      child: AtlasCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (interrupted) const InterruptedDeletionCard() else ..._form(context),
            const SizedBox(height: AtlasSpacing.sm),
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

  List<Widget> _form(BuildContext context) => [
    Text(
      context.l10n.createUsernameHeading,
      style: AtlasText.cardTitle.withTitleFont(context).copyWith(color: context.atlas.textPrimary),
    ),
    const SizedBox(height: AtlasSpacing.lg),
    AtlasTextField(
      hintText: context.l10n.authUsername,
      controller: usernameController,
      prefixIcon: Icons.person_outline,
      maxLength: UsernameRules.maxLength,
      onChanged: (_) => setState(() {
        error = null;
        errorCode = null;
      }),
    ),
    const SizedBox(height: AtlasSpacing.sm),
    if (error != null) ...[AtlasErrorBox(message: error!, code: errorCode), const SizedBox(height: AtlasSpacing.md)],
    AtlasPrimaryButton(text: context.l10n.commonContinue, loading: loading, onPressed: _save),
  ];
}
