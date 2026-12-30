// Guide di Lucien — I PASSI (09/12/2026). Ogni pagina ha da 1 a 3 passi; ogni passo ha
// un'espressione di Lucien, un testo FISSO dei file di traduzione (mai generato) e,
// se serve, l'elemento da evidenziare (id di GuideTarget). La guida iniziale (sopra la
// Mappa) ha i suoi 4 passi, approvati in Q11-2.
// Per aggiungere la guida di una pagina: un id in PageGuides, i suoi passi in
// pageGuideSteps, i testi IT/EN e PageGuideGate(id: ...) intorno alla pagina.
import '../../../../core/widgets/mascot/lucien_mood.dart';
import '../../../../l10n/app_localizations.dart';

class GuideStep {
  const GuideStep(this.mood, this.text, {this.targets = const []});

  final LucienMood mood;
  final String Function(AppLocalizations l10n) text;

  /// Id degli elementi da evidenziare (GuideTarget), anche più di uno; vuoto = nessuno.
  /// Prove del 09/12/2026: ogni passo illumina PROPRIO ciò di cui parla il testo.
  final List<String> targets;
}

/// Id delle guide delle pagine (stabili: si salvano come "già viste").
abstract final class PageGuides {
  static const library = 'library';
  static const characters = 'characters';
  static const characterSheet = 'character-sheet';
  static const creation = 'creation';
}

/// Id degli elementi evidenziati (uguali nei GuideTarget delle pagine).
abstract final class GuideTargets {
  static const homeMap = 'home-map';
  static const homeCards = 'home-cards';
  static const librarySearch = 'library-search';
  static const libraryGrid = 'library-grid';
  static const homeContinue = 'home-continue';
  static const charactersNew = 'characters-new';
  static const charactersList = 'characters-list';
  static const creationGuided = 'creation-guided';
  static const creationOthers = 'creation-others';

  /// Voce [index] della navigazione principale (3 = Biblioteca, 4 = Torre).
  static String nav(int index) => 'nav-$index';

  /// Luogo [name] della mappa della Home (disegno + etichetta): map_place_targets.dart.
  static String place(String name) => 'place-$name';
}

/// Guida iniziale (sopra la Mappa, una volta per account).
final List<GuideStep> startGuideSteps = [
  GuideStep(LucienMood.saluta, (l) => l.guideStep1),
  // Il testo parla di Taverna e Tavolo (mappa e barra): si illuminano quelli.
  GuideStep(LucienMood.indica, (l) => l.guideStep2, targets: [
    GuideTargets.place('tavern'), GuideTargets.place('table'),
    GuideTargets.nav(1), GuideTargets.nav(2),
  ]),
  // Il testo parla di Biblioteca, Torre e "Continua": si illuminano proprio quelli.
  GuideStep(LucienMoods.library, (l) => l.guideStep3,
      targets: [GuideTargets.nav(3), GuideTargets.nav(4), GuideTargets.homeContinue]),
  GuideStep(LucienMood.ghigno, (l) => l.guideStep4),
];

/// Guide delle pagine (Biblioteca; Taverna e scheda del personaggio da F5.3).
final Map<String, List<GuideStep>> pageGuideSteps = {
  PageGuides.library: [
    GuideStep(LucienMoods.library, (l) => l.libraryGuide1, targets: [GuideTargets.librarySearch]),
    GuideStep(LucienMoods.study, (l) => l.libraryGuide2, targets: [GuideTargets.libraryGrid]),
  ],
  PageGuides.characters: [
    GuideStep(LucienMood.indica, (l) => l.charactersGuide1, targets: [GuideTargets.charactersNew]),
    GuideStep(LucienMood.saluta, (l) => l.charactersGuide2, targets: [GuideTargets.charactersList]),
  ],
  PageGuides.characterSheet: [
    GuideStep(LucienMood.indica, (l) => l.characterSheetGuide1),
    GuideStep(LucienMood.compiaciuto, (l) => l.characterSheetGuide2),
    GuideStep(LucienMoods.library, (l) => l.characterSheetGuide3),
  ],
  // "Come vuoi iniziare?" (30/12/2026).
  PageGuides.creation: [
    GuideStep(LucienMood.saluta, (l) => l.creationGuide1, targets: [GuideTargets.creationGuided]),
    GuideStep(LucienMood.indica, (l) => l.creationGuide2, targets: [GuideTargets.creationOthers]),
    GuideStep(LucienMood.compiaciuto, (l) => l.creationGuide3),
  ],
};
