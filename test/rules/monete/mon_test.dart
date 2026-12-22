// MON001–MON005 (lib/rules/monete/mon.dart): valori della tabella SRD 5.2.1 p. 90
// (1 mo = 100 mr = 10 ma = 2 me; 1 mp = 10 mo), uguali ai dati del compendio.
import 'package:atlaslantern_flutter/rules/monete/mon.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';

void main() {
  test('valori in monete di rame', () {
    expect({for (final c in Coin.values) c.name: c.valueCp}, {'cp': 1, 'sp': 10, 'ep': 50, 'gp': 100, 'pp': 1000});
    expect(Coin.gp.valueCp ~/ Coin.ep.valueCp, 2);
    expect(Coin.pp.valueCp ~/ Coin.gp.valueCp, 10);
  });

  test('codici, valori e sigle uguali alle voci (mr/cp…)', () async {
    final entries = packEntries('rules_srd.json', 'coin');
    expect([for (final c in Coin.values) c.code], [for (final e in entries) e.id]);
    for (final e in entries) {
      final c = Coin.byCode(e.id)!;
      expect(e.data['valueCp'], c.valueCp);
      for (final lang in ['it', 'en']) {
        expect(e.aliases[lang], [(await l10nFor(lang)).ruleCoinAbbr(e.id)]);
      }
    }
  });
}
