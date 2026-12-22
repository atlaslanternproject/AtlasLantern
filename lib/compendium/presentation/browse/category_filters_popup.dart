// COMPENDIO — pop-up "Filtri" delle sottopagine della Biblioteca (22/12/2026): si apre con
// l'icona Filtri nell'intestazione (category_header_actions.dart). Dentro c'è la barra dei
// filtri di sempre (EntryFiltersBar, la stessa della Revisione): ogni scelta vale subito e
// si salva tra le scelte del compendio; si chiude con "Fatto" o toccando fuori.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../domain/compendium_entry.dart';
import '../../providers/compendium_choices_providers.dart';
import 'entry_filters_bar.dart';

/// Apre i filtri delle voci [all] (quelle della sottopagina).
Future<void> showCategoryFilters(BuildContext context, List<CompendiumEntry> all) {
  final l10n = context.l10n;
  return showAtlasPopup<void>(
    context,
    (popupContext) => AtlasPopup(
      key: const Key('category-filters-popup'),
      title: l10n.compFilters,
      content: Consumer(
        builder: (context, ref, _) {
          final c = ref.watch(compendiumChoicesProvider);
          return EntryFiltersBar(
            all: all,
            filters: c.filters,
            onChanged: (f) => ref.read(compendiumChoicesProvider.notifier).update(c.copyWith(filters: f)),
          );
        },
      ),
      actions: [AtlasPopupButton(text: l10n.compDone, onPressed: () => Navigator.pop(popupContext))],
    ),
  );
}
