// COMPENDIO — comandi nell'INTESTAZIONE delle sottopagine della Biblioteca (22/12/2026,
// approvato dal proprietario: prima erano nella riga sotto, category_toolbar.dart).
// Cerca (lente), Filtri (numerino = quanti sono attivi), Ordina e carte/elenco.
// - Telefono: solo icone. Computer/tablet, se c'è spazio: "Ordina: nome" scritto.
// - Se le icone non ci stanno (telefono stretto, testo grande) NON si rimpiccioliscono:
//   Ordina e carte/elenco vanno nel menu ⋮ (categoryHeaderLayout qui sotto).
// - Ogni comando ha un nome per il lettore di schermo: i pulsanti a icona con il tooltip (regola
//   di test/accessibility_test.dart); Ordina e ⋮ senza fumetto (copriva la riga sotto, prove del
//   09/12/2026), con il nome sull'icona.
// Misure: tutte da AtlasLayout (48 px). Titolo e scritta "Ordina: …" si MISURANO con il
// carattere e la dimensione del testo veri (_textWidth): niente stime.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../../core/widgets/navigation/atlas_settings_header.dart';
import '../../domain/compendium_choices.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/entry_sort.dart';
import '../../providers/compendium_choices_providers.dart';
import 'category_filters_popup.dart';

/// Spazio minimo del campo di ricerca quando è aperto (al posto del titolo).
const double _searchMin = 160;

/// Come stanno i comandi: [compact] = Ordina e vista nel menu ⋮; [sortLabel] = "Ordina: nome"
/// scritto. [titleWidth] e [sortLabelWidth] sono misurati; [width] = intestazione senza margini.
({bool compact, bool sortLabel}) categoryHeaderLayout({
  required double width,
  required double screenWidth,
  required double titleWidth,
  required double sortLabelWidth,
  required bool searching,
}) {
  const icon = AtlasLayout.minTouchTarget;
  final title = searching ? _searchMin : titleWidth;
  final full = (searching ? 0 : 1) + 3; // (lente) + filtri + ordina + vista
  final free = width - headerBackWidth - full * icon;
  final compact = free < title;
  final phone = AtlasLayout.formFactor(screenWidth) == AtlasFormFactor.phone;
  final sortLabel = !compact && !phone && free - sortLabelWidth >= title + AtlasSpacing.lg;
  return (compact: compact, sortLabel: sortLabel);
}

/// Larghezza di [text] scritto con [style] e la dimensione del testo scelta.
double _textWidth(BuildContext context, String text, TextStyle style) => (TextPainter(
      text: TextSpan(text: text, style: style),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout())
        .width;

class CategoryHeaderActions extends ConsumerWidget {
  const CategoryHeaderActions({
    super.key,
    required this.width,
    required this.all,
    required this.searching,
    required this.onSearch,
    required this.searchLabel,
    required this.title,
  });

  /// Larghezza dell'intestazione (senza margini).
  final double width;

  /// Voci della categoria (valori dei filtri).
  final List<CompendiumEntry> all;
  final bool searching;
  final VoidCallback onSearch;

  /// Nome della lente per il lettore di schermo (es. "Cerca in Incantesimi").
  final String searchLabel;

  /// Titolo della pagina (per misurare quanto spazio gli serve).
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final c = ref.watch(compendiumChoicesProvider);
    void save(CompendiumChoices next) => ref.read(compendiumChoicesProvider.notifier).update(next);
    final sortName = l10n.compSortBy(l10n.compSortName(c.sort.name));
    final layout = categoryHeaderLayout(
      width: width,
      screenWidth: MediaQuery.sizeOf(context).width,
      titleWidth: _textWidth(context, title, AtlasText.pageTitle.withTitleFont(context)),
      // icona + spazi + scritta
      sortLabelWidth: _textWidth(context, sortName, AtlasText.body) + 24 + 2 * AtlasSpacing.xs,
      searching: searching,
    );
    final viewName = c.grid ? l10n.compViewList : l10n.compViewGrid;
    final active = c.filters.active;
    void toggleView() => save(c.copyWith(grid: !c.grid));
    return Row(mainAxisSize: MainAxisSize.min, children: [
      if (!searching)
        IconButton(
          key: const Key('compendium-search'),
          tooltip: searchLabel,
          onPressed: onSearch,
          icon: AtlasIcon(AtlasIcons.setSearch, color: p.primary, size: 24),
        ),
      IconButton(
        key: const Key('compendium-filters'),
        tooltip: l10n.compFiltersActive(active),
        onPressed: () => showCategoryFilters(context, all),
        icon: Badge(
          isLabelVisible: active > 0,
          label: ExcludeSemantics(child: Text('$active')), // il numero è già nel nome
          backgroundColor: p.primary,
          textColor: p.onPrimary,
          child: AtlasIcon(AtlasIcons.setFilters, color: p.primary, size: 24),
        ),
      ),
      if (layout.compact)
        PopupMenuButton<Object>(
          key: const Key('compendium-more'),
          tooltip: '',
          color: p.raisedSurface,
          icon: AtlasIcon(AtlasIcons.setMore, color: p.primary, size: 24, semanticLabel: l10n.compMoreActions),
          onSelected: (v) => v is EntrySort ? save(c.copyWith(sort: v)) : toggleView(),
          itemBuilder: (_) => [
            PopupMenuItem<Object>(enabled: false, child: Text(l10n.compSortTitle)),
            for (final s in EntrySort.values)
              CheckedPopupMenuItem<Object>(value: s, checked: s == c.sort, child: Text(l10n.compSortName(s.name))),
            const PopupMenuDivider(),
            PopupMenuItem<Object>(value: 'view', child: Text(viewName)),
          ],
        )
      else ...[
        PopupMenuButton<EntrySort>(
          key: const Key('compendium-sort'),
          tooltip: '', // niente fumetto: il nome lo dice la scritta o il lettore di schermo
          initialValue: c.sort,
          color: p.raisedSurface,
          onSelected: (s) => save(c.copyWith(sort: s)),
          itemBuilder: (_) => [
            for (final s in EntrySort.values) PopupMenuItem(value: s, child: Text(l10n.compSortName(s.name))),
          ],
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AtlasLayout.minTouchTarget,
              minHeight: AtlasLayout.minTouchTarget,
            ),
            child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
              AtlasIcon(AtlasIcons.setSort, color: p.primary, size: 24, semanticLabel: layout.sortLabel ? null : sortName),
              if (layout.sortLabel) ...[
                const SizedBox(width: AtlasSpacing.xs),
                Text(sortName, style: AtlasText.body.copyWith(color: p.textPrimary)),
                const SizedBox(width: AtlasSpacing.xs),
              ],
            ]),
          ),
        ),
        IconButton(
          key: const Key('compendium-view'),
          tooltip: viewName,
          onPressed: toggleView,
          icon: AtlasIcon(c.grid ? AtlasIcons.setList : AtlasIcons.setCards, color: p.primary, size: 24),
        ),
      ],
    ]);
  }
}
