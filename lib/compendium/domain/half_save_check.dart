// COMPENDIO — controllo "metà dei danni" (30/12/2026): confronta i dati di tiro (SAZ) con
// il testo italiano dell'incantesimo collegato. Se la voce ha danni e tiro salvezza:
// - il testo parla di "metà dei danni" ma onSave è "none" → avviso;
// - onSave è "half" ma il testo non ne parla → avviso.
// Le eccezioni giuste (es. la metà vale solo per un turno) stanno in un elenco con il
// motivo: tool/compendium/half_save_exceptions.json per i pacchetti pubblici, e
// half_save_exceptions.json accanto alle sorgenti per il privato (fuori dal repository).
// Lo usano tool/build_compendium.dart (avvisi) e test/compendium/half_save_check_test.dart.
import '../../rules/incantesimi/spell_action.dart';
import 'compendium_entry.dart';

/// "metà dei danni", "la metà di quei danni"…: se non trova una frase nuova, aggiungerla qui.
final RegExp halfDamageRe = RegExp(r'metà\s+(dei|di quei|di questi|di tali|del)\s+dann', caseSensitive: false);

/// Avvisi per le voci SAZ di [actions]; [spells] = incantesimi per ID (pubblici e privati).
/// [exceptions] = ID SAZ → motivo: quelle voci non danno avviso.
List<String> halfSaveWarnings(Iterable<CompendiumEntry> actions, Map<String, CompendiumEntry> spells, Map<String, String> exceptions) {
  final out = <String>[];
  for (final e in actions) {
    if (e.type != spellActionType || exceptions.containsKey(e.id)) continue;
    final d = e.data;
    final rolls = (d['rolls'] as List?) ?? const [];
    if (d['save'] == null || !rolls.any((r) => r is Map && r['kind'] == 'damage')) continue;
    final text = spells[d['spell']]?.text['it'] ?? '';
    final saysHalf = halfDamageRe.hasMatch(text);
    if (saysHalf && d['onSave'] != 'half') out.add('${e.id}: il testo dice "metà dei danni" ma onSave è "${d['onSave']}"');
    if (!saysHalf && d['onSave'] == 'half') out.add('${e.id}: onSave è "half" ma il testo non parla di metà dei danni');
  }
  return out;
}
