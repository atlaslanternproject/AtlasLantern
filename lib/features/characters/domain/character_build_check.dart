// PERSONAGGI — controlli della costruzione del personaggio prima di salvare (schema 2,
// 26/12/2026). Gli STESSI limiti delle regole Firestore (firestore.rules, validBase2) più
// quelli che le regole non sanno fare (i codici dentro le liste). Se un limite cambia:
// character_limits.dart, firestore.rules e test/firestore_rules/rules.test.mjs.
// Usato da character_validation.dart. Solo Dart puro.
import '../../../rules/rules.dart';
import 'character_build.dart';
import 'character_limits.dart';

/// Codice del problema: costruzione del personaggio non valida (tradotto in modo generico).
const String problemBuild = 'build';

/// Codice del problema: un punteggio fuori da 1–30.
const String problemAbilities = 'abilities';

bool _code(String? c) => c != null && c.isNotEmpty && c.length <= maxCodeLength;
bool _codes(List<String> l, int max, {int length = maxCodeLength}) =>
    l.length <= max && l.every((c) => c.isNotEmpty && c.length <= length);
bool _choices(Map<String, List<String>> m, int keys, int codes) =>
    m.length <= keys &&
    m.entries.every((e) => e.key.isNotEmpty && e.key.length <= maxChoiceKeyLength && !e.key.contains('.') && _codes(e.value, codes, length: maxOptionLength));

/// Problemi dei punteggi (vuoto = validi).
List<String> abilityProblems(Map<Ast, int> scores) =>
    scores.length == Ast.values.length && scores.values.every(isValidAbilityScore) ? const [] : const [problemAbilities];

/// Problemi della costruzione (vuoto = si può salvare).
List<String> buildProblems(CharacterBuild b) {
  final ok = (b.abilityMethod == null || abilityMethods.contains(b.abilityMethod)) &&
      (b.species == null ||
          (_code(b.species!.id) &&
              (b.species!.option == null || (b.species!.option!.isNotEmpty && b.species!.option!.length <= maxOptionLength)) &&
              (b.species!.spellAbility == null || _code(b.species!.spellAbility)) &&
              (b.species!.skill == null || _code(b.species!.skill)))) &&
      (b.background == null ||
          (_code(b.background!.id) &&
              b.background!.increase.length >= 2 &&
              b.background!.increase.length <= 3 &&
              b.background!.increase.entries.every((e) => Ast.byCode(e.key) != null && (e.value == 1 || e.value == 2)) &&
              (b.background!.tool == null || _code(b.background!.tool)))) &&
      _codes(b.languages, maxLanguages) &&
      b.classes.length <= maxClasses &&
      b.classes.every((c) =>
          _code(c.id) &&
          c.level >= 1 &&
          c.level <= maxLevel &&
          (c.subclass == null || _code(c.subclass)) &&
          _codes(c.skills, maxClassSkills) &&
          c.hp.length <= maxLevel &&
          c.hp.every((h) => h >= 1 && h <= 12) &&
          _choices(c.choices, maxClassChoices, maxCodesPerChoice)) &&
      b.feats.length <= maxFeats &&
      b.feats.every((f) => _code(f.id) && f.level >= 1 && f.level <= maxLevel && _choices(f.choices, maxFeatChoices, maxCodesPerFeatChoice)) &&
      _codes(b.spells.cantrips, maxCantrips) &&
      _codes(b.spells.prepared, maxPreparedSpells) &&
      _codes(b.spells.book, maxSpellbook) &&
      (b.classEquipment == null || const {'a', 'b', 'c'}.contains(b.classEquipment)) &&
      (b.backgroundEquipment == null || const {'a', 'b'}.contains(b.backgroundEquipment)) &&
      b.overrides.length <= maxOverrides &&
      b.overrides.every((o) => o.path.isNotEmpty && o.path.length <= maxOverridePathLength);
  return ok ? const [] : const [problemBuild];
}
