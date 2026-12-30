// CREAZIONE — toglie dalla bozza le scelte che non esistono più (30/12/2026): una voce privata
// uscita dalla Biblioteca, un trucchetto di una lista cambiata, le scelte di un'opzione tolta.
// NON toglie i doppioni né la Maestria in un'abilità persa: quelli si mostrano e si spiegano
// (CreationView.problems). Da usare SOLO quando si sa chi guarda e il compendio è caricato
// (creationReadyProvider): altrimenti si perderebbero le scelte private. Solo Dart puro.
import '../../../rules/rules.dart';
import 'creation_catalog.dart';
import 'creation_choice.dart';
import 'creation_draft.dart';
import 'creation_equipment.dart';
import 'creation_view.dart';

/// Campi della bozza che sono scelte con un nome (oltre a [CreationDraft.choices]).
const _fields = [
  'classSkills', 'bgTool', 'speciesSize', 'speciesOption', 'speciesSpellAbility', 'speciesSkill', 'languages', 'cantrips', 'book', 'prepared',
];

CreationDraft pruneDraft(CreationDraft draft, CreationCatalog c) {
  var d = draft;
  if (d.classId != null && c.entry(d.classId, 'class') == null) d = d.withClass(null);
  if (d.backgroundId != null && c.entry(d.backgroundId, 'background') == null) d = d.withBackground(null);
  if (d.speciesId != null && c.entry(d.speciesId, 'species') == null) d = d.withSpecies(null);
  // Togliere una scelta può farne sparire altre: si ripete finché non cambia più niente.
  for (var i = 0; i < 6; i++) {
    final view = CreationView(d, c);
    var next = d;
    for (final id in [..._fields, ...d.choices.keys]) {
      final picks = d.picks(id);
      if (picks.isEmpty) continue;
      final ch = view.choice(id);
      final keep = [
        for (final p in picks)
          if (ch != null && (ch.from.contains(p) || (ch.kind == ChoiceKind.expertise && c.byId.containsKey(p)))) p,
      ];
      if (keep.length != picks.length) next = next.withPicks(id, keep);
    }
    if (identical(next, d)) break;
    d = next;
  }
  return _pruneEquipment(d, c);
}

CreationDraft _pruneEquipment(CreationDraft d, CreationCatalog c) {
  var out = d;
  List<String> valid(List<String> picks, List<List<String>> from) => [
        for (final (i, p) in picks.indexed) i < from.length && from[i].contains(p) ? p : '',
      ];
  bool same(List<String> a, List<String> b) => a.length == b.length && a.indexed.every((x) => x.$2 == b[x.$1]);
  final cls = c.entry(d.classId, 'class'), bg = c.entry(d.backgroundId, 'background');
  if (cls != null && d.classEquipment != null) {
    final ok = classEquipmentOptions(cls.data).contains(d.classEquipment);
    final picks = ok ? valid(d.classPicks, classEquipmentChoices(cls.data, d.classEquipment!, c.tools)) : const <String>[];
    if (!ok || !same(picks, d.classPicks)) out = out.withClassEquipment(ok ? d.classEquipment : null, picks);
  }
  if (bg != null && d.bgEquipment != null) {
    final ok = backgroundEquipmentOptions(bg).contains(d.bgEquipment);
    final picks = ok ? valid(d.bgPicks, backgroundEquipmentChoices(bg, d.bgEquipment!)) : const <String>[];
    if (!ok || !same(picks, d.bgPicks)) out = out.withBgEquipment(ok ? d.bgEquipment : null, picks);
  }
  return out;
}
