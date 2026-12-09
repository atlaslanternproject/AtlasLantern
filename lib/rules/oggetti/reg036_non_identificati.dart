// REG036 — Oggetti non identificati (cartella: oggetti).
// Regola: il DM può nascondere nome e proprietà di un oggetto finché non viene identificato (riposo
//   breve con l'oggetto o incantesimo Identificare). Il DM li vede sempre.
// Fonte: SRD 5.2.1 p. 103 (inglese).
// Esempio: pozione nascosta e non identificata: il giocatore vede "Oggetto sconosciuto", il DM il
//   nome vero.
// Test: test/rules/oggetti/reg036_non_identificati_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg036Info = RuleInfo(code: 'REG036', folder: 'oggetti', file: 'reg036_non_identificati', srdPage: 103);

class ItemIdentity {
  const ItemIdentity({this.identified = false, this.hiddenByDm = false});

  final bool identified;

  /// Il DM ha scelto di nascondere nome e proprietà.
  final bool hiddenByDm;

  /// Chi guarda vede nome e proprietà veri?
  bool revealsTo({required bool isDm}) => isDm || identified || !hiddenByDm;

  ItemIdentity identify() => ItemIdentity(identified: true, hiddenByDm: hiddenByDm);
}
