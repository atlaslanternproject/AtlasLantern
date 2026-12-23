// COMPENDIO — elenco di una categoria (Q11-3, mockup Incantesimi), UNICO per tutte le
// sottopagine della Biblioteca (Regole compresa). Intestazione fissa con il numero di voci e,
// dal 22/12/2026, i comandi Cerca, Filtri, Ordina e carte/elenco (category_header_actions.dart).
// Sotto: la riga sottile dei filtri attivi (solo se ce n'è almeno uno), le schede
// (category_toolbar.dart) e le voci a CARTE (griglia) o in ELENCO compatto.
// Cerca: la lente apre il campo al posto del titolo, con la "x" per chiudere; cerca solo in
// questa sottopagina, mentre si scrive, nel nome italiano e inglese, insieme a filtri e
// ordinamento (compendium_browse.dart, tutto in memoria: anche offline, niente Firebase).
// Griglia ed elenco sono "pigri": si costruiscono solo le carte visibili.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../../../features/settings/presentation/widgets/settings_search_field.dart';
import '../../domain/compendium_browse.dart';
import '../../domain/compendium_category.dart';
import '../../domain/compendium_choices.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/entry_filters.dart';
import '../../providers/compendium_choices_providers.dart';
import '../../providers/compendium_providers.dart';
import 'category_header_actions.dart';
import 'category_toolbar.dart';
import 'entry_card.dart';
import 'entry_filters_bar.dart';
import 'entry_row.dart';
import 'entry_viewer.dart';
import 'search_empty.dart';

class CategoryPage extends ConsumerStatefulWidget {
  const CategoryPage({super.key, required this.category});

  final CompendiumCategory category;

  @override
  ConsumerState<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends ConsumerState<CategoryPage> {
  bool _searching = false;
  String _query = '';

  void _closeSearch() => setState(() {
        _searching = false;
        _query = '';
      });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final category = widget.category;
    final lang = Localizations.localeOf(context).languageCode;
    final all = (ref.watch(visibleCompendiumProvider).value ?? const []).where(category.contains).toList();
    final choices = ref.watch(compendiumChoicesProvider).copyWith(favorites: ref.watch(shownFavoritesProvider));
    final history = ref.watch(shownHistoryProvider);
    final shown = browseEntries(all, category, choices, history, lang: lang, query: _query);
    final hasClasses = all.any((e) => (e.data['classes'] as List?)?.isNotEmpty == true);
    final name = l10n.compCategoryName(category.name);
    final empty = switch (choices.tab) {
      CompendiumTab.recommended when choices.filters.cls == null && hasClasses => l10n.compEmptyChooseClass,
      CompendiumTab.mine => l10n.compEmptyFavorites,
      _ => l10n.compEmptyFilters,
    };
    void setFilters(EntryFilters f) => ref.read(compendiumChoicesProvider.notifier).update(choices.copyWith(filters: f));
    return AtlasFixedHeaderPage(
      title: name,
      subtitle: l10n.compCategoryCount(shown.length, l10n.compSortName(choices.sort.name)),
      // Aperta dall'indirizzo (link diretto, ospiti): niente da chiudere → la Biblioteca.
      onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.compendium),
      titleReplacement: _searching
          ? SettingsSearchField(
              key: const Key('category-search-field'),
              padded: false,
              autofocus: true,
              hintText: l10n.compSearchIn(name),
              closeLabel: l10n.compSearchClose,
              onChanged: (q) => setState(() => _query = q),
              onClose: _closeSearch,
            )
          : null,
      trailing: (context, width) => CategoryHeaderActions(
        width: width,
        all: all,
        searching: _searching,
        searchLabel: l10n.compSearchIn(name),
        title: name,
        onSearch: () => setState(() => _searching = true),
      ),
      // Il margine si legge DENTRO la pagina (Builder): fuori valeva quello del telefono e
      // sul computer le carte arrivavano ai bordi (prove del 09/12/2026, v0.73.1).
      body: Builder(
        builder: (context) {
          final pad = EdgeInsets.symmetric(horizontal: AtlasPageInset.of(context));
          return Column(children: [
            // Riga sottile dei filtri attivi, ferma sotto l'intestazione.
            if (choices.filters.active > 0)
              Padding(
                key: const Key('active-filters'),
                padding: pad.copyWith(bottom: AtlasSpacing.sm),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: EntryFiltersBar(all: all, filters: choices.filters, onlyActive: true, onChanged: setFilters),
                ),
              ),
            Expanded(
              child: CustomScrollView(slivers: [
                SliverPadding(
                  padding: pad,
                  sliver: SliverToBoxAdapter(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      CategoryToolbar(hasClasses: hasClasses),
                      const SizedBox(height: AtlasSpacing.md),
                      if (shown.isEmpty && _query.trim().isNotEmpty)
                        const Padding(padding: EdgeInsets.only(bottom: AtlasSpacing.lg), child: CompendiumSearchEmpty())
                      else if (shown.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(AtlasSpacing.lg),
                          child: Text(
                            empty,
                            textAlign: TextAlign.center,
                            style: AtlasText.body.copyWith(color: p.textSecondary),
                          ),
                        ),
                    ]),
                  ),
                ),
                SliverPadding(
                  padding: pad.copyWith(bottom: AtlasSpacing.lg),
                  sliver: _Entries(shown: shown, grid: choices.grid),
                ),
              ]),
            ),
          ]);
        },
      ),
    );
  }
}

/// Le voci a carte o in elenco (si costruiscono solo quelle visibili).
class _Entries extends ConsumerWidget {
  const _Entries({required this.shown, required this.grid});

  final List<CompendiumEntry> shown;
  final bool grid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(shownFavoritesProvider);
    final history = ref.watch(shownHistoryProvider);
    void open(int i) => openEntryViewer(context, shown, i);
    if (grid) {
      return SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          // Misura FISSA per tutte le carte (prove del 09/12/2026), anche con il testo
          // grande: i testi lunghi si accorciano con "…".
          maxCrossAxisExtent: entryCardExtent,
          mainAxisExtent: entryCardHeight,
          mainAxisSpacing: AtlasSpacing.sm,
          crossAxisSpacing: AtlasSpacing.sm,
        ),
        itemCount: shown.length,
        itemBuilder: (context, i) => EntryCard(
          key: ValueKey(shown[i].id),
          entry: shown[i],
          favorite: favorites.contains(shown[i].id),
          isNew: history.isNew(shown[i]),
          onTap: () => open(i),
        ),
      );
    }
    return SliverList.separated(
      itemCount: shown.length,
      separatorBuilder: (_, _) => const SizedBox(height: AtlasSpacing.sm),
      itemBuilder: (context, i) => EntryRow(
        key: ValueKey(shown[i].id),
        entry: shown[i],
        favorite: favorites.contains(shown[i].id),
        isNew: history.isNew(shown[i]),
        onTap: () => open(i),
      ),
    );
  }
}
