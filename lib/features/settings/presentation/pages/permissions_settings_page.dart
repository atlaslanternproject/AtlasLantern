// Sottopagina Impostazioni > Permessi (nel menu principale dal 03/12/2026) (come la pagina di AmaterasuTrip):
// spiega quali permessi usa l'app, a cosa servono e come riattivarli se negati.
// Solo testi fissi (file di traduzione). La richiesta vera è in core/media/pick_image_flow.dart.
// Se in futuro si usa un permesso nuovo: aggiungere qui una card con il suo testo.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../widgets/settings_subpage.dart';

class PermissionsSettingsPage extends StatelessWidget {
  const PermissionsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget card(IconData icon, String title, String subtitle, String body) =>
        AtlasSettingsCard(
          icon: icon,
          title: title,
          subtitle: subtitle,
          expanded: true,
          children: [
            Text(body, style: TextStyle(color: context.atlas.textSecondary)),
          ],
        );
    return SettingsSubpage(
      title: l10n.dataPermissions,
      subtitle: l10n.permissionsIntro,
      children: [
        card(Icons.photo_library_outlined, l10n.permissionsPhotos,
            l10n.permissionsPhotosSubtitle, l10n.permissionsPhotosBody),
        card(Icons.photo_camera_outlined, l10n.permissionsCamera,
            l10n.permissionsCameraSubtitle, l10n.permissionsCameraBody),
        card(Icons.notifications_none_outlined, l10n.permissionsNotifications,
            l10n.permissionsNotificationsSubtitle, l10n.permissionsNotificationsBody),
        card(Icons.location_off_outlined, l10n.permissionsLocation,
            l10n.permissionsLocationSubtitle, l10n.permissionsLocationBody),
        card(Icons.settings_outlined, l10n.permissionsReenable,
            l10n.permissionsReenableSubtitle, l10n.permissionsReenableBody),
      ],
    );
  }
}
