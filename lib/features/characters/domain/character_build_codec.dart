// PERSONAGGI — da costruzione del personaggio (character_build.dart) a campi di `base` e
// ritorno (schema 2, 26/12/2026). Si scrivono solo i campi scelti (un campo assente = non
// ancora scelto). LETTURA TOLLERANTE come il resto (character_codec.dart): un valore
// rovinato si salta, senza bloccare il resto; le liste troppo lunghe si tagliano al massimo
// di character_limits.dart. Solo numeri, testi, mappe e liste. Solo Dart puro.
import 'character_build.dart';
import 'character_limits.dart';

typedef _Json = Map<String, Object?>;
typedef BuildJson = Map<String, Object?>;

String _source(FeatSource s) => s == FeatSource.classFeature ? 'class' : s.name;
FeatSource _sourceFrom(Object? v) =>
    v == 'class' ? FeatSource.classFeature : FeatSource.values.where((s) => s.name == v && s != FeatSource.classFeature).firstOrNull ?? FeatSource.other;

/// Campi della costruzione da aggiungere a `base` (solo quelli scelti).
BuildJson encodeBuild(CharacterBuild b) => {
      if (b.abilityMethod != null) 'abilityMethod': b.abilityMethod,
      if (b.species case final s?)
        'species': {
          'id': s.id,
          if (s.option != null) 'option': s.option,
          if (s.spellAbility != null) 'spellAbility': s.spellAbility,
          if (s.skill != null) 'skill': s.skill,
        },
      if (b.background case final g?) 'background': {'id': g.id, 'increase': {...g.increase}, if (g.tool != null) 'tool': g.tool},
      if (b.languages.isNotEmpty) 'languages': [...b.languages],
      if (b.classes.isNotEmpty)
        'classes': [
          for (final c in b.classes)
            {
              'id': c.id,
              'level': c.level,
              if (c.subclass != null) 'subclass': c.subclass,
              if (c.skills.isNotEmpty) 'skills': [...c.skills],
              'hp': [...c.hp],
              if (c.choices.isNotEmpty) 'choices': {for (final e in c.choices.entries) e.key: [...e.value]},
            },
        ],
      if (b.feats.isNotEmpty)
        'feats': [
          for (final f in b.feats)
            {
              'id': f.id,
              'source': _source(f.source),
              'level': f.level,
              if (f.choices.isNotEmpty) 'choices': {for (final e in f.choices.entries) e.key: [...e.value]},
            },
        ],
      if (!b.spells.isEmpty)
        'spells': {
          if (b.spells.cantrips.isNotEmpty) 'cantrips': [...b.spells.cantrips],
          if (b.spells.prepared.isNotEmpty) 'prepared': [...b.spells.prepared],
          if (b.spells.book.isNotEmpty) 'book': [...b.spells.book],
        },
      if (b.classEquipment != null || b.backgroundEquipment != null)
        'equipment': {
          if (b.classEquipment != null) 'class': b.classEquipment,
          if (b.backgroundEquipment != null) 'background': b.backgroundEquipment,
        },
      if (b.overrides.isNotEmpty) 'overrides': [for (final o in b.overrides) {'path': o.path, 'value': o.value, 'base': o.base}],
    };

/// Costruzione letta da `base` (schema 2); campi rovinati saltati.
CharacterBuild decodeBuild(BuildJson base) {
  final sp = _map(base['species']);
  final bg = _map(base['background']);
  final eq = _map(base['equipment']);
  final spells = _map(base['spells']);
  final method = _code(base['abilityMethod'], 12);
  return CharacterBuild(
    abilityMethod: abilityMethods.contains(method) ? method : null,
    species: _code(sp['id']) == null
        ? null
        : SpeciesPick(_code(sp['id'])!, option: _code(sp['option'], maxOptionLength), spellAbility: _code(sp['spellAbility']), skill: _code(sp['skill'])),
    background: _code(bg['id']) == null
        ? null
        : BackgroundPick(_code(bg['id'])!,
            increase: {for (final e in _map(bg['increase']).entries) if (e.value is int && (e.value == 1 || e.value == 2)) e.key: e.value! as int},
            tool: _code(bg['tool'])),
    languages: _codes(base['languages'], maxLanguages),
    classes: [
      for (final c in _list(base['classes']).map(_map).take(maxClasses))
        if (_code(c['id']) case final id?)
          ClassPick(id,
              level: _int(c['level'], 1).clamp(1, maxLevel),
              subclass: _code(c['subclass']),
              skills: _codes(c['skills'], maxClassSkills),
              hp: [for (final h in _list(c['hp']).take(maxLevel)) if (h is int && h >= 1 && h <= 12) h],
              choices: _choices(c['choices'], maxClassChoices, maxCodesPerChoice)),
    ],
    feats: [
      for (final f in _list(base['feats']).map(_map).take(maxFeats))
        if (_code(f['id']) case final id?)
          FeatPick(id,
              source: _sourceFrom(f['source']),
              level: _int(f['level'], 1).clamp(1, maxLevel),
              choices: _choices(f['choices'], maxFeatChoices, maxCodesPerFeatChoice)),
    ],
    spells: SpellPicks(
      cantrips: _codes(spells['cantrips'], maxCantrips),
      prepared: _codes(spells['prepared'], maxPreparedSpells),
      book: _codes(spells['book'], maxSpellbook),
    ),
    classEquipment: const {'a', 'b', 'c'}.contains(eq['class']) ? eq['class']! as String : null,
    backgroundEquipment: const {'a', 'b'}.contains(eq['background']) ? eq['background']! as String : null,
    overrides: [
      for (final o in _list(base['overrides']).map(_map).take(maxOverrides))
        if (_code(o['path'], maxOverridePathLength) case final path?) BaseOverride(path, o['value'], base: o['base']),
    ],
  );
}

Map<String, List<String>> _choices(Object? v, int maxKeys, int maxCodes) => {
      for (final e in _map(v).entries.take(maxKeys))
        if (e.key.isNotEmpty && e.key.length <= maxChoiceKeyLength && !e.key.contains('.')) e.key: _codes(e.value, maxCodes, length: maxOptionLength),
    };

List<String> _codes(Object? v, int max, {int length = maxCodeLength}) =>
    [for (final x in _list(v)) ?_code(x, length)].take(max).toList();

String? _code(Object? v, [int length = maxCodeLength]) => v is String && v.isNotEmpty && v.length <= length ? v : null;
List<Object?> _list(Object? v) => v is List ? v : const [];
_Json _map(Object? v) => v is Map ? {for (final e in v.entries) '${e.key}': e.value} : const {};
int _int(Object? v, int fallback) => v is num && v.isFinite ? v.toInt() : fallback;
