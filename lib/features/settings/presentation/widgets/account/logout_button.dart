// Pulsante "Logout" in fondo al menu delle impostazioni, con conferma nel pop-up
// comune (atlas_popup.dart). Esce tramite il controller (come AmaterasuTrip):
// chiude anche Google sul telefono. Dopo l'uscita il router riporta al login.
// Testi nei file di traduzione (logout…, commonExit).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../auth/providers/auth_controller.dart';
import 'unsynced_logout.dart';

class LogoutButton extends ConsumerWidget {
  const LogoutButton({super.key});

  Future<void> _confirmAndLogout(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    // Controller preso PRIMA di aprire il pop-up.
    final controller = ref.read(authControllerProvider);
    final ok = await showAtlasConfirm(
      context,
      iconAsset: AtlasIcons.setLogout,
      title: l10n.logoutTitle,
      message: l10n.logoutBody,
      confirmText: l10n.commonExit,
      cancelText: l10n.logoutStay,
      destructive: true,
    );
    // F5.2: avviso se ci sono modifiche non ancora online (unsynced_logout.dart).
    if (!ok || !context.mounted || !await confirmUnsyncedLogout(context, controller)) return;
    await controller.logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: AtlasIcon(AtlasIcons.setLogout, color: context.atlas.error),
      title: Text(
        context.l10n.logoutButton,
        style: TextStyle(
          color: context.atlas.error,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () => _confirmAndLogout(context, ref),
    );
  }
}
