// Compendio di tutti (Q11-3): filtri (anche "Altri filtri"), ordinamenti, schede
// Consigliati / Scelti da me / Tutti, preferiti (anche nel documento dell'account),
// NEW per voce e versione, aperti di recente, ricerca IT/EN/alias.
// Dati finti (nomi SRD), nessun testo vero.
import 'package:atlaslantern_flutter/compendium/domain/compendium_browse.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_category.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_choices.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/entry_filters.dart';
import 'package:atlaslantern_flutter/compendium/domain/entry_sort.dart';
import 'package:atlaslantern_flutter/compendium/domain/search_index.dart';
import 'package:atlaslantern_flutter/core/dice/dice_mode.dart';
import 'package:atlaslantern_flutter/features/settings/domain/account_preferences.dart';
import 'package:atlaslantern_flutter/features/settings/domain/appearance_settings.dart';
import 'package:atlaslantern_flutter/features/settings/domain/gameplay_settings.dart';
import 'package:atlaslantern_flutter/features/settings/domain/notification_settings.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:flutter_test/flutter_test.dart';

CompendiumEntry spell(String id, String it, String en, int level, String school, List<String> classes,
        {bool conc = false, bool ritual = false, String cast = 'action', List<String> comps = const ['v', 's'],
        int version = 1, List<String> aliasIt = const []}) =>
    CompendiumEntry(
      id: id,
      slug: 'spell.$en',
      type: 'spell',
      source: EntrySource.srd52,
      status: EntryStatus.approvata,
      version: version,
      name: {'it': it, 'en': en},
      aliases: {'it': aliasIt},
      data: {
        'level': level,
        'school': school,
        'classes': classes,
        'concentration': conc,
        'ritual': ritual,
        'castingTime': cast,
        'components': comps,
      },
    );

final fireball = spell('SPL162', 'Palla di fuoco', 'Fireball', 3, 'evocation', ['sorcerer', 'wizard'],
    comps: ['v', 's', 'm'], aliasIt: ['pdf']);
final shield = spell('SPL055', 'Scudo', 'Shield', 1, 'abjuration', ['sorcerer', 'wizard'], cast: 'reaction');
final eldritch = spell('CAN006', 'Deflagrazione occulta', 'Eldritch Blast', 0, 'evocation', ['warlock']);
final hold = spell('SPL074', 'Blocca persone', 'Hold Person', 2, 'enchantment', ['warlock', 'wizard'],
    conc: true, comps: ['v', 's', 'm']);
final alarm = spell('SPL001', 'Allarme', 'Alarm', 1, 'abjuration', ['wizard'], ritual: true, cast: '1 minute');
final all = [fireball, shield, eldritch, hold, alarm];

List<String> ids(Iterable<CompendiumEntry> l) => [for (final e in l) e.id];

void main() {
  test('filtri: barra a icone e "Altri filtri"; si salvano e si rileggono', () {
    int count(EntryFilters f) => all.where(f.matches).length;
    expect(count(const EntryFilters(school: 'evocation')), 2);
    expect(count(const EntryFilters(level: 1)), 2);
    expect(count(const EntryFilters(cls: 'warlock')), 2);
    expect(count(const EntryFilters(concentration: true)), 1);
    expect(count(const EntryFilters(ritual: true)), 1);
    expect(count(const EntryFilters(castingTime: 'reaction')), 1);
    expect(count(const EntryFilters(component: 'm')), 2);
    const f = EntryFilters(school: 'abjuration', level: 1, ritual: true, component: 'v');
    expect(ids(all.where(f.matches)), ['SPL001']);
    expect(EntryFilters.fromMap(f.toMap()), f);
    expect(EntryFilters.fromMap({'level': 'tre', 'source': 'boh'}), const EntryFilters());
    expect(f.active, 4);
    expect(f.activeMore, 2);
  });

  test('ordinamenti: nome, livello, scuola, ultimi aperti, preferiti prima', () {
    List<String> sorted(EntrySort s) =>
        ids(sortEntries(all, s, lang: 'it', recent: ['SPL074', 'SPL001'], favorites: {'SPL162'}));
    expect(sorted(EntrySort.name), ['SPL001', 'SPL074', 'CAN006', 'SPL162', 'SPL055']);
    expect(sorted(EntrySort.level), ['CAN006', 'SPL001', 'SPL055', 'SPL074', 'SPL162']);
    expect(sorted(EntrySort.school).first, 'SPL001'); // abjuration, livello 1, Allarme
    expect(sorted(EntrySort.recent).take(2), ['SPL074', 'SPL001']);
    expect(sorted(EntrySort.favoritesFirst).first, 'SPL162');
  });

  test('Regole (F1): senza livello restano raggruppate per tipo, poi per nome', () {
    CompendiumEntry rule(String id, String type, String it) => CompendiumEntry(
        id: id, slug: '$type.x', type: type, source: EntrySource.srd52, status: EntryStatus.approvata,
        version: 1, name: {'it': it, 'en': it});
    final rules = [rule('MON004', 'coin', 'Moneta d\'oro'), rule('DMG001', 'damage_type', 'Acido'),
      rule('ABL001', 'skill', 'Acrobazia'), rule('AST002', 'ability', 'Destrezza'), rule('AST001', 'ability', 'Forza')];
    expect(ids(sortEntries(rules, EntrySort.level, lang: 'it')), ['AST002', 'AST001', 'ABL001', 'DMG001', 'MON004']);
  });

  test('schede: Consigliati per la classe, Scelti da me, Tutti (la classe vale solo per i Consigliati)', () {
    const h = CompendiumHistory();
    List<String> shown(CompendiumChoices c) =>
        ids(browseEntries(all, CompendiumCategory.spells, c, h, lang: 'it'));
    const warlock = EntryFilters(cls: 'warlock');
    expect(shown(const CompendiumChoices(tab: CompendiumTab.recommended)), isEmpty); // nessuna classe scelta
    expect(shown(const CompendiumChoices(tab: CompendiumTab.recommended, filters: warlock)), ['CAN006', 'SPL074']);
    expect(shown(const CompendiumChoices(tab: CompendiumTab.all, filters: warlock)).length, 5);
    expect(shown(const CompendiumChoices(tab: CompendiumTab.mine, favorites: {'SPL055'})), ['SPL055']);
    expect(countByCategory(all)[CompendiumCategory.spells], 5);
    expect(countByCategory(all)[CompendiumCategory.monsters], 0); // "in arrivo"
  });

  test('preferiti: si aggiungono e tolgono, massimo $maxFavorites, vanno sull\'account in un solo campo', () {
    var c = const CompendiumChoices();
    c = c.toggleFavorite('SPL162').toggleFavorite('SPL055');
    expect(c.favorites, {'SPL162', 'SPL055'});
    c = c.toggleFavorite('SPL055');
    expect(c.favorites, {'SPL162'});
    final full = CompendiumChoices(favorites: {for (var i = 0; i < maxFavorites; i++) 'X$i'});
    expect(full.toggleFavorite('SPL001').favorites.length, maxFavorites);
    expect(CompendiumChoices.fromMap(c.copyWith(grid: false, sort: EntrySort.name).toMap()),
        c.copyWith(grid: false, sort: EntrySort.name));
    final prefs = AccountPreferences(
      appearance: const AppearanceSettings(),
      language: 'it',
      regional: const RegionalSettings(),
      gameplay: const GameplaySettings(),
      notifications: const NotificationSettings(),
      diceMode: DiceMode.manual,
      compendium: c,
    );
    final doc = prefs.toMap();
    expect(doc.length, lessThanOrEqualTo(39)); // regola: massimo 40 campi (con updatedAt)
    expect(AccountPreferences.fromMap(doc, localNavigation: 'side').compendium, c);
    doc.remove('compendium');
    expect(AccountPreferences.fromMap(doc, localNavigation: 'side').compendium, isNull); // restano le locali
  });

  test('NEW: niente al primo avvio; voce nuova o cambiata finché non si apre; recenti', () {
    var h = const CompendiumHistory();
    expect(h.isNew(fireball), isFalse); // mai segnato nulla: nessun NEW
    h = h.baseline(all);
    expect(all.any(h.isNew), isFalse);
    final changed = spell('SPL162', 'Palla di fuoco', 'Fireball', 3, 'evocation', ['wizard'], version: 2);
    final added = spell('SPL999', 'Nuovo', 'New', 1, 'evocation', ['wizard']);
    expect(h.isNew(changed), isTrue);
    expect(h.isNew(added), isTrue);
    h = h.open(changed).open(added);
    expect(h.isNew(changed) || h.isNew(added), isFalse);
    expect(h.recent.first, 'SPL999');
    for (var i = 0; i < 15; i++) {
      h = h.open(spell('T$i', 't', 't', 1, 'evocation', const []));
    }
    expect(h.recent.length, maxRecent);
    expect(h.opened.length, 17);
    expect(CompendiumHistory.fromMap(h.toMap()).recent, h.recent);
  });

  test('ricerca in tutto il compendio: italiano, inglese, alias, errori', () {
    final index = SearchIndex(all);
    expect(index.search('palla di fuoco').first.id, 'SPL162');
    expect(index.search('Fireball').first.id, 'SPL162');
    expect(index.search('pdf').first.id, 'SPL162');
    expect(index.search('eldrich').first.id, 'CAN006'); // una lettera sbagliata
    expect(index.search('scudo').first.id, 'SPL055');
  });
}
