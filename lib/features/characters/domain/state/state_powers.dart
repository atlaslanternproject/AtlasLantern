// STATO DI GIOCO — i privilegi che, usandoli, ridanno qualcosa che la scheda conta (31/12/2026), con
// le regole del SRD 5.2.1. Tutti gli altri: "Usa" scala l'uso e l'effetto si legge nel testo.
// - Scaltrezza magica (Warlock 2): metà degli slot del patto, per eccesso; tutti con Maestro
//   dell'occulto (20). - Recupero arcano (Mago) e Recupero naturale (Circolo della terra): slot per un
//   totale di livelli pari a metà del livello, per eccesso, mai dal 6º in su, dopo un riposo breve.
// - Recupero stregonesco (Stregone 5): punti fino a metà del livello, per difetto.
// - Secondo fiato (Guerriero): 1d10 + livello punti ferita.
// Solo Dart puro.
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';
import '../sheet/sheet_build.dart';
import 'sheet_state.dart';
import 'sheet_uses.dart';
import 'state_actions.dart';

/// Gli slot dal 6º livello in su non tornano con questi privilegi.
const int maxRecoveredSlot = 5;

int _levelWith(Character c, CreationCatalog catalog, String feature) =>
    sheetClasses(c.base, catalog).where((k) => [...k.features, ...k.subclassFeatures].any((f) => f.code == feature)).firstOrNull?.level ?? 0;

/// Livelli di slot da scegliere usando [u]; null = non è un privilegio che ridà slot a scelta.
int? slotBudget(Character c, CreationCatalog catalog, SheetUse u) =>
    const {'arcaneRecovery', 'naturalRecovery'}.contains(u.key) ? (_levelWith(c, catalog, u.key) + 1) ~/ 2 : null;

/// I gruppi di slot che un privilegio del genere può ridare (mai quelli del patto).
List<SlotGroup> recoverable(SheetState view) => [for (final g in view.slots) if (!g.pact && g.level <= maxRecoveredSlot && g.spent > 0) g];

/// Dado e bonus di una cura legata all'uso; null = non cura.
({int sides, int bonus})? useHealing(Character c, CreationCatalog catalog, SheetUse u) =>
    u.key == 'secondWind' ? (sides: 10, bonus: _levelWith(c, catalog, u.key)) : null;

/// Usa [u]: [amount] usi (di solito 1), gli slot scelti ([slots]: chiave → quanti) e la cura già tirata.
Character spendUse(Character c, CreationCatalog catalog, SheetState view, SheetUse u, {int amount = 1, Map<String, int> slots = const {}, int healing = 0}) {
  var next = setUsesLeft(c, u.key, u.max, u.left - amount);
  for (final g in view.slots) {
    if (slots[g.key] case final n?) next = setSlotsLeft(next, g, g.left + n);
  }
  if (u.key == 'magicalCunning') {
    final all = _levelWith(c, catalog, 'eldritchMaster') > 0;
    for (final g in view.slots.where((g) => g.pact)) {
      next = setSlotsLeft(next, g, all ? g.max : g.left + (g.max + 1) ~/ 2);
    }
  }
  if (u.key == 'sorcerousRestoration') {
    final points = view.uses.where((x) => x.key == 'fontOfMagic').firstOrNull;
    if (points != null) next = setUsesLeft(next, points.key, points.max, points.left + _levelWith(c, catalog, u.key) ~/ 2);
  }
  return healing > 0 ? heal(next, view, healing) : next;
}
