// COMPENDIO — ingresso, la "Biblioteca" (Q11-3, mockup Compendio): sopra la ricerca in
// TUTTO il compendio (italiano, inglese, alias, codici, con errori di battitura:
// search_index.dart), poi i riquadri delle categorie con il numero di voci letto dai
// pacchetti ("in arrivo" se non ci sono dati), sotto gli aperti di recente
// (library_grid.dart, centrati e allineati a titolo e ricerca).
// L'app normale conta solo le voci APPROVATE; in modalità sviluppatore anche le bozze.
// Al primo avvio segna tutte le voci di oggi come già viste (niente NEW ovunque).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/brand/atlas_loader.dart';
import '../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../../../features/settings/presentation/widgets/settings_search_field.dart';
import '../../providers/compendium_choices_providers.dart';
import '../../providers/compendium_providers.dart';
import 'entry_row.dart';
import 'entry_viewer.dart';
import 'library_grid.dart';
import '../../../features/mascot/presentation/guide/guide_steps.dart';
import '../../../features/mascot/presentation/guide/guide_target.dart';
import '../../../features/mascot/presentation/guide/page_guide_gate.dart';

class CompendiumHomePage extends ConsumerStatefulWidget {
  const CompendiumHomePage({super.key});

  @override
  ConsumerState<CompendiumHomePage> createState() => _CompendiumHomePageState();
}

class _CompendiumHomePageState extends ConsumerState<CompendiumHomePage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = ref.watch(compendiumProvider);
    final visible = ref.watch(visibleCompendiumProvider).value;
    final history = ref.watch(compendiumHistoryProvider);
    final favorites = ref.watch(compendiumChoicesProvider.select((c) => c.favorites));
    // Solo se ci sono voci: con il compendio vuoto "seen" resterebbe vuoto e si rifarebbe a ogni disegno.
    if (data.value != null && data.value!.byId.isNotEmpty && history.seen.isEmpty) {
      Future.microtask(() => ref.read(compendiumHistoryProvider.notifier).baseline(data.value!.byId.values));
    }
    Widget body;
    if (data.hasError) {
      // Stessi margini della pagina (dentro l'intestazione: Builder).
      body = Builder(
        builder: (context) => Padding(
          padding: EdgeInsets.symmetric(horizontal: AtlasPageInset.of(context), vertical: AtlasSpacing.md),
          child: AtlasErrorBox(message: l10n.compLoadError, lucien: true),
        ),
      );
    } else if (visible == null) {
      body = const Center(child: AtlasLoader());
    } else if (_query.trim().isNotEmpty) {
      final results = ref.watch(compendiumSearchProvider)?.search(_query) ?? const [];
      body = results.isEmpty
          ? Builder(builder: (context) => Padding(
              padding: EdgeInsets.symmetric(horizontal: AtlasPageInset.of(context), vertical: AtlasSpacing.lg),
              // Ricerca senza risultati: lo dice Lucien confuso (mascotte_v3, 09/12/2026).
              child: Row(key: const Key('search-empty'), crossAxisAlignment: CrossAxisAlignment.end, children: [
                const AtlasMascot(mood: LucienMoods.searchEmpty, size: 96),
                Expanded(child: AtlasSpeechBubble(speaker: l10n.mascotName, text: l10n.compSearchEmpty)),
              ]),
            ))
          : Builder(
              builder: (context) {
                final inset = AtlasPageInset.of(context); // margine della pagina (sotto l'intestazione)
                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(inset, 0, inset, AtlasSpacing.lg),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AtlasSpacing.sm),
                  itemBuilder: (context, i) => EntryRow(
                    entry: results[i],
                    favorite: favorites.contains(results[i].id),
                    isNew: history.isNew(results[i]),
                    onTap: () => openEntryViewer(context, results, i),
                  ),
                );
              },
            );
    } else {
      body = LibraryGrid(visible: visible);
    }
    // Guida della Biblioteca (Lucien): la prima volta, e di nuovo con il "?" accanto alla ricerca.
    return PageGuideGate(
      page: PageGuides.library,
      child: AtlasFixedHeaderPage(
        title: l10n.navPageTitle(l10n.navCompendium, l10n.navCompendiumPage), // come la barra
        contentWidth: (available) => libraryContentWidth(context, available),
        body: Column(
          children: [
            Builder(
              builder: (context) => Padding(
                padding: EdgeInsets.symmetric(horizontal: AtlasPageInset.of(context)),
                child: Row(
                  children: [
                    Expanded(
                      child: GuideTarget(
                        id: GuideTargets.librarySearch,
                        child: SettingsSearchField(
                          padded: false,
                          hintText: l10n.compSearchHint,
                          onChanged: (q) => setState(() => _query = q),
                        ),
                      ),
                    ),
                    const PageGuideButton(page: PageGuides.library),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AtlasSpacing.sm),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
