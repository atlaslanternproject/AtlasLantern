// REG099 — Scalare e nuotare (cartella: movimento).
// Regola: scalando o nuotando ogni metro costa 1 metro in più (2 in più in Terreno difficile), a meno che tu abbia una Velocità di scalare o di nuotare e la usi. Su una superficie scivolosa o con pochi appigli, o in acque agitate, il DM può chiedere una prova di Forza (Atletica) CD 15.
// Fonte: SRD 5.2.1 p. 178 (inglese).
// Esempio: scalare 3 m senza Velocità di scalare costa 6 m; con Velocità di scalare 3 m.
// Test: test/rules/movimento/reg099_scalare_nuotare_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'reg097_terreno_difficile.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg099Info = RuleInfo(code: 'REG099', folder: 'movimento', file: 'reg099_scalare_nuotare', srdPage: 178);

/// CD della prova di Forza (Atletica) che il DM può chiedere (superficie scivolosa, acque agitate).
const int climbSwimDc = 15;

/// Costo di scalare o nuotare per [feet] piedi; [hasSpeed] = Velocità di scalare/nuotare usata.
int climbSwimCost(int feet, {bool hasSpeed = false, bool difficult = false}) =>
    movementCost(feet, difficult: difficult, slowMode: !hasSpeed);
