// CND001–CND015 (lib/rules/condizioni/cnd.dart): il codice di ogni condizione è l'ID
// della sua voce (testi approvati invariati) e data.code è il nome inglese.
import 'package:atlaslantern_flutter/rules/condizioni/cnd.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';

void main() {
  test('15 condizioni, codice = ID della voce', () {
    final entries = packEntries('conditions_srd.json', 'condition');
    expect(entries.length, Condition.values.length);
    for (final e in entries) {
      expect(Condition.byCode(e.id)?.name, e.data['code'], reason: e.id);
    }
    expect(Condition.blinded.code, 'CND001');
    expect(Condition.exhaustion.code, 'CND007');
  });
}
