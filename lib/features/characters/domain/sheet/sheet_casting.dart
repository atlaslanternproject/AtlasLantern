// SCHEDA — i numeri della magia, dal personaggio salvato e dal suo livello (30/12/2026):
// - [castingNumbers]: CD (REG057) e attacco con incantesimo (REG056), spiegati passaggio per
//   passaggio, uno per caratteristica da incantatore: della classe, della specie e dei talenti;
// - [sheetSlots]: slot TOTALI per livello della classe (REG067), la Magia del patto a parte. Quanti
//   ne restano oggi non è salvato: la scheda non lo inventa (PROPOSTA-STATO-DI-GIOCO.md).
// Codici dei passaggi, tradotti in sheet_why.dart: spellBase, ability (AST), proficiencyBonus.
// Solo Dart puro.
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';
import '../character_scores.dart';
import 'sheet_spells.dart';

class SheetCasting {
  const SheetCasting(this.ability, this.sources, {required this.dc, required this.attack});
  final Ast ability;

  /// Chi usa questi numeri (classe, specie, talenti).
  final List<SpellSource> sources;
  final Explained<int> dc;
  final Explained<int> attack;
}

class SheetSlots {
  const SheetSlots(this.classId, this.counts, {required this.pact});
  final String classId;

  /// Slot per livello di incantesimo (indice 0 = 1° livello).
  final List<int> counts;

  /// Magia del patto: pochi slot, tutti dello stesso livello, tornano con un riposo breve.
  final bool pact;
}

/// Livello totale del personaggio; senza classe (modulo breve, dati vecchi) = null.
int? sheetLevel(CharacterBase base) => base.build.classes.isEmpty ? null : base.build.level.clamp(1, 20);

/// I numeri giusti per l'incantesimo [s]: quelli di chi lo dà; in mancanza, i primi.
SheetCasting? castingFor(List<SheetCasting> all, SheetSpell s) =>
    all.where((k) => k.sources.any((x) => s.sources.any((y) => y.origin == x.origin && y.entryId == x.entryId))).firstOrNull ?? all.firstOrNull;

List<SheetCasting> castingNumbers(CharacterBase base, CreationCatalog catalog) {
  final level = sheetLevel(base);
  if (level == null) return const [];
  final b = base.build, scores = finalAbilities(base), pb = proficiencyBonus(level);
  final byAbility = <Ast, List<SpellSource>>{};
  void add(String? code, SpellSource s) {
    if (Ast.byCode(code ?? '') case final a?) (byAbility[a] ??= []).add(s);
  }

  for (final c in b.classes) {
    add(catalog.classData(c.id)?.spellcasting?.ability, SpellSource(SpellOrigin.classe, entryId: c.id));
  }
  if (b.species case final sp?) add(sp.spellAbility, SpellSource(SpellOrigin.specie, entryId: sp.id));
  for (final f in b.feats) {
    add(f.choices['spellAbility']?.firstOrNull, SpellSource(SpellOrigin.talento, entryId: f.id));
  }
  return [
    for (final MapEntry(:key, :value) in byAbility.entries)
      () {
        final mod = abilityModifier(scores[key]!);
        final steps = [ExplainStep('ability', mod, detail: key.code), ExplainStep('proficiencyBonus', pb)];
        return SheetCasting(key, value,
            dc: Explained(saveDc(abilityMod: mod, proficiency: pb), [const ExplainStep('spellBase', 8), ...steps]),
            attack: Explained(spellAttackBonus(abilityMod: mod, proficiency: pb), steps));
      }(),
  ];
}

List<SheetSlots> sheetSlots(CharacterBase base, CreationCatalog catalog) => [
      for (final c in base.build.classes)
        if (catalog.classData(c.id) case final data? when data.spellcasting != null)
          if (spellSlotsAt(data, c.level.clamp(1, 20)) case final counts when counts.any((n) => n > 0))
            SheetSlots(c.id, counts, pact: data.spellcasting!.kind == CasterKind.pact),
    ];
