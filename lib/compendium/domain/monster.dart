// COMPENDIO — MOSTRI E CREATURE (29/12/2026, Parte 4): dati letti dai campi di una voce
// "monster" (CRE), UNICI per la scheda, i filtri e i test. Valgono anche per le creature
// private (stesso formato di risorse/animali_srd/animali_srd.json, in italiano):
// descrizione ("Bestia Grande, senza allineamento"), ca, pf, dadiVita, velocita ("9 m, volo 18 m"),
// caratteristiche {For: {valore, mod, ts}…}, sensi, lingue, gs ("1/4"), pe, bc, tratti, azioni,
// azioni_bonus, reazioni, usi {formaSelvatica: {livelloMinimo}, metamorfosi, trovaFamiglio,
// pattoDellaCatena, animareMorti}. Le voci SRD hanno anche data.en: gli stessi testi in inglese.
// Se una taglia o un tipo non si riconosce: aggiungere la parola nelle tabelle qui sotto.
// Solo Dart puro.
import 'compendium_entry.dart';

const String monsterType = 'monster';

/// Taglie in ordine (codici stabili, salvati nei filtri).
const List<String> monsterSizes = ['tiny', 'small', 'medium', 'large', 'huge', 'gargantuan'];

/// Tipi di creatura (codici stabili, ordine alfabetico inglese come nell'SRD).
const List<String> monsterTypes = [
  'aberration', 'beast', 'celestial', 'construct', 'dragon', 'elemental', 'fey', 'fiend', 'giant', 'humanoid',
  'monstrosity', 'ooze', 'plant', 'undead',
];

/// Movimenti speciali filtrabili.
const List<String> monsterMoves = ['fly', 'swim', 'climb', 'burrow'];

/// Livelli del druido in cui cambia la Forma selvatica (SRD 5.2.1, tabella Forme bestiali).
const List<int> wildShapeLevels = [2, 4, 8];

final Map<RegExp, String> _sizeWords = {
  RegExp(r'\b(Minuscol[aoie]|Tiny)\b'): 'tiny',
  RegExp(r'\b(Piccol[aoie]|Small)\b'): 'small',
  RegExp(r'\b(Medi[aoie]|Medium)\b'): 'medium',
  RegExp(r'\b(Grand[ei]|Large)\b'): 'large',
  RegExp(r'\b(Enorm[ei]|Huge)\b'): 'huge',
  RegExp(r'\b(Mastodontic[aoihe]+|Gargantuan)\b'): 'gargantuan',
};

final Map<RegExp, String> _typeWords = {
  RegExp(r'\b(Aberrazione|Aberration)'): 'aberration',
  RegExp(r'\b(Bestia|bestie|Beasts?)\b'): 'beast',
  RegExp(r'\b(Celestiale|Celestial)\b'): 'celestial',
  RegExp(r'\b(Costrutto|Construct)\b'): 'construct',
  RegExp(r'\b(Drago|Dragon)\b'): 'dragon',
  RegExp(r'\b(Elementale|Elemental)\b'): 'elemental',
  RegExp(r'\b(Folletto|Fey)\b'): 'fey',
  RegExp(r'\b(Immondo|Fiend)\b'): 'fiend',
  RegExp(r'\b(Gigante|Giant)\b'): 'giant',
  RegExp(r'\b(Umanoide|Humanoid)\b'): 'humanoid',
  RegExp(r'\b(Mostruosità|Monstrosity)'): 'monstrosity',
  RegExp(r'\b(Melma|Ooze)\b'): 'ooze',
  RegExp(r'\b(Vegetale|Plant)\b'): 'plant',
  RegExp(r'\b(Non morto|Undead)\b'): 'undead',
};

String _head(CompendiumEntry e) => '${e.data['descrizione'] ?? ''}'.split(',').first;

/// Taglia (la prima parola di taglia: "Sciame Medio di bestie Minuscole" → medium).
String? monsterSize(CompendiumEntry e) {
  final h = _head(e);
  (int, String)? best;
  for (final MapEntry(:key, :value) in _sizeWords.entries) {
    final m = key.firstMatch(h);
    if (m != null && (best == null || m.start < best.$1)) best = (m.start, value);
  }
  return best?.$2;
}

/// Tipo di creatura; uno sciame di bestie è una bestia (SRD: "Swarm of Tiny Beasts").
String? monsterKind(CompendiumEntry e) {
  final h = _head(e);
  for (final MapEntry(:key, :value) in _typeWords.entries) {
    if (key.hasMatch(h)) return value;
  }
  return null;
}

/// È uno sciame?
bool isSwarm(CompendiumEntry e) => RegExp(r'\b(Sciame|Swarm)\b').hasMatch(_head(e));

/// Grado di sfida come numero ("1/4" → 0.25); null se manca.
double? monsterCr(CompendiumEntry e) {
  final g = '${e.data['gs'] ?? ''}'.trim();
  final f = RegExp(r'^(\d+)/(\d+)$').firstMatch(g);
  if (f != null) return int.parse(f[1]!) / int.parse(f[2]!);
  return double.tryParse(g);
}

/// Movimenti speciali dalla velocità ("6 m, volo 18 m, nuoto 9 m").
Set<String> monsterMovesOf(CompendiumEntry e) {
  final v = '${e.data['velocita'] ?? ''}'.toLowerCase();
  return {
    if (v.contains('volo') || v.contains('fly')) 'fly',
    if (v.contains('nuoto') || v.contains('swim')) 'swim',
    if (v.contains('scalata') || v.contains('climb')) 'climb',
    if (v.contains('scavo') || v.contains('burrow')) 'burrow',
  };
}

Map<String, Object?> _uses(CompendiumEntry e) => (e.data['usi'] as Map?)?.cast<String, Object?>() ?? const {};

/// Livello minimo del druido per la Forma selvatica (null = non ammessa o GS troppo alto).
int? wildShapeMinLevel(CompendiumEntry e) => switch (_uses(e)['formaSelvatica']) {
      final Map m => (m['livelloMinimo'] as num?)?.toInt(),
      _ => null,
    };

/// Forma possibile con Trova famiglio.
bool isFamiliarForm(CompendiumEntry e) => _uses(e)['trovaFamiglio'] == true;

/// Testo di un campo nella lingua scelta: per l'inglese data.en se c'è, altrimenti l'italiano.
Object? monsterField(CompendiumEntry e, String key, String lang) {
  final en = e.data['en'];
  if (lang == 'en' && en is Map && en[key] != null) return en[key];
  return e.data[key];
}

/// Elenco (tratti, azioni…) come coppie (nome, testo) nella lingua scelta.
List<(String, String)> monsterList(CompendiumEntry e, String key, String lang) => [
      for (final a in (monsterField(e, key, lang) as List?) ?? const [])
        if (a is Map) ('${a['nome'] ?? ''}', '${a['testo'] ?? ''}'),
    ];
