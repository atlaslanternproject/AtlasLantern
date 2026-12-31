// CLASSI — i privilegi (REG066) che si usano un numero limitato di volte, e quando tornano (31/12/2026),
// dal testo SRD 5.2.1. La chiave è il codice del privilegio nei dati.
// - Quanti: numero fisso, colonna della tabella della classe, modificatore di una caratteristica
//   (minimo 1), 5 × livello (Imposizione delle mani) o uno per ogni volta che il privilegio torna
//   nella tabella (Indomito, Azione impetuosa, Arcanum mistico).
// - Il riposo lungo li ridà tutti; il breve nessuno, uno solo (Ira, Incanalare divinità, Forma
//   selvatica, Recuperare energie) o tutti.
// - Recupero naturale (Druido) ha due effetti, una volta ciascuno: conta 2.
// Se un numero è sbagliato: correggere qui la riga del privilegio. Le sottoclassi private non ci sono.
// Test: test/rules/classi/class_uses_test.dart. Solo Dart puro.
import '../caratteristiche/ast.dart';

/// Che cosa ridà il riposo breve.
enum ShortRestUses { none, one, all }

class FeatureUses {
  const FeatureUses({this.count = 1, this.column, this.ability, this.perLevel = 0, this.perRow = false, this.short = ShortRestUses.none, this.shortFrom});

  final int count;

  /// Colonna della tabella della classe (es. "rages").
  final String? column;

  /// Modificatore di caratteristica, minimo 1.
  final Ast? ability;

  /// Punti per livello della classe.
  final int perLevel;

  /// Un uso per ogni riga del privilegio già raggiunta.
  final bool perRow;
  final ShortRestUses short;

  /// Privilegio che fa tornare TUTTI gli usi anche con il riposo breve (Fonte di ispirazione).
  final String? shortFrom;

  /// Usi massimi: [columnValue] = valore della colonna al livello, [mod] = modificatore, [rows] = righe raggiunte.
  int max({required int level, Object? columnValue, int mod = 0, int rows = 1}) {
    if (column != null) return columnValue is num ? columnValue.toInt() : 0;
    if (ability != null) return mod < 1 ? 1 : mod;
    if (perLevel > 0) return perLevel * level;
    return perRow ? rows : count;
  }
}

const Map<String, FeatureUses> featureUses = {
  // Barbaro
  'rage': FeatureUses(column: 'rages', short: ShortRestUses.one),
  'persistentRage': FeatureUses(),
  'intimidatingPresence': FeatureUses(),
  // Bardo
  'bardicInspiration': FeatureUses(ability: Ast.cha, shortFrom: 'fontOfInspiration'),
  // Chierico e Paladino
  'channelDivinity': FeatureUses(column: 'channelDivinity', short: ShortRestUses.one),
  'divineIntervention': FeatureUses(),
  'layOnHands': FeatureUses(perLevel: 5),
  'paladinsSmite': FeatureUses(),
  'faithfulSteed': FeatureUses(),
  'holyNimbus': FeatureUses(),
  // Druido
  'wildShape': FeatureUses(column: 'wildShape', short: ShortRestUses.one),
  'wildResurgence': FeatureUses(),
  'naturalRecovery': FeatureUses(count: 2),
  'archdruid': FeatureUses(),
  // Guerriero e Ladro
  'secondWind': FeatureUses(column: 'secondWind', short: ShortRestUses.one),
  'actionSurge': FeatureUses(perRow: true, short: ShortRestUses.all),
  'indomitable': FeatureUses(perRow: true),
  'strokeOfLuck': FeatureUses(short: ShortRestUses.all),
  // Mago
  'arcaneRecovery': FeatureUses(),
  'signatureSpells': FeatureUses(count: 2, short: ShortRestUses.all),
  // Monaco
  'monksFocus': FeatureUses(column: 'focusPoints', short: ShortRestUses.all),
  'uncannyMetabolism': FeatureUses(),
  'wholenessOfBody': FeatureUses(ability: Ast.wis),
  // Ranger
  'favoredEnemy': FeatureUses(column: 'favoredEnemy'),
  'tireless': FeatureUses(ability: Ast.wis),
  'naturesVeil': FeatureUses(ability: Ast.wis),
  // Stregone
  'innateSorcery': FeatureUses(count: 2),
  'fontOfMagic': FeatureUses(column: 'sorceryPoints'),
  'sorcerousRestoration': FeatureUses(),
  'dragonWings': FeatureUses(),
  'dragonCompanion': FeatureUses(),
  // Warlock
  'magicalCunning': FeatureUses(),
  'contactPatron': FeatureUses(),
  'mysticArcanum': FeatureUses(perRow: true),
  'darkOnesOwnLuck': FeatureUses(ability: Ast.cha),
  'hurlThroughHell': FeatureUses(),
};

/// Opzioni di una scelta di classe (Suppliche occulte) con usi limitati.
const Map<String, FeatureUses> optionUses = {
  'giftOfTheDepths': FeatureUses(),
  'giftOfTheProtectors': FeatureUses(),
};

/// Talenti con usi limitati, per codice della voce.
const Map<String, FeatureUses> featUses = {
  'TLN029': FeatureUses(short: ShortRestUses.all), // Dono del fato
  'TLN048': FeatureUses(), // Iniziato alla magia: l'incantesimo di 1º livello, una volta senza slot
};
