// RICERCA OVUNQUE — "Ricerche recenti" (mockup 28/12/2026): le ultime parole cercate, solo su
// questo dispositivo (recent_searches.dart). Un tocco le cerca di nuovo; "Cancella" le toglie
// tutte. Si vede solo con il campo vuoto e se ce n'è almeno una.
// Aree toccabili di almeno 48 px. Colori e spazi dai token del tema.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../data/recent_searches.dart';

class SearchRecentCard extends ConsumerWidget {
  const SearchRecentCard({super.key, required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider);
    if (recent.isEmpty) return const SizedBox.shrink();
    final p = context.atlas;
    final l10n = context.l10n;
    return AtlasCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.history, color: p.primary),
          const SizedBox(width: AtlasSpacing.sm),
          Expanded(
            child: Text(l10n.searchRecent, style: AtlasText.optionTitle.copyWith(color: p.textPrimary).withTitleFont(context)),
          ),
          TextButton(
            key: const Key('search-recent-clear'),
            style: TextButton.styleFrom(minimumSize: const Size(AtlasLayout.minTouchTarget, AtlasLayout.minTouchTarget)),
            onPressed: () => ref.read(recentSearchesProvider.notifier).clear(),
            child: Text(l10n.searchRecentClear),
          ),
        ]),
        Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
          for (final q in recent)
            ActionChip(
              key: Key('search-recent-$q'),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              label: Text(q),
              onPressed: () => onPick(q),
            ),
        ]),
        const SizedBox(height: AtlasSpacing.xs),
        Text(l10n.searchRecentNote, style: AtlasText.subtitle.copyWith(color: p.textMuted)),
      ]),
    );
  }
}
