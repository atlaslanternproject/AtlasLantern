// FONDAMENTA — le 18 abilità come voci codificate ABL001–ABL018 (F1, 09/12/2026).
// Fonte: SRD 5.2.1 p. 10 EN / p. 11 IT (tabella "Skills" / "Abilità"). Ogni abilità
// punta alla SUA caratteristica (Ast), non a un testo. Codici e ordine come le icone
// (assets/models/items/ABL001.png…) e la vecchia tabella del proprietario
// (ordine alfabetico italiano). Esempio: Abl.stealth → 'ABL005', caratteristica Ast.dex.
// Nomi e testi nel compendio (tool/compendium/source/rules.json). Solo Dart puro.
import 'ast.dart';

enum Abl {
  acrobatics('ABL001', Ast.dex),
  animalHandling('ABL002', Ast.wis),
  arcana('ABL003', Ast.int_),
  athletics('ABL004', Ast.str),
  stealth('ABL005', Ast.dex),
  investigation('ABL006', Ast.int_),
  deception('ABL007', Ast.cha),
  intimidation('ABL008', Ast.cha),
  performance('ABL009', Ast.cha),
  insight('ABL010', Ast.wis),
  medicine('ABL011', Ast.wis),
  nature('ABL012', Ast.int_),
  perception('ABL013', Ast.wis),
  persuasion('ABL014', Ast.cha),
  sleightOfHand('ABL015', Ast.dex),
  religion('ABL016', Ast.int_),
  survival('ABL017', Ast.wis),
  history('ABL018', Ast.int_);

  const Abl(this.code, this.ast);

  /// Codice stabile (non cambiarlo).
  final String code;

  /// Caratteristica della prova (es. Furtività → Destrezza).
  final Ast ast;

  static Abl? byCode(String? code) => values.where((a) => a.code == code).firstOrNull;
}
