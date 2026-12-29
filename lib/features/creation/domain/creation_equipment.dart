// CREAZIONE GUIDATA — passo 6 EQUIPAGGIAMENTO: cosa offrono classe (REG070) e background
// (REG055), letto dai dati delle voci visibili. Le scelte stanno nella bozza: pacchetto
// ('a', 'b', 'c') e, per ogni voce "a scelta" del pacchetto, il codice scelto (in ordine,
// '' = non ancora scelto). L'inventario si riempie solo con il Riepilogo (passo 10, in arrivo).
// Solo Dart puro. Se una voce "a scelta" non mostra le opzioni giuste: [equipmentTools].
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';

/// Dati degli strumenti visibili per codice (le categorie "strumento musicale" e
/// "da artigiano" di REG070 si leggono da qui, anche gli strumenti privati).
Map<String, Map<String, Object?>> equipmentTools(Iterable<CompendiumEntry> visible) =>
    {for (final e in visible) if (e.type == 'tool') e.id: e.data};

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

/// Equipaggiamento della classe scelto e completo.
bool classEquipmentDone(CompendiumEntry cls, String? option, List<String> picks, Map<String, Map<String, Object?>> tools) =>
    option != null && classEquipment(cls.data, option, picks: picks, tools: tools) != null;

/// Equipaggiamento del background scelto e completo.
bool backgroundEquipmentDone(CompendiumEntry bg, String? option, List<String> picks, String? bgTool) =>
    backgroundEquipmentLines(bg, option, picks, bgTool) != null;

/// Mette [code] al posto [index] delle scelte (le altre restano; '' = vuoto).
List<String> setEquipmentPick(List<String> picks, int index, String code) =>
    [for (var i = 0; i < (index + 1 > picks.length ? index + 1 : picks.length); i++) i == index ? code : (i < picks.length ? picks[i] : '')];
