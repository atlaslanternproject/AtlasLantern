// REG121 — Aree di effetto (cartella: incantesimi).
// Regola: forme: cono, cubo, cilindro, emanazione, linea, sfera. Ognuna ha un punto d'origine; un
// punto è fuori dall'area se ogni linea dall'origine è bloccata da Copertura totale. L'origine è
// inclusa solo per cilindro e sfera (per le altre solo se chi crea l'area lo decide). Il cono è
// largo, in ogni punto, quanto la sua distanza dall'origine.
// Fonte: SRD 5.2.1 pp. 177-188 (glossario, inglese).
// Esempio: cono di 4,5 m (15 piedi): alla fine è largo 4,5 m.
// Test: test/rules/incantesimi/reg121_aree_effetto_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg121Info = RuleInfo(code: 'REG121', folder: 'incantesimi', file: 'reg121_aree_effetto', srdPage: 177);

/// Forme delle aree di effetto.
enum AreaShape { cone, cube, cylinder, emanation, line, sphere }

/// L'origine è dentro l'area di sicuro (le altre forme: a scelta di chi la crea).
bool originAlwaysIncluded(AreaShape shape) => shape == AreaShape.cylinder || shape == AreaShape.sphere;

/// Larghezza del cono a [distanceFt] dall'origine (non oltre la lunghezza massima).
int coneWidthAt(int distanceFt, {required int lengthFt}) =>
    distanceFt > lengthFt ? 0 : (distanceFt < 0 ? 0 : distanceFt);

/// L'emanazione si sposta con chi la genera, salvo effetti istantanei o fissi.
bool emanationMoves({bool instantaneous = false, bool stationary = false}) => !instantaneous && !stationary;
