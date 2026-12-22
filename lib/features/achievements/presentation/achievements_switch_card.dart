// Q11-6 (09/12/2026) — Interruttore "Avvisi dei traguardi" in Impostazioni > Gameplay.
// Spento = Lucien non annuncia più i traguardi; si segnano lo stesso (si vedono in
// Profilo > Traguardi). Salvato sul dispositivo (achievements_provider.dart).
import 'package:flutter/material.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/widgets/settings/atlas_settings_card.dart';
import '../provider/achievements_provider.dart';

class AchievementsSwitchCard extends ConsumerWidget {
  const AchievementsSwitchCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final on = ref.watch(achievementsProvider.select((s) => s.enabled));
    final c = ref.read(achievementsProvider.notifier);
    return AtlasSettingsCard(
      iconAsset: AtlasIcons.setAchievements,
      title: l.achievementsSwitch,
      subtitle: l.achievementsSwitchSubtitle,
      onTap: () => c.setEnabled(!on),
      trailing: Switch(
        key: const Key('achievements-switch'),
        value: on,
        activeThumbColor: context.atlas.primary,
        onChanged: c.setEnabled,
      ),
    );
  }
}
