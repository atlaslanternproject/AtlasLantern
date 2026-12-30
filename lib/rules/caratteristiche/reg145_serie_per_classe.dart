// REG145 — Serie standard consigliata per classe (cartella: caratteristiche).
// Regola: con la serie standard, la tabella "Standard Array by Class" suggerisce dove mettere i
//   sei valori per ogni classe: i più alti vanno nelle caratteristiche principali. È solo un
//   consiglio: il giocatore può cambiarli. Senza tabella (classi private): il valore più alto alla
//   caratteristica primaria, poi Costituzione, poi le altre in ordine.
// Fonte: SRD 5.2.1 p. 21 (inglese), "Assign Ability Scores" → Standard Array by Class.
// Esempio: Mago → FOR 8, DES 12, COS 13, INT 15, SAG 14, CAR 10.
// Dati: data.standardArray della classe (class_grants.dart).
// Test: test/rules/caratteristiche/reg145_serie_per_classe_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'ast.dart';
import 'reg026_serie_standard.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg145Info =
    RuleInfo(code: 'REG145', folder: 'caratteristiche', file: 'reg145_serie_per_classe', srdPage: 21);

/// Punteggi consigliati (AST… → valore): la tabella [table] dei dati se è completa, altrimenti
/// i valori in ordine a [primary], Costituzione e poi le altre.
Map<String, int> suggestedStandardArray(Map<String, int> table, List<String> primary) {
  final fromTable = {for (final MapEntry(:key, :value) in table.entries) ?Ast.byCode(key): value};
  if (isStandardArrayAssignment(fromTable)) return Map.of(table);
  final order = <String>{for (final a in primary) if (Ast.byCode(a) != null) a, Ast.con.code, for (final a in Ast.values) a.code};
  return {for (final (i, a) in order.indexed) a: standardArray[i]};
}
