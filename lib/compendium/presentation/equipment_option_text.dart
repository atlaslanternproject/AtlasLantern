// COMPENDIO — un'opzione di equipaggiamento iniziale in parole (24/12/2026), UNICA per
// background e classi: "Armatura di cuoio, 2 × Pugnale, uno a scelta tra …, 19 mo".
// Elementi possibili in `items`:
//   {id, count}                              voce del compendio (nome dalla lingua scelta)
//   {id, count, focus: "druidic"|"arcane"}   arma usata come focus ("Bastone ferrato (focus druidico)")
//   {choose: [ID…], count}                   una voce a scelta tra quelle elencate
//   {choose: "instrument" | ["artisan", "instrument"], count}   una a scelta di una categoria
//   {sameAsTool: true, …}                    lo stesso strumento scelto per la competenza
//   {name: {it, en}, count}                  oggetto dell'SRD che non è (ancora) nel compendio
// Se una voce collegata non è visibile resta il codice. Solo lettura dei dati.
import '../../l10n/app_localizations.dart';
import 'equipment_facts.dart' show EntryName;
import 'item_facts.dart';

final _code = RegExp(r'^[A-Z]{3}\d{3}$');

/// Categorie di strumenti ("strumenti musicali o strumenti da artigiano").
String toolKindsText(AppLocalizations l10n, Object? kinds) =>
    (kinds is List ? kinds : [kinds]).map((k) => l10n.compClassToolKind('$k')).join(l10n.compClassOr);

String equipmentOptionText(AppLocalizations l10n, Object? raw, String lang, EntryName nameOf) {
  final o = raw as Map;
  String name(Object? id) => nameOf('$id') ?? '$id';
  String what(Map it) {
    if (it['sameAsTool'] == true) return l10n.compBgSameTool;
    final choose = it['choose'];
    if (choose is String || (choose is List && !choose.any((c) => _code.hasMatch('$c')))) {
      return l10n.compClassToolChoice(1, toolKindsText(l10n, choose));
    }
    if (choose is List) return l10n.compBgChoice(choose.map(name).join(' / '));
    if (it['name'] case final Map n) return '${n[lang] ?? n['en']}';
    final base = name(it['id']);
    return it['focus'] == null ? base : l10n.compClassFocus(base, '${it['focus']}');
  }

  return [
    for (final it in (o['items'] as List).cast<Map>())
      () {
        final count = (it['count'] as num? ?? 1).toInt();
        return count == 1 ? what(it) : l10n.compPackItem(count, what(it));
      }(),
    itemPriceText(l10n, ((o['gp'] as num?) ?? 0).toInt() * 100, lang),
  ].join(', ');
}
