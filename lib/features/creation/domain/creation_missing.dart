// CREAZIONE — cosa manca ancora, passo per passo (30/12/2026): lo mostrano il Riepilogo e la
// Scheda veloce con un avviso preciso e "Vai". Le frasi sono in creation_missing_text.dart.
// I doppioni sono a parte (CreationView.problems). Solo Dart puro.
import 'creation_choice.dart';
import 'creation_options.dart';
import 'creation_steps.dart';
import 'creation_view.dart';

/// Una mancanza: [choice] = la scelta da completare ([have] fatte su [need]); null = [what]:
/// "entry" (classe, background o specie), "increase", "scores", "equipment", "name".
class CreationMissing {
  const CreationMissing(this.step, this.what, {this.choice, this.have = 0, this.need = 1});

  final CreationStep step;
  final String what;
  final CreationChoice? choice;
  final int have;
  final int need;
}

List<CreationMissing> creationMissing(CreationView v) {
  final out = <CreationMissing>[];
  for (final s in CreationStep.values) {
    if (s == CreationStep.riepilogo) continue;
    final entry = switch (s) { CreationStep.classe => v.cls, CreationStep.background => v.background, CreationStep.specie => v.species, _ => null };
    final wantsEntry = s == CreationStep.classe || s == CreationStep.background || s == CreationStep.specie;
    if (wantsEntry && (entry == null || creationUnusable(entry).isNotEmpty)) {
      out.add(CreationMissing(s, 'entry'));
      continue;
    }
    if (s == CreationStep.background && !backgroundIncreaseValid(entry!, v.draft.bgIncrease)) out.add(CreationMissing(s, 'increase'));
    for (final c in v.choicesOf(s)) {
      final have = v.draft.picks(c.id).length, need = v.needed(c);
      // I preparati si scelgono dal libro: finché il libro manca, basta l'avviso del libro.
      if (c.id == 'prepared' && v.choice('book') != null && !v.choiceDone(v.choice('book')!)) continue;
      if (have < need) out.add(CreationMissing(s, 'choice', choice: c, have: have, need: need));
    }
    if (s == CreationStep.caratteristiche && !v.done.contains(s)) out.add(CreationMissing(s, 'scores'));
    // Senza classe o background lo dice già il loro avviso.
    if (s == CreationStep.equipaggiamento && !v.done.contains(s) && v.cls != null && v.background != null) out.add(CreationMissing(s, 'equipment'));
    if (s == CreationStep.dettagli && !hasName(v.draft.name)) out.add(CreationMissing(s, 'name'));
  }
  return out;
}
