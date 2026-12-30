// CREAZIONE — PF, CA, Iniziativa e Velocità al 1° livello, con i passaggi spiegati ("Perché
// questo numero?"), dai dati della bozza (30/12/2026). Regole usate:
// - PF: REG065 (Dado Vita al massimo + Costituzione) e REG064 (tratti e talenti con hpPerLevel);
// - CA: REG046 con l'armatura e lo scudo dei pacchetti scelti, solo se c'è l'addestramento
//   (REG049); la Difesa senza armatura di Barbaro e Monaco dai dati della classe; i talenti con
//   armorClassBonus (Stile Difesa). Fra le combinazioni possibili si mostra la più alta;
// - Iniziativa: prova di Destrezza (REG083), più il bonus di competenza con Allerta;
// - Velocità: REG060 (con l'opzione della specie), meno REG047 se l'armatura chiede più Forza.
// NON coperti: gli incantesimi che cambiano la CA (es. Armatura magica) e i bonus temporanei.
// Codici dei passaggi, tradotti in creation_why.dart: hitDie, ability (AST), entry (voce),
// base, proficiency (talento), heavyArmor (armatura). Solo Dart puro.
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';
import 'creation_choice.dart';
import 'creation_choices.dart';
import 'creation_equipment.dart';
import 'creation_view.dart';

class CreationNumbers {
  const CreationNumbers({this.hp, this.ac, this.initiative, this.speed});

  /// null = manca ancora qualcosa per calcolarlo.
  final Explained<int>? hp;
  final Explained<int>? ac;
  final Explained<int>? initiative;
  final Explained<int>? speed;
}

ExplainStep _ability(Map<String, int> scores, Ast a, {int? value}) =>
    ExplainStep('ability', value ?? abilityModifier(scores[a.code]!), detail: a.code);

CreationNumbers creationNumbers(CreationView v) {
  final cls = v.classData, species = v.speciesData, scores = v.scores;
  final ready = scores.length == Ast.values.length;
  final feats = [for (final g in v.grants) if (g.kind == GrantKind.feat) ?v.catalog.byId[g.id]];
  final armor = !ready || cls == null ? null : _bestArmor(v, cls, scores, feats);
  return CreationNumbers(
    hp: !ready || cls == null ? null : _hp(v, cls, scores, feats),
    ac: armor == null ? null : Explained.sum(armor.steps),
    initiative: !ready
        ? null
        : Explained.sum([
            _ability(scores, Ast.dex),
            for (final f in feats)
              if (_effects(f).any((e) => e['code'] == 'initiativeProficiency')) ExplainStep('proficiency', proficiencyBonus(creationLevel), detail: f.id),
          ]),
    speed: species == null
        ? null
        : Explained.sum([
            ExplainStep('entry', speciesSpeed(species, option: v.draft.speciesOption), detail: v.species!.id),
            if (armor?.worn case final a? when armorSpeedPenalty(strScore: scores[Ast.str.code]!, strengthMin: _int(a, 'strengthMin')) > 0)
              ExplainStep('heavyArmor', -armorSpeedPenaltyFt, detail: a.id),
          ]),
  );
}

/// Categorie di armatura e scudo usate per la CA mostrata ('light', 'shield'…); vuoto = niente addosso.
Set<String> creationArmorKinds(CreationView v) => {
      for (final s in creationNumbers(v).ac?.steps ?? const <ExplainStep>[])
        if (v.catalog.byId[s.detail] case final e? when e.data['category'] == 'armor') '${e.data['armorCategory']}',
    };

int? _int(CompendiumEntry e, String key) => (e.data[key] as num?)?.toInt();
Iterable<Map> _effects(CompendiumEntry feat) => ((feat.data['effects'] as List?) ?? const []).whereType<Map>();

Explained<int> _hp(CreationView v, ClassData cls, Map<String, int> scores, List<CompendiumEntry> feats) => Explained.sum([
      ExplainStep('hitDie', cls.hitDie),
      _ability(scores, Ast.con, value: firstLevelHitPoints(cls.hitDie, abilityModifier(scores[Ast.con.code]!)) - cls.hitDie),
      if (v.speciesData case final s? when speciesHpBonus(s, creationLevel) != 0) ExplainStep('entry', speciesHpBonus(s, creationLevel), detail: v.species!.id),
      for (final f in feats)
        for (final e in _effects(f))
          if (e['hpPerLevel'] case final num n) ExplainStep('entry', n.toInt() * creationLevel, detail: f.id),
    ]);

/// Voci dei due pacchetti scelti (null finché manca una scelta).
List<EquipmentLine>? startingLines(CreationView v) {
  final cls = v.cls, bg = v.background;
  if (cls == null || bg == null) return null;
  final a = classEquipmentLines(v.draft, cls, v.catalog), b = backgroundEquipmentLines(bg, v.draft.bgEquipment, v.draft.bgPicks, v.draft.bgTool);
  return a == null || b == null ? null : [...a, ...b];
}

typedef _Armor = ({List<ExplainStep> steps, CompendiumEntry? worn});

/// La combinazione con la CA più alta fra armature e scudi dei pacchetti e difesa senza armatura.
_Armor _bestArmor(CreationView v, ClassData cls, Map<String, int> scores, List<CompendiumEntry> feats) {
  final trained = {...cls.armor, for (final g in classGrantsNow(v.draft, cls)) ...g.armor};
  final owned = [for (final l in startingLines(v) ?? const <EquipmentLine>[]) if (v.catalog.byId[l.id] case final e? when e.data['category'] == 'armor') e];
  final shield = trained.contains('shields') ? owned.where((e) => e.data['armorCategory'] == 'shield').firstOrNull : null;
  final dex = abilityModifier(scores[Ast.dex.code]!);

  _Armor build(CompendiumEntry? worn, {String? extra, bool shieldOk = true}) {
    final ac = worn == null ? null : ArmorAc(base: _int(worn, 'acBase')!, addDex: worn.data['addDex'] == true, dexMax: _int(worn, 'dexMax'));
    final hand = shieldOk ? shield : null;
    final base = armorClass(dexMod: dex, armor: ac, shieldBonus: hand == null ? null : _int(hand, 'acBonus'));
    return (
      worn: worn,
      steps: [
        for (final s in base.steps)
          switch (s.code) {
            'base' => worn == null ? s : ExplainStep('entry', s.value, detail: worn.id),
            'shield' => ExplainStep('entry', s.value, detail: hand!.id),
            _ => _ability(scores, Ast.dex, value: s.value),
          },
        if (extra != null) _ability(scores, Ast.byCode(extra)!),
        for (final f in feats)
          for (final e in _effects(f))
            if (e['code'] == 'armorClassBonus' && worn != null && ((e['whileWearing'] as List?) ?? const []).contains(worn.data['armorCategory']))
              ExplainStep('entry', (e['value'] as num).toInt(), detail: f.id),
      ],
    );
  }

  int total(_Armor a) => a.steps.fold(0, (n, s) => n + s.value);
  final all = [
    build(null),
    for (final g in classGrantsNow(v.draft, cls))
      if (g.unarmoredDefense case final u?) build(null, extra: u.ability, shieldOk: u.shield),
    for (final e in owned)
      if (trained.contains(e.data['armorCategory']) && e.data['acBase'] is num) build(e),
  ];
  return all.reduce((a, b) => total(b) > total(a) ? b : a);
}
