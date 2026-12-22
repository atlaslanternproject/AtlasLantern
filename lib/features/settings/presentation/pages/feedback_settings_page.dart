// Sottopagine Impostazioni > Notifiche > Vibrazione e > Suoni (04/12/2026), UNA pagina
// per entrambe ([sound]): interruttore generale + uno per tipo con il pulsante "Prova".
// Salvate solo sul dispositivo (feedback_provider.dart). Tipi futuri "in arrivo".
// - Vibrazione: schemi in core/feedback/atlas_haptics.dart; se il dispositivo non vibra
//   (computer, app Windows, iPhone dal sito) la pagina lo dice in alto.
// - Suoni: spenti di base; i file audio non ci sono ancora (da scegliere: licenza),
//   quindi "Prova" dice "in arrivo". Le scelte si salvano già.
// Icone dei tipi e dei suoni: mancano tra quelle del proprietario (per ora Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/feedback/atlas_haptics.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../core/widgets/feedback/coming_soon.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../domain/feedback_settings.dart';
import '../../provider/feedback_provider.dart';
import '../widgets/settings_subpage.dart';

class FeedbackSettingsPage extends ConsumerWidget {
  const FeedbackSettingsPage({super.key, required this.sound});

  /// true = Suoni, false = Vibrazione.
  final bool sound;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final f = ref.watch(feedbackProvider);
    void save(FeedbackSettings v) => ref.read(feedbackProvider.notifier).update(v);
    final masterOn = sound ? f.sounds : f.vibration;
    // onChanged null = interruttore spento e non toccabile (generale spento).
    Widget toggle(bool value, ValueChanged<bool>? onChanged) => Switch(
          value: value,
          activeThumbColor: context.atlas.primary,
          onChanged: onChanged,
        );
    final rows = <(String, IconData, String, String)>[
      (FeedbackSettings.typeCritical, Icons.auto_awesome, l10n.feedbackCritical, l10n.feedbackCriticalPattern),
      (FeedbackSettings.typeFumble, Icons.heart_broken_outlined, l10n.feedbackFumble, l10n.feedbackFumblePattern),
      (FeedbackSettings.typeDamage, Icons.local_fire_department_outlined, l10n.feedbackDamage, l10n.feedbackDamagePattern),
      (FeedbackSettings.typeTap, Icons.touch_app_outlined, l10n.feedbackTap, l10n.feedbackTapPattern),
    ];
    return SettingsSubpage(
      title: sound ? l10n.gameplaySounds : l10n.gameplayVibration,
      subtitle: sound ? l10n.feedbackSoundsSubtitle : l10n.feedbackVibrationSubtitle,
      children: [
        if (sound)
          AtlasErrorBox(message: l10n.feedbackSoundsLater, info: true)
        else if (!vibrationAvailable)
          AtlasErrorBox(message: l10n.feedbackVibrationUnavailable, info: true),
        AtlasSettingsCard(
          icon: sound ? Icons.volume_up_outlined : null,
          iconAsset: sound ? null : AtlasIcons.setVibration,
          title: sound ? l10n.feedbackAllSounds : l10n.feedbackAllVibrations,
          subtitle: masterOn ? l10n.feedbackOn : l10n.feedbackOff,
          onTap: () => save(sound ? f.copyWith(sounds: !masterOn) : f.copyWith(vibration: !masterOn)),
          trailing: toggle(masterOn,
              (on) => save(sound ? f.copyWith(sounds: on) : f.copyWith(vibration: on))),
        ),
        for (final (type, icon, title, pattern) in rows)
          AtlasSettingsCard(
            icon: icon,
            title: title,
            subtitle: sound ? l10n.feedbackSoundPattern : pattern,
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                tooltip: l10n.feedbackTry(title),
                icon: const Icon(Icons.play_circle_outline),
                color: context.atlas.primary,
                onPressed: sound
                    ? () => showComingSoon(context, message: l10n.feedbackSoundsLater)
                    : (vibrationAvailable ? () => playHaptic(type) : null),
              ),
              toggle(
                (sound ? f.plays(type) : f.vibrates(type)),
                masterOn ? (on) => save(f.toggleType(type, on: on, sound: sound)) : null,
              ),
            ]),
          ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setTurn,
          title: l10n.feedbackFutureTurn,
          subtitle: l10n.feedbackFutureSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setLevelUp,
          title: l10n.feedbackFutureLevelUp,
          subtitle: l10n.feedbackFutureSubtitle,
          comingSoon: true,
        ),
      ],
    );
  }
}
