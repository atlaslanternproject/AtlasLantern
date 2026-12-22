// COMPENDIO — elenco di una categoria (Q11-3, mockup Incantesimi): intestazione fissa
// con il numero di voci, comandi (category_toolbar.dart), filtri a icone
// (entry_filters_bar.dart) e le voci a CARTE (griglia) o in ELENCO compatto.
// Griglia ed elenco sono "pigri": si costruiscono solo le carte visibili, così resta
// fluido anche con centinaia di voci. Toccare una voce apre la carta a schermo intero.
// Cosa mostrare: compendium_browse.dart (schede, filtri, ordinamento).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../../domain/compendium_browse.dart';
import '../../domain/compendium_category.dart';
import '../../domain/compendium_choices.dart';
import '../../providers/compendium_choices_providers.dart';
import '../../providers/compendium_providers.dart';
import 'category_toolbar.dart';
import 'entry_card.dart';
import 'entry_filters_bar.dart';
import 'entry_row.dart';
import 'entry_viewer.dart';

class CategoryPage extends ConsumerWidget {
  const CategoryPage({super.key, required this.category});

  final CompendiumCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final all = (ref.watch(visibleCompendiumProvider).value ?? const [])
        .where(category.contains)
        .toList();
    final choices = ref.watch(compendiumChoicesProvider);
    final history = ref.watch(compendiumHistoryProvider);
    final shown = browseEntries(all, category, choices, history, lang: lang);
    final hasClasses = all.any(
      (e) => (e.data['classes'] as List?)?.isNotEmpty == true,
    );
    void open(int i) => openEntryViewer(context, shown, i);
    final empty = switch (choices.tab) {
      CompendiumTab.recommended
          when choices.filters.cls == null && hasClasses =>
        l10n.compEmptyChooseClass,
      CompendiumTab.mine => l10n.compEmptyFavorites,
      _ => l10n.compEmptyFilters,
    };
    return AtlasFixedHeaderPage(
      title: l10n.compCategoryName(category.name),
      subtitle: l10n.compCategoryCount(
        shown.length,
        l10n.compSortName(choices.sort.name),
      ),
      onBack: () => context.pop(),
      // Il margine si legge DENTRO la pagina (Builder): fuori valeva quello del telefono e
      // sul computer le carte arrivavano ai bordi (prove del 09/12/2026, v0.73.0).
      body: Builder(
        builder: (context) {
          final pad = EdgeInsets.symmetric(
            horizontal: AtlasPageInset.of(context),
          );
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: pad,
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CategoryToolbar(hasClasses: hasClasses),
                      const SizedBox(height: AtlasSpacing.sm),
                      EntryFiltersBar(
                        all: all,
                        filters: choices.filters,
                        onChanged: (f) => ref
                            .read(compendiumChoicesProvider.notifier)
                            .update(choices.copyWith(filters: f)),
                      ),
                      const SizedBox(height: AtlasSpacing.md),
                      if (shown.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(AtlasSpacing.lg),
                          child: Text(
                            empty,
                            textAlign: TextAlign.center,
                            style: AtlasText.body.copyWith(
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: pad.copyWith(bottom: AtlasSpacing.lg),
                sliver: choices.grid
                    ? SliverGrid.builder(
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          // Misura FISSA per tutte le carte (prove del 09/12/2026), anche con
                          // il testo grande: i testi lunghi si accorciano con "…".
                          maxCrossAxisExtent: entryCardExtent,
                          mainAxisExtent: entryCardHeight,
                          mainAxisSpacing: AtlasSpacing.sm,
                          crossAxisSpacing: AtlasSpacing.sm,
                        ),
                        itemCount: shown.length,
                        itemBuilder: (context, i) => EntryCard(
                          key: ValueKey(shown[i].id),
                          entry: shown[i],
                          favorite: choices.favorites.contains(shown[i].id),
                          isNew: history.isNew(shown[i]),
                          onTap: () => open(i),
                        ),
                      )
                    : SliverList.separated(
                        itemCount: shown.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AtlasSpacing.sm),
                        itemBuilder: (context, i) => EntryRow(
                          key: ValueKey(shown[i].id),
                          entry: shown[i],
                          favorite: choices.favorites.contains(shown[i].id),
                          isNew: history.isNew(shown[i]),
                          onTap: () => open(i),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
