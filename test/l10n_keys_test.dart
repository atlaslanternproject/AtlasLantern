// Controllo delle traduzioni (gira con flutter test, a ogni sotto-passo):
// app_en.arb (riferimento) e app_it.arb devono avere le stesse chiavi,
// nessun testo vuoto e gli stessi segnaposto ({nome}).
// Se fallisce: aggiungere/correggere il testo indicato nel file della lingua.
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String code) =>
    jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _textKeys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  final en = _arb('en');
  final it = _arb('it');

  test('IT ed EN hanno esattamente le stesse chiavi', () {
    final enKeys = _textKeys(en);
    final itKeys = _textKeys(it);
    expect(enKeys.difference(itKeys), isEmpty,
        reason: 'mancano in app_it.arb');
    expect(itKeys.difference(enKeys), isEmpty,
        reason: 'mancano in app_en.arb (riferimento)');
  });

  test('nessun testo vuoto', () {
    for (final arb in [en, it]) {
      for (final key in _textKeys(arb)) {
        expect((arb[key] as String).trim(), isNotEmpty, reason: key);
      }
    }
  });

  test('i segnaposto di EN ci sono anche in IT', () {
    for (final key in _textKeys(en)) {
      final meta = en['@$key'];
      if (meta is! Map || meta['placeholders'] is! Map) continue;
      for (final name in (meta['placeholders'] as Map).keys) {
        expect(it[key] as String, contains('{$name'), reason: '$key: {$name}');
      }
    }
  });
}
