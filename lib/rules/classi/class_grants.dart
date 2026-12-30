// CLASSI — cosa DÀ un privilegio o un'opzione (30/12/2026, creazione del personaggio al 100%).
// Solo dati: nessuna classe è citata per nome, così vale anche per le classi private.
// Schema in `data` della classe:
//   grants        [{feature, level, languages?: [LNG…], spells?: [SPL…] (sempre preparati),
//                   unarmoredDefense?: {ability: AST…, shield: true|false}}]
//   choices[].options[].grants   {weapons?, armor?, languages?, spells?,
//                   cantrips?: {count, list?}            trucchetti da scegliere (list = classe; assente = tutte)
//                   spellPicks?: {count, level, ritual?, list?}}   incantesimi da scegliere
//   recommended   {cantrips?, prepared?, book?: [codici]}   "consigliati" dal testo SRD della classe
//   standardArray {AST001: 8, …}   tabella "Standard Array by Class" (SRD 5.2.1 p. 21, REG145)
// Controlli: [grantProblems], [creationDataProblems] (li usa class_check.dart).
// Test: test/rules/classi/class_grants_test.dart. Solo Dart puro.

/// Incantesimi o trucchetti da scegliere: [level] 0 = trucchetti; [list] null = qualsiasi lista.
class SpellPick {
  const SpellPick({required this.count, required this.level, this.list, this.ritual = false});
  final int count;
  final int level;
  final String? list;
  final bool ritual;
}

/// Difesa senza armatura: 10 + Destrezza + [ability]; [shield] = si può usare anche lo scudo.
class UnarmoredDefense {
  const UnarmoredDefense(this.ability, {required this.shield});
  final String ability;
  final bool shield;
}

class ClassGrant {
  const ClassGrant({
    this.feature = '',
    this.level = 1,
    this.weapons = const [],
    this.armor = const [],
    this.languages = const [],
    this.spells = const [],
    this.picks = const [],
    this.unarmoredDefense,
  });

  /// Privilegio che lo dà (vuoto per le opzioni di una scelta).
  final String feature;
  final int level;
  final List<String> weapons;
  final List<String> armor;
  final List<String> languages;

  /// Incantesimi sempre preparati.
  final List<String> spells;

  /// Trucchetti e incantesimi da scegliere.
  final List<SpellPick> picks;
  final UnarmoredDefense? unarmoredDefense;

  static List<String> _l(Object? v) => [for (final x in (v as List?) ?? const []) '$x'];

  static ClassGrant fromData(Map g) {
    final c = g['cantrips'] as Map?, s = g['spellPicks'] as Map?, u = g['unarmoredDefense'] as Map?;
    return ClassGrant(
      feature: '${g['feature'] ?? ''}',
      level: (g['level'] as num? ?? 1).toInt(),
      weapons: _l(g['weapons']),
      armor: _l(g['armor']),
      languages: _l(g['languages']),
      spells: _l(g['spells']),
      picks: [
        if (c != null) SpellPick(count: (c['count'] as num).toInt(), level: 0, list: c['list'] as String?),
        if (s != null)
          SpellPick(count: (s['count'] as num).toInt(), level: (s['level'] as num).toInt(), list: s['list'] as String?, ritual: s['ritual'] == true),
      ],
      unarmoredDefense: u == null ? null : UnarmoredDefense('${u['ability']}', shield: u['shield'] == true),
    );
  }
}

final RegExp _lng = RegExp(r'^LNG\d{3}$');
final RegExp _spl = RegExp(r'^SPL\d{3}$');
final RegExp _anySpell = RegExp(r'^(SPL|CAN)\d{3}$');
final RegExp _ast = RegExp(r'^AST00[1-6]$');

bool _all(Object? l, bool Function(String) ok) => l == null || (l is List && l.isNotEmpty && l.every((x) => x is String && ok(x)));

/// Problemi di un `grants` (vuoto = valido). [weapons]/[armor] = categorie ammesse.
List<String> grantProblems(Object? g, String where, Set<String> weapons, Set<String> armor) {
  if (g == null) return const [];
  if (g is! Map) return ['$where: grants non valido'];
  bool count(Object? n) => n is int && n > 0 && n <= 10;
  final c = g['cantrips'], s = g['spellPicks'], u = g['unarmoredDefense'];
  final ok = _all(g['weapons'], weapons.contains) &&
      _all(g['armor'], armor.contains) &&
      _all(g['languages'], _lng.hasMatch) &&
      _all(g['spells'], _spl.hasMatch) &&
      (c == null || (c is Map && count(c['count']))) &&
      (s == null || (s is Map && count(s['count']) && s['level'] is int && (s['level'] as int) >= 1 && (s['level'] as int) <= 9)) &&
      (u == null || (u is Map && u['ability'] is String && _ast.hasMatch(u['ability'] as String) && u['shield'] is bool));
  return ok ? const [] : ['$where: grants non valido'];
}

/// Problemi dei dati per la creazione: grants dei privilegi, consigliati, serie standard, libro.
List<String> creationDataProblems(Map<String, Object?> d, Map<String, int> featureLevels, Set<String> weapons, Set<String> armor) {
  final p = <String>[];
  final grants = d['grants'];
  if (grants != null && grants is! List) p.add('grants non valido');
  for (final g in grants is List ? grants : const []) {
    if (g is! Map || !featureLevels.containsKey(g['feature']) || g['level'] is! int) {
      p.add('grants: privilegio o livello non valido');
      continue;
    }
    p.addAll(grantProblems(g, 'grants ${g['feature']}', weapons, armor));
  }
  final r = d['recommended'];
  if (r != null && (r is! Map || !const ['cantrips', 'prepared', 'book'].every((k) => _all(r[k], _anySpell.hasMatch)))) p.add('recommended non valido');
  final s = d['standardArray'];
  if (s != null) {
    final v = s is Map && s.keys.every((k) => _ast.hasMatch('$k')) ? ([for (final x in s.values) x is int ? x : 0]..sort()).join(',') : '';
    if (v != '8,10,12,13,14,15') p.add('standardArray: servono i sei valori 15, 14, 13, 12, 10, 8');
  }
  final sc = d['spellcasting'];
  final b = sc is Map ? sc['spellbook'] : null;
  if (b != null && (b is! Map || b['start'] is! int || b['perLevel'] is! int)) p.add('spellcasting.spellbook non valido');
  return p;
}
