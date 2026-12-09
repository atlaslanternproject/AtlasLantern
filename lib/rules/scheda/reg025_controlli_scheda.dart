// REG025 — Controlli della scheda (cartella: scheda).
// Regola: la scheda è del giocatore: Atlas non cambia mai un valore; se le regole danno un
//   risultato diverso mostra un avviso con i due valori. "Suggerimento" = correzione sicura da
//   confermare; "scelta" = promemoria.
// Fonte: SRD 5.2.1 p. 22 (inglese).
// Esempio: Percezione passiva 13 sulla scheda, 14 per le regole → suggerimento (13 → 14).
// Test: test/rules/scheda/reg025_controlli_scheda_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg025Info = RuleInfo(code: 'REG025', folder: 'scheda', file: 'reg025_controlli_scheda', srdPage: 22);

enum NoticeKind { suggestion, choice }

class RuleNotice {
  const RuleNotice(this.code, this.kind, {this.sheet, this.rules});

  /// Codice stabile, es. 'passive_perception' (tradotto a schermo).
  final String code;
  final NoticeKind kind;

  /// Valore sulla scheda (resta questo) e valore secondo le regole.
  final Object? sheet;
  final Object? rules;
}

/// Valore della scheda diverso da quello calcolato.
RuleNotice? checkValue(
  String code, {
  required int sheet,
  required int rules,
  NoticeKind kind = NoticeKind.suggestion,
}) =>
    sheet == rules ? null : RuleNotice(code, kind, sheet: sheet, rules: rules);

/// Più incantesimi preparati del massimo della classe.
RuleNotice? checkPrepared(
  String code, {
  required int sheet,
  required int limit,
  NoticeKind kind = NoticeKind.choice,
}) => sheet > limit ? RuleNotice(code, kind, sheet: sheet, rules: limit) : null;

/// Una scelta delle regole che sulla scheda manca (es. caratteristica degli incantesimi
/// della specie, strumenti del background, sintonia di un oggetto).
RuleNotice? checkPresent(
  String code, {
  required bool present,
  NoticeKind kind = NoticeKind.suggestion,
}) => present ? null : RuleNotice(code, kind);
