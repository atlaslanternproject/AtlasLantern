// PERSONAGGI — PF, CA, Iniziativa e Velocità con i passaggi spiegati ("Perché questo numero?"),
// calcolo UNICO per la creazione (creation_numbers.dart, dalla bozza) e per la scheda
// (sheet_numbers.dart, dal personaggio salvato e dal suo livello). 30/12/2026. Regole usate:
// - PF: REG065 (Dado Vita al massimo al 1° livello, poi i valori salvati; Costituzione a ogni
//   livello, minimo 1) e REG064 (tratti e talenti con hpPerLevel);
// - CA: REG046 con l'armatura e lo scudo posseduti, solo se c'è l'addestramento (REG049); la
//   Difesa senza armatura dai dati della classe; i talenti con armorClassBonus (Stile Difesa).
//   Fra le combinazioni possibili si mostra la più alta;
// - Iniziativa: prova di Destrezza (REG083), più il bonus di competenza con Allerta;
// - Privilegi che cambiano un numero (Movimento veloce, Resilienza draconica…): REG066;
// - Velocità: REG060 (con l'opzione della specie), meno REG047 se l'armatura chiede più Forza.
// NON coperti: gli incantesimi che cambiano la CA (es. Armatura magica) e i bonus temporanei.
// Codici dei passaggi: hitDie, laterDice, laterFixed, ability e abilityLevels (AST), entry (voce),
// base, proficiency (talento), heavyArmor (armatura), feature (codice del privilegio). Solo Dart puro.
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../rules/rules.dart';

/// Una classe per i calcoli: dati, livello, punti ferita salvati (il primo è il Dado Vita al
/// massimo) e ciò che danno privilegi e opzioni già ottenuti.
class NumberClass {
  const NumberClass(this.data, {this.level = 1, this.hp = const [], this.grants = const [], this.bonuses = const {}});
  final ClassData data;
  final int level;
  final List<int> hp;
  final List<ClassGrant> grants;

  /// Privilegi che cambiano un numero (REG066): codice → bonus.
  final Map<String, FeatureBonus> bonuses;
}

/// Tutto ciò che serve ai calcoli, da qualunque parte arrivi.
class NumberFacts {
  const NumberFacts({this.classes = const [], this.level = 1, this.species, this.speciesId, this.speciesOption, this.scores, this.feats = const [], this.armor = const [], this.armorChosen = false, this.shieldChosen = false});

  /// La prima classe è quella del 1° livello. Vuoto = niente PF e CA.
  final List<NumberClass> classes;
  final int level;
  final SpeciesData? species;
  final String? speciesId;
  final String? speciesOption;

  /// I 6 punteggi finali; null = non ancora tutti scelti.
  final Map<Ast, int>? scores;
  final List<CompendiumEntry> feats;

  /// Armature e scudi posseduti; solo quelli indossati se il giocatore l'ha detto ([armorChosen],
  /// [shieldChosen]): allora valgono anche se la CA è più bassa di quella possibile.
  final List<CompendiumEntry> armor;
  final bool armorChosen;
  final bool shieldChosen;
}

class CharacterNumbers {
  const CharacterNumbers({this.hp, this.ac, this.initiative, this.speed, this.armor, this.shield = false});

  /// null = manca ancora qualcosa per calcolarlo.
  final Explained<int>? hp;
  final Explained<int>? ac;
  final Explained<int>? initiative;
  final Explained<int>? speed;

  /// L'armatura e lo scudo contati nella CA.
  final CompendiumEntry? armor;
  final bool shield;
}

CharacterNumbers characterNumbers(NumberFacts f) {
  final scores = f.scores, species = f.species;
  final armor = scores == null || f.classes.isEmpty ? null : _bestArmor(f, scores);
  return CharacterNumbers(
    armor: armor?.worn,
    shield: armor?.shield ?? false,
    hp: scores == null || f.classes.isEmpty ? null : _hp(f, scores),
    ac: armor == null ? null : Explained.sum(armor.steps),
    initiative: scores == null
        ? null
        : Explained.sum([
            _ability(scores, Ast.dex),
            for (final x in f.feats)
              if (_effects(x).any((e) => e['code'] == 'initiativeProficiency')) ExplainStep('proficiency', proficiencyBonus(f.level), detail: x.id),
          ]),
    speed: species == null
        ? null
        : Explained.sum([
            ExplainStep('entry', speciesSpeed(species, option: f.speciesOption), detail: f.speciesId),
            if (armor?.worn case final a? when armorSpeedPenalty(strScore: scores![Ast.str]!, strengthMin: _int(a, 'strengthMin')) > 0)
              ExplainStep('heavyArmor', -armorSpeedPenaltyFt, detail: a.id),
            for (final c in f.classes)
              for (final MapEntry(:key, value: b) in c.bonuses.entries)
                if (_speed(c, b, armor) case final n when n != 0) ExplainStep('feature', n, detail: key),
          ]),
  );
}

/// Piedi in più di un privilegio, se l'armatura mostrata lo permette.
int _speed(NumberClass c, FeatureBonus b, _Armor? armor) {
  final heavy = armor?.worn?.data['armorCategory'] == 'heavy';
  final blocked = switch (b.speedLimit) {
    SpeedLimit.heavyArmor => heavy,
    SpeedLimit.anyArmorOrShield => armor?.worn != null || (armor?.shield ?? false),
    null => false,
  };
  if (blocked) return 0;
  final column = b.speedColumn == null ? null : c.data.column(b.speedColumn!)?.values[c.level.clamp(1, 20) - 1];
  return column is num ? column.toInt() : b.speed;
}

ExplainStep _ability(Map<Ast, int> scores, Ast a, {int? value}) => ExplainStep('ability', value ?? abilityModifier(scores[a]!), detail: a.code);

int? _int(CompendiumEntry e, String key) => (e.data[key] as num?)?.toInt();
Iterable<Map> _effects(CompendiumEntry feat) => ((feat.data['effects'] as List?) ?? const []).whereType<Map>();

Explained<int> _hp(NumberFacts f, Map<Ast, int> scores) {
  final con = abilityModifier(scores[Ast.con]!), first = f.classes.first;
  var dice = 0, fixed = 0, total = firstLevelHitPoints(first.data.hitDie, con);
  for (final (i, c) in f.classes.indexed) {
    for (var l = i == 0 ? 1 : 0; l < c.level; l++) {
      final saved = l < c.hp.length ? c.hp[l] : null;
      final die = saved ?? fixedHitPointsPerLevel(c.data.hitDie);
      if (saved == null) {
        fixed += die;
      } else {
        dice += die;
      }
      total += levelUpHitPoints(die, con);
    }
  }
  return Explained.sum([
    ExplainStep('hitDie', first.data.hitDie),
    if (dice != 0) ExplainStep('laterDice', dice),
    if (fixed != 0) ExplainStep('laterFixed', fixed),
    ExplainStep(f.level > 1 ? 'abilityLevels' : 'ability', total - first.data.hitDie - dice - fixed, detail: Ast.con.code),
    if (f.species case final s? when speciesHpBonus(s, f.level) != 0) ExplainStep('entry', speciesHpBonus(s, f.level), detail: f.speciesId),
    for (final c in f.classes)
      for (final MapEntry(:key, value: b) in c.bonuses.entries)
        if (b.hpPerClassLevel != 0) ExplainStep('feature', b.hpPerClassLevel * c.level, detail: key),
    for (final x in f.feats)
      for (final e in _effects(x))
        if (e['hpPerLevel'] case final num n) ExplainStep('entry', n.toInt() * f.level, detail: x.id),
  ]);
}

typedef _Armor = ({List<ExplainStep> steps, CompendiumEntry? worn, bool shield});

/// La combinazione con la CA più alta fra armature e scudi posseduti e difesa senza armatura.
_Armor _bestArmor(NumberFacts f, Map<Ast, int> scores) {
  final grants = [for (final c in f.classes) ...c.grants];
  final trained = {...f.classes.first.data.armor, for (final g in grants) ...g.armor};
  final shield = trained.contains('shields') ? f.armor.where((e) => e.data['armorCategory'] == 'shield').firstOrNull : null;
  final dex = abilityModifier(scores[Ast.dex]!);
  // Detto dal giocatore: l'armatura che indossa vale sempre, anche senza addestramento (REG049).
  final body = f.armor.where((e) => e.data['armorCategory'] != 'shield' && e.data['acBase'] is num);
  final must = f.armorChosen ? body.firstOrNull : null;
  final carried = f.shieldChosen && f.armor.any((e) => e.data['armorCategory'] == 'shield');

  _Armor build(CompendiumEntry? worn, {String? extra, bool shieldOk = true}) {
    final ac = worn == null ? null : ArmorAc(base: _int(worn, 'acBase')!, addDex: worn.data['addDex'] == true, dexMax: _int(worn, 'dexMax'));
    final hand = shieldOk ? shield : null;
    final base = armorClass(dexMod: dex, armor: ac, shieldBonus: hand == null ? null : _int(hand, 'acBonus'));
    return (
      worn: worn,
      shield: hand != null || carried,
      steps: [
        for (final s in base.steps)
          switch (s.code) {
            'base' => worn == null ? s : ExplainStep('entry', s.value, detail: worn.id),
            'shield' => ExplainStep('entry', s.value, detail: hand!.id),
            _ => _ability(scores, Ast.dex, value: s.value),
          },
        if (extra != null) _ability(scores, Ast.byCode(extra)!),
        for (final x in f.feats)
          for (final e in _effects(x))
            if (e['code'] == 'armorClassBonus' && worn != null && ((e['whileWearing'] as List?) ?? const []).contains(worn.data['armorCategory']))
              ExplainStep('entry', (e['value'] as num).toInt(), detail: x.id),
      ],
    );
  }

  int total(_Armor a) => a.steps.fold(0, (n, s) => n + s.value);
  if (must != null) return build(must);
  final all = [
    build(null),
    for (final g in grants)
      if (g.unarmoredDefense case final u? when u.shield || !carried) build(null, extra: u.ability, shieldOk: u.shield),
    for (final c in f.classes)
      for (final b in c.bonuses.values)
        if (b.unarmoredAbility case final a?) build(null, extra: a.code),
    for (final e in body)
      if (trained.contains(e.data['armorCategory'])) build(e),
  ];
  return all.reduce((a, b) => total(b) > total(a) ? b : a);
}
