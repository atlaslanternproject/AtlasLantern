// REG103 — Taglia, spazio occupato e portata (cartella: movimento).
// Regola: spazio per taglia: Minuscola 2,5 piedi (4 per quadretto), Piccola e Media 5 piedi (1 quadretto), Grande 10 (2×2), Enorme 15 (3×3), Mastodontica 20 (4×4). Portata 1,5 m salvo regole diverse. Puoi attraversare lo spazio di un alleato, di una creatura Incapacitata, di una Minuscola o di una di due taglie più grande o più piccola; lo spazio di un'altra creatura è Terreno difficile salvo sia Minuscola o alleata. Non puoi finire il movimento nello spazio di un'altra creatura; se capita sei Prono, salvo tu sia Minuscolo o più grande dell'altra. Uno spazio è occupato se c'è una creatura o è pieno di oggetti.
// Fonte: SRD 5.2.1 p. 14 (inglese).
// Esempio: Grande → 10×10 piedi, 4 quadretti.
// Test: test/rules/movimento/reg103_taglia_spazio_portata_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../carico/reg031_carico.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg103Info = RuleInfo(code: 'REG103', folder: 'movimento', file: 'reg103_taglia_spazio_portata', srdPage: 14);

/// Portata predefinita in piedi.
const int defaultReachFt = 5;

/// Lato dello spazio in piedi.
double spaceFt(CreatureSize s) => const [2.5, 5.0, 5.0, 10.0, 15.0, 20.0][s.index];

/// Quadretti occupati (per la Minuscola: 0,25, cioè 4 per quadretto).
double spaceSquares(CreatureSize s) => const [0.25, 1.0, 1.0, 4.0, 9.0, 16.0][s.index];

/// Si può attraversare lo spazio di un'altra creatura?
bool canMoveThrough(CreatureSize mover, CreatureSize other, {bool ally = false, bool incapacitated = false}) =>
    ally || incapacitated || other == CreatureSize.tiny || (mover.index - other.index).abs() >= 2;

/// Lo spazio di un'altra creatura è Terreno difficile (salvo Minuscola o alleata).
bool creatureSpaceIsDifficult(CreatureSize other, {bool ally = false}) => !(ally || other == CreatureSize.tiny);
