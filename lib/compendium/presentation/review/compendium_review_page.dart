// REVISIONE COMPENDIO — elenco (modalità sviluppatore, 08/12/2026):
// - "Copia le revisioni": il JSON da incollare a Claude (review_store.dart), con quante
//   decisioni sono ancora "da riportare" (F3: la revisione parte da reviews.json);
// - UNICA per tutti i tipi (F3, 09/12/2026): filtro Tipo (incantesimi, condizioni,
//   fondamenta, regole REG, oggetti…);
// - filtri Da rivedere / Approvate / Da correggere, ricerca IT/EN/codice, e in più
//   fonte, livello, scuola, classe, testo italiano mancante (browse/entry_filters_bar.dart, la stessa barra del compendio);
// - "Approva tutti quelli filtrati" con conferma e "Annulla l'ultima approvazione multipla";
// - tocco su una voce → scheda con Approva / Da correggere;
// - 24/12/2026: filtri Lotto (dati di tiro) e Classe (classe e sottoclassi), review_chip_filter.dart.
// Fuori dalla modalità sviluppatore la pagina è vuota (come la pagina sviluppatore).
import 'package:flutter/material.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/settings/atlas_settings_card.dart';
import '../../../features/settings/presentation/widgets/settings_subpage.dart';
import '../../../features/settings/provider/dev_mode_provider.dart';
import '../../data/review_store.dart';
import '../../data/shipped_reviews.dart';
import '../../domain/search_index.dart';
import '../../providers/compendium_providers.dart';
import '../../domain/compendium_entry.dart';
import 'review_chip_filter.dart';
import 'review_entry_tile.dart';
import '../browse/entry_filters_bar.dart';
import 'review_logic.dart';

class CompendiumReviewPage extends ConsumerStatefulWidget {
  const CompendiumReviewPage({super.key});

  @override
  ConsumerState<CompendiumReviewPage> createState() => _CompendiumReviewPageState();
}

class _CompendiumReviewPageState extends ConsumerState<CompendiumReviewPage> {
  ReviewFilter _filter = ReviewFilter.toReview;
  EntryFilters _more = const EntryFilters();
  String _query = '';

  /// Tipi scelti nel filtro Tipo (vuoto = tutti).
  Set<String> _types = const {};

  /// Lotti scelti dei dati di tiro (vuoto = tutti).
  Set<int> _batches = const {};

  /// Classi scelte (vuoto = tutte): la classe e le sue sottoclassi.
  Set<String> _classes = const {};
  List<CompendiumEntry> _shown = const [];
  List<CompendiumEntry> _all = const [];

  /// Stato di prima dell'ultima approvazione multipla (per Annulla), o null.
  Map<String, EntryReview?>? _lastBatch;

  Future<void> _approveAll() async {
    final l10n = context.l10n;
    final ids = [for (final e in _shown) e.id];
    final ok = await showAtlasConfirm(context,
        title: l10n.reviewApproveAllTitle(ids.length),
        message: l10n.reviewApproveAllMessage(ids.length),
        confirmText: l10n.reviewApproveAll(ids.length),
        iconAsset: AtlasIcons.devApprove);
    if (!ok) return;
    final before = await ref.read(compendiumReviewsProvider.notifier).setMany(ids, reviewApproved);
    if (mounted) setState(() => _lastBatch = before);
  }

  Future<void> _undoBatch() async {
    final before = _lastBatch;
    if (before == null) return;
    await ref.read(compendiumReviewsProvider.notifier).restore(before);
    if (mounted) setState(() => _lastBatch = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!ref.watch(devModeProvider).enabled) {
      return SettingsSubpage(title: l10n.devCompendiumReview, subtitle: l10n.devModeOff, children: const []);
    }
    final local = ref.watch(compendiumReviewsProvider);
    final shipped = ref.watch(shippedReviewsProvider).value ?? const <String, EntryReview>{};
    final data = ref.watch(compendiumProvider);
    final present = {for (final e in data.value?.byId.values ?? const <CompendiumEntry>[]) e.type};
    final List<Widget> list = data.when(
      loading: () => const [Center(child: CircularProgressIndicator())],
      error: (_, _) => [AtlasErrorBox(message: l10n.reviewLoadError, lucien: true)],
      data: (d) {
        final all = sortedEntries(d.byId.values);
        final found = _query.trim().isEmpty ? all : sortedEntries(SearchIndex(all).search(_query, limit: 400));
        final shown = found
            .where((e) =>
                matchesFilter(e, local, _filter, shipped) &&
                _more.matches(e) &&
                (_types.isEmpty || _types.contains(e.type)) &&
                matchesBatch(e, _batches) &&
                matchesClass(e, _classes))
            .toList();
        _shown = shown;
        _all = all;
        return [
          Text(l10n.reviewCount(shown.length), style: TextStyle(color: context.atlas.textMuted)),
          if (shown.isEmpty) Text(l10n.reviewEmpty, style: TextStyle(color: context.atlas.textSecondary)),
          for (final e in shown)
            ReviewEntryTile(
              entry: e,
              status: effectiveStatus(e, local, shipped),
              pending: isPendingReport(e.id, local, shipped),
              onTap: () => context.push(AppRoutes.compendiumReviewEntry(e.id)),
            ),
        ];
      },
    );
    return SettingsSubpage(
      title: l10n.devCompendiumReview,
      subtitle: l10n.devCompendiumReviewSubtitle,
      children: [
        AtlasSettingsCard(
          iconAsset: AtlasIcons.devCopy,
          title: l10n.reviewExport,
          subtitle: l10n.reviewExportSubtitle(pendingReportCount(local, shipped)),
          onTap: local.isEmpty
              ? null
              : () async {
                  await Clipboard.setData(
                      ClipboardData(text: ref.read(compendiumReviewsProvider.notifier).exportJson()));
                  if (context.mounted) await showAtlasMessage(context, l10n.reviewExportDone);
                },
        ),
        SegmentedButton<ReviewFilter>(
          style: SegmentedButton.styleFrom(minimumSize: const Size(0, AtlasLayout.minTouchTarget)),
          segments: [
            ButtonSegment(value: ReviewFilter.toReview, label: Text(l10n.reviewFilterToReview)),
            ButtonSegment(value: ReviewFilter.approved, label: Text(l10n.reviewFilterApproved)),
            ButtonSegment(value: ReviewFilter.toFix, label: Text(l10n.reviewFilterToFix)),
          ],
          selected: {_filter},
          onSelectionChanged: (s) => setState(() => _filter = s.first),
        ),
        Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
          for (final t in reviewTypes)
            if (present.contains(t))
              FilterChip(
                key: Key('review-type-$t'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                label: Text(l10n.compTypeName(t)),
                selected: _types.contains(t),
                onSelected: (on) => setState(() => _types = on ? {..._types, t} : ({..._types}..remove(t))),
              ),
        ]),
        ReviewChipFilter<int>(
          label: l10n.reviewBatchFilter,
          keyPrefix: 'review-batch',
          options: [for (final b in spellActionBatches(_all)) (b, l10n.spellFactBatch(b))],
          selected: _batches,
          onChanged: (s) => setState(() => _batches = s),
        ),
        ReviewChipFilter<String>(
          label: l10n.reviewClassFilter,
          keyPrefix: 'review-class',
          options: [for (final c in reviewClasses(_all)) (c.id, c.displayName(Localizations.localeOf(context).languageCode))],
          selected: _classes,
          onChanged: (s) => setState(() => _classes = s),
        ),
        EntryFiltersBar(all: _all, filters: _more, review: true, onChanged: (f) => setState(() => _more = f)),
        if (_shown.isNotEmpty && _filter != ReviewFilter.approved)
          AtlasSettingsCard(
            iconAsset: AtlasIcons.devApprove,
            title: l10n.reviewApproveAll(_shown.length),
            subtitle: l10n.reviewApproveAllSubtitle,
            onTap: _approveAll,
          ),
        if (_lastBatch != null)
          AtlasSettingsCard(
            iconAsset: AtlasIcons.devUndo,
            title: l10n.reviewUndoBatch(_lastBatch!.length),
            subtitle: l10n.reviewUndoBatchSubtitle,
            onTap: _undoBatch,
          ),
        TextField(
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.reviewSearchHint),
          onChanged: (v) => setState(() => _query = v),
        ),
        ...list,
      ],
    );
  }
}
