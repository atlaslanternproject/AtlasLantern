// STATO DI GIOCO — i riposi (31/12/2026; ok a ricaricare anche PF, slot, Dadi Vita e usi, sempre con
// "Annulla"). Regole: REG021 (breve), REG022 (lungo), REG033 (oggetti), class_uses.dart (usi).
// - Breve: slot della Magia del patto e usi che tornano con il breve. I Dadi Vita si spendono a parte,
//   uno alla volta (spendHitDie). Instancabile (Ranger 10): −1 Indebolimento.
// - Lungo: tutti i PF, i Dadi Vita, gli slot e gli usi; −1 Indebolimento; i PF temporanei finiscono.
//   Dormendo si perde la concentrazione. Ingegnoso (Umano): ispirazione eroica.
// Le condizioni NON si tolgono: dipende dalla loro durata, lo decide il tavolo.
// Per riposare serve almeno 1 punto ferita: l'interfaccia avvisa. Solo Dart puro.
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';
import '../inventory_uses.dart';
import '../item_stats.dart' show CatalogLookup;
import '../sheet/sheet_build.dart';
import '../sheet/sheet_features.dart';
import 'sheet_state.dart';
import 'sheet_uses.dart';

/// Che cosa ridà un riposo, da mostrare prima di confermare.
class RestPlan {
  const RestPlan({required this.after, this.hp = false, this.temp = false, this.slots = const [], this.hitDice = const [], this.uses = const [], this.exhaustion = false, this.concentration = false, this.inspiration = false});
  final Character after;

  /// Recupera punti ferita; perde i temporanei.
  final bool hp;
  final bool temp;
  final List<SlotGroup> slots;
  final List<HitDicePool> hitDice;
  final List<SheetUse> uses;
  final bool exhaustion;

  /// La concentrazione finisce.
  final bool concentration;
  final bool inspiration;
}

RestPlan restPlan(Character c, CreationCatalog catalog, CatalogLookup lookup, {required bool long}) {
  final view = sheetState(c, catalog), s = c.play.state;
  final slots = [for (final g in view.slots) if (g.spent > 0 && (long || g.pact)) g];
  final uses = [for (final u in view.uses) if (u.back(long: long) > 0) u];
  final dice = [for (final d in view.hitDice) if (long && d.spent > 0) d];
  final tireless = sheetClasses(c.base, catalog).any((k) => k.features.any((f) => f.code == 'tireless'));
  final rested = s.exhaustion > 0 && (long || tireless);
  final inspired = long && !s.inspiration && sheetTraits(c.base, catalog).any((t) => t.code == 'resourceful');
  // I conti di ciò che la scheda non conosce (es. una classe privata non visibile ora) restano, tranne
  // con il riposo lungo, che ridà tutto.
  Map<String, int> less(Map<String, int> m, Map<String, int> left) => {...m, ...left}..removeWhere((_, v) => v == 0);
  final next = long
      ? s.copyWith(damage: 0, temp: 0, slots: const {}, hitDice: const {}, uses: const {}, deathOk: 0, deathFail: 0, concentration: '')
      : s.copyWith(
          slots: less(s.slots, {for (final g in slots) g.key: 0}),
          uses: less(s.uses, {for (final u in uses) u.key: u.spent - u.back(long: false)}));
  final items = rechargeItems(c, long ? RechargeEvent.longRest : RechargeEvent.shortRest, lookup);
  return RestPlan(
    after: items.withState(next.copyWith(exhaustion: rested ? s.exhaustion - 1 : s.exhaustion, inspiration: inspired ? true : s.inspiration)),
    hp: long && (view.hp == null ? s.damage > 0 : view.hp!.current < view.hp!.max),
    temp: long && s.temp > 0,
    slots: slots,
    hitDice: dice,
    uses: uses,
    exhaustion: rested,
    concentration: long && s.concentration.isNotEmpty,
    inspiration: inspired,
  );
}
