// REVISIONE COMPENDIO — elenco (modalità sviluppatore, 08/12/2026):
// - "Copia le revisioni": il JSON da incollare a Claude (review_store.dart);
// - filtri Da rivedere / Approvate / Da correggere, ricerca IT/EN/codice;
// - tocco su una voce → scheda con Approva / Da correggere.
// Fuori dalla modalità sviluppatore la pagina è vuota (come la pagina sviluppatore).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/settings/atlas_settings_card.dart';
import '../../../features/settings/presentation/widgets/settings_subpage.dart';
import '../../../features/settings/provider/dev_mode_provider.dart';
import '../../data/review_store.dart';
import '../../domain/search_index.dart';
import '../../providers/compendium_providers.dart';
import 'review_entry_tile.dart';
import 'review_logic.dart';

class CompendiumReviewPage extends ConsumerStatefulWidget {
  const CompendiumReviewPage({super.key});

  @override
  ConsumerState<CompendiumReviewPage> createState() => _CompendiumReviewPageState();
}

class _CompendiumReviewPageState extends ConsumerState<CompendiumReviewPage> {
  ReviewFilter _filter = ReviewFilter.toReview;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!ref.watch(devModeProvider).enabled) {
      return SettingsSubpage(title: l10n.devCompendiumReview, subtitle: l10n.devModeOff, children: const []);
    }
    final local = ref.watch(compendiumReviewsProvider);
    final data = ref.watch(compendiumProvider);
    final List<Widget> list = data.when(
      loading: () => const [Center(child: CircularProgressIndicator())],
      error: (_, _) => [AtlasErrorBox(message: l10n.reviewLoadError)],
      data: (d) {
        final all = sortedEntries(d.byId.values);
        final found = _query.trim().isEmpty ? all : sortedEntries(SearchIndex(all).search(_query, limit: 400));
        final shown = found.where((e) => matchesFilter(e, local, _filter)).toList();
        return [
          Text(l10n.reviewCount(shown.length), style: TextStyle(color: context.atlas.textMuted)),
          if (shown.isEmpty) Text(l10n.reviewEmpty, style: TextStyle(color: context.atlas.textSecondary)),
          for (final e in shown)
            ReviewEntryTile(
              entry: e,
              review: local[e.id],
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
          icon: Icons.content_copy,
          title: l10n.reviewExport,
          subtitle: l10n.reviewExportSubtitle(local.length),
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
        TextField(
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.reviewSearchHint),
          onChanged: (v) => setState(() => _query = v),
        ),
        ...list,
      ],
    );
  }
}
