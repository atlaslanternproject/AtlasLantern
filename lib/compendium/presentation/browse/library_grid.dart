// COMPENDIO — contenuto della Biblioteca senza ricerca (Q11-3; disposizione delle
// correzioni del 09/12/2026, punto 5): riquadri delle categorie con il numero di voci
// letto dai pacchetti e, sotto, gli aperti di recente. Misure della griglia SOLO da
// AtlasLayout.libraryGrid (telefono: 3 colonne; tablet e computer: riquadri fissi da
// 180, quante colonne ci stanno, contenuto centrato largo al massimo 1100).
// Misura dei riquadri FISSA anche con il testo grande (prove del 09/12/2026): i testi
// lunghi si accorciano. Se i riquadri sono troppo bassi: cambiare _height.
// Eccezione (DA-CONFERMARE n. 40, 23/12/2026): se nome e numero non ci stanno (telefono
// stretto, testo grande) meno colonne e riquadri più alti (library_tile_layout.dart).
// 29/12/2026 (Parte 8): pulsante "Preferiti" sotto i riquadri (favorites_page.dart), non per gli ospiti.
// [embedded]: dentro una pagina che scorre già tutta (compendium_home_page.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../../../features/auth/providers/guest_provider.dart';
import '../../domain/compendium_browse.dart';
import '../../domain/compendium_category.dart';
import '../../domain/compendium_entry.dart';
import '../../providers/compendium_choices_providers.dart';
import '../entry_icon.dart';
import 'category_tile.dart';
import 'library_tile_layout.dart';
import 'entry_viewer.dart';
import '../../../features/mascot/presentation/guide/guide_steps.dart';
import '../../../features/mascot/presentation/guide/guide_target.dart';

/// Spazio tra i riquadri (uguale per griglia e larghezza della pagina).
const double libraryGap = AtlasSpacing.sm2;

/// Larghezza del contenuto della Biblioteca per AtlasFixedHeaderPage.contentWidth.
double libraryContentWidth(BuildContext context, double available) =>
    AtlasLayout.libraryGrid(available, screenWidth: MediaQuery.sizeOf(context).width, gap: libraryGap).width;

/// Riquadri da mostrare: tutti, tranne quelli nascosti quando sono vuoti (Multiverso, 29/12/2026:
/// solo contenuti privati, quindi c'è solo per chi li vede).
List<CompendiumCategory> libraryCategories(Map<CompendiumCategory, int> counts) =>
    [for (final c in CompendiumCategory.values) if (!c.hiddenWhenEmpty || (counts[c] ?? 0) > 0) c];

class LibraryGrid extends ConsumerWidget {
  const LibraryGrid({super.key, required this.visible, this.embedded = false});

  final List<CompendiumEntry> visible;

  /// true = non scorre da sola: scorre la pagina intera (testo grande, telefono stretto).
  final bool embedded;

  // Altezza dei riquadri: quadrati su tablet e computer, un po' più alti al telefono
  // (mockup); uguale con qualunque dimensione del testo.
  static double _height(BuildContext context, double tile, bool phone) => tile * (phone ? 1.07 : 1);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final history = ref.watch(shownHistoryProvider); // ospite: niente recenti
    final inset = AtlasPageInset.of(context);
    final screen = MediaQuery.sizeOf(context).width;
    final phone = AtlasLayout.formFactor(screen) == AtlasFormFactor.phone;
    final counts = countByCategory(visible);
    // Multiverso (29/12/2026): solo contenuti privati, quindi il riquadro c'è solo per chi li vede.
    final shown = libraryCategories(counts);
    final byId = {for (final e in visible) e.id: e};
    final recent = [for (final id in history.recent) ?byId[id]];
    return LayoutBuilder(
      builder: (context, constraints) {
        final grid = AtlasLayout.libraryGrid(constraints.maxWidth, screenWidth: screen, gap: libraryGap);
        final tiles = libraryTileLayout(
          context,
          grid: grid,
          normalHeight: _height(context, grid.tile, phone),
          gap: libraryGap,
          labels: [
            for (final c in shown)
              (l10n.compCategoryName(c.name), counts[c]! > 0 ? '${counts[c]}' : l10n.commonComingSoonShort),
          ],
        );
        return ListView(
          shrinkWrap: embedded,
          physics: embedded ? const NeverScrollableScrollPhysics() : null,
          padding: EdgeInsets.fromLTRB(inset, AtlasSpacing.xs, inset, AtlasSpacing.lg),
          children: [
            GuideTarget(
              id: GuideTargets.libraryGrid,
              child: GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                clipBehavior: Clip.none, // l'alone del passaggio del mouse esce dal riquadro
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: tiles.columns,
                  mainAxisSpacing: libraryGap,
                  crossAxisSpacing: libraryGap,
                  mainAxisExtent: tiles.height,
                ),
                children: [
                  for (final c in shown)
                    CategoryTile(
                      category: c,
                      count: counts[c]!,
                      big: !phone,
                      hasNew: visible.any((e) => c.contains(e) && history.isNew(e)),
                      onTap: () => context.push(AppRoutes.compendiumCategory(c.name)),
                    ),
                ],
              ),
            ),
            if (!ref.watch(isGuestProvider)) ...[
              const SizedBox(height: AtlasSpacing.md),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const Key('library-favorites'),
                  onPressed: () => context.push(AppRoutes.compendiumFavorites),
                  icon: AtlasIcon(AtlasIcons.setFavorites, color: p.gold, size: 24),
                  label: Text(l10n.compFavoritesOpen),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(AtlasLayout.minTouchTarget, AtlasLayout.minTouchTarget),
                    foregroundColor: p.textPrimary,
                    side: BorderSide(color: p.gold),
                  ),
                ),
              ),
            ],
            if (recent.isNotEmpty) ...[
              const SizedBox(height: AtlasSpacing.md),
              AtlasCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.compRecent,
                      style: AtlasText.body.copyWith(color: p.primary, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AtlasSpacing.sm),
                    Wrap(
                      spacing: AtlasSpacing.sm,
                      runSpacing: AtlasSpacing.xs,
                      children: [
                        for (final (i, e) in recent.indexed)
                          ActionChip(
                            materialTapTargetSize: MaterialTapTargetSize.padded,
                            avatar: EntryIcon(entry: e, size: 20),
                            label: Text(e.displayName(Localizations.localeOf(context).languageCode)),
                            onPressed: () => openEntryViewer(context, recent, i),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
