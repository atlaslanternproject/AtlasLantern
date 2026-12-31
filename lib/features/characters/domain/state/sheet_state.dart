// STATO DI GIOCO — che cosa RESTA al personaggio (31/12/2026): punti ferita, slot, Dadi Vita, usi e se è
// a terra, da ciò che è speso (game_state.dart) e dai massimi della scheda. È qui che i numeri fuori
// posto (sotto zero o oltre il massimo) diventano numeri veri; il documento resta com'è.
// Se i PF massimi non si possono calcolare (classe non visibile, dati vecchi) [hp] è null: la scheda
// lo dice e non inventa. Solo Dart puro.
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';
import '../sheet/sheet_build.dart';
import '../sheet/sheet_casting.dart';
import '../sheet/sheet_numbers.dart';
import 'sheet_uses.dart';

class SlotGroup {
  const SlotGroup(this.key, this.level, {required this.max, required this.left, this.classId});

  /// Chiave in play.state.slots: '1'…'9' o 'pact'.
  final String key;
  final int level;
  final int max;
  final int left;
  final String? classId;

  bool get pact => key == pactSlots;
  int get spent => max - left;
}

class HitDicePool {
  const HitDicePool(this.classId, this.die, {required this.max, required this.left});
  final String classId;

  /// Facce del dado (6, 8, 10, 12).
  final int die;
  final int max;
  final int left;
  int get spent => max - left;
}

class SheetState {
  const SheetState({this.hp, this.slots = const [], this.hitDice = const [], this.uses = const [], this.saves = const DeathSaves(), required this.raw});
  final HitPoints? hp;
  final List<SlotGroup> slots;
  final List<HitDicePool> hitDice;
  final List<SheetUse> uses;
  final DeathSaves saves;

  /// Com'è salvato.
  final GameState raw;

  /// A 0 punti ferita.
  bool get down => hp?.isZero ?? false;

  /// Morto: tre fallimenti a 0 PF, o Indebolimento 6 (REG016).
  bool get dead => (down && saves.state == DeathState.dead) || exhaustionIsDeath(raw.exhaustion);
}

SheetState sheetState(Character c, CreationCatalog catalog) {
  final s = c.play.state, max = sheetNumbers(c, catalog).hp?.value;
  int left(int max, int? spent) => (max - (spent ?? 0)).clamp(0, max);
  return SheetState(
    raw: s,
    hp: max == null || max <= 0 ? null : HitPoints(current: left(max, s.damage), max: max, temp: s.temp),
    slots: [
      for (final g in sheetSlots(c.base, catalog))
        for (final (i, n) in g.counts.indexed)
          if (n > 0) SlotGroup(g.pact ? pactSlots : '${i + 1}', i + 1, max: n, left: left(n, s.slots[g.pact ? pactSlots : '${i + 1}']), classId: g.classId),
    ],
    hitDice: [for (final k in sheetClasses(c.base, catalog)) HitDicePool(k.pick.id, k.data.hitDie, max: k.level, left: left(k.level, s.hitDice[k.pick.id]))],
    uses: sheetUses(c, catalog),
    saves: DeathSaves(successes: s.deathOk, failures: s.deathFail),
  );
}
