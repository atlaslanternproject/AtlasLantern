// REG026 — Serie standard (e metodi permessi dal DM) (cartella: caratteristiche).
// Regola: si assegnano i sei valori 15, 14, 13, 12, 10, 8, uno per caratteristica. I metodi sono
//   tre (serie standard, acquisto a punti, casuale): il DM sceglie quali permettere.
// Fonte: SRD 5.2.1 p. 22 (inglese).
// Esempio: FOR 15, DES 14, COS 13, INT 12, SAG 10, CAR 8 → valida; due 15 → non valida.
// Test: test/rules/caratteristiche/reg026_serie_standard_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'ast.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg026Info = RuleInfo(code: 'REG026', folder: 'caratteristiche', file: 'reg026_serie_standard', srdPage: 22);

/// Metodi per i punteggi (il DM sceglie quali permettere nella campagna).
enum ScoreMethod { standard, pointBuy, random }

/// I sei valori della serie standard.
const List<int> standardArray = [15, 14, 13, 12, 10, 8];

/// Assegnazione valida: tutte e sei le caratteristiche, ogni valore usato una volta.
bool isStandardArrayAssignment(Map<Ast, int> scores) {
  if (scores.length != Ast.values.length) return false;
  final given = scores.values.toList()..sort();
  final wanted = [...standardArray]..sort();
  for (var i = 0; i < wanted.length; i++) {
    if (given[i] != wanted[i]) return false;
  }
  return true;
}
