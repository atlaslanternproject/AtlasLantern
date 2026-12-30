// RICERCA OVUNQUE — riquadro "Cerca solo in" (mockup 28/12/2026): Classe (Tutte o una delle
// classi: incantesimi della sua lista, la classe, le sue sottoclassi) e Tipo (Tutto o una
// categoria della Biblioteca). Una scelta per riga; toccare quella attiva non cambia nulla.
// Sul telefono si apre con "Altri filtri", sul computer sta a destra dei risultati.
// Chip con area toccabile di almeno 48 px (padded). Colori e spazi dai token del tema.
import 'package:flutter/material.dart';
import '../../../compendium/domain/class_keys.dart';
import '../../../compendium/domain/compendium_category.dart';
import '../../../compendium/domain/global_search.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';

class SearchScopePanel extends StatelessWidget {
  const SearchScopePanel({super.key, required this.scope, required this.categories, required this.onChanged});

  final SearchScope scope;

  /// Categorie che hanno voci (le altre non si mostrano).
  final List<CompendiumCategory> categories;
  final ValueChanged<SearchScope> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final label = AtlasText.subtitle.copyWith(color: p.textSecondary);
    Widget chips<T>(String prefix, List<(T?, String)> options, T? selected, void Function(T?) pick) => Wrap(
          spacing: AtlasSpacing.sm,
          runSpacing: AtlasSpacing.xs,
          children: [
            for (final (value, text) in options)
              ChoiceChip(
                key: Key('$prefix-${value ?? 'all'}'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                label: Text(text),
                selected: value == selected,
                onSelected: (_) => pick(value),
              ),
          ],
        );
    final classes = classKeyById.values.toList()..sort((a, b) => l10n.compClassName(a).compareTo(l10n.compClassName(b)));
    return AtlasCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.search, color: p.primary),
          const SizedBox(width: AtlasSpacing.sm),
          Expanded(
            child: Text(l10n.searchScopeTitle, style: AtlasText.optionTitle.copyWith(color: p.textPrimary).withTitleFont(context)),
          ),
        ]),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.searchScopeClass, style: label),
        chips<String>(
          'search-class',
          [(null, l10n.searchAllClasses), for (final c in classes) (c, l10n.compClassName(c))],
          scope.classKey,
          (c) => onChanged(SearchScope(category: scope.category, classKey: c)),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.searchScopeType, style: label),
        chips<CompendiumCategory>(
          'search-type',
          [(null, l10n.searchAll), for (final c in categories) (c, l10n.compCategoryName(c.name))],
          scope.category,
          (c) => onChanged(SearchScope(category: c, classKey: scope.classKey)),
        ),
      ]),
    );
  }
}
