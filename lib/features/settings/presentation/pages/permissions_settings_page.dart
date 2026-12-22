// Sottopagina Impostazioni > Permessi (nel menu principale dal 03/12/2026) (come la pagina di AmaterasuTrip):
// per ogni permesso lo STATO (permission_status_row.dart: sul sito quello vero del
// browser, nell'app cosa chiede davvero l'app) e a cosa serve. In fondo
// "Apri impostazioni del dispositivo" (core/platform/device_settings.dart); sul
// sito non si può aprire dal codice: la card spiega il lucchetto del browser.
// Testi fissi nei file di traduzione. La richiesta vera è in core/media/pick_image_flow.dart.
// Se in futuro si usa un permesso nuovo: aggiungere qui una card con il suo testo.
// 04/12/2026: card chiuse all'apertura (una aperta alla volta), icona su ogni riga.
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/platform/device_settings.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../widgets/permissions/permission_status_row.dart';
import '../widgets/settings_subpage.dart';

class PermissionsSettingsPage extends StatefulWidget {
  const PermissionsSettingsPage({super.key});

  @override
  State<PermissionsSettingsPage> createState() => _PermissionsSettingsPageState();
}

class _PermissionsSettingsPageState extends State<PermissionsSettingsPage> {
  // Una sola card aperta alla volta; all'inizio tutte chiuse.
  String? _open;

  Future<void> _openSettings(BuildContext context) async {
    final l10n = context.l10n;
    if (!await openDeviceSettings() && context.mounted) {
      await showAtlasMessage(context, l10n.permissionsReenableBody, iconAsset: AtlasIcons.setPermissions);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget card(String asset, String title, String subtitle, String body, Widget status) =>
        AtlasSettingsCard(
          iconAsset: asset,
          title: title,
          subtitle: subtitle,
          expanded: _open == title,
          onTap: () => setState(() => _open = _open == title ? null : title),
          children: [
            status,
            const SizedBox(height: AtlasSpacing.sm),
            Text(body, style: TextStyle(color: context.atlas.textSecondary)),
          ],
        );
    return SettingsSubpage(
      title: l10n.dataPermissions,
      subtitle: l10n.permissionsIntro,
      children: [
        card(AtlasIcons.setGallery, l10n.permissionsPhotos,
            l10n.permissionsPhotosSubtitle, l10n.permissionsPhotosBody,
            PermissionStatusRow(appText: l10n.permStatePicker, webText: l10n.permStateFileWindow)),
        card(AtlasIcons.setCamera, l10n.permissionsCamera,
            l10n.permissionsCameraSubtitle, l10n.permissionsCameraBody,
            PermissionStatusRow(appText: l10n.permStateAskedWhenUsed, browserName: 'camera')),
        card(AtlasIcons.setNotifications, l10n.permissionsNotifications,
            l10n.permissionsNotificationsSubtitle, l10n.permissionsNotificationsBody,
            PermissionStatusRow(appText: l10n.permStateNotUsed, browserName: 'notifications')),
        card(AtlasIcons.setVibration, l10n.permissionsVibration,
            l10n.permissionsVibrationSubtitle, l10n.permissionsVibrationBody,
            PermissionStatusRow(appText: l10n.permStateNoneNeeded, webText: l10n.permStateBrowserDepends)),
        card(AtlasIcons.setLocation, l10n.permissionsLocation,
            l10n.permissionsLocationSubtitle, l10n.permissionsLocationBody,
            PermissionStatusRow(appText: l10n.permStateNotUsed, webText: l10n.permStateNotUsed)),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setPermissionDenied,
          title: kIsWeb ? l10n.permissionsReenable : l10n.permissionsOpenDevice,
          subtitle: kIsWeb ? l10n.permissionsBrowserLock : l10n.permissionsOpenDeviceSubtitle,
          onTap: kIsWeb ? null : () => _openSettings(context),
        ),
      ],
    );
  }
}
