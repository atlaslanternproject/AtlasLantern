// REG068 — Lingue iniziali: il Comune più due lingue standard diverse (SRD 5.2.1 p. 20).
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final languages = <String, Map>{
    for (final e in (jsonDecode(File('assets/compendium/languages_srd.json').readAsStringSync())['entries'] as List).cast<Map>())
      e['id'] as String: e['data'] as Map,
  };

  test('il Comune lo conoscono tutti e non si sceglie', () {
    expect(isEveryCharacterLanguage(languages['LNG001']!), isTrue);
    expect(isStartingLanguageChoice(languages['LNG001']!), isFalse);
  });

  test('si scelgono solo le standard: 9 nell\'SRD; le rare no', () {
    expect(languages.values.where(isStartingLanguageChoice), hasLength(9));
    expect(isStartingLanguageChoice(languages['LNG016']!), isFalse); // Infernale, rara
  });

  test('esempi della regola', () {
    expect(areValidStartingLanguages(['LNG003', 'LNG009'], languages), isTrue);
    expect(areValidStartingLanguages(['LNG016'], languages), isFalse);
    expect(areValidStartingLanguages(['LNG003', 'LNG016'], languages), isFalse);
    expect(areValidStartingLanguages(['LNG003', 'LNG003'], languages), isFalse);
    expect(areValidStartingLanguages(['LNG001', 'LNG003'], languages), isFalse);
    expect(areValidStartingLanguages(['LNG002', 'LNG003', 'LNG004'], languages), isFalse);
  });
}
