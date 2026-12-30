// REG098 — Strisciare (cartella: movimento).
// Regola: strisciando ogni metro costa 1 metro in più (2 in più in Terreno difficile). È l'unico modo di muoversi da Prono, oltre a rialzarsi spendendo metà della Velocità (per difetto); con Velocità 0 non ci si rialza. Mettersi Prono nel proprio turno non costa nulla, ma non con Velocità 0.
// Fonte: SRD 5.2.1 p. 179 (inglese).
// Esempio: strisciare per 3 m costa 6 m; rialzarsi con Velocità 9 m costa 4,5 m.
// Test: test/rules/movimento/reg098_strisciare_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'reg097_terreno_difficile.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg098Info = RuleInfo(code: 'REG098', folder: 'movimento', file: 'reg098_strisciare', srdPage: 179);

/// Costo dello strisciare per [feet] piedi.
int crawlCost(int feet, {bool difficult = false}) => movementCost(feet, difficult: difficult, slowMode: true);

/// Movimento per rialzarsi da Prono: metà Velocità per difetto; null se la Velocità è 0.
int? standUpCost(int speedFt) => speedFt <= 0 ? null : speedFt ~/ 2;
