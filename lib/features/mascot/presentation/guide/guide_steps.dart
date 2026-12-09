// Guide di Lucien — I PASSI (09/12/2026). Ogni pagina ha da 1 a 3 passi; ogni passo ha
// un'espressione di Lucien, un testo FISSO dei file di traduzione (mai generato) e,
// se serve, l'elemento da evidenziare (id di GuideTarget). La guida iniziale (sopra la
// Mappa) ha i suoi 4 passi, approvati in Q11-2.
// Per aggiungere la guida di una pagina: un id in PageGuides, i suoi passi in
// pageGuideSteps, i testi IT/EN e PageGuideGate(id: ...) intorno alla pagina.
import '../../../../core/widgets/mascot/lucien_mood.dart';
import '../../../../l10n/app_localizations.dart';

class GuideStep {
  const GuideStep(this.mood, this.text, {this.target});

  final LucienMood mood;
  final String Function(AppLocalizations l10n) text;

  /// Id dell'elemento da evidenziare (GuideTarget); null = nessuno.
  final String? target;
}

/// Id delle guide delle pagine (stabili: si salvano come "già viste").
abstract final class PageGuides {
  static const library = 'library';
}

/// Id degli elementi evidenziati (uguali nei GuideTarget delle pagine).
abstract final class GuideTargets {
  static const homeMap = 'home-map';
  static const homeCards = 'home-cards';
  static const librarySearch = 'library-search';
  static const libraryGrid = 'library-grid';
}

/// Guida iniziale (sopra la Mappa, una volta per account).
final List<GuideStep> startGuideSteps = [
  GuideStep(LucienMood.saluta, (l) => l.guideStep1),
  GuideStep(LucienMood.indica, (l) => l.guideStep2, target: GuideTargets.homeMap),
  GuideStep(LucienMood.grimorio, (l) => l.guideStep3, target: GuideTargets.homeCards),
  GuideStep(LucienMood.ghigno, (l) => l.guideStep4),
];

/// Guide delle pagine (per ora solo la Biblioteca; le altre arriveranno).
final Map<String, List<GuideStep>> pageGuideSteps = {
  PageGuides.library: [
    GuideStep(LucienMood.indica, (l) => l.libraryGuide1, target: GuideTargets.librarySearch),
    GuideStep(LucienMood.grimorio, (l) => l.libraryGuide2, target: GuideTargets.libraryGrid),
  ],
};
