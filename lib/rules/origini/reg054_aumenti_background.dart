// REG054 — Aumento dei punteggi del background (cartella: origini).
// Regola: il background elenca tre caratteristiche: se ne aumenta una di 2 e un'altra di 1,
//   oppure tutte e tre di 1. Nessun aumento porta un punteggio oltre 20 (il punto in più si
//   perde, come in REG053, che fa il calcolo).
// Fonte: SRD 5.2.1 p. 83 (inglese), "Parts of a Background" → Ability Scores.
// Esempio: Accolito (INT, SAG, CAR) con SAG 15 e CAR 13: +2 SAG, +1 CAR → 17 e 14;
//   +2 a Forza non è ammesso (Forza non è fra le tre).
// Dati: data.abilities delle voci BCK.
// Test: test/rules/origini/reg054_aumenti_background_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../caratteristiche/ast.dart';
import 'reg053_aumento_caratteristica.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg054Info = RuleInfo(code: 'REG054', folder: 'origini', file: 'reg054_aumenti_background', srdPage: 83);

/// Massimo raggiungibile con l'aumento del background.
const int backgroundIncreaseMax = 20;

/// Modi ammessi sulle tre caratteristiche [listed] del background (+2/+1 oppure +1/+1/+1).
AbilityIncrease backgroundIncrease(Iterable<Ast> listed) => AbilityIncrease(
      abilities: listed.toSet(),
      options: const [
        [2, 1],
        [1, 1, 1],
      ],
      max: backgroundIncreaseMax,
    );

/// Caratteristiche del background dai dati (data.abilities: AST001…).
List<Ast> backgroundAbilities(Object? raw) => [for (final c in (raw as List?) ?? const []) ?Ast.byCode('$c')];

/// Applica l'aumento del background; null se la scelta non è ammessa.
IncreaseResult? applyBackgroundIncrease(Map<Ast, int> scores, Iterable<Ast> listed, Map<Ast, int> choice) =>
    applyIncrease(scores, backgroundIncrease(listed), choice);
