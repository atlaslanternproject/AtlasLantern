// Controlla la regola della cache del sito in firebase.json (decisione del 01/12/2026):
// pagina principale e codice dell'app ricontrollati a ogni apertura (no-cache);
// immagini, font e modelli 3D in cache. Se fallisce: vedere "headers" in firebase.json.
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final hosting = (jsonDecode(File('firebase.json').readAsStringSync())
      as Map<String, dynamic>)['hosting'] as Map<String, dynamic>;
  final rules = (hosting['headers'] as List).cast<Map<String, dynamic>>();

  String? cacheFor(String source) {
    final rule = rules.where((r) => r['source'] == source).firstOrNull;
    final headers = (rule?['headers'] as List?)?.cast<Map<String, dynamic>>();
    return headers
        ?.firstWhere((h) => h['key'] == 'Cache-Control')['value'] as String?;
  }

  test('pagina principale e codice: sempre ricontrollati', () {
    expect(cacheFor('/'), 'no-cache');
    final code = rules.firstWhere(
        (r) => (r['source'] as String).contains('js|'))['source'] as String;
    for (final ext in ['html', 'js', 'json', 'wasm']) {
      expect(code, contains(ext), reason: ext);
    }
    expect(cacheFor(code), 'no-cache');
  });

  test('immagini, font e modelli 3D: in cache', () {
    final assets = rules.firstWhere(
        (r) => (r['source'] as String).contains('glb'))['source'] as String;
    for (final ext in ['png', 'ttf', 'glb']) {
      expect(assets, contains(ext), reason: ext);
    }
    expect(cacheFor(assets), contains('max-age='));
  });
}
