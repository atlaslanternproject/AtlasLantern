// Home (Q11-4, 09/12/2026, mockup Main): barra con l'avatar e gli avvisi del DM, le card
// "Prossima sessione" e "Continua", poi la mappa con i quattro luoghi (o, con Aspetto >
// "Home a elenco", gli stessi luoghi in card). Sostituisce la Home con il marchio.
// La mappa occupa lo spazio che resta, mai meno di _minMap: con il testo grande la
// pagina scorre invece di schiacciare la mappa. Sfondo e scena dello stile dietro.
// Larghezze e margini da AtlasPageInset (atlas_layout.dart), come le altre pagine:
// sul computer barra e card restano larghe al massimo come gli elenchi, centrate, e la
// mappa cresce in proporzione restando al centro (correzioni del 09/12/2026, punto 6).
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../compendium/providers/compendium_choices_providers.dart';
import '../../../compendium/providers/compendium_providers.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/layout/atlas_background.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../../settings/provider/appearance_provider.dart';
import '../domain/home_place.dart';
import '../../mascot/presentation/guide/guide_steps.dart';
import '../../mascot/presentation/guide/guide_target.dart';
import 'home_header.dart';
import 'home_places.dart';
import 'home_quick_cards.dart';
import 'map/home_map.dart';

/// Altezza minima della mappa.
const double _minMap = 420;

class HomeDashboard extends ConsumerWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance = ref.watch(appearanceProvider);
    final history = ref.watch(compendiumHistoryProvider);
    final entries = ref.watch(visibleCompendiumProvider).value ?? const [];
    final badges = {if (entries.any(history.isNew)) HomePlace.library};
    // Con il testo grande la mappa si allunga (fino a 1,6 volte), così le etichette ci stanno.
    final text = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    // Material trasparente: i tocchi con l'effetto inchiostro (InkWell) ne hanno bisogno.
    return Material(
      type: MaterialType.transparency,
      child: AtlasBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              // Margine come le pagine a elenco (la Home non è dentro AtlasFixedHeaderPage).
              final pad = EdgeInsets.symmetric(
                horizontal: AtlasPageInset.compute(context, box.maxWidth),
              );
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: pad.copyWith(top: AtlasSpacing.sm),
                    sliver: const SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          HomeHeader(),
                          SizedBox(height: AtlasSpacing.sm),
                          GuideTarget(id: GuideTargets.homeCards, child: HomeQuickCards()),
                          SizedBox(height: AtlasSpacing.sm),
                        ],
                      ),
                    ),
                  ),
                  if (appearance.homeList)
                    SliverPadding(
                      padding: pad,
                      sliver: const SliverToBoxAdapter(child: HomePlaceList()),
                    )
                  else
                    SliverLayoutBuilder(
                      builder: (context, c) {
                        // Spazio che resta sotto le card (stabile mentre si scorre).
                        final rest =
                            c.viewportMainAxisExtent - c.precedingScrollExtent;
                        return SliverToBoxAdapter(
                          child: SizedBox(
                            height: math.max(rest, _minMap * text),
                            // Evidenziata dalla guida iniziale di Lucien (passo 2).
                            child: GuideTarget(
                              id: GuideTargets.homeMap,
                              child: HomeMap(
                                style: appearance.texture,
                                badges: badges,
                                onEnter: (p) => enterPlace(context, ref, p),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
