// Sottopagina Impostazioni > Notifiche (03/12/2026):
// - Avvisi nell'app (funzionanti): Novità dopo un aggiornamento; Nuova versione
//   disponibile (solo sito: su telefono gli aggiornamenti arrivano dallo store);
// - Notifiche push: "in arrivo" con le campagne;
// - Email di sicurezza: solo informazione (verifica dell'email, password
//   dimenticata, cambio email arrivano sempre: modelli di Firebase).
// Le scelte si salvano sul dispositivo (notification_provider.dart).
// 04/12/2026: tolto "Leggi tutte le novità" (c'è già in Informazioni > Versione);
// arrivano qui Vibrazione e Suoni, come sottopagine (feedback_settings_page.dart).
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../domain/notification_settings.dart';
import '../../provider/notification_provider.dart';
import '../widgets/settings_subpage.dart';

class NotificationSettingsPage extends ConsumerWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final n = ref.watch(notificationProvider);
    void save(NotificationSettings v) => ref.read(notificationProvider.notifier).update(v);
    Widget toggle(bool value, NotificationSettings Function(bool) change) => Switch(
          value: value,
          activeThumbColor: context.atlas.primary,
          onChanged: (on) => save(change(on)),
        );
    return SettingsSubpage(
      title: l10n.settingsNotifications,
      subtitle: l10n.settingsNotificationsSubtitle,
      children: [
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setNews,
          title: l10n.notifyWhatsNew,
          subtitle: l10n.notifyWhatsNewSubtitle,
          onTap: () => save(n.copyWith(whatsNew: !n.whatsNew)),
          trailing: toggle(n.whatsNew, (on) => n.copyWith(whatsNew: on)),
        ),
        if (kIsWeb)
          // Icona "nuova versione": manca tra quelle del proprietario (per ora Flutter).
          AtlasSettingsCard(
            icon: Icons.system_update_alt,
            title: l10n.notifyUpdate,
            subtitle: l10n.notifyUpdateSubtitle,
            onTap: () => save(n.copyWith(updateNotice: !n.updateNotice)),
            trailing: toggle(n.updateNotice, (on) => n.copyWith(updateNotice: on)),
          ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setVibration,
          title: l10n.gameplayVibration,
          subtitle: l10n.feedbackVibrationSubtitle,
          onTap: () => context.push(AppRoutes.vibrationSettings),
        ),
        AtlasSettingsCard(
          icon: Icons.volume_up_outlined, // icona "suoni": manca tra quelle del proprietario
          title: l10n.gameplaySounds,
          subtitle: l10n.feedbackSoundsSubtitle,
          onTap: () => context.push(AppRoutes.soundSettings),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setNotifications,
          title: l10n.notifyPush,
          subtitle: l10n.notifyPushSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setSecurity,
          title: l10n.notifySecurityEmails,
          subtitle: l10n.notifySecurityEmailsSubtitle,
        ),
      ],
    );
  }
}
