// CREAZIONE GUIDATA — passo 6 EQUIPAGGIAMENTO: cosa offrono classe (REG070) e background
// (REG055), letto dai dati delle voci visibili. Le scelte stanno nella bozza: pacchetto
// ('a', 'b', 'c') e, per ogni voce "a scelta" del pacchetto, il codice scelto (in ordine,
// '' = non ancora scelto). Una voce "come lo strumento della classe" (Monaco) non si chiede: è
// quello già scelto nel passo Classe. L'inventario si riempie solo con il Riepilogo.
// Solo Dart puro. Se una voce "a scelta" non mostra le opzioni giuste: [equipmentTools].
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';
import 'creation_catalog.dart';
import 'creation_draft.dart';

/// Pacchetti del background ('a', 'b'), in ordine.
List<String> backgroundEquipmentOptions(CompendiumEntry bg) =>
    [...((bg.data['equipment'] as Map?) ?? const {}).keys.whereType<String>()]..sort();

/// Voci "a scelta" del pacchetto [option] del background: i codici fra cui scegliere.
List<List<String>> backgroundEquipmentChoices(CompendiumEntry bg, String option) {
  final o = ((bg.data['equipment'] as Map?) ?? const {})[option] as Map?;
  return [
    for (final it in ((o?['items'] as List?) ?? const []).whereType<Map>())
      if (it['choose'] is List) [for (final x in it['choose'] as List) '$x'],
  ];
}

/// Voci del pacchetto del background come righe (lo strumento "come sopra" = [bgTool]).
/// Null se manca una scelta.
List<EquipmentLine>? backgroundEquipmentLines(CompendiumEntry bg, String? option, List<String> picks, String? bgTool) {
  if (option == null) return null;
  final r = backgroundEquipment(bg.data, option, picks: picks, toolPick: bgTool);
  return r == null ? null : [for (final (id, n) in r.items) EquipmentLine(id: id, count: n)];
}

/// Monete d'oro del pacchetto del background.
int backgroundEquipmentGp(CompendiumEntry bg, String option) =>
    ((((bg.data['equipment'] as Map?) ?? const {})[option] as Map?)?['gp'] as num? ?? 0).toInt();

/// Per ogni voce "a scelta" del pacchetto [option] della classe: è lo strumento già scelto?
List<bool> classPicksFromTool(CompendiumEntry cls, String option) => [
      for (final it in ((((cls.data['equipment'] as Map?) ?? const {})[option] as Map?)?['items'] as List? ?? const []).whereType<Map>())
        if (it['choose'] != null) it['sameAsTool'] == true,
    ];

/// Scelte del pacchetto della classe, con lo strumento della classe al suo posto.
List<String> classPicksNow(CreationDraft d, CompendiumEntry cls) => [
      for (final (i, fromTool) in (d.classEquipment == null ? const <bool>[] : classPicksFromTool(cls, d.classEquipment!)).indexed)
        fromTool ? (d.picks('class.${choiceKey('tools', 1)}').firstOrNull ?? '') : (i < d.classPicks.length ? d.classPicks[i] : ''),
    ];

/// Voci del pacchetto della classe scelto (null se manca una scelta).
List<EquipmentLine>? classEquipmentLines(CreationDraft d, CompendiumEntry cls, CreationCatalog c) =>
    d.classEquipment == null ? null : classEquipment(cls.data, d.classEquipment!, picks: classPicksNow(d, cls), tools: c.tools);

/// Pacchetti di classe e background scelti e completi.
bool equipmentDone(CreationDraft d, CreationCatalog c) {
  final cls = c.entry(d.classId, 'class'), bg = c.entry(d.backgroundId, 'background');
  return cls != null &&
      bg != null &&
      classEquipmentLines(d, cls, c) != null &&
      backgroundEquipmentLines(bg, d.bgEquipment, d.bgPicks, d.bgTool) != null;
}

/// Mette [code] al posto [index] delle scelte (le altre restano; '' = vuoto).
List<String> setEquipmentPick(List<String> picks, int index, String code) =>
    [for (var i = 0; i < (index + 1 > picks.length ? index + 1 : picks.length); i++) i == index ? code : (i < picks.length ? picks[i] : '')];
