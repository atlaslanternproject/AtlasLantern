// MOTORE DI BASE — vantaggio e svantaggio (D&D 2024).
// Verificato sull'SRD 5.2 (08/12/2026, glossario "Advantage", "Disadvantage",
// "Heroic Inspiration"):
// - vantaggio: due d20, si tiene il più alto; svantaggio: il più basso;
// - più fonti dello stesso tipo non si sommano;
// - vantaggio e svantaggio insieme si annullano (un solo d20), qualunque sia il
//   numero di fonti;
// - Ispirazione eroica: si ritira UN dado subito dopo il tiro e si usa il nuovo
//   risultato; con vantaggio/svantaggio si ritira uno solo dei due dadi.
// Solo Dart puro.

enum RollMode { normal, advantage, disadvantage }

/// Modalità finale dalle fonti di vantaggio e svantaggio.
RollMode resolveRollMode({required int advantageSources, required int disadvantageSources}) {
  final adv = advantageSources > 0;
  final dis = disadvantageSources > 0;
  if (adv == dis) return RollMode.normal; // nessuna, o si annullano
  return adv ? RollMode.advantage : RollMode.disadvantage;
}

/// Quanti d20 si tirano.
int d20Count(RollMode mode) => mode == RollMode.normal ? 1 : 2;

/// Dado tenuto tra quelli tirati (tutti vanno mostrati a schermo).
int keptD20(RollMode mode, List<int> dice) {
  if (dice.isEmpty) throw ArgumentError('nessun dado');
  if (dice.length == 1 || mode == RollMode.normal) return dice.first;
  final a = dice[0], b = dice[1];
  return mode == RollMode.advantage ? (a > b ? a : b) : (a < b ? a : b);
}

/// Ispirazione eroica: sostituisce il dado in posizione [index] con [reroll]
/// (il nuovo risultato si usa comunque, anche se è peggiore).
List<int> heroicReroll(List<int> dice, int index, int reroll) =>
    [for (var i = 0; i < dice.length; i++) i == index ? reroll : dice[i]];
