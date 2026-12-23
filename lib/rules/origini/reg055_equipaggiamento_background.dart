// REG055 — Equipaggiamento del background (cartella: origini).
// Regola: ogni background offre una scelta tra il suo pacchetto di equipaggiamento (A) e
//   50 mo (B). Nel pacchetto A alcune voci sono "a scelta" (es. il simbolo sacro) o
//   "lo stesso scelto sopra" (il gioco del Soldato = lo strumento scelto).
// Fonte: SRD 5.2.1 p. 83 (inglese), "Parts of a Background" → Equipment.
// Esempio: Soldato, A con lo strumento "dadi" → lancia, arco corto, 20 frecce, dadi…
//   e 14 mo; B → niente oggetti e 50 mo.
// Dati: data.equipment {a, b} e data.tool delle voci BCK. Non tocca l'inventario: dice solo
// cosa arriva (lo collegherà la scheda del personaggio).
// Test: test/rules/origini/reg055_equipaggiamento_background_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg055Info =
    RuleInfo(code: 'REG055', folder: 'origini', file: 'reg055_equipaggiamento_background', srdPage: 83);

/// Cosa arriva: oggetti (codice, quantità) e monete d'oro.
class StartingEquipment {
  const StartingEquipment(this.items, this.gp);

  final List<(String, int)> items;
  final int gp;
}

/// Strumento del background: quello fisso o [pick] fra quelli a scelta; null se manca la scelta.
String? backgroundTool(Map<String, Object?> data, {String? pick}) {
  final tool = (data['tool'] as Map?) ?? const {};
  if (tool['id'] is String) return tool['id'] as String;
  final options = (tool['choose'] as List?) ?? const [];
  return options.contains(pick) ? pick : null;
}

/// Equipaggiamento scelto ([option] 'a' o 'b'). [picks] = scelte per le voci "a scelta", in
/// ordine; [toolPick] = strumento scelto. Null se manca una scelta o non è valida.
StartingEquipment? backgroundEquipment(
  Map<String, Object?> data,
  String option, {
  List<String> picks = const [],
  String? toolPick,
}) {
  final o = ((data['equipment'] as Map?) ?? const {})[option] as Map?;
  if (o == null) return null;
  final queue = [...picks];
  final items = <(String, int)>[];
  for (final it in ((o['items'] as List?) ?? const []).cast<Map>()) {
    final count = (it['count'] as num? ?? 1).toInt();
    final String? id;
    if (it['sameAsTool'] == true) {
      id = backgroundTool(data, pick: toolPick);
    } else if (it['choose'] is List) {
      final pick = queue.isEmpty ? null : queue.removeAt(0);
      id = (it['choose'] as List).contains(pick) ? pick : null;
    } else {
      id = it['id'] as String?;
    }
    if (id == null) return null;
    items.add((id, count));
  }
  return StartingEquipment(items, (o['gp'] as num? ?? 0).toInt());
}
