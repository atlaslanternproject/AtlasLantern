// RICERCA OVUNQUE — apre un risultato nella carta aperta della Biblioteca (entry_viewer.dart),
// con le altre voci trovate a destra e a sinistra (ognuna una volta sola).
// Una classe trovata dentro un privilegio o una supplica si apre su quella riga, già aperta
// (focus: chiave della parte, class_text.dart).
import 'package:flutter/widgets.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/domain/global_search.dart';
import '../../../compendium/presentation/browse/entry_viewer.dart';

Future<void> openSearchResult(BuildContext context, List<SearchResult> all, SearchResult chosen) {
  final seen = <String>{};
  final entries = <CompendiumEntry>[
    for (final r in all)
      if (seen.add(r.entry.id)) r.entry,
  ];
  final index = entries.indexWhere((e) => e.id == chosen.entry.id);
  return openEntryViewer(context, entries, index < 0 ? 0 : index, focus: chosen.hit?.section?.key);
}
