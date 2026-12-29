// COMPENDIO — dati di un PIANO del Multiverso come righe "etichetta: valore" (29/12/2026,
// Parte 5): gruppo (etichetta fissa), allineamenti, città portale, piani tra cui si trova.
// Le voci dei piani sono solo nel pacchetto privato: qui nessun nome, solo i campi generici.
// Usato da entry_facts.dart.
import '../../l10n/app_localizations.dart';
import '../domain/compendium_entry.dart';
import 'equipment_facts.dart' show EntryName;

List<(String, String)> planeFacts(AppLocalizations l10n, CompendiumEntry e, EntryName names) {
  final d = e.data;
  final align = d['alignments'];
  final between = d['between'];
  return [
    (l10n.planeGroupLabel, l10n.planeGroup('${d['group']}')),
    if (align is List && align.isNotEmpty) (l10n.planeAlignmentsLabel, align.join(', ')),
    if (align is String && align.isNotEmpty) (l10n.planeAlignmentsLabel, align),
    if (d['gateTown'] case final String t when t.isNotEmpty) (l10n.planeGateTownLabel, t),
    if (between is List && between.isNotEmpty)
      (l10n.planeBetweenLabel, between.map((id) => names('$id') ?? '$id').join(', ')),
  ];
}
