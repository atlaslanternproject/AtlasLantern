// Q11-6 (09/12/2026) — Pagina Traguardi (Torre > Profilo > Traguardi), modello
// Traguardi.dc.html: prima quelli ottenuti, poi quelli da ottenere, poi gli "in arrivo".
// Avanzamento di "Topo di biblioteca": voci aperte del compendio (CompendiumHistory.opened).
// Se gli avvisi sono spenti (Gameplay) una nota lo dice: i traguardi si segnano lo stesso.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../compendium/providers/compendium_choices_providers.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../settings/presentation/widgets/settings_subpage.dart';
import '../../settings/provider/regional_provider.dart';
import '../domain/achievement.dart';
import '../provider/achievements_provider.dart';
import 'achievement_tile.dart';

class AchievementsPage extends ConsumerWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(achievementsProvider);
    final opened = ref.watch(compendiumHistoryProvider.select((h) => h.opened.length));
    final formats = ref.watch(atlasFormatsProvider);
    int rank(Achievement a) => s.has(a) ? 0 : (a.available ? 1 : 2);
    final list = [...Achievement.values]..sort((a, b) => rank(a).compareTo(rank(b)));
    return SettingsSubpage(
      title: l.achievementsTitle,
      subtitle: l.achievementsSubtitle,
      children: [
        if (!s.enabled)
          Text(l.achievementsOffNote, style: AtlasText.subtitle.copyWith(color: context.atlas.textSecondary)),
        for (final a in list)
          AchievementTile(
            key: Key('achievement-${a.key}'),
            achievement: a,
            earnedOn: s.unlocked[a] == null ? null : formats.date(s.unlocked[a]!),
            progress: a == Achievement.bookworm ? opened : 0,
          ),
      ],
    );
  }
}
