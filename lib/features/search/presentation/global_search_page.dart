// RICERCA OVUNQUE (mockup 28/12/2026 "cerca" e "cerca-testo"), aperta dalla lente della Mappa.
// - Campo di ricerca (lo stesso delle impostazioni), "Solo nei nomi" / "Anche nel testo";
// - chip veloci: Tutto, il filtro attivo ("Solo Warlock") e "Altri filtri" (search_scope_panel);
// - risultati per gruppo (global_search.dart), solo i gruppi che esistono;
// - campo vuoto: le ricerche recenti di questo dispositivo.
// Computer: i filtri restano sempre a destra dei risultati. Tutto in memoria, anche senza rete;
// l'indice dei testi si prepara solo la prima volta che si sceglie "Anche nel testo".
// Telefono stretto con testo grande (AtlasLayout.isCramped): scorre tutta la pagina.
// Telefono (29/12/2026): scelto un filtro, il pannello si chiude da solo e il filtro resta in alto
// ("Solo Warlock"), così i risultati tornano subito sotto. Computer: non cambia niente.
// L'ospite non arriva qui (niente Mappa); in ogni caso le voci sono quelle visibili a chi guarda.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../compendium/domain/compendium_category.dart';
import '../../../compendium/domain/global_search.dart';
import '../../../compendium/domain/text_search.dart';
import '../../../compendium/presentation/browse/search_empty.dart';
import '../../../compendium/providers/compendium_providers.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../../settings/presentation/widgets/settings_search_field.dart';
import '../data/recent_searches.dart';
import 'search_open.dart';
import 'search_recent_card.dart';
import 'search_result_card.dart';
import 'search_scope_panel.dart';

class GlobalSearchPage extends ConsumerStatefulWidget {
  const GlobalSearchPage({super.key});

  @override
  ConsumerState<GlobalSearchPage> createState() => _GlobalSearchPageState();
}

class _GlobalSearchPageState extends ConsumerState<GlobalSearchPage> {
  final _field = TextEditingController();
  String _query = '';
  bool _inText = false;
  bool _filtersOpen = false;
  SearchScope _scope = const SearchScope();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _search(String q) => setState(() {
        _field.text = q;
        _query = q;
      });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final entries = ref.watch(visibleCompendiumProvider).value ?? const [];
    final names = ref.watch(compendiumSearchProvider);
    final TextSearchIndex? texts = _inText ? ref.watch(compendiumTextSearchProvider(lang)) : null;
    final query = _query.trim();
    final groups = names == null || query.isEmpty ? const <SearchGroup, List<SearchResult>>{} : globalSearch(query, names: names, texts: texts, scope: _scope);
    final count = groups.values.fold<int>(0, (n, g) => n + g.length);
    final categories = [
      for (final c in CompendiumCategory.values)
        if (entries.any((e) => searchCategoryOf(e) == c)) c,
    ];
    final width = MediaQuery.sizeOf(context).width;
    final wide = AtlasLayout.formFactor(width) == AtlasFormFactor.computer;
    // Telefono stretto con testo grande (come la Biblioteca): scorre anche l'intestazione.
    final reflow = AtlasLayout.isCramped(width, MediaQuery.textScalerOf(context).scale(1));
    final panel = SearchScopePanel(
      scope: _scope,
      categories: categories,
      onChanged: (s) => setState(() {
        _scope = s;
        if (!wide) _filtersOpen = false;
      }),
    );
    void open(SearchResult r) {
      ref.read(recentSearchesProvider.notifier).add(query);
      openSearchResult(context, [for (final g in groups.values) ...g], r);
    }

    final results = <Widget>[
      if (query.isEmpty) SearchRecentCard(onPick: _search),
      if (query.isNotEmpty && _inText && query.length < textSearchMinLength)
        Text(l10n.searchTextMin(textSearchMinLength), style: AtlasText.body.copyWith(color: p.textSecondary)),
      if (query.isNotEmpty && count == 0) const CompendiumSearchEmpty(),
      for (final MapEntry(key: g, value: list) in groups.entries)
        SearchResultCard(group: g, results: list, onOpen: (i) => open(list[i])),
    ];
    return AtlasFixedHeaderPage(
      title: l10n.searchTitle,
      subtitle: query.isEmpty ? l10n.searchSubtitle : l10n.searchCount(count),
      contentWidth: (available) => AtlasLayout.searchContentWidth(available, screenWidth: MediaQuery.sizeOf(context).width),
      onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.home),
      scrollsWithBody: reflow,
      body: Builder(builder: (context) {
        final inset = AtlasPageInset.of(context);
        final top = <Widget>[
          SettingsSearchField(
            key: const Key('global-search-field'),
            controller: _field,
            padded: false,
            autofocus: true,
            hintText: l10n.searchHint,
            onChanged: (q) => setState(() => _query = q),
            onSubmitted: (q) => ref.read(recentSearchesProvider.notifier).add(q),
          ),
          SegmentedButton<bool>(
            key: const Key('search-mode'),
            style: SegmentedButton.styleFrom(minimumSize: const Size(0, AtlasLayout.minTouchTarget)),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: false, label: Text(l10n.searchModeNames)),
              ButtonSegment(value: true, label: Text(l10n.searchModeText)),
            ],
            selected: {_inText},
            onSelectionChanged: (s) => setState(() => _inText = s.first),
          ),
          Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
            ChoiceChip(
              key: const Key('search-all'),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              label: Text(l10n.searchAll),
              selected: _scope.isEmpty,
              onSelected: (_) => setState(() => _scope = const SearchScope()),
            ),
            if (_scope.classKey != null)
              ChoiceChip(
                key: const Key('search-only-class'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                label: Text(l10n.searchOnly(l10n.compClassName(_scope.classKey!))),
                selected: true,
                onSelected: (_) => setState(() => _scope = SearchScope(category: _scope.category)),
              ),
            if (_scope.category != null)
              ChoiceChip(
                key: const Key('search-only-type'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                label: Text(l10n.searchOnly(l10n.compCategoryName(_scope.category!.name))),
                selected: true,
                onSelected: (_) => setState(() => _scope = SearchScope(classKey: _scope.classKey)),
              ),
            if (!wide)
              FilterChip(
                key: const Key('search-more-filters'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                label: Text(l10n.searchMoreFilters),
                selected: _filtersOpen,
                onSelected: (on) => setState(() => _filtersOpen = on),
              ),
          ]),
          if (!wide && _filtersOpen) panel,
        ];
        Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const SizedBox(height: AtlasSpacing.sm2),
                  children[i],
                ],
              ],
            );
        return ListView(
          shrinkWrap: reflow,
          physics: reflow ? const NeverScrollableScrollPhysics() : null,
          padding: EdgeInsets.fromLTRB(inset, 0, inset, AtlasSpacing.lg),
          children: [
            if (!wide) column([...top, ...results])
            else ...[
              column(top),
              const SizedBox(height: AtlasSpacing.md),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: column(results)),
                const SizedBox(width: AtlasSpacing.lg),
                SizedBox(width: AtlasLayout.searchFiltersWidth, child: panel),
              ]),
            ],
          ],
        );
      }),
    );
  }
}
