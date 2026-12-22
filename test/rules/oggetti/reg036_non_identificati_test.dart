// REG036 — Oggetti non identificati: lib/rules/oggetti/reg036_non_identificati.dart.
// Esempio della regola: pozione nascosta e non identificata: il giocatore vede "Oggetto sconosciuto", il DM il nome vero.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG036: Oggetti non identificati', () {
    const hidden = ItemIdentity(hiddenByDm: true);
    expect(hidden.revealsTo(isDm: false), isFalse);
    expect(hidden.revealsTo(isDm: true), isTrue);
    expect(hidden.identify().revealsTo(isDm: false), isTrue);
    expect(const ItemIdentity().revealsTo(isDm: false), isTrue);
  });
}
