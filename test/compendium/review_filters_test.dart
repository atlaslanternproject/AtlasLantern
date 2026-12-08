// Revisione compendio (08/12/2026): approvo → ricarico → resta approvato (anche se
// approvo subito, prima che il caricamento finisca); approvazione multipla e annulla;
// filtri fonte, livello, scuola, classe, testo italiano mancante.
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/data/review_store.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/presentation/review/review_logic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Map<String, EntryReview>> _reload() async {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  c.read(compendiumReviewsProvider);
  await Future<void>.delayed(const Duration(milliseconds: 20));
  return c.read(compendiumReviewsProvider);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('approvo → ricarico → resta approvato, anche approvando subito', () async {
    final c1 = ProviderContainer();
    await c1.read(compendiumReviewsProvider.notifier).set('SPL001', reviewApproved);
    c1.dispose();
    // Seconda apertura: approvo SUBITO, senza aspettare il caricamento.
    final c2 = ProviderContainer();
    await c2.read(compendiumReviewsProvider.notifier).set('SPL002', reviewApproved);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(c2.read(compendiumReviewsProvider).keys, containsAll(['SPL001', 'SPL002']));
    c2.dispose();
    final again = await _reload();
    expect(again['SPL001']?.status, reviewApproved);
    expect(again['SPL002']?.status, reviewApproved);
  });

  test('approvazione multipla e annulla', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(compendiumReviewsProvider.notifier);
    await n.set('SPL003', reviewToFix, note: 'nome');
    final before = await n.setMany(['SPL003', 'SPL004'], reviewApproved);
    expect(c.read(compendiumReviewsProvider)['SPL004']?.status, reviewApproved);
    await n.restore(before);
    final s = c.read(compendiumReviewsProvider);
    expect(s['SPL003']?.status, reviewToFix);
    expect(s.containsKey('SPL004'), isFalse);
    expect((await _reload())['SPL003']?.note, 'nome');
  });

  test('filtri', () async {
    final data = await CompendiumRepository(loadAsset: (p) => File(p).readAsString(), store: MemoryPackStore()).load();
    final all = sortedEntries(data.byId.values);
    int count(ReviewFilters f) => all.where(f.matches).length;
    expect(count(const ReviewFilters()), all.length);
    expect(count(const ReviewFilters(source: EntrySource.privato)), 0); // il pacchetto privato non è nel repository
    final cantrips = all.where((e) => e.data['level'] == 0).length;
    expect(count(const ReviewFilters(level: 0)), cantrips);
    expect(cantrips, greaterThan(0));
    final wiz = count(const ReviewFilters(cls: 'wizard', school: 'evocation'));
    expect(wiz, greaterThan(0));
    expect(all.where(const ReviewFilters(cls: 'wizard', school: 'evocation').matches).every(
        (e) => e.data['school'] == 'evocation' && (e.data['classes'] as List).contains('wizard')), isTrue);
    expect(count(const ReviewFilters(missingItalian: true)), all.where((e) => (e.text['it'] ?? '').isEmpty).length);
    expect(valuesOf<String>(all, (e) => [if (e.data['school'] case final String s) s]), contains('evocation'));
  });
}
