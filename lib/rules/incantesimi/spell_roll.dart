// INCANTESIMI — "Tira dalla carta" (24/12/2026): quanti dadi tirare e il risultato
// spiegato, dai dati di comportamento (spell_action.dart). Non applica niente a nessuno:
// il giocatore legge il risultato al tavolo, il DM decide.
// - slot superiore: per ogni gradino ([SpellUpcast.every] livelli sopra [SpellUpcast.from])
//   si aggiungono dadi, numeri fissi o dardi/raggi, come dice l'incantesimo;
// - trucchetti: i dadi o i raggi si moltiplicano con il livello del personaggio (REG059);
// - critico: solo con tiro per colpire o per i danni aggiunti a un colpo (onHit), si
//   tirano due volte i dadi di danno (REG017); con più raggi si sceglie raggio per raggio
//   (24/12/2026: ogni raggio ha il suo tiro per colpire);
// - modificatore da incantatore: lo scrive il giocatore, mai inventato (null = manca);
// - tiro salvezza riuscito con "metà": metà del totale, per difetto.
// - 30/12/2026: un tiro "a parte" (apart) non entra nel totale e ha la sua metà; un tiro
//   "noSave" resta intero anche se il tiro salvezza riesce.
// - dadi veri (28/12/2026, Torre > Gameplay su Manuale): il giocatore scrive il TOTALE di ogni
//   gruppo di dadi (spellDiceGroups dice quali, nell'ordine) e qui si aggiungono numero fisso e
//   modificatore, come con i dadi dell'app ([manualTotals]); senza, tutto come prima.
// Test: test/rules/incantesimi/spell_roll_test.dart. Solo Dart puro.
import 'reg059_trucchetti.dart';
import 'spell_action.dart';

/// Un tiro preparato: dadi già aumentati per slot o livello.
class PlannedRoll {
  const PlannedRoll(this.spec, this.dice);

  final SpellRollSpec spec;
  final SpellDice dice;
}

/// Cosa tirare: [instances] dardi/raggi, ognuno con tutti i [rolls].
class SpellRollPlan {
  const SpellRollPlan(this.instances, this.rolls);

  final int instances;
  final List<PlannedRoll> rolls;
}

/// Gradini di potenziamento con lo slot [slot] (0 se lo slot è quello base).
int upcastSteps(SpellUpcast? up, int slot) => up == null || slot <= up.from ? 0 : (slot - up.from) ~/ up.every;

/// Piano dei dadi per lo slot [level] (o il livello del personaggio per i trucchetti).
SpellRollPlan planSpellRoll(SpellAction a, int level) {
  final steps = upcastSteps(a.upcast, level);
  final scale = a.cantrip == null ? 1 : cantripScale(level);
  final instances = (a.count + steps * (a.upcast?.count ?? 0)) * (a.cantrip == 'count' ? scale : 1);
  return SpellRollPlan(instances, [
    for (var i = 0; i < a.rolls.length; i++)
      () {
        final base = a.rolls[i].dice;
        var count = base.count * (a.cantrip == 'dice' ? scale : 1);
        var bonus = base.bonus;
        for (final add in a.upcast?.add ?? const <UpcastAdd>[]) {
          if (add.roll != i) continue;
          if (add.dice != null && add.dice!.sides == base.sides) count += steps * add.dice!.count;
          bonus += steps * (add.flat + (add.dice?.bonus ?? 0));
        }
        return PlannedRoll(a.rolls[i], SpellDice(count, base.sides, bonus));
      }(),
  ]);
}

/// Un pezzo del risultato: un tiro di un dardo/raggio.
class RolledPart {
  const RolledPart({
    required this.instance,
    required this.spec,
    required this.sides,
    required this.values,
    required this.bonus,
    required this.mod,
    required this.total,
    this.critical = false,
    this.manualCount,
  });

  final int instance;
  final SpellRollSpec spec;
  final int sides;
  final List<int> values;
  final int bonus;
  final int mod;
  final int total;
  final bool critical;

  /// Dadi veri: quanti dadi ha tirato il giocatore ([values] ha solo il loro totale); null = dadi dell'app.
  final int? manualCount;
}

class SpellRollResult {
  const SpellRollResult(this.parts, {required this.halfOnSave});

  final List<RolledPart> parts;

  /// Almeno un pezzo con il critico.
  bool get critical => parts.any((p) => p.critical);
  final bool halfOnSave;

  /// Pezzi che entrano nel totale (30/12/2026: senza quelli "a parte").
  List<RolledPart> get main => [
    for (final p in parts)
      if (!p.spec.apart) p,
  ];

  /// Pezzi mostrati a parte, fuori dal totale.
  List<RolledPart> get apart => [
    for (final p in parts)
      if (p.spec.apart) p,
  ];

  /// Il tiro salvezza riguarda il pezzo [p] (incantesimo con metà e tiro non "noSave").
  bool savesHalf(RolledPart p) => halfOnSave && !p.spec.noSave;

  /// Totale per tipo (danni per tipo di danno, cura, PF temporanei).
  Map<String, int> get totals {
    final out = <String, int>{};
    for (final p in main) {
      // Danni di un tipo a scelta (29/12/2026): chiave "choice".
      final key = p.spec.label ?? (p.spec.kind == SpellRollKind.damage ? (p.spec.damage?.code ?? 'choice') : p.spec.kind.name);
      out[key] = (out[key] ?? 0) + p.total;
    }
    return out;
  }

  int get total => main.fold(0, (a, p) => a + p.total);

  /// Totale se il tiro salvezza riesce ("metà dei danni", per difetto): i tiri "noSave"
  /// restano interi; null se la metà non riguarda nessun pezzo del totale.
  int? get onSuccessfulSave {
    final half = main.where(savesHalf);
    if (half.isEmpty) return null;
    return main.where((p) => !savesHalf(p)).fold(0, (a, p) => a + p.total) + half.fold(0, (a, p) => a + p.total) ~/ 2;
  }
}

/// Errore: serve il modificatore da incantatore e non è stato scritto.
class MissingSpellModifier implements Exception {
  const MissingSpellModifier();
}

/// Gruppi di dadi da tirare, nell'ordine di [rollSpell]: (quanti dadi, facce).
List<(int, int)> spellDiceGroups(SpellAction a, SpellRollPlan plan, {required Set<SpellRollKind> kinds, Set<int> critical = const {}}) => [
  for (var i = 0; i < plan.instances; i++)
    for (final r in plan.rolls)
      if (kinds.contains(r.spec.kind) && r.dice.count > 0) (critical.contains(i) && a.critFor(r.spec) ? r.dice.count * 2 : r.dice.count, r.dice.sides),
];

/// Tira i dadi del piano. [die] dà un numero da 1 a sides (dadi dell'app o fissi nei test).
/// [kinds] = quali tiri fare (danni, oppure cura e PF temporanei).
/// [critical] = numeri (da 0) dei dardi/raggi che hanno fatto critico; con un solo
/// bersaglio basta {0}. Vale solo dove [SpellAction.critFor] lo ammette.
SpellRollResult rollSpell(
  SpellAction a,
  SpellRollPlan plan, {
  required Set<SpellRollKind> kinds,
  required int Function(int sides) die,
  int? mod,
  Set<int> critical = const {},
  List<int>? manualTotals,
}) {
  final parts = <RolledPart>[];
  var next = 0;
  for (var i = 0; i < plan.instances; i++) {
    for (final r in plan.rolls) {
      if (!kinds.contains(r.spec.kind)) continue;
      if (r.spec.addMod && mod == null) throw const MissingSpellModifier();
      final crit = critical.contains(i) && a.critFor(r.spec);
      final n = crit ? r.dice.count * 2 : r.dice.count;
      final manual = manualTotals != null && n > 0;
      final values = manual ? [manualTotals[next++]] : [for (var k = 0; k < n; k++) die(r.dice.sides)];
      final m = r.spec.addMod ? mod! : 0;
      final raw = values.fold(0, (s, v) => s + v) + r.dice.bonus + m;
      parts.add(RolledPart(instance: i, spec: r.spec, sides: r.dice.sides, values: values, bonus: r.dice.bonus, mod: m, total: raw < 0 ? 0 : raw, critical: crit, manualCount: manual ? n : null));
    }
  }
  return SpellRollResult(parts, halfOnSave: a.onSave == 'half' && kinds.contains(SpellRollKind.damage));
}
