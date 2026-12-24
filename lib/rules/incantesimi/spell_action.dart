// INCANTESIMI — dati di comportamento di un incantesimo (24/12/2026, decisione del
// proprietario: dati nel JSON, comportamento nel codice, testi approvati invariati).
// Una voce SAZ### del pacchetto "spell_actions" (tipo spell_action) per incantesimo SRD
// con numeri: si approva a parte in Revisione; l'incantesimo resta com'è.
// Schema di `data` (solo codici e numeri, mai parole):
//   spell   "SPL017"   incantesimo collegato (obbligatorio)
//   batch   1          lotto di inserimento (filtro in Revisione)
//   attack  "melee" | "ranged"            tiro per colpire (critico ammesso)
//   save    "AST002"   caratteristica del tiro salvezza del bersaglio
//   onSave  "half" | "none"               cosa succede se il tiro salvezza riesce
//   rolls   [{dice: "2d4+4", kind: "damage"|"heal"|"tempHp", damage: "DMG004",
//             addMod: true (somma il modificatore da incantatore), perTurn: true (si ripete
//             nei turni successivi, vedi testo)}]
//   count   3          dardi, raggi o fasci: ognuno tira tutti i rolls (di base 1)
//   upcast  {from: 1, every: 1, count: 1, add: [{roll: 0, dice: "1d6"} | {roll: 0, flat: 5}]}
//   cantrip "dice" | "count"   trucchetto: crescono i dadi o i raggi (REG059)
// Se un incantesimo non rientra nello schema resta solo testo (nessuna voce SAZ).
// Test: test/rules/incantesimi/spell_action_test.dart. Solo Dart puro.
import '../caratteristiche/ast.dart';
import '../danni/dmg.dart';

/// Tipo delle voci nel compendio.
const String spellActionType = 'spell_action';

enum SpellAttack { melee, ranged }

enum SpellRollKind { damage, heal, tempHp }

/// "2d4+4" → 2 dadi da 4 + 4. Solo i dadi che esistono nell'app (d4–d12).
final RegExp _diceRe = RegExp(r'^(\d+)d(4|6|8|10|12)(?:\+(\d+))?$');

class SpellDice {
  const SpellDice(this.count, this.sides, [this.bonus = 0]);

  final int count;
  final int sides;
  final int bonus;

  static SpellDice? parse(Object? raw) {
    final m = raw is String ? _diceRe.firstMatch(raw) : null;
    if (m == null || int.parse(m[1]!) < 1) return null;
    return SpellDice(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3] ?? '0'));
  }

  @override
  String toString() => '${count}d$sides${bonus > 0 ? '+$bonus' : ''}';
}

class SpellRollSpec {
  const SpellRollSpec({required this.dice, required this.kind, this.damage, this.addMod = false, this.perTurn = false});

  final SpellDice dice;
  final SpellRollKind kind;
  final Dmg? damage;
  final bool addMod;
  final bool perTurn;
}

/// Aumento per ogni gradino di slot: altri dadi ([dice]) o un numero fisso ([flat]) al tiro [roll].
class UpcastAdd {
  const UpcastAdd({required this.roll, this.dice, this.flat = 0});

  final int roll;
  final SpellDice? dice;
  final int flat;
}

class SpellUpcast {
  const SpellUpcast({required this.from, this.every = 1, this.count = 0, this.add = const []});

  final int from;
  final int every;
  final int count;
  final List<UpcastAdd> add;
}

class SpellAction {
  const SpellAction({
    required this.spell,
    required this.batch,
    required this.rolls,
    this.attack,
    this.save,
    this.onSave,
    this.count = 1,
    this.upcast,
    this.cantrip,
  });

  final String spell;
  final int batch;
  final List<SpellRollSpec> rolls;
  final SpellAttack? attack;
  final Ast? save;
  final String? onSave;
  final int count;
  final SpellUpcast? upcast;
  final String? cantrip;

  bool get needsMod => rolls.any((r) => r.addMod);
  bool has(SpellRollKind k) => rolls.any((r) => r.kind == k);

  /// Lettura dei dati; null se non sono validi (vedi [spellActionProblems]).
  static SpellAction? fromData(Map<String, Object?> d) {
    if (spellActionProblems(d).isNotEmpty) return null;
    final up = d['upcast'] as Map?;
    return SpellAction(
      spell: d['spell']! as String,
      batch: (d['batch']! as num).toInt(),
      attack: d['attack'] == null ? null : SpellAttack.values.byName(d['attack']! as String),
      save: Ast.byCode(d['save'] as String?),
      onSave: d['onSave'] as String?,
      count: (d['count'] as num?)?.toInt() ?? 1,
      cantrip: d['cantrip'] as String?,
      rolls: [
        for (final r in d['rolls']! as List)
          SpellRollSpec(
            dice: SpellDice.parse((r as Map)['dice'])!,
            kind: SpellRollKind.values.byName(r['kind'] as String),
            damage: Dmg.byCode(r['damage'] as String?),
            addMod: r['addMod'] == true,
            perTurn: r['perTurn'] == true,
          ),
      ],
      upcast: up == null
          ? null
          : SpellUpcast(
              from: (up['from'] as num).toInt(),
              every: (up['every'] as num?)?.toInt() ?? 1,
              count: (up['count'] as num?)?.toInt() ?? 0,
              add: [
                for (final a in (up['add'] as List?) ?? const [])
                  UpcastAdd(roll: ((a as Map)['roll'] as num).toInt(), dice: SpellDice.parse(a['dice']), flat: (a['flat'] as num?)?.toInt() ?? 0),
              ],
            ),
    );
  }
}

/// Problemi dei dati (vuoto = validi). Lo usa il controllo dei pacchetti.
List<String> spellActionProblems(Map<String, Object?> d) {
  final p = <String>[];
  if (d['spell'] is! String || !RegExp(r'^(SPL|CAN)\d{3}$').hasMatch(d['spell']! as String)) p.add('spell non valido');
  if (d['batch'] is! int || (d['batch']! as int) < 1) p.add('batch non valido');
  if (d['attack'] != null && !SpellAttack.values.any((a) => a.name == d['attack'])) p.add('attack sconosciuto');
  if (d['save'] != null && Ast.byCode(d['save'] as String?) == null) p.add('save sconosciuto');
  if (d['onSave'] != null && !['half', 'none'].contains(d['onSave'])) p.add('onSave sconosciuto');
  if ((d['onSave'] != null) != (d['save'] != null)) p.add('onSave e save vanno insieme');
  if (d['count'] != null && (d['count'] is! int || (d['count']! as int) < 1)) p.add('count non valido');
  if (d['cantrip'] != null && !['dice', 'count'].contains(d['cantrip'])) p.add('cantrip sconosciuto');
  final rolls = d['rolls'];
  if (rolls is! List || rolls.isEmpty) return p..add('rolls mancante');
  for (final r in rolls) {
    if (r is! Map) {
      p.add('roll non valido');
      continue;
    }
    if (SpellDice.parse(r['dice']) == null) p.add('dadi "${r['dice']}" non validi');
    final kind = SpellRollKind.values.where((k) => k.name == r['kind']).firstOrNull;
    if (kind == null) p.add('kind sconosciuto');
    if (kind == SpellRollKind.damage && Dmg.byCode(r['damage'] as String?) == null) p.add('tipo di danno mancante');
    if (kind != SpellRollKind.damage && r['damage'] != null) p.add('tipo di danno solo per i danni');
  }
  final up = d['upcast'];
  if (up != null) {
    if (up is! Map || up['from'] is! int || (up['from']! as int) < 1 || (up['from']! as int) > 9) return p..add('upcast.from non valido');
    if (up['every'] != null && (up['every'] is! int || (up['every']! as int) < 1)) p.add('upcast.every non valido');
    for (final a in (up['add'] as List?) ?? const []) {
      final ok = a is Map && a['roll'] is int && (a['roll']! as int) >= 0 && (a['roll']! as int) < rolls.length &&
          (SpellDice.parse(a['dice']) != null || (a['flat'] is int && (a['flat']! as int) > 0));
      if (!ok) p.add('upcast.add non valido');
    }
    if (((up['add'] as List?) ?? const []).isEmpty && (up['count'] ?? 0) == 0) p.add('upcast senza aumento');
  }
  if (d['cantrip'] != null && up != null) p.add('un trucchetto non usa slot superiori');
  return p;
}
