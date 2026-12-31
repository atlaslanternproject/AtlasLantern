// STATO DI GIOCO — in quali modi si può lanciare ADESSO un incantesimo della scheda (31/12/2026,
// disegno "lancia"): con uno slot rimasto del suo livello o più alto, con un uso di un privilegio, a
// volontà, o come rituale (10 minuti in più, senza slot). L'app propone, chi gioca conferma. SRD 5.2.1:
// "Casting Spells" (rituali: serve averlo preparato; il Mago anche solo nel libro, Adepto dei rituali).
// Solo Dart puro.
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';
import '../sheet/sheet_build.dart';
import '../sheet/sheet_spells.dart';
import 'sheet_state.dart';
import 'sheet_uses.dart';
import 'state_actions.dart';

enum CastCost { free, use, slot, ritual }

class CastWay {
  const CastWay(this.cost, {this.slot, this.use});
  final CastCost cost;
  final SlotGroup? slot;
  final SheetUse? use;

  String get id => slot?.key ?? use?.key ?? cost.name;
}

/// Usi di un privilegio che lanciano un incantesimo fisso.
const Map<String, String> _useSpells = {
  'favoredEnemy': 'SPL036', // Marchio del cacciatore
  'paladinsSmite': 'SPL044', // Punizione divina
  'faithfulSteed': 'SPL122', // Trova cavalcatura
  'contactPatron': 'SPL231', // Contattare altri piani
  'dragonCompanion': 'SPL257', // Evoca drago
  'giftOfTheDepths': 'SPL169', // Respirare sott'acqua
};

/// Patto della catena: Trova famiglio senza slot, sempre.
const Map<String, String> _freeSpells = {'pactOfTheChain': 'SPL062'};

/// Privilegi i cui incantesimi si scelgono: la scelta salvata comincia con il loro codice.
const Set<String> _chosenUses = {'mysticArcanum', 'signatureSpells'};

List<CastWay> castWays(Character c, CreationCatalog catalog, SheetState view, SheetSpell s) {
  final e = s.entry;
  if (e == null) return const [];
  if (s.state == SpellState.cantrip) return const [CastWay(CastCost.free)];
  final classes = sheetClasses(c.base, catalog), level = CreationCatalog.spellLevel(e);
  final features = {for (final k in classes) for (final f in k.features) f.code};
  final chosen = {for (final k in classes) for (final o in k.options) o.code};
  bool picked(String feature) => c.base.build.classes.any((k) => k.choices.entries.any((x) => x.key.startsWith(feature) && x.value.contains(s.id)));
  final ready = s.state != SpellState.book;
  final feats = {for (final x in s.sources) if (x.origin == SpellOrigin.talento) x.entryId};
  return [
    if (ready) ...[
      if (_freeSpells.entries.any((x) => x.value == s.id && chosen.contains(x.key)) || picked('spellMastery')) const CastWay(CastCost.free),
      for (final u in view.uses)
        if (u.left > 0 && (u.key == s.id || _useSpells[u.key] == s.id || (u.source == UseSource.feat && feats.contains(u.entryId)) || (_chosenUses.contains(u.key) && picked(u.key))))
          CastWay(CastCost.use, use: u),
      for (final g in view.slots) if (g.left > 0 && g.level >= level) CastWay(CastCost.slot, slot: g),
    ],
    if (e.data['ritual'] == true && (ready || features.contains('ritualAdept'))) const CastWay(CastCost.ritual),
  ];
}

/// Lancia: spende ciò che serve; se l'incantesimo chiede concentrazione, passa a questo.
Character castSpell(Character c, SheetSpell s, CastWay way) {
  var next = c;
  if (way.slot case final g?) next = setSlotsLeft(next, g, g.left - 1);
  if (way.use case final u?) next = setUsesLeft(next, u.key, u.max, u.left - 1);
  return s.entry?.data['concentration'] == true ? concentrateOn(next, s.id) : next;
}
