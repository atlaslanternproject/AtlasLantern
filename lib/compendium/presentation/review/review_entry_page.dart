// REVISIONE COMPENDIO — scheda di una voce con le azioni (modalità sviluppatore,
// 08/12/2026): scheda unica (entry_view.dart) + Approva / Da correggere (con nota) /
// Togli la mia revisione. Dopo Approva o Da correggere si apre da sola la prossima
// voce da rivedere ("una voce alla volta"); se non ce ne sono si torna all'elenco.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../features/settings/presentation/widgets/settings_subpage.dart';
import '../../../features/settings/provider/dev_mode_provider.dart';
import '../../data/review_store.dart';
import '../../data/shipped_reviews.dart';
import '../../providers/compendium_providers.dart';
import '../entry_view.dart';
import '../spell/spell_action_facts.dart';
import '../../../rules/incantesimi/spell_action.dart';
import 'review_logic.dart';

class ReviewEntryPage extends ConsumerWidget {
  const ReviewEntryPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final entry = ref.watch(compendiumProvider).value?.byId[id];
    if (!ref.watch(devModeProvider).enabled || entry == null) {
      return SettingsSubpage(title: l10n.devCompendiumReview, subtitle: l10n.reviewEmpty, children: const []);
    }
    final local = ref.watch(compendiumReviewsProvider);
    final shipped = ref.watch(shippedReviewsProvider).value ?? const <String, EntryReview>{};
    final mine = local[id];
    final note = effectiveNote(id, local, shipped);
    final reviews = ref.read(compendiumReviewsProvider.notifier);
    Future<void> decide(String status, {String? note}) async {
      await reviews.set(id, status, note: note);
      if (!context.mounted) return;
      final all = sortedEntries(ref.read(compendiumProvider).value!.byId.values);
      final next = nextToReview(all, ref.read(compendiumReviewsProvider), id, shipped);
      if (next == null) {
        // Niente da rivedere: torna indietro, o alla lista se la scheda era aperta da un link diretto.
        context.canPop() ? context.pop() : context.go(AppRoutes.compendiumReview);
      } else {
        context.pushReplacement(AppRoutes.compendiumReviewEntry(next));
      }
    }

    const tall = Size(0, AtlasLayout.minTouchTarget);
    return SettingsSubpage(
      title: entry.displayName(Localizations.localeOf(context).languageCode),
      subtitle: l10n.devCompendiumReview,
      children: [
        // Dati di tiro (24/12/2026): i dati in parole e, sotto, il testo dell'incantesimo.
        if (entry.type == spellActionType) ..._spellActionView(context, ref, entry.data)
        else
        // Revisione (solo sviluppatore): i nomi collegati anche tra le bozze.
        EntryView(
            entry: entry,
            nameOf: entryNamesIn(ref.watch(compendiumProvider).value!.byId.values,
                Localizations.localeOf(context).languageCode)),
        if (note != null && note.isNotEmpty)
          Text(l10n.reviewNoteLabel(note), style: TextStyle(color: context.atlas.warning)),
        Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(minimumSize: tall),
            icon: const Icon(Icons.check),
            label: Text(l10n.reviewApprove),
            onPressed: () => decide(reviewApproved),
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: tall),
            icon: const Icon(Icons.build_outlined),
            label: Text(l10n.reviewToFix),
            onPressed: () async {
              final written = await _askNote(context, note);
              if (written != null) await decide(reviewToFix, note: written);
            },
          ),
          if (mine != null)
            TextButton(
              style: TextButton.styleFrom(minimumSize: tall),
              onPressed: () => reviews.remove(id),
              child: Text(l10n.reviewUndo),
            ),
        ]),
      ],
    );
  }
}

/// Dati di tiro + testo dell'incantesimo collegato (con "Tira dalla carta" per provarli).
List<Widget> _spellActionView(BuildContext context, WidgetRef ref, Map<String, Object?> data) {
  final action = SpellAction.fromData(data);
  final spell = ref.watch(compendiumProvider).value?.byId[data['spell']];
  return [
    if (action != null) SpellActionFacts(action: action),
    Text(context.l10n.spellFactSpellText, style: TextStyle(color: context.atlas.textMuted)),
    if (spell != null) EntryView(entry: spell),
  ];
}

/// Nota per "Da correggere"; null se si annulla.
Future<String?> _askNote(BuildContext context, String? initial) {
  final controller = TextEditingController(text: initial);
  return showAtlasPopup<String>(
    context,
    (popup) => AtlasPopup(
      title: popup.l10n.reviewNoteTitle,
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLines: 4,
        minLines: 2,
        decoration: InputDecoration(hintText: popup.l10n.reviewNoteHint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(popup), child: Text(popup.l10n.commonCancel)),
        AtlasPopupButton(
          text: popup.l10n.reviewToFix,
          onPressed: () => Navigator.pop(popup, controller.text.trim()),
        ),
      ],
    ),
  );
}
