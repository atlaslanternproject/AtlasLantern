// REG052 — Talenti ripetibili: lib/rules/origini/reg052_talenti_ripetibili.dart.
// Esempio della regola: Allerta no, Abile sì, Iniziato alla magia solo con un'altra lista.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'origini_helpers.dart';

void main() {
  bool again(String id, {int times = 1, List<String> lists = const [], String? list}) {
    final d = feat(id).data;
    return canTakeFeat(repeatable: d['repeatable'] == true, timesTaken: times, repeatRule: d['repeatRule'] as String?,
        chosenLists: lists, newList: list);
  }

  test('REG052: una volta sola, salvo "Ripetibile"', () {
    expect(again('TLN005', times: 0), isTrue);
    expect(again('TLN005'), isFalse); // Allerta
    expect(again('TLN001', times: 3), isTrue); // Abile
    expect(again('TLN009', times: 2), isTrue); // Aumento dei punteggi
  });

  test('REG052: Iniziato alla magia con una lista di incantesimi diversa', () {
    expect(again('TLN048', lists: ['cleric'], list: 'wizard'), isTrue);
    expect(again('TLN048', lists: ['cleric'], list: 'cleric'), isFalse);
    expect(again('TLN048', lists: ['cleric']), isFalse);
  });
}
