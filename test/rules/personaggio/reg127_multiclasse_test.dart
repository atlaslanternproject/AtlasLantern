// REG127 — Multiclasse (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('prerequisiti', () {
    final s = {'str': 14, 'dex': 12, 'wis': 13};
    expect(meetsMulticlassPrerequisites(s, [[{'str'}], [{'wis'}]]), isTrue);
    expect(meetsPrimary(s, [{'dex', 'wis'}]), isFalse);
    expect(meetsPrimary(s, [{'str'}, {'dex'}]), isTrue);
  });
  test('slot', () {
    final lv = multiclassCasterLevel({'ranger': 4, 'sorcerer': 3});
    expect(lv, 5);
    expect(multiclassSlots(lv), [4, 3, 2]);
    expect(multiclassCasterLevel({'paladin': 3, 'warlock': 5}), 2);
    expect(multiclassSlots(20), [4, 3, 3, 3, 3, 2, 2, 1, 1]);
    expect(totalCharacterLevel({'cleric': 6, 'fighter': 1}), 7);
  });
}
