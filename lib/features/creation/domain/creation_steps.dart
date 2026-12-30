// CREAZIONE GUIDATA — i dieci PASSI (mockup 04_taverna, ordine dell'SRD 5.2.1 p. 18–19:
// classe, origini con background, specie e lingue, poi caratteristiche) e quando un passo è
// completo. Un passo incompleto non blocca gli altri: si può tornare indietro e saltare avanti
// dalla barra. Aspetto e Dettagli sono facoltativi, tranne il nome (30/12/2026).
// Solo Dart puro. Se un controllo è sbagliato: [stepDone] (scelte: creation_choices.dart).
import 'creation_equipment.dart';
import 'creation_options.dart';
import 'creation_view.dart';

enum CreationStep {
  classe,
  background,
  specie,
  lingue,
  caratteristiche,
  equipaggiamento,
  incantesimi,
  aspetto,
  dettagli,
  riepilogo;
}

/// Ultimo passo pronto (i seguenti dicono "in arrivo").
const CreationStep lastReadyStep = CreationStep.incantesimi;

/// Passo completo con le scelte della bozza. Il Riepilogo è completo quando lo sono gli altri e c'è il nome.
bool stepDone(CreationStep s, CreationView v) {
  bool choices() => v.choicesOf(s).every(v.choiceDone);
  switch (s) {
    case CreationStep.classe:
      return v.cls != null && creationUnusable(v.cls!).isEmpty && choices();
    case CreationStep.background:
      final bg = v.background;
      return bg != null && creationUnusable(bg).isEmpty && backgroundIncreaseValid(bg, v.draft.bgIncrease) && choices();
    case CreationStep.specie:
      return v.species != null && creationUnusable(v.species!).isEmpty && choices();
    case CreationStep.lingue:
      return choices();
    case CreationStep.caratteristiche:
      return standardScoresDone(v.draft.scores);
    case CreationStep.equipaggiamento:
      return equipmentDone(v.draft, v.catalog);
    case CreationStep.incantesimi:
      return v.cls != null && choices();
    case CreationStep.aspetto:
    case CreationStep.dettagli:
      return true;
    case CreationStep.riepilogo:
      return hasName(v.draft.name) && CreationStep.values.take(s.index).every((x) => stepDone(x, v));
  }
}

/// Il nome è scritto (gli spazi non contano).
bool hasName(String name) => name.trim().isNotEmpty;
