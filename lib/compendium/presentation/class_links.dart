// COMPENDIO — voci collegate a una CLASSE, per le linguette della sua scheda (class_view.dart):
// - Sottoclassi (mockup 28/12/2026 "classe-sottoclassi"): quelle con data.class = la classe,
//   tra le voci che chi guarda può vedere; si aprono nella loro scheda, che non cambia;
// - Incantesimi: quelli della lista della classe (class_keys.dart), un gruppo chiuso per livello.
// Righe uguali a quelle della Biblioteca (entry_row.dart). Spazi e colori dai token del tema.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/atlas_palette.dart';
import '../../core/theme/atlas_spacing.dart';
import '../../core/theme/atlas_typography.dart';
import '../../core/widgets/cards/atlas_fold_row.dart';
import '../domain/class_keys.dart';
import '../domain/compendium_entry.dart';
import '../providers/compendium_choices_providers.dart';
import '../providers/compendium_providers.dart';
import 'browse/entry_row.dart';
import 'browse/entry_viewer.dart';

/// Righe della Biblioteca per [entries], una sotto l'altra; il tocco apre la carta.
class _Rows extends ConsumerWidget {
  const _Rows(this.entries);

  final List<CompendiumEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(shownFavoritesProvider);
    final history = ref.watch(shownHistoryProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < entries.length; i++) ...[
        if (i > 0) const SizedBox(height: AtlasSpacing.sm),
        EntryRow(
          key: Key('class-link-${entries[i].id}'),
          entry: entries[i],
          favorite: favorites.contains(entries[i].id),
          isNew: history.isNew(entries[i]),
          onTap: () => openEntryViewer(context, entries, i),
        ),
      ],
    ]);
  }
}

class ClassSubclassList extends ConsumerWidget {
  const ClassSubclassList({super.key, required this.classEntry, this.subclassLevel});

  final CompendiumEntry classEntry;
  final int? subclassLevel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final subs = [
      for (final e in ref.watch(visibleCompendiumProvider).value ?? const <CompendiumEntry>[])
        if (e.type == 'subclass' && e.data['class'] == classEntry.id) e,
    ]..sort((a, b) => a.id.compareTo(b.id));
    final note = AtlasText.body.copyWith(color: context.atlas.textSecondary);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (subclassLevel != null)
        Padding(
          padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
          child: Text(l10n.classSubclassChosenAt(subclassLevel!), style: note),
        ),
      if (subs.isEmpty) Text(l10n.classNoSubclasses, style: note) else _Rows(subs),
    ]);
  }
}

class ClassSpellList extends ConsumerWidget {
  const ClassSpellList({super.key, required this.classEntry});

  final CompendiumEntry classEntry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final key = classKeyById[classEntry.id];
    final byLevel = <int, List<CompendiumEntry>>{};
    for (final e in ref.watch(visibleCompendiumProvider).value ?? const <CompendiumEntry>[]) {
      if (e.type == 'spell' && key != null && classKeysOf(e).contains(key)) {
        byLevel.putIfAbsent((e.data['level'] as num?)?.toInt() ?? 0, () => []).add(e);
      }
    }
    final levels = byLevel.keys.toList()..sort();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final level in levels) ...[
        AtlasFoldRow(
          key: Key('class-spells-$level'),
          title: level == 0 ? l10n.classCantrips : l10n.classSpellLevel(level),
          preview: l10n.classSpellCount(byLevel[level]!.length),
          child: _Rows(byLevel[level]!..sort((a, b) => a.displayName(lang).compareTo(b.displayName(lang)))),
        ),
        const SizedBox(height: AtlasSpacing.sm),
      ],
    ]);
  }
}
