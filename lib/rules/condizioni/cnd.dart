// FONDAMENTA — le 15 condizioni come voci codificate CND001–CND015 (F1, 09/12/2026).
// Fonte: SRD 5.2.1, glossario "Conditions". Il codice è l'ID della voce nel compendio
// (tool/compendium/source/conditions.json, ordine alfabetico italiano: testi approvati,
// invariati); il nome inglese (es. 'blinded') è data.code della voce.
// Esempio: Condition.blinded.code == 'CND001'. Solo Dart puro.

enum Condition {
  blinded('CND001'),
  charmed('CND002'),
  deafened('CND004'),
  exhaustion('CND007'),
  frightened('CND013'),
  grappled('CND003'),
  incapacitated('CND006'),
  invisible('CND008'),
  paralyzed('CND009'),
  petrified('CND010'),
  poisoned('CND005'),
  prone('CND012'),
  restrained('CND015'),
  stunned('CND014'),
  unconscious('CND011');

  const Condition(this.code);

  /// Codice stabile (= ID della voce nel compendio).
  final String code;

  static Condition? byCode(String? code) => values.where((c) => c.code == code).firstOrNull;
}
