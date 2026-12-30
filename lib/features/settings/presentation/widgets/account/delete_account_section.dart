// Contenuto della card "Elimina account" (come AmaterasuTrip): avviso, password
// attuale (o conferma con Google per chi entra solo con Google), pulsante rosso
// e dialogo di conferma finale. Usa AuthController.deleteAccount (S13).
// Visibile solo con le regole S13 pubblicate (FeatureFlags.accountRulesPublished).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/inputs/atlas_password_field.dart';
import '../../../../../core/config/feature_flags.dart';
import '../../../../auth/domain/account_deletion.dart';
import '../../../../auth/providers/auth_controller.dart';
import '../../../../characters/providers/character_providers.dart';
import '../../../../characters/providers/portrait_providers.dart';
import '../../../../profile/providers/profile_photo_provider.dart';
import '../../../domain/account_access.dart';
import '../../../provider/settings_reset.dart';

class DeleteAccountSection extends ConsumerStatefulWidget {
  const DeleteAccountSection({super.key, required this.hasPassword});
  final bool hasPassword;

  @override
  ConsumerState<DeleteAccountSection> createState() =>
      _DeleteAccountSectionState();
}

class _DeleteAccountSectionState extends ConsumerState<DeleteAccountSection> {
  final _password = TextEditingController();
  String? _error;
  bool _deleting = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<bool> _confirm() {
    final l10n = context.l10n;
    return showAtlasConfirm(
      context,
      iconAsset: AtlasIcons.setDeleteAccount,
      title: l10n.accountDeleteConfirmTitle,
      message: l10n.accountDeleteConfirmBody,
      confirmText: l10n.accountDeleteConfirmYes,
      destructive: true,
    );
  }

  Future<void> _delete() async {
    if (!await _confirm() || !mounted) return;
    setState(() {
      _deleting = true;
      _error = null;
    });
    // Preso PRIMA: dopo l'eliminazione la pagina può chiudersi (router → login).
    final container = ProviderScope.containerOf(context, listen: false);
    final portraits = ref.read(deleteMyPortraitsProvider), photo = ref.read(profilePhotoRepositoryProvider);
    try {
      await ref.read(authControllerProvider).deleteAccount(
            password: widget.hasPassword ? _password.text : null,
            // F5.2: prima del profilo si cancellano i personaggi (regole pubblicate).
            deleteCharacters: FeatureFlags.characterRulesPublished
                ? ref.read(deleteMyCharactersProvider)
                : null,
            // Con il ritratto attivo si cancella anche la foto su Storage.
            // e i ritratti dei personaggi (se l'interruttore è acceso).
            deleteExtraData: () async {
              await portraits();
              if (FeatureFlags.profilePhotoEnabled) await photo.deletePhoto();
            },
          );
      // Anche le preferenze e lo storico sul dispositivo (scelta del 04/12/2026).
      await clearDeviceDataAfterDeletion(container);
      // Il router porta al login appena l'utente non c'è più.
    } on AccountOfflineException {
      // F5.2: senza rete non si parte e non si cancella niente.
      if (mounted) setState(() => _error = context.l10n.accountDeleteOffline);
    } on FirebaseAuthException catch (e) {
      debugPrint('ELIMINA ACCOUNT ERRORE: ${e.code}');
      if (!mounted) return;
      final l10n = context.l10n;
      setState(() => _error = switch (passwordErrorFromCode(e.code)) {
            PasswordChangeError.wrongCurrent => l10n.accountPasswordWrong,
            PasswordChangeError.tooManyRequests => l10n.accountPasswordTooMany,
            _ => l10n.accountDeleteError,
          });
    } catch (e) {
      debugPrint('ELIMINA ACCOUNT ERRORE: ${e.runtimeType}');
      if (mounted) setState(() => _error = context.l10n.accountDeleteError);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.accountDeleteWarning,
            style: TextStyle(color: context.atlas.textSecondary)),
        const SizedBox(height: AtlasSpacing.md),
        if (widget.hasPassword)
          AtlasPasswordField(
            hintText: l10n.accountPasswordCurrent,
            controller: _password,
          )
        else
          Text(l10n.accountDeleteGoogleNote,
              style: TextStyle(color: context.atlas.textMuted)),
        if (_error != null) ...[
          const SizedBox(height: AtlasSpacing.sm),
          AtlasErrorBox(message: _error!),
        ],
        const SizedBox(height: AtlasSpacing.md),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: context.atlas.errorStrong,
            foregroundColor: context.atlas.readableOn(context.atlas.errorStrong),
          ),
          onPressed: _deleting ? null : _delete,
          child: Text(l10n.accountDeleteButton),
        ),
      ],
    );
  }
}
