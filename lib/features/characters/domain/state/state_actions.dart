// STATO DI GIOCO — ciò che succede al tavolo (31/12/2026). Ogni azione dà un personaggio nuovo;
// "Annulla" rimette quello di prima (character_undo.dart). Regole: danni, cure e PF temporanei REG019,
// morte REG020, concentrazione REG058. L'app non decide: chi gioca tocca, il DM ha l'ultima parola.
// Partono sempre dai numeri VERI di sheet_state.dart, così un conto fuori posto si aggiusta da solo.
// Solo Dart puro.
import '../../../../rules/rules.dart';
import '../character.dart';
import 'sheet_state.dart';

class DamageResult {
  const DamageResult(this.character, {this.concentrationCheck, this.concentrationLost = false, this.fell = false, this.instantDeath = false});
  final Character character;

  /// CD del tiro salvezza su Costituzione per restare concentrati (null = non serve).
  final int? concentrationCheck;

  /// A 0 PF la concentrazione finisce da sola.
  final bool concentrationLost;

  /// È arrivato ora a 0 punti ferita.
  final bool fell;
  final bool instantDeath;
}

Character _with(Character c, GameState Function(GameState s) change) => c.withState(change(c.play.state));

/// Subisce [amount] danni, già ridotti da resistenze. A 0 PF ogni danno è un fallimento (due se [critical]).
DamageResult takeDamage(Character c, SheetState view, int amount, {bool critical = false}) {
  final hp = view.hp;
  if (hp == null || amount <= 0) return DamageResult(c);
  final hit = hp.takeDamage(amount), now = hit.hp, spell = c.play.state.concentration;
  final wasDown = hp.isZero, hurt = amount > hit.absorbedByTemp;
  final saves = wasDown && hurt ? view.saves.damaged(critical: critical) : view.saves;
  final failures = hit.instantDeath ? 3 : saves.failures;
  return DamageResult(
    _with(c, (s) => s.copyWith(damage: now.max - now.current, temp: now.temp, deathFail: failures, concentration: now.isZero ? '' : spell)),
    concentrationCheck: spell.isEmpty || now.isZero ? null : concentrationDc(amount),
    concentrationLost: spell.isNotEmpty && now.isZero,
    fell: now.isZero && !wasDown,
    instantDeath: hit.instantDeath,
  );
}

/// Recupera [amount] punti ferita; da 0 PF si rialza e i tiri contro la morte si azzerano.
Character heal(Character c, SheetState view, int amount) {
  final hp = view.hp;
  if (hp == null || amount <= 0) return c;
  final now = hp.heal(amount);
  return _with(c, (s) => s.copyWith(damage: now.max - now.current, deathOk: 0, deathFail: 0));
}

/// Punti ferita temporanei: non si sommano. L'interfaccia propone il più alto, sceglie il giocatore.
Character setTemp(Character c, int amount) => _with(c, (s) => s.copyWith(temp: amount.clamp(0, maxTempPoints)));

/// Massimo dei temporanei (come nelle regole Firestore).
const int maxTempPoints = 999;

Map<String, int> _put(Map<String, int> m, String key, int spent) => {...m, key: spent}..removeWhere((_, v) => v == 0);

/// [left] slot rimasti nel gruppo [g].
Character setSlotsLeft(Character c, SlotGroup g, int left) => _with(c, (s) => s.copyWith(slots: _put(s.slots, g.key, g.max - left.clamp(0, g.max))));

/// [left] usi rimasti con la chiave [key] su [max].
Character setUsesLeft(Character c, String key, int max, int left) => _with(c, (s) => s.copyWith(uses: _put(s.uses, key, max - left.clamp(0, max))));

/// Spende un Dado Vita del gruppo [d] e recupera [rolled] + Costituzione, minimo 1 (REG021).
Character spendHitDie(Character c, SheetState view, HitDicePool d, {required int rolled, required int conMod}) {
  if (d.left <= 0 || view.hp == null || view.down) return c;
  final healed = heal(c, view, hitDieHealing(rolled, conMod));
  return _with(healed, (s) => s.copyWith(hitDice: _put(s.hitDice, d.classId, d.spent + 1)));
}

Character setInspiration(Character c, bool on) => _with(c, (s) => s.copyWith(inspiration: on));

/// Aggiunge la condizione [code] (o ne cambia la durata). L'Indebolimento ha i livelli: [setExhaustion].
/// Con Incapacitato, e con le condizioni che lo portano con sé, la concentrazione finisce.
Character addCondition(Character c, String code, {String duration = ''}) => _with(
    c,
    (s) => s.copyWith(
        conditions: {...s.conditions, code: duration}, concentration: endsConcentration(code) ? '' : s.concentration));

Character removeCondition(Character c, String code) => _with(c, (s) => s.copyWith(conditions: {...s.conditions}..remove(code)));

Character setExhaustion(Character c, int level) => _with(c, (s) => s.copyWith(exhaustion: level.clamp(0, 6)));

/// Incapacitato, Paralizzato, Pietrificato, Stordito e Privo di sensi (SRD 5.2.1, glossario).
bool endsConcentration(String code) => const {
      Condition.incapacitated, Condition.paralyzed, Condition.petrified, Condition.stunned, Condition.unconscious, //
    }.contains(Condition.byCode(code));

/// Si concentra su [spell] ('' = smette): una concentrazione sola alla volta.
Character concentrateOn(Character c, String spell) => _with(c, (s) => s.copyWith(concentration: spell));

/// Tiro contro la morte con [natural] sul d20 e [penalty] (Indebolimento, 0 o meno). Con 20 naturale
/// torna a 1 punto ferita, 1 naturale vale due fallimenti: il resto conta il totale.
({Character character, DeathState state}) rollDeathSave(Character c, SheetState view, int natural, {int penalty = 0}) {
  final r = view.saves.roll(natural == 1 || natural == 20 ? natural : (natural + penalty).clamp(2, 19));
  if (r.state == DeathState.revived) return (character: heal(c, view, 1), state: r.state);
  return (character: setDeathSaves(c, r.saves), state: r.state);
}

/// Successi e fallimenti segnati a mano.
Character setDeathSaves(Character c, DeathSaves d) => _with(c, (s) => s.copyWith(deathOk: d.successes, deathFail: d.failures));
