// CREAZIONE — le voci visibili in Biblioteca, preparate UNA volta per tutti i passi (30/12/2026):
// per codice, per tipo, dati di classi e specie già letti, incantesimi per lista e livello.
// Nessun elenco scritto a mano: una voce aggiunta domani, anche privata, compare da sola.
// Solo Dart puro.
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';

class CreationCatalog {
  CreationCatalog(Iterable<CompendiumEntry> visible) : byId = {for (final e in visible) e.id: e};

  final Map<String, CompendiumEntry> byId;
  final Map<String, ClassData?> _classes = {};
  final Map<String, SpeciesData?> _species = {};

  late final Map<String, List<CompendiumEntry>> _byType = () {
    final out = <String, List<CompendiumEntry>>{};
    for (final e in byId.values) {
      (out[e.type] ??= []).add(e);
    }
    return out;
  }();

  List<CompendiumEntry> ofType(String type) => _byType[type] ?? const [];
  List<String> idsOf(String type) => [for (final e in ofType(type)) e.id];

  /// La voce [id] se è visibile ed è del tipo [type].
  CompendiumEntry? entry(String? id, String type) => switch (byId[id]) {
        final CompendiumEntry e when e.type == type => e,
        _ => null,
      };

  ClassData? classData(String id) => _classes.putIfAbsent(id, () => ClassData.fromData(byId[id]?.data ?? const {}));
  SpeciesData? speciesData(String id) => _species.putIfAbsent(id, () => SpeciesData.fromData(byId[id]?.data ?? const {}));

  /// Dati degli strumenti per codice (categorie "instrument" e "artisan" di REG070).
  late final Map<String, Map<String, Object?>> tools = {for (final e in ofType('tool')) e.id: e.data};

  /// Strumenti di una categoria: "instrument" (musicali), "artisan" (da artigiano), "gaming" (giochi).
  List<String> toolsOf(String category) => [
        for (final MapEntry(:key, :value) in tools.entries)
          if ((category == 'instrument' && value['variantOf'] == 'musical_instrument') ||
              (category == 'artisan' && value['toolKind'] == 'artisan') ||
              (category == 'gaming' && value['variantOf'] == 'gaming_set'))
            key,
      ];

  static int spellLevel(CompendiumEntry e) => (e.data['level'] as num? ?? -1).toInt();

  /// Incantesimi di [level] (0 = trucchetti) della lista [list] (null = qualsiasi), anche solo rituali.
  List<String> spells(int level, {String? list, bool ritual = false}) => [
        for (final e in ofType('spell'))
          if (spellLevel(e) == level &&
              (list == null || ((e.data['classes'] as List?) ?? const []).contains(list)) &&
              (!ritual || e.data['ritual'] == true))
            e.id,
      ];
}
