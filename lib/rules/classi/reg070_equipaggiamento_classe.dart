// REG070 — Equipaggiamento iniziale della classe (cartella: classi).
// Regola: ogni classe offre una scelta fra due o tre pacchetti (A, B, a volte C): oggetti più
//   monete d'oro, oppure solo monete. Alcune voci sono "a scelta" (un simbolo sacro fra tre,
//   uno strumento musicale, uno strumento da artigiano o musicale). Le monete si possono
//   spendere subito in equipaggiamento (lo decide il giocatore con il DM).
// Fonte: SRD 5.2.1 p. 20 (inglese), "Choose Starting Equipment", e la riga "Starting
//   Equipment" della tabella di ogni classe (es. Barbaro p. 28).
// Esempio: Barbaro A → ascia bipenne, 4 asce, dotazione da esploratore e 15 mo; B → 75 mo.
//   Bardo A → … uno strumento musicale a scelta (scelta [instrument]) … e 19 mo.
// Dati: data.equipment {a, b, c?} delle voci CLS: voci {id, count}, {name: {it, en}, count}
//   (oggetti senza scheda, es. il libro degli incantesimi), {choose: [codici] | categoria}.
//   Categorie: "instrument" = strumenti con variantOf "musical_instrument"; "artisan" =
//   strumenti con toolKind "artisan". Non tocca l'inventario: dice solo cosa arriva.
// Test: test/rules/classi/reg070_equipaggiamento_classe_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg070Info =
    RuleInfo(code: 'REG070', folder: 'classi', file: 'reg070_equipaggiamento_classe', srdPage: 20);

/// Una voce che arriva: codice del compendio oppure nome (oggetto senza scheda), e quantità.
class EquipmentLine {
  const EquipmentLine({this.id, this.name = const {}, this.count = 1, this.weightLb = 0});

  final String? id;
  final Map<String, String> name;
  final int count;

  /// Peso di un pezzo in libbre, solo per gli oggetti senza scheda (gli altri lo hanno nella loro voce).
  final double weightLb;
}

/// Pacchetti offerti dalla classe, in ordine ('a', 'b', 'c').
List<String> classEquipmentOptions(Map<String, Object?> data) =>
    [...((data['equipment'] as Map?) ?? const {}).keys.whereType<String>()]..sort();

/// Monete d'oro del pacchetto [option] (0 se non c'è).
int classEquipmentGp(Map<String, Object?> data, String option) =>
    ((_option(data, option)?['gp'] as num?) ?? 0).toInt();

/// Per ogni voce "a scelta" del pacchetto, in ordine, i codici fra cui scegliere.
/// [tools] = dati degli strumenti visibili per codice (servono per le categorie).
List<List<String>> classEquipmentChoices(
  Map<String, Object?> data,
  String option,
  Map<String, Map<String, Object?>> tools,
) =>
    [
      for (final it in _items(data, option))
        if (it['choose'] != null) _choices(it['choose'], tools),
    ];

/// Voci del pacchetto [option] con le scelte [picks] (in ordine, una per voce "a scelta").
/// Null se manca una scelta o non è fra quelle ammesse, o se il pacchetto non esiste.
List<EquipmentLine>? classEquipment(
  Map<String, Object?> data,
  String option, {
  List<String> picks = const [],
  Map<String, Map<String, Object?>> tools = const {},
}) {
  if (_option(data, option) == null) return null;
  final queue = [...picks];
  final lines = <EquipmentLine>[];
  for (final it in _items(data, option)) {
    final count = (it['count'] as num? ?? 1).toInt();
    if (it['choose'] != null) {
      final pick = queue.isEmpty ? null : queue.removeAt(0);
      if (!_choices(it['choose'], tools).contains(pick)) return null;
      lines.add(EquipmentLine(id: pick, count: count));
    } else if (it['id'] is String) {
      lines.add(EquipmentLine(id: it['id'] as String, count: count));
    } else if (it['name'] is Map) {
      lines.add(EquipmentLine(name: {
        for (final MapEntry(:key, :value) in (it['name'] as Map).entries)
          if (value is String) '$key': value,
      }, count: count, weightLb: (it['weightLb'] as num? ?? 0).toDouble()));
    } else {
      return null;
    }
  }
  return lines;
}

Map? _option(Map<String, Object?> data, String option) => ((data['equipment'] as Map?) ?? const {})[option] as Map?;

List<Map> _items(Map<String, Object?> data, String option) =>
    ((_option(data, option)?['items'] as List?) ?? const []).whereType<Map>().toList();

/// Codici ammessi per una voce "a scelta": elenco di codici o categorie di strumenti.
List<String> _choices(Object? choose, Map<String, Map<String, Object?>> tools) {
  final list = choose is List ? choose.whereType<String>().toList() : [if (choose is String) choose];
  bool inCategory(Map<String, Object?> t, String c) =>
      (c == 'instrument' && t['variantOf'] == 'musical_instrument') || (c == 'artisan' && t['toolKind'] == 'artisan');
  return [
    for (final c in list)
      if (c == 'instrument' || c == 'artisan')
        for (final MapEntry(:key, :value) in tools.entries)
          if (inCategory(value, c)) key
          else ...[]
      else
        c,
  ];
}
