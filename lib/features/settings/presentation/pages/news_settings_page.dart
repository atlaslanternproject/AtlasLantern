// Impostazioni > Informazioni > Novità: tutte le versioni con le loro novità,
// la più recente in alto, nella lingua dell'app (dal file changelog.json).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/changelog/changelog.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../widgets/settings_subpage.dart';

class NewsSettingsPage extends ConsumerWidget {
  const NewsSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final entries = ref.watch(changelogProvider).value ?? const [];
    final text = Theme.of(context).textTheme;
    return SettingsSubpage(
      title: l10n.infoNews,
      subtitle: l10n.infoNewsSubtitle,
      children: [
        for (final entry in entries)
          Container(
            padding: const EdgeInsets.all(AtlasSpacing.md),
            decoration: BoxDecoration(
              color: context.atlas.surface,
              borderRadius: BorderRadius.circular(AtlasRadius.md),
              border: Border.all(color: context.atlas.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.infoNewsEntryTitle(entry.version, entry.date),
                  style: text.titleMedium?.copyWith(
                    color: context.atlas.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AtlasSpacing.sm),
                for (final line in entry.linesFor(language))
                  Padding(
                    padding: const EdgeInsets.only(bottom: AtlasSpacing.xs),
                    child: Text(
                      '• $line',
                      style: text.bodyMedium
                          ?.copyWith(color: context.atlas.textMuted),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
