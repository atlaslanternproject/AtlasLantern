// COMPENDIO — controlli dei pacchetti, UNICI per script, app e test (08/12/2026).
// Ogni problema dice QUALE voce e PERCHÉ (regola degli errori, Questionario 10).
// Controlli:
// - ID unico e nel formato giusto per il tipo (SPL###, CAN###, CND###, …);
// - slug unico, nel formato "tipo.nome";
// - nomi IT ed EN presenti (IT può mancare solo nelle bozze);
// - pacchetto pubblico: solo voci con source = srd52 (le altre vanno nel privato);
// - niente nomi fuori licenza (maghi famosi: Tenser, Mordenkainen… non sono SRD);
// - campi obbligatori per tipo; collegamenti [[ID]] esistenti; unità in piedi;
// - niente righe di intestazione finite nel testo ("Tempo di lancio", tabellina
//   "Componente"…): quei dati stanno nei campi di `data` (24/12/2026);
// - tabelle del testo con la struttura giusta: separatore sotto l'intestazione e righe
//   con tante celle quante le colonne (text_blocks.dart, 24/12/2026).
// Se serve un tipo nuovo: aggiungere prefisso e campi obbligatori qui sotto.
// Solo Dart puro.
import 'compendium_entry.dart';
import 'compendium_pack.dart';
import 'roll_table.dart';
import 'text_blocks.dart';
import '../../rules/incantesimi/spell_action.dart';
import '../../rules/classi/class_data.dart';
import '../../rules/classi/subclass_data.dart';
import '../../rules/specie/species_data.dart';

/// Prefissi dell'ID per tipo (uguali ai nomi delle icone in assets/models/items).
const Map<String, List<String>> idPrefixes = {
  'spell': ['SPL', 'CAN'],
  'condition': ['CND'],
  // Fondamenta (F1, 09/12/2026): pacchetto "rules".
  'ability': ['AST'],
  'skill': ['ABL'],
  'damage_type': ['DMG'],
  'coin': ['MON'],
  // Regole del motore (F2): una voce per file regNNN_*.dart.
  'rule': ['REG'],
  // Oggetti (F4): pacchetto "objects", una cartella per oggetto.
  'item': ['OBJ'],
  // Equipaggiamento (23/12/2026): pacchetti "tools", "weapons" (con proprietà e
  // padronanze), "armor". Una cartella per voce, come gli oggetti.
  'tool': ['TLS'],
  'weapon': ['WPN'],
  'weapon_property': ['WPP'],
  'weapon_mastery': ['WPM'],
  'armor': ['ARM'],
  // Lingue (24/12/2026): pacchetto "languages", una cartella per lingua.
  'language': ['LNG'],
  // Talenti (24/12/2026): pacchetto "feats", una cartella per talento.
  'feat': ['TLN'],
  // Background (24/12/2026): pacchetto "backgrounds", una cartella per background.
  'background': ['BCK'],
  // Dati di comportamento degli incantesimi (24/12/2026): pacchetto "spell_actions",
  // approvati a parte; l'incantesimo collegato non cambia (rules/incantesimi/spell_action.dart).
  'spell_action': ['SAZ'],
  // Specie (24/12/2026): pacchetto "species", una cartella per specie; ID = icona SPC
  // (ordine alfabetico italiano: SPC001 Aasimar non è nell'SRD). rules/specie/species_data.dart.
  'species': ['SPC'],
  // Classi (24/12/2026): pacchetto "classes", una cartella per classe; ID = icona CLS (ordine
  // alfabetico italiano). Sottoclassi: stesso pacchetto, SCL nello stesso ordine (subclass_data.dart).
  // rules/classi/class_data.dart.
  'class': ['CLS'],
  'subclass': ['SCL'],
  // Glossario (29/12/2026): pacchetto "glossary", termini SRD con ref a una voce o testo breve.
  'glossary': ['GLO'],
  // Tabelle dell'equipaggiamento (29/12/2026): pacchetto "objects", stile di vita, monili…
  'equipment_table': ['EQT'],
  // Mostri e creature (29/12/2026): pacchetto "monsters", CRE001–102 SRD, CRE501+ privati.
  'monster': ['CRE'],
  // Piani del Multiverso (29/12/2026): solo nel pacchetto privato.
  'plane': ['PNI'],
};

/// Campi obbligatori in `data` per tipo.
const Map<String, List<String>> requiredData = {
  'spell': ['level', 'school', 'classes', 'castingTime', 'range', 'components', 'duration', 'concentration', 'ritual'],
  'condition': ['code', 'effects'],
  'ability': ['code'],
  'skill': ['code', 'ability'],
  'damage_type': ['code'],
  'coin': ['code', 'valueCp'],
  // Regole: con un calcolo anche file e test (controllo sotto); senza calcolo calc: false + reason.
  'rule': ['folder', 'page', 'icon'],
  'item': ['category', 'priceCp', 'weightLb'],
  'tool': ['category', 'toolKind', 'ability', 'utilizeDc', 'priceCp', 'weightLb'],
  'weapon': ['category', 'weaponCategory', 'attackKind', 'damage', 'properties', 'mastery', 'priceCp', 'weightLb'],
  'weapon_property': ['code'],
  'weapon_mastery': ['code'],
  'armor': ['category', 'armorCategory', 'priceCp', 'weightLb', 'donMinutes', 'doffMinutes'],
  'language': ['code', 'rarity'],
  'feat': ['category', 'prerequisite', 'repeatable', 'abilityIncrease', 'effects'],
  'background': ['abilities', 'feat', 'skills', 'tool', 'equipment'],
  'spell_action': ['spell', 'batch', 'rolls'],
  'species': ['creatureType', 'sizes', 'speed', 'traits'],
  'class': ['hitDie', 'primary', 'saves', 'skills', 'weapons', 'armor', 'equipment', 'subclassLevel', 'features'],
  'subclass': ['class', 'features'],
  'glossary': ['icon'],
  'equipment_table': ['icon'],
  'monster': ['ca'],
  'plane': ['group'],
};

/// Nomi propri fuori dall'SRD (product identity): vietati nei pacchetti pubblici.
/// "Otto" solo come nome ("Otto's", "di Otto"): in italiano "Otto raggi" è il numero 8 (09/12/2026).
final RegExp nonSrdNames = RegExp(
    r"\b(Tenser|Tasha|Melf|Leomund|Mordenkainen|Bigby|Otiluke|Rary|Drawmij|Evard|Nystul|Snilloc|Aganazzar|Maximilian|Abi-Dalzim)\b|\bOtto['’]s\b|\bdi Otto\b");

/// Righe d'intestazione dell'incantesimo copiate per errore nel testo (IT/EN, 24/12/2026).
/// Se segnala un falso allarme: restringere qui le parole.
final RegExp strayHeaders = RegExp(
    r'^\| *(Component|Components|Componente|Componenti) *:|^\*\*(Casting Time|Range|Components|Duration|Tempo di lancio|Gittata|Componenti|Durata):\*\*',
    multiLine: true);

final RegExp _link = RegExp(r'\[\[([A-Z]{3}\d{3})\]\]');

/// Elenco dei problemi (vuoto = pacchetto valido). [knownIds] = ID di tutti i
/// pacchetti, per controllare i collegamenti tra pacchetti diversi.
List<String> validatePack(CompendiumPack p, {required bool public, Set<String> knownIds = const {}}) {
  final problems = <String>[];
  final ids = <String>{};
  final slugs = <String>{};
  final all = {...knownIds, ...p.entries.map((e) => e.id)};
  if (public && p.source != EntrySource.srd52) problems.add('${p.pack}: pacchetto pubblico con source ${p.source.name}');
  if (public && (p.attribution ?? '').isEmpty) problems.add('${p.pack}: manca l\'attribuzione CC-BY-4.0');
  // I nomi in più (es. con i maghi) possono stare solo nel pacchetto privato.
  if (public && p.extraAliases.isNotEmpty) problems.add('${p.pack}: extraAliases in un pacchetto pubblico: vanno nel privato');
  for (final e in p.entries) {
    String bad(String why) => '${e.id} (${e.name['en'] ?? '?'}): $why';
    final prefixes = idPrefixes[e.type];
    if (prefixes == null) {
      problems.add(bad('tipo "${e.type}" sconosciuto: aggiungerlo in pack_validator.dart'));
      continue;
    }
    if (!RegExp(r'^[A-Z]{3}\d{3}$').hasMatch(e.id) || !prefixes.contains(e.id.substring(0, 3))) {
      problems.add(bad('ID non valido per il tipo ${e.type} (atteso ${prefixes.join('/')}###)'));
    }
    if (!ids.add(e.id)) problems.add(bad('ID ripetuto'));
    if (!RegExp('^${e.type}\\.[a-z0-9_]+\$').hasMatch(e.slug)) problems.add(bad('slug "${e.slug}" non nel formato ${e.type}.nome'));
    if (!slugs.add(e.slug)) problems.add(bad('slug ripetuto'));
    if ((e.name['en'] ?? '').isEmpty) problems.add(bad('manca il nome inglese'));
    if ((e.name['it'] ?? '').isEmpty && e.isApproved) problems.add(bad('approvata senza nome italiano'));
    if (public && e.source != EntrySource.srd52) problems.add(bad('source ${e.source.name} in un pacchetto pubblico: va nel privato'));
    if (public) {
      for (final t in [...e.name.values, ...e.text.values, ...e.higherLevels.values]) {
        final m = nonSrdNames.firstMatch(t);
        if (m != null) problems.add(bad('"${m[0]}" non è nell\'SRD: togliere il nome'));
      }
    }
    for (final f in requiredData[e.type]!) {
      if (!e.data.containsKey(f)) problems.add(bad('manca data.$f'));
    }
    // Glossario: o richiama una voce (ref, anche in links) o ha il suo testo in IT ed EN.
    if (e.type == 'glossary' && e.data['ref'] == null && ((e.text['it'] ?? '') == '' || (e.text['en'] ?? '') == '')) {
      problems.add(bad('termine del glossario senza ref né testo IT/EN'));
    }
    if (e.type == 'glossary' && e.data['ref'] != null && !e.links.contains(e.data['ref'])) {
      problems.add(bad('ref del glossario non in links'));
    }
    if (e.type == 'rule') {
      if (e.data['calc'] == false) {
        final r = e.data['reason'];
        if (r is! Map || (r['it'] ?? '') == '' || (r['en'] ?? '') == '') problems.add(bad('regola senza calcolo: manca reason {it, en}'));
      } else {
        for (final f in const ['file', 'test']) {
          if (!e.data.containsKey(f)) problems.add(bad('manca data.$f'));
        }
      }
    }
    if (e.type == spellActionType) {
      for (final why in spellActionProblems(e.data)) {
        problems.add(bad(why));
      }
      if (!all.contains(e.data['spell'])) problems.add(bad('incantesimo ${e.data['spell']} inesistente (o privato)'));
    }
    for (final t in [...e.text.values, ...e.higherLevels.values]) {
      if (strayHeaders.hasMatch(t)) problems.add(bad('riga d\'intestazione nel testo ("${strayHeaders.firstMatch(t)![0]}"): toglierla, il dato sta nei campi'));
      for (final why in tableProblems(t)) {
        problems.add(bad('$why: ricomporre la tabella (formato in text_blocks.dart)'));
      }
    }
    // Tabelle da tirare (Monili): ogni risultato del dado ha la sua riga, in ogni lingua.
    if (rollTableFaces(e) case final faces?) {
      for (final t in e.text.values) {
        for (final why in rollTableProblems(t, faces)) {
          problems.add(bad(why));
        }
      }
    }
    if (e.type == classType || e.type == subclassType) {
      for (final why in e.type == classType ? classProblems(e.data) : subclassProblems(e.data)) {
        problems.add(bad(why));
      }
    }
    if (e.type == speciesType || e.type == classType || e.type == subclassType) {
      if (e.type == speciesType) {
        for (final why in speciesProblems(e.data)) {
          problems.add(bad(why));
        }
      }
      // Collegamenti senza copie: ogni voce citata nei dati sta anche in links.
      for (final id in speciesLinkedIds(e.data)) {
        if (!e.links.contains(id)) problems.add(bad('$id citato nei dati ma non in links'));
      }
    }
    final range = e.data['range'];
    if (range is Map && range['feet'] != null && range['feet'] is! int) problems.add(bad('gittata non in piedi interi'));
    for (final t in [...e.text.values, ...e.higherLevels.values]) {
      for (final m in _link.allMatches(t)) {
        if (!all.contains(m[1])) problems.add(bad('collegamento [[${m[1]}]] a una voce che non esiste'));
      }
    }
    for (final l in e.links) {
      if (!all.contains(l)) problems.add(bad('voce collegata $l inesistente'));
    }
  }
  return problems;
}
