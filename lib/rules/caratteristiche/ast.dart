// FONDAMENTA — le sei caratteristiche come voci codificate AST001–AST006 (F1, 09/12/2026).
// Fonte: SRD 5.2.1 p. 6 (tabella "Ability Descriptions" / "Descrizioni delle
// caratteristiche"). Il codice è uguale all'ID della voce nel compendio
// (tool/compendium/source/rules.json) e al nome dell'icona (assets/models/items/AST001.png).
// Qui solo i codici (servono alle regole): nomi e testi nel compendio, sigle nei file di
// traduzione (ruleAbilityAbbr). Esempio: Ast.dex.code == 'AST002'.
// Solo Dart puro.

enum Ast {
  str('AST001'),
  dex('AST002'),
  con('AST003'),
  int_('AST004'),
  wis('AST005'),
  cha('AST006');

  const Ast(this.code);

  /// Codice stabile (non cambiarlo: è nei dati salvati e nelle icone).
  final String code;

  /// Voce dal codice ('AST002' → Ast.dex); null se il codice non esiste.
  static Ast? byCode(String? code) => values.where((a) => a.code == code).firstOrNull;
}
