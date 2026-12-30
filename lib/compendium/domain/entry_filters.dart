// COMPENDIO — filtri delle voci (Q11-3, 08/12/2026), UNICI per il compendio di tutti
// e per la Revisione (modalità sviluppatore). Prima erano solo nella revisione
// (ReviewFilters, 08/12/2026): spostati qui senza cambiare il comportamento.
// - barra a icone: scuola, livello, classe, fonte;
// - "Altri filtri": concentrazione, rituale, tempo di lancio, componente;
// - solo Revisione: testo italiano mancante;
// - oggetti (F4, 09/12/2026): categoria, rarità, fascia di prezzo e di peso
//   (item_price.dart), richiede sintonia, consumabile.
// - mostri (29/12/2026): un solo campo [monster] (monster_filters.dart).
// null = nessun filtro su quel dato. Si salvano con toMap/fromMap (scelte dell'account).
// Solo Dart puro.
import 'compendium_entry.dart';
import 'item_price.dart';
import 'monster_filters.dart';
import 'spell_roll_filters.dart';
export 'monster_filters.dart';
export 'spell_roll_filters.dart';

class EntryFilters {
  const EntryFilters({
    this.source,
    this.level,
    this.school,
    this.cls,
    this.concentration,
    this.ritual,
    this.castingTime,
    this.component,
    this.missingItalian = false,
    this.itemCategory,
    this.rarity,
    this.priceBand,
    this.weightBand,
    this.attunement,
    this.consumable,
    this.monster = const MonsterFilters(),
    this.spellRoll = const SpellRollFilters(),
  });

  final EntrySource? source;
  final int? level;
  final String? school;
  final String? cls;
  final bool? concentration;
  final bool? ritual;

  /// Codice del tempo di lancio nei dati ('action', 'bonusAction', 'reaction', '1 minute'…).
  final String? castingTime;

  /// Componente richiesta: 'v', 's' o 'm'.
  final String? component;

  /// Solo le voci senza testo italiano (text.it vuoto). Usato dalla Revisione.
  final bool missingItalian;

  /// Oggetti: data.category, data.rarity, fasce (priceBands, weightBands), sintonia, consumabile.
  final String? itemCategory;
  final String? rarity;
  final String? priceBand;
  final String? weightBand;
  final bool? attunement;
  final bool? consumable;

  /// Mostri: grado di sfida, taglia, tipo, movimento, Forma selvatica, famiglio.
  final MonsterFilters monster;

  /// Incantesimi: tipo di danno e tiro salvezza dai dati di tiro (29/12/2026, spell_roll_filters.dart).
  final SpellRollFilters spellRoll;

  /// Quanti filtri sono attivi (numero sul pulsante).
  int get active =>
      [
        source,
        level,
        school,
        cls,
        concentration,
        ritual,
        castingTime,
        component,
        itemCategory,
        rarity,
        priceBand,
        weightBand,
        attunement,
        consumable,
      ].where((v) => v != null).length +
      (missingItalian ? 1 : 0) +
      monster.active +
      spellRoll.active;

  /// Quanti dei filtri di "Altri filtri" sono attivi.
  int get activeMore => [concentration, ritual, castingTime, component].where((v) => v != null).length;

  EntryFilters copyWith({
    EntrySource? Function()? source,
    int? Function()? level,
    String? Function()? school,
    String? Function()? cls,
    bool? Function()? concentration,
    bool? Function()? ritual,
    String? Function()? castingTime,
    String? Function()? component,
    bool? missingItalian,
    String? Function()? itemCategory,
    String? Function()? rarity,
    String? Function()? priceBand,
    String? Function()? weightBand,
    bool? Function()? attunement,
    bool? Function()? consumable,
    MonsterFilters? monster,
    SpellRollFilters? spellRoll,
  }) => EntryFilters(
    monster: monster ?? this.monster,
    spellRoll: spellRoll ?? this.spellRoll,
    source: source == null ? this.source : source(),
    level: level == null ? this.level : level(),
    school: school == null ? this.school : school(),
    cls: cls == null ? this.cls : cls(),
    concentration: concentration == null ? this.concentration : concentration(),
    ritual: ritual == null ? this.ritual : ritual(),
    castingTime: castingTime == null ? this.castingTime : castingTime(),
    component: component == null ? this.component : component(),
    missingItalian: missingItalian ?? this.missingItalian,
    itemCategory: itemCategory == null ? this.itemCategory : itemCategory(),
    rarity: rarity == null ? this.rarity : rarity(),
    priceBand: priceBand == null ? this.priceBand : priceBand(),
    weightBand: weightBand == null ? this.weightBand : weightBand(),
    attunement: attunement == null ? this.attunement : attunement(),
    consumable: consumable == null ? this.consumable : consumable(),
  );

  bool matches(CompendiumEntry e) {
    final d = e.data;
    return (source == null || e.source == source) &&
        (level == null || d['level'] == level) &&
        (school == null || d['school'] == school) &&
        (cls == null || (d['classes'] as List?)?.contains(cls) == true) &&
        (concentration == null || (d['concentration'] == true) == concentration) &&
        (ritual == null || (d['ritual'] == true) == ritual) &&
        (castingTime == null || d['castingTime'] == castingTime) &&
        (component == null || (d['components'] as List?)?.contains(component) == true) &&
        (!missingItalian || (e.text['it'] ?? '').trim().isEmpty) &&
        (itemCategory == null || d['category'] == itemCategory) &&
        (rarity == null || d['rarity'] == rarity) &&
        (priceBand == null || priceBandOf(e) == priceBand) &&
        (weightBand == null || weightBandOf(e) == weightBand) &&
        (attunement == null || (d['attunement'] == true) == attunement) &&
        (consumable == null || (d['consumable'] == true) == consumable) &&
        monster.matches(e) &&
        spellRoll.matches(e);
  }

  Map<String, Object> toMap() => {
    'source': ?source?.name,
    'level': ?level,
    'school': ?school,
    'cls': ?cls,
    'concentration': ?concentration,
    'ritual': ?ritual,
    'castingTime': ?castingTime,
    'component': ?component,
    'itemCategory': ?itemCategory,
    'rarity': ?rarity,
    'priceBand': ?priceBand,
    'weightBand': ?weightBand,
    'attunement': ?attunement,
    'consumable': ?consumable,
    if (monster.active > 0) 'monster': monster.toMap(),
  };

  /// Valori rotti o sconosciuti = nessun filtro.
  factory EntryFilters.fromMap(Map<String, dynamic>? m) {
    if (m == null) return const EntryFilters();
    T? as<T>(Object? v) => v is T ? v : null;
    return EntryFilters(
      source: EntrySource.values.where((s) => s.name == m['source']).firstOrNull,
      level: as<int>(m['level']),
      school: as<String>(m['school']),
      cls: as<String>(m['cls']),
      concentration: as<bool>(m['concentration']),
      ritual: as<bool>(m['ritual']),
      castingTime: as<String>(m['castingTime']),
      component: as<String>(m['component']),
      itemCategory: as<String>(m['itemCategory']),
      rarity: as<String>(m['rarity']),
      priceBand: priceBands.contains(m['priceBand']) ? m['priceBand'] as String : null,
      weightBand: weightBands.contains(m['weightBand']) ? m['weightBand'] as String : null,
      attunement: as<bool>(m['attunement']),
      consumable: as<bool>(m['consumable']),
      monster: MonsterFilters.fromMap(m['monster']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is EntryFilters &&
      other.source == source &&
      other.level == level &&
      other.school == school &&
      other.cls == cls &&
      other.concentration == concentration &&
      other.ritual == ritual &&
      other.castingTime == castingTime &&
      other.component == component &&
      other.missingItalian == missingItalian &&
      other.itemCategory == itemCategory &&
      other.rarity == rarity &&
      other.priceBand == priceBand &&
      other.weightBand == weightBand &&
      other.attunement == attunement &&
      other.consumable == consumable &&
      other.monster == monster;

  @override
  int get hashCode =>
      Object.hash(source, level, school, cls, concentration, ritual, castingTime, component, missingItalian,
          itemCategory, rarity, priceBand, weightBand, attunement, consumable, monster);
}

/// Valori presenti nei dati (per riempire i menu dei filtri), in ordine.
List<T> valuesOf<T extends Comparable<Object>>(
  Iterable<CompendiumEntry> all,
  Iterable<T> Function(CompendiumEntry) of,
) => ({for (final e in all) ...of(e)}.toList()..sort());
