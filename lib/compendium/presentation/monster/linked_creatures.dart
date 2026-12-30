// COMPENDIO — "Creature collegate" (29/12/2026, Parte 5): sotto una voce (incantesimo,
// sottoclasse, classe) le creature che la citano in data.richiamataDa, tra quelle che chi guarda
// può vedere. Oggi sono solo creature del pacchetto privato: per gli ospiti e per chi non è nella
// lista del gruppo l'elenco è vuoto e non si vede niente. Il testo della voce non cambia.
// Righe uguali a quelle della Biblioteca (entry_row.dart). Spazi e colori dai token del tema.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/monster.dart';
import '../../providers/compendium_choices_providers.dart';
import '../../providers/compendium_providers.dart';
import '../browse/entry_row.dart';
import '../browse/entry_viewer.dart';

/// Creature visibili che citano [id] in richiamataDa (testo o elenco).
List<CompendiumEntry> creaturesCalledBy(Iterable<CompendiumEntry> visible, String id) => [
      for (final e in visible)
        if (e.type == monsterType &&
            switch (e.data['richiamataDa']) { final String s => s == id, final List l => l.contains(id), _ => false })
          e,
    ];

class LinkedCreatures extends ConsumerWidget {
  const LinkedCreatures({super.key, required this.targetId});

  final String targetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = creaturesCalledBy(ref.watch(visibleCompendiumProvider).value ?? const [], targetId);
    if (list.isEmpty) return const SizedBox.shrink();
    final favorites = ref.watch(shownFavoritesProvider);
    final history = ref.watch(shownHistoryProvider);
    return Padding(
      padding: const EdgeInsets.only(top: AtlasSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(context.l10n.monsterLinked, style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary)),
        for (var i = 0; i < list.length; i++) ...[
          const SizedBox(height: AtlasSpacing.sm),
          EntryRow(
            key: Key('linked-creature-${list[i].id}'),
            entry: list[i],
            favorite: favorites.contains(list[i].id),
            isNew: history.isNew(list[i]),
            onTap: () => openEntryViewer(context, list, i),
          ),
        ],
      ]),
    );
  }
}
