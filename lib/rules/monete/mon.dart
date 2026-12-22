// FONDAMENTA — le 5 monete come voci codificate MON001–MON005 (F1, 09/12/2026).
// Fonte: SRD 5.2.1 p. 90 EN / p. 102 IT (tabella "Coin Values" / "Valore della moneta"):
// 1 mo = 100 mr = 10 ma = 2 me; 1 mp = 10 mo. Valore salvato in monete di rame (mr),
// così i conti sono sempre numeri interi. Sigle (mr, ma, me, mo, mp / cp, sp, ep, gp, pp)
// nei file di traduzione (ruleCoinAbbr). Esempio: Coin.gp.valueCp == 100.
// Solo Dart puro.

enum Coin {
  cp('MON001', 1),
  sp('MON002', 10),
  ep('MON003', 50),
  gp('MON004', 100),
  pp('MON005', 1000);

  const Coin(this.code, this.valueCp);

  /// Codice stabile (non cambiarlo).
  final String code;

  /// Valore in monete di rame.
  final int valueCp;

  static Coin? byCode(String? code) => values.where((c) => c.code == code).firstOrNull;
}
