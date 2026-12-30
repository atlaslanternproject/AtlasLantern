// SCHEDA — abilità, tiri salvezza, sensi, lingue e resistenze dal personaggio salvato (30/12/2026):
// - abilità: competenze di background, classe, specie, privilegi e talenti; Maestria (REG130);
//   Taumaturgo e Mago del Druido aggiungono la Saggezza (minimo +1) a due abilità (SRD 5.2);
// - tiri salvezza (REG010): quelli della PRIMA classe (REG127);
// - i privilegi che li cambiano (Factotum, Aura di protezione, Mente sfuggente…): REG066;
// - Percezione passiva (REG012): 10 + il bonus di Percezione;
// - senza una classe il livello non c'è: resta il solo modificatore, senza competenza.
// Codici dei passaggi, tradotti in sheet_why.dart: feature, ability, proficiencyBonus, expertise,
// thaumaturge, magician, passiveBase. Solo Dart puro.
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../../../creation/domain/creation_options.dart';
import '../character.dart';
import '../character_scores.dart';
import 'sheet_build.dart';
import 'sheet_casting.dart';

class SheetCheck<T> {
  const SheetCheck(this.of, this.bonus, {required this.proficient, this.expertise = false});
  final T of;
  final Explained<int> bonus;
  final bool proficient;
  final bool expertise;
}

class SheetSkills {
  const SheetSkills({required this.skills, required this.saves, required this.passivePerception});
  final List<SheetCheck<Abl>> skills;
  final List<SheetCheck<Ast>> saves;
  final Explained<int> passivePerception;
}

/// Opzioni di 1° livello che danno la Saggezza a due abilità di Intelligenza.
const Map<String, Set<Abl>> _wisdomHelps = {
  'thaumaturge': {Abl.arcana, Abl.religion},
  'magician': {Abl.arcana, Abl.nature},
};

SheetSkills sheetSkills(CharacterBase base, CreationCatalog catalog) {
  final b = base.build, classes = sheetClasses(base, catalog), scores = finalAbilities(base);
  final level = sheetLevel(base), pb = level == null ? 0 : proficiencyBonus(level);
  final saved = [for (final c in classes) ...[...c.choices, ...c.subclassChoices]];
  Iterable<String> picked(String kind) => saved.where((x) => x.choice.pick == kind).expand((x) => x.picks);
  final trained = {
    if (catalog.entry(b.background?.id, 'background') case final bg?) ...backgroundSkills(bg),
    for (final c in b.classes) ...c.skills,
    ?b.species?.skill,
    ...picked('skill'),
    for (final f in b.feats)
      for (final l in f.choices.values) ...l,
  };
  final expert = picked('expertise').toSet();
  final helps = {for (final c in classes) for (final o in c.options) if (_wisdomHelps.containsKey(o.code)) o.code};
  final wis = abilityModifier(scores[Ast.wis]!);

  final bonuses = {for (final c in classes) ...c.bonuses};
  final half = [for (final e in bonuses.entries) if (e.value.halfSkills) e.key].firstOrNull;

  Explained<int> check(Ast a, {required bool proficient, bool expertise = false, List<ExplainStep> more = const []}) => Explained.sum([
        ExplainStep('ability', abilityModifier(scores[a]!), detail: a.code),
        if (proficient && level != null) ExplainStep('proficiencyBonus', pb),
        if (proficient && expertise && level != null) ExplainStep('expertise', skillCheckBonus(0, pb, proficient: true, expertise: true).value - pb),
        ...more,
      ]);

  final skills = [
    for (final s in Abl.values)
      SheetCheck(
        s,
        check(s.ast, proficient: trained.contains(s.code), expertise: expert.contains(s.code), more: [
          for (final h in helps) if (_wisdomHelps[h]!.contains(s)) ExplainStep(h, wis < 1 ? 1 : wis),
          if (half != null && !trained.contains(s.code) && pb ~/ 2 > 0) ExplainStep('feature', pb ~/ 2, detail: half),
        ]),
        proficient: trained.contains(s.code),
        expertise: trained.contains(s.code) && expert.contains(s.code),
      ),
  ];
  final first = b.classes.firstOrNull;
  final saves = {for (final x in (catalog.entry(first?.id, 'class')?.data['saves'] as List?) ?? const []) '$x', for (final b in bonuses.values) for (final a in b.saves) a.code};
  final auras = [
    for (final MapEntry(:key, :value) in bonuses.entries)
      if (value.saveAura case final a?)
        if (abilityModifier(scores[a]!) case final mod) ExplainStep('feature', mod < 1 ? 1 : mod, detail: key),
  ];
  final perception = skills.firstWhere((s) => s.of == Abl.perception).bonus;
  return SheetSkills(
    skills: skills,
    saves: [for (final a in Ast.values) SheetCheck(a, check(a, proficient: saves.contains(a.code), more: auras), proficient: saves.contains(a.code))],
    passivePerception: Explained.sum([const ExplainStep('passiveBase', 10), ...perception.steps]),
  );
}

class SheetSenses {
  const SheetSenses({this.darkvision, this.tremorsense, this.truesight, this.languages = const [], this.resistances = const {}});

  /// Distanze in piedi; null = non ce l'ha.
  final int? darkvision;
  final int? tremorsense;
  final int? truesight;

  /// Codici LNG.
  final List<String> languages;
  final Set<Dmg> resistances;
}

final RegExp _language = RegExp(r'^LNG\d+$');

SheetSenses sheetSenses(CharacterBase base, CreationCatalog catalog) {
  final b = base.build, classes = sheetClasses(base, catalog), level = sheetLevel(base) ?? 1;
  final species = b.species == null ? null : catalog.speciesData(b.species!.id);
  int? max(Iterable<Object?> all) => all.whereType<num>().fold<int?>(null, (m, n) => m == null || n > m ? n.toInt() : m);
  return SheetSenses(
    darkvision: species == null ? null : speciesDarkvision(species, option: b.species!.option),
    tremorsense: species == null ? null : max(speciesTraitsAt(species, level).map((t) => t.raw['action'] == null ? t.raw['tremorsense'] : null)),
    truesight: max([
      for (final f in sheetFeats(base, catalog))
        for (final e in ((f.data['effects'] as List?) ?? const []).whereType<Map>())
          if (e['code'] == 'truesight') e['feet'],
    ]),
    languages: {
      ...b.languages,
      for (final c in classes) ...[
        for (final g in c.grants) ...g.languages,
        for (final l in c.pick.choices.values) ...l.where(_language.hasMatch),
      ],
      for (final f in b.feats)
        for (final l in f.choices.values) ...l.where(_language.hasMatch),
    }.toList(),
    resistances: species == null ? const {} : speciesResistances(species, option: b.species!.option),
  );
}
