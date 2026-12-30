// Ordine dei collegamenti (30/12/2026): tra due voci con lo stesso nome la scelta è sempre la
// stessa, qualunque sia l'ordine delle voci e su ogni motore (si prova anche nel browser:
// flutter test --platform chrome test/compendium/link_order_test.dart). Voci finte, niente file.
// Se fallisce: lib/compendium/domain/text_links.dart (linkRank), link_words.dart, completeness.dart.
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/completeness.dart';
import 'package:atlaslantern_flutter/compendium/domain/text_links.dart';
import 'package:flutter_test/flutter_test.dart';

CompendiumEntry _e(String id, String type, String name, {String text = '', List<String> links = const []}) => CompendiumEntry(
      id: id, slug: '$type.$id', type: type, source: EntrySource.srd52, status: EntryStatus.approvata, version: 1,
      name: {'it': name, 'en': name}, text: {'it': text, 'en': ''}, links: links, data: const {'x': 1},
    );

void main() {
  final rule = _e('REG900', 'rule', 'Vista al buio');
  final spell = _e('SPL900', 'spell', 'Vista al buio');
  final cond = _e('CND900', 'condition', 'Stanchezza');
  final rule2 = _e('REG901', 'rule', 'Stanchezza');
  final beast = _e('CRE900', 'monster', 'Mulo da soma');
  final item = _e('OBJ900', 'item', 'Mulo da soma');
  final species = _e('SPC900', 'species', 'Popolo', text: 'Ha Vista al buio e non soffre la Stanchezza; cavalca un mulo da soma.');
  final table = _e('EQT900', 'equipment_table', 'Animali', text: 'Mulo da soma: 8 mo.');
  final targets = [rule, spell, cond, rule2, beast, item];

  Map<String, Set<String>> expected(List<CompendiumEntry> all) => expectedLinksOf(all);

  test('omonimi: regola prima dell\'incantesimo, condizione prima della regola, creatura fuori dall\'equipaggiamento', () {
    final got = expected([...targets, species, table]);
    expect(got['SPC900'], {'REG900', 'CND900', 'CRE900'});
    expect(got['EQT900'], {'OBJ900'}, reason: 'tabella dei prezzi: l\'oggetto');
  });

  test('stesso risultato con le voci in ogni ordine', () {
    final base = expected([...targets, species, table]);
    final orders = [
      [...targets.reversed, table, species],
      [spell, item, rule2, species, beast, cond, table, rule],
      [table, beast, species, spell, cond, item, rule, rule2],
    ];
    for (final o in orders) {
      expect(expected(o), base);
    }
    // Anche linkify da solo, con i bersagli in ordine inverso.
    List<LinkTarget> t(List<CompendiumEntry> l) => [for (final e in l) LinkTarget(e.id, [e.name['it']!], type: e.type)];
    final a = linkedIds(species.text['it']!, t(targets), fromType: 'species');
    final b = linkedIds(species.text['it']!, t(targets.reversed.toList()), fromType: 'species');
    expect(a, b);
  });

  test('"Cosa manca": un collegamento verso l\'omonimo conta come fatto', () {
    final withSpell = _e('SPC901', 'species', 'Altro', text: 'Ha Vista al buio.', links: const ['SPL900']);
    final none = _e('SPC902', 'species', 'Altro2', text: 'Ha Vista al buio.');
    final r = checkCompleteness([rule, spell, withSpell, none], hasIcon: (_) => true);
    final gaps = {for (final c in r.chapters) for (final g in c.gaps) g.entry.id: g.missing};
    expect(gaps['SPC901']?.contains(Need.links) ?? false, isFalse);
    expect(gaps['SPC902'], contains(Need.links));
  });
}
