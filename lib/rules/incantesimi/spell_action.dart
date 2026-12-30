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
//   rolls   [{dice: "2d4+4", kind: "damage"|"heal"|"tempHp"|"bonus"|"penalty", damage: "DMG004",
//             damageOptions: ["DMG001", …] (29/12/2026: tipo di danno a scelta, al posto di damage),
//             addMod: true (somma il modificatore da incantatore), perTurn: true (lo stesso
//             tiro si rifà nei turni successivi: danno o cura, non solo il tiro salvezza),
//             onHit: true (danni aggiunti al colpo di un attacco con tiro per colpire:
//             con un critico si tirano due volte i dadi, REG017)}]
//   count   3          dardi, raggi o fasci: ognuno tira tutti i rolls (di base 1)
//   upcast  {from: 1, every: 1, count: 1, add: [{roll: 0, dice: "1d6"} | {roll: 0, flat: 5}]}
//   30/12/2026, campi facoltativi di ogni tiro (chi non li usa resta com'era):
//     noCrit: true   il critico non raddoppia questo tiro (es. l'esplosione di Coltello di ghiaccio)
//     noSave: true   il tiro salvezza e la sua metà non riguardano questo tiro
//     apart: true    si mostra a parte e non entra nel totale
//     label: codice  nome del tiro al posto del tipo (vedi [spellRollLabels], testi spellRollLabel)
//     note: codice   breve frase accanto al tiro (vedi [spellRollNotes], testi spellRollNote)
//   cantrip "dice" | "count"   trucchetto: crescono i dadi o i raggi (REG059)
//   trigger "hp_over_100" | "teleport_blocked" | "stone_broken" | "against_command" |
//           "wakes_after_failed_save"   i danni si tirano solo
//           in quel caso: una frase accanto al pulsante lo dice (vedi [spellTriggers])
//   29/12/2026 (Parte 6): "bonus"/"penalty" = dado che il bersaglio somma o sottrae a un tiro
//   (Benedizione, Anatema, Guida); rolls può essere VUOTO se c'è attack o save (solo il tiro
//   per colpire o il tiro salvezza, niente dadi da tirare: es. Blocca persone).
// Se un incantesimo non rientra nello schema resta solo testo: il motivo è in
// assets/compendium/checks/spell_roll_reasons.json (spell_roll_reasons.dart).
// Test: test/rules/incantesimi/spell_action_test.dart. Solo Dart puro.
import '../caratteristiche/ast.dart';
import '../danni/dmg.dart';
import 'spell_action_check.dart';

export 'spell_action_check.dart';

/// Tipo delle voci nel compendio.
const String spellActionType = 'spell_action';

enum SpellAttack { melee, ranged }

enum SpellRollKind { damage, heal, tempHp, bonus, penalty }

/// Casi in cui i danni si tirano solo a una condizione (testo IT/EN: spellTrigger…).
const List<String> spellTriggers = ['hp_over_100', 'teleport_blocked', 'stone_broken', 'against_command', 'wakes_after_failed_save'];

/// Nomi dei tiri al posto del tipo (30/12/2026; testo IT/EN: spellRollLabel…).
const List<String> spellRollLabels = ['damage_taken', 'max_hp'];

/// Frasi brevi accanto a un tiro (30/12/2026; testo IT/EN: spellRollNote…).
const List<String> spellRollNotes = ['explosion', 'next_turn_failed_save', 'start_of_turn', 'end_of_turn', 'half_on_miss', 'nearby_creatures'];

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
  const SpellRollSpec({
    required this.dice,
    required this.kind,
    this.damage,
    this.damageOptions = const [],
    this.addMod = false,
    this.perTurn = false,
    this.onHit = false,
    this.noCrit = false,
    this.noSave = false,
    this.apart = false,
    this.label,
    this.note,
  });

  final SpellDice dice;
  final SpellRollKind kind;
  final Dmg? damage;

  /// Tipi di danno tra cui scegliere (29/12/2026); vuoto se il tipo è uno solo ([damage]).
  final List<Dmg> damageOptions;
  final bool addMod;
  final bool perTurn;
  final bool onHit;
  final bool noCrit;
  final bool noSave;
  final bool apart;
  final String? label;
  final String? note;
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
  const SpellAction({required this.spell, required this.batch, required this.rolls, this.attack, this.save, this.onSave, this.count = 1, this.upcast, this.cantrip, this.trigger});

  final String spell;
  final int batch;
  final List<SpellRollSpec> rolls;
  final SpellAttack? attack;
  final Ast? save;
  final String? onSave;
  final int count;
  final SpellUpcast? upcast;
  final String? cantrip;
  final String? trigger;

  bool get needsMod => rolls.any((r) => r.addMod);
  bool has(SpellRollKind k) => rolls.any((r) => r.kind == k);

  /// Il critico vale per questo tiro: incantesimo con tiro per colpire, o danni aggiunti a un colpo.
  bool critFor(SpellRollSpec r) => r.kind == SpellRollKind.damage && !r.noCrit && (attack != null || r.onHit);

  /// Si può scegliere il critico (almeno un tiro di danni lo ammette).
  bool get canCrit => rolls.any(critFor);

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
      trigger: d['trigger'] as String?,
      rolls: [
        for (final r in d['rolls']! as List)
          SpellRollSpec(
            dice: SpellDice.parse((r as Map)['dice'])!,
            kind: SpellRollKind.values.byName(r['kind'] as String),
            damage: Dmg.byCode(r['damage'] as String?),
            damageOptions: [for (final c in (r['damageOptions'] as List?) ?? const []) Dmg.byCode('$c')!],
            addMod: r['addMod'] == true,
            perTurn: r['perTurn'] == true,
            onHit: r['onHit'] == true,
            noCrit: r['noCrit'] == true,
            noSave: r['noSave'] == true,
            apart: r['apart'] == true,
            label: r['label'] as String?,
            note: r['note'] as String?,
          ),
      ],
      upcast: up == null
          ? null
          : SpellUpcast(
              from: (up['from'] as num).toInt(),
              every: (up['every'] as num?)?.toInt() ?? 1,
              count: (up['count'] as num?)?.toInt() ?? 0,
              add: [for (final a in (up['add'] as List?) ?? const []) UpcastAdd(roll: ((a as Map)['roll'] as num).toInt(), dice: SpellDice.parse(a['dice']), flat: (a['flat'] as num?)?.toInt() ?? 0)],
            ),
    );
  }
}
