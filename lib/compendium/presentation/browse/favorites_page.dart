// COMPENDIO — pagina PREFERITI (29/12/2026, Parte 8, disegno "preferiti"): le voci con la stella
// di ogni categoria e, sotto, gli aperti di recente. Stesse carte della Biblioteca (EntryCard,
// stessa misura fissa), stessa pagina con intestazione fissa; si apre dalla Biblioteca (pulsante
// "Preferiti" sotto i riquadri). Ospite: niente stelle né recenti (shownFavorites/shownHistory vuoti) → frase "vuota".
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../../domain/compendium_entry.dart';
import '../../providers/compendium_choices_providers.dart';
import '../../providers/compendium_providers.dart';
import 'entry_card.dart';
import 'entry_viewer.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final byId = {for (final e in ref.watch(visibleCompendiumProvider).value ?? const <CompendiumEntry>[]) e.id: e};
    final favorites = ref.watch(shownFavoritesProvider);
    final history = ref.watch(shownHistoryProvider);
    final stars = [for (final id in favorites) ?byId[id]]..sort((a, b) => a.displayName(lang).compareTo(b.displayName(lang)));
    final recent = [for (final id in history.recent) ?byId[id]];
    Widget grid(String key, List<CompendiumEntry> list) => SliverGrid.builder(
          key: Key(key),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: entryCardExtent,
            mainAxisExtent: entryCardHeight,
            mainAxisSpacing: AtlasSpacing.sm,
            crossAxisSpacing: AtlasSpacing.sm,
          ),
          itemCount: list.length,
          itemBuilder: (context, i) => EntryCard(
            key: ValueKey('$key-${list[i].id}'),
            entry: list[i],
            favorite: favorites.contains(list[i].id),
            isNew: history.isNew(list[i]),
            onTap: () => openEntryViewer(context, list, i),
          ),
        );
    final title = AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary);
    final muted = AtlasText.body.copyWith(color: context.atlas.textSecondary);
    return AtlasFixedHeaderPage(
      title: l10n.compFavoritesTitle,
      subtitle: l10n.compFavoritesSubtitle,
      onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.compendium),
      body: Builder(builder: (context) {
        final pad = EdgeInsets.symmetric(horizontal: AtlasPageInset.of(context), vertical: AtlasSpacing.sm);
        return CustomScrollView(slivers: [
          if (stars.isEmpty)
            SliverPadding(padding: pad, sliver: SliverToBoxAdapter(child: Text(l10n.compEmptyFavorites, style: muted)))
          else
            SliverPadding(padding: pad, sliver: grid('favorites', stars)),
          if (recent.isNotEmpty) ...[
            SliverPadding(
              padding: pad,
              sliver: SliverToBoxAdapter(
                child: Row(children: [
                  AtlasIcon(AtlasIcons.setRecent, color: context.atlas.primary, size: 24),
                  const SizedBox(width: AtlasSpacing.sm),
                  Expanded(child: Text(l10n.compRecent, style: title)),
                ]),
              ),
            ),
            SliverPadding(padding: pad, sliver: grid('recent', recent)),
          ],
        ]);
      }),
    );
  }
}
