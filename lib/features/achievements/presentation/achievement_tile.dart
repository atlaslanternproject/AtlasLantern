// Q11-6 — Una riga della pagina Traguardi (modello Traguardi.dc.html): cerchio con il
// simbolo, nome, descrizione o data, barra di avanzamento per i traguardi "a conteggio",
// a destra spunta (ottenuto), conteggio o "In arrivo". Colori solo dai token del tema
// (oro = ottenuto, come nel modello). Testo sempre su un riquadro pieno.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../domain/achievement.dart';
import 'achievement_texts.dart';

class AchievementTile extends StatelessWidget {
  const AchievementTile({super.key, required this.achievement, this.earnedOn, this.progress = 0});

  final Achievement achievement;

  /// Data già scritta nel formato dell'utente; null = non ancora ottenuto.
  final String? earnedOn;

  /// Avanzamento (es. voci aperte) per i traguardi con goal > 1.
  final int progress;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas, l = context.l10n, a = achievement;
    final got = earnedOn != null;
    final ring = got ? p.gold : p.textMuted;
    final count = a.available && !got && a.goal > 1;
    final status = !a.available
        ? l.commonComingSoonShort
        : got
            ? l.achievementGot
            : count
                ? l.achievementProgress(progress, a.goal)
                : l.achievementNotYet;
    return Semantics(
      container: true,
      label: '${achievementName(l, a)}. ${achievementDescription(l, a)}. $status',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 68),
        padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm2, vertical: AtlasSpacing.sm2),
        decoration: BoxDecoration(
          color: Color.alphaBlend((got ? p.gold : p.textPrimary).withValues(alpha: got ? .12 : .04), p.surface),
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          border: Border.all(color: got ? p.gold.withValues(alpha: .6) : p.border),
        ),
        child: Row(children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ring, width: 2)),
            child: AchievementGlyph(achievement: a, color: got ? p.gold : p.textSecondary),
          ),
          const SizedBox(width: AtlasSpacing.sm2),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(achievementName(l, a), style: AtlasText.optionTitle.copyWith(color: p.textPrimary)),
              Text(got ? l.achievementGotOn(earnedOn!) : achievementDescription(l, a),
                  style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
              if (count) ...[
                const SizedBox(height: AtlasSpacing.xs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AtlasSpacing.xs),
                  child: LinearProgressIndicator(
                    value: (progress / a.goal).clamp(0.0, 1.0),
                    minHeight: 6,
                    color: p.primary,
                    backgroundColor: p.textPrimary.withValues(alpha: .15),
                  ),
                ),
              ],
            ]),
          ),
          const SizedBox(width: AtlasSpacing.sm),
          if (got)
            Icon(Icons.check, color: p.success, size: 24)
          else
            Text(a.available && count ? l.achievementProgress(progress, a.goal) : status,
                style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
        ]),
      ),
    );
  }
}
