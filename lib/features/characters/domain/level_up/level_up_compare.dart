// SALI DI LIVELLO — il confronto fra il personaggio di prima e quello salito (30/12/2026): le righe
// della tabella "Cosa cambia", i punti ferita guadagnati e i privilegi nuovi. Gli stessi calcoli
// della scheda (domain/sheet/): qui non si rifà nessun conto. I nomi li mette la pagina.
// Solo Dart puro.
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../../../creation/domain/creation_draft.dart';
import '../character.dart';
import '../character_scores.dart';
import '../sheet/sheet_casting.dart';
import '../sheet/sheet_features.dart';
import '../sheet/sheet_numbers.dart';
import 'level_up_result.dart';
import 'level_up_view.dart';

/// Una riga: [row] = codice (o AST… per un punteggio); [before] e [after] = numeri, o gli slot.
class LevelRow {
  const LevelRow(this.row, this.before, this.after);
  final String row;
  final Object before;
  final Object after;
}

/// I punti ferita di questa salita: il dado (o la media), la Costituzione e il resto.
typedef LevelHp = ({int before, int after, int die, int con, int other});

Character _as(Character c, CharacterBase base) => c.copyWith(base: base);

/// Senza le scelte del passo Novità: un aumento di Costituzione si vede nel confronto finale.
LevelHp? levelHp(LevelUpView v, Character now, {int? die}) {
  final data = v.classData;
  final plain = LevelUpView(const CreationDraft(), v.catalog, v.base, index: v.index);
  final before = sheetNumbers(now, v.catalog).hp?.value;
  final after = sheetNumbers(_as(now, result(plain, die: die)), v.catalog).hp?.value;
  if (data == null || before == null || after == null) return null;
  final n = die ?? fixedHitPointsPerLevel(data.hitDie), con = abilityModifier(finalAbilities(v.base)[Ast.con]!);
  final own = n + con < 1 ? 1 : n + con;
  return (before: before, after: after, die: n, con: con, other: after - before - own);
}

List<LevelRow> levelRows(Character before, Character after, CreationCatalog c) {
  final a = sheetNumbers(before, c), b = sheetNumbers(after, c);
  final sa = before.base.build.spells, sb = after.base.build.spells;
  final slotsA = sheetSlots(before.base, c), slotsB = sheetSlots(after.base, c);
  final castA = castingNumbers(before.base, c).firstOrNull, castB = castingNumbers(after.base, c).firstOrNull;
  final fa = finalAbilities(before.base), fb = finalAbilities(after.base);
  final la = before.base.build.level, lb = after.base.build.level;
  final die = c.classData(after.base.build.classes.first.id)?.hitDie;
  List<int> counts(List<SheetSlots> l) => l.isEmpty ? const [] : l.first.counts;
  LevelRow? changed(String row, Object? x, Object? y) => x == null || y == null || x == y ? null : LevelRow(row, x, y);
  return [
    LevelRow('level', la, lb),
    if (a.hp != null && b.hp != null) LevelRow('hp', a.hp!.value, b.hp!.value),
    if (die != null) LevelRow('hitDice', '${la}d$die', '${lb}d$die'),
    for (final s in Ast.values) ?changed(s.code, fa[s], fb[s]),
    if (sb.cantrips.isNotEmpty) LevelRow('cantrips', sa.cantrips.length, sb.cantrips.length),
    if (sb.book.isNotEmpty) LevelRow('book', sa.book.length, sb.book.length),
    if (sb.prepared.isNotEmpty) LevelRow('prepared', sa.prepared.length, sb.prepared.length),
    if (slotsB.isNotEmpty) LevelRow(slotsB.first.pact ? 'pact' : 'slots', counts(slotsA), counts(slotsB)),
    LevelRow('proficiency', proficiencyBonus(la), proficiencyBonus(lb)),
    ?changed('dc', castA?.dc.value, castB?.dc.value),
    ?changed('ac', a.ac?.value, b.ac?.value),
    ?changed('initiative', a.initiative?.value, b.initiative?.value),
    ?changed('speed', a.speed?.value, b.speed?.value),
  ];
}

/// Un privilegio nuovo e la classe o sottoclasse da cui viene.
typedef NewFeature = ({String entryId, SheetFeature feature});

/// Ciò che arriva al livello nuovo, con le scelte fatte finora.
List<NewFeature> newFeatures(LevelUpView v) => [
      for (final g in sheetFeatureGroups(result(v), v.catalog))
        for (final f in g.features)
          if (f.feature.level == v.level) (entryId: g.entryId, feature: f),
    ];
