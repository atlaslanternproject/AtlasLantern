// REG145 — Serie standard consigliata per classe (SRD 5.2.1 p. 21): le 12 righe della tabella.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../classi/classi_helpers.dart';

/// Tabella "Standard Array by Class" ricopiata dall'SRD: FOR, DES, COS, INT, SAG, CAR.
const _srd = {
  'CLS001': [15, 13, 14, 10, 12, 8], 'CLS002': [8, 14, 12, 13, 10, 15], 'CLS003': [14, 8, 13, 10, 15, 12],
  'CLS004': [8, 12, 14, 13, 15, 10], 'CLS005': [15, 14, 13, 8, 10, 12], 'CLS006': [12, 15, 13, 14, 10, 8],
  'CLS007': [8, 12, 13, 15, 14, 10], 'CLS008': [12, 15, 13, 10, 14, 8], 'CLS009': [15, 10, 13, 8, 12, 14],
  'CLS010': [12, 15, 13, 8, 14, 10], 'CLS011': [10, 13, 14, 8, 12, 15], 'CLS012': [8, 14, 13, 12, 10, 15],
};

void main() {
  test('le 12 classi come nella tabella', () {
    for (final MapEntry(:key, :value) in _srd.entries) {
      final s = suggestedStandardArray(klass(key).standardArray, const []);
      expect([for (final a in Ast.values) s[a.code]], value, reason: key);
    }
  });

  test('senza tabella: primaria, Costituzione, poi le altre', () {
    final s = suggestedStandardArray(const {}, const ['AST006']);
    expect([s['AST006'], s['AST003'], s['AST001']], [15, 14, 13]);
    expect(isStandardArrayAssignment({for (final e in s.entries) Ast.byCode(e.key)!: e.value}), isTrue);
  });
}
