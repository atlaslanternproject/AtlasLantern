// COMPENDIO — ingresso, la "Biblioteca" (Q11-3, mockup Compendio): sopra la ricerca in
// TUTTO il compendio (italiano, inglese, alias, codici, con errori di battitura:
// search_index.dart), poi i riquadri delle categorie con il numero di voci letto dai
// pacchetti ("in arrivo" se non ci sono dati), sotto gli aperti di recente.
// L'app normale conta solo le voci APPROVATE; in modalità sviluppatore anche le bozze.
// Al primo avvio segna tutte le voci di oggi come già viste (niente NEW ovunque).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/brand/atlas_loader.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../../../features/settings/presentation/widgets/settings_search_field.dart';
import '../../domain/compendium_browse.dart';
import '../../domain/compendium_category.dart';
import '../../providers/compendium_choices_providers.dart';
import '../../providers/compendium_providers.dart';
import '../entry_icon.dart';
import 'category_tile.dart';
import 'entry_row.dart';
import 'entry_viewer.dart';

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
    final p = context.atlas;
    final data = ref.watch(compendiumProvider);
    final visible = ref.watch(visibleCompendiumProvider).value;
    final history = ref.watch(compendiumHistoryProvider);
    final favorites = ref.watch(compendiumChoicesProvider.select((c) => c.favorites));
    if (data.value != null && history.seen.isEmpty) {
      Future.microtask(() => ref.read(compendiumHistoryProvider.notifier).baseline(data.value!.byId.values));
    }
    final inset = AtlasPageInset.of(context);
    Widget body;
    if (data.hasError) {
      body = Padding(
        padding: EdgeInsets.all(inset),
        child: AtlasErrorBox(message: l10n.compLoadError),
      );
    } else if (visible == null) {
      body = const Center(child: AtlasLoader());
    } else if (_query.trim().isNotEmpty) {
      final results = ref.watch(compendiumSearchProvider)?.search(_query) ?? const [];
      body = results.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(AtlasSpacing.lg),
              child: Text(l10n.compSearchEmpty, style: AtlasText.body.copyWith(color: p.textSecondary)),
            )
          : ListView.separated(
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
    } else {
      final counts = countByCategory(visible);
      final byId = {for (final e in visible) e.id: e};
      final recent = [for (final id in history.recent) ?byId[id]];
      body = ListView(
        padding: EdgeInsets.fromLTRB(inset, 0, inset, AtlasSpacing.lg),
        children: [
          GridView.count(
            crossAxisCount: (MediaQuery.sizeOf(context).width / 150).floor().clamp(3, 6),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AtlasSpacing.sm,
            crossAxisSpacing: AtlasSpacing.sm,
            childAspectRatio: 0.95 / MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
            children: [
              for (final c in CompendiumCategory.values)
                CategoryTile(
                  category: c,
                  count: counts[c]!,
                  hasNew: visible.any((e) => c.contains(e) && history.isNew(e)),
                  onTap: () => context.push(AppRoutes.compendiumCategory(c.name)),
                ),
            ],
          ),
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
    }
    return AtlasFixedHeaderPage(
      title: l10n.compHomeTitle,
      subtitle: l10n.compHomeSubtitle,
      body: Column(
        children: [
          SettingsSearchField(hintText: l10n.compSearchHint, onChanged: (q) => setState(() => _query = q)),
          const SizedBox(height: AtlasSpacing.sm),
          Expanded(child: body),
        ],
      ),
    );
  }
}
