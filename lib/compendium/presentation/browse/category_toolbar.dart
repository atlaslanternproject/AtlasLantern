// COMPENDIO — comandi in cima all'elenco di una categoria (Q11-3): ordinamento,
// carte/elenco, schede Consigliati per <classe> / Scelti da me / Tutti e la legenda
// (★ = scelto da me). Le scelte si salvano subito (compendiumChoicesProvider).
// "Consigliati" compare solo se le voci hanno delle classi (es. incantesimi).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../domain/compendium_choices.dart';
import '../../domain/entry_sort.dart';
import '../../providers/compendium_choices_providers.dart';

class CategoryToolbar extends ConsumerWidget {
  const CategoryToolbar({super.key, required this.hasClasses});

  /// true = le voci hanno delle classi: c'è la scheda "Consigliati".
  final bool hasClasses;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final c = ref.watch(compendiumChoicesProvider);
    void save(CompendiumChoices next) => ref.read(compendiumChoicesProvider.notifier).update(next);
    final cls = c.filters.cls;
    final tabs = [
      if (hasClasses)
        ButtonSegment(
          value: CompendiumTab.recommended,
          label: Text(
            cls == null
                ? l10n.compTabRecommended
                : l10n.compTabRecommendedFor(l10n.compClassName(cls)),
          ),
        ),
      ButtonSegment(
        value: CompendiumTab.mine,
        label: Text(l10n.compTabMine),
        icon: const Icon(Icons.star, size: 18),
      ),
      ButtonSegment(value: CompendiumTab.all, label: Text(l10n.compTabAll)),
    ];
    final tab = !hasClasses && c.tab == CompendiumTab.recommended ? CompendiumTab.all : c.tab;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // Ordina a sinistra, vista a destra
          children: [
            // Flexible + "…": su un telefono stretto con il testo grande la scritta
            // "Ordina: …" si accorcia invece di uscire dalla riga (22/12/2026).
            Flexible(
              child: PopupMenuButton<EntrySort>(
                key: const Key('compendium-sort'),
                // Niente fumetto al passaggio del mouse: copriva la riga sotto (prove del
                // 09/12/2026). La parola "Ordina" è scritta nel pulsante.
                tooltip: '',
                initialValue: c.sort,
                color: p.raisedSurface,
                onSelected: (s) => save(c.copyWith(sort: s)),
                itemBuilder: (_) => [
                  for (final s in EntrySort.values)
                    PopupMenuItem(value: s, child: Text(l10n.compSortName(s.name))),
                ],
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.sort, color: p.primary),
                      const SizedBox(width: AtlasSpacing.xs),
                      Flexible(
                        child: Text(
                          l10n.compSortBy(l10n.compSortName(c.sort.name)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AtlasText.body.copyWith(color: p.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              key: const Key('compendium-view'),
              tooltip: c.grid ? l10n.compViewList : l10n.compViewGrid,
              onPressed: () => save(c.copyWith(grid: !c.grid)),
              icon: Icon(c.grid ? Icons.view_list : Icons.grid_view, color: p.primary),
            ),
          ],
        ),
        const SizedBox(height: AtlasSpacing.sm),
        SegmentedButton<CompendiumTab>(
          key: const Key('compendium-tabs'),
          style: SegmentedButton.styleFrom(minimumSize: const Size(0, AtlasLayout.minTouchTarget)),
          showSelectedIcon: false,
          segments: tabs,
          selected: {tab},
          onSelectionChanged: (s) => save(c.copyWith(tab: s.first)),
        ),
      ],
    );
  }
}
