// REG023 — Livelli dei talenti di classe (cartella: scheda).
// Regola: Aumento dei punteggi o talento ai livelli di classe 4, 8, 12, 16 (al 19 il dono epico).
//   Se sulla scheda ne mancano: solo un promemoria.
// Fonte: SRD 5.2.1 p. 28 (inglese).
// Esempio: livello 9 con 1 talento → promemoria "2 secondo le regole".
// Test: test/rules/scheda/reg023_livelli_talenti_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'reg025_controlli_scheda.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg023Info = RuleInfo(code: 'REG023', folder: 'scheda', file: 'reg023_livelli_talenti', srdPage: 28);

/// Livelli di classe con Aumento dei punteggi o talento.
const List<int> featLevels = [4, 8, 12, 16];

/// Talenti di classe mancanti (Aumento dei punteggi o talento ai livelli 4, 8…).
RuleNotice? checkClassFeats(
  String code, {
  required int classLevel,
  required int recorded,
  NoticeKind kind = NoticeKind.choice,
}) {
  final expected = featLevels.where((l) => classLevel >= l).length;
  return recorded < expected
      ? RuleNotice(code, kind, sheet: recorded, rules: expected)
      : null;
}
