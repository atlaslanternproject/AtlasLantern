// COMPENDIO — schede in cima all'elenco di una categoria (Q11-3): Consigliati per <classe> /
// Scelti da me / Tutti. Le scelte si salvano subito (compendiumChoicesProvider).
// "Consigliati" compare solo se le voci hanno delle classi (es. incantesimi).
// 22/12/2026: Ordina e carte/elenco sono passati nell'intestazione
// (category_header_actions.dart, con Cerca e Filtri); qui restano solo le schede.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../domain/compendium_choices.dart';
import '../../providers/compendium_choices_providers.dart';

class CategoryToolbar extends ConsumerWidget {
  const CategoryToolbar({super.key, required this.hasClasses});

  /// true = le voci hanno delle classi: c'è la scheda "Consigliati".
  final bool hasClasses;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = ref.watch(compendiumChoicesProvider);
    void save(CompendiumChoices next) => ref.read(compendiumChoicesProvider.notifier).update(next);
    final cls = c.filters.cls;
    final tabs = [
      if (hasClasses)
        ButtonSegment(
          value: CompendiumTab.recommended,
          label: Text(cls == null ? l10n.compTabRecommended : l10n.compTabRecommendedFor(l10n.compClassName(cls))),
        ),
      ButtonSegment(value: CompendiumTab.mine, label: Text(l10n.compTabMine), icon: const Icon(Icons.star, size: 18)),
      ButtonSegment(value: CompendiumTab.all, label: Text(l10n.compTabAll)),
    ];
    final tab = !hasClasses && c.tab == CompendiumTab.recommended ? CompendiumTab.all : c.tab;
    return SegmentedButton<CompendiumTab>(
      key: const Key('compendium-tabs'),
      style: SegmentedButton.styleFrom(minimumSize: const Size(0, AtlasLayout.minTouchTarget)),
      showSelectedIcon: false,
      segments: tabs,
      selected: {tab},
      onSelectionChanged: (s) => save(c.copyWith(tab: s.first)),
    );
  }
}
