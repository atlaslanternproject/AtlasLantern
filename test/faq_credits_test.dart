// Informazioni (03/12/2026): ogni domanda frequente ha la sua risposta in
// italiano e in inglese; i crediti contengono le attribuzioni obbligatorie
// (SRD 5.2 CC-BY-4.0, dadi JayDesigns3D) e "non affiliata con Wizards of the Coast".
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;

void main() {
  for (final lang in ['it', 'en']) {
    test('FAQ in $lang: domande e risposte in coppia, tutte nella pagina', () {
      final arb = _arb(lang);
      final page = File('lib/features/settings/presentation/pages/faq_page.dart').readAsStringSync();
      final questions = arb.keys.where((k) => RegExp(r'^faqQ\d+$').hasMatch(k)).toList();
      expect(questions.length, greaterThanOrEqualTo(10));
      for (final q in questions) {
        final n = q.substring(4);
        expect(arb['faqA$n'], isA<String>(), reason: 'risposta $n');
        expect(page, contains('(l.faqQ$n, l.faqA$n)'), reason: 'domanda $n nella pagina');
      }
    });

    test('crediti in $lang: SRD 5.2, dadi e Wizards of the Coast', () {
      final credits = _arb(lang)['infoCreditsBody'] as String;
      expect(credits, contains('SRD 5.2'));
      expect(credits, contains('creativecommons.org/licenses/by/4.0'));
      expect(credits, contains('JayDesigns3D'));
      expect(credits, contains('Wizards of the Coast'));
      expect(credits, contains('Team AtlasLantern'));
    });
  }
}
