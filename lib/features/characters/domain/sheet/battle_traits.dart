// SCHEDA, BATTAGLIA — suppliche e talenti (SRD 5.2.1) che cambiano un attacco (31/12/2026): Deflagrazione
// agonizzante e respingente, Lancia occulta, Patto della lama e le lame che ne dipendono, Combattere con
// armi possenti e con due armi, Aggressore selvaggio, Lottatore, i doni epici. Gli effetti dei talenti
// si riconoscono dal codice nei dati, le suppliche dal codice dell'opzione. Ciò che dipende dal momento
// ("una volta per turno") si scrive, non si applica. Il trucchetto di una supplica è quello scelto nel
// salire di livello; se manca e ce n'è uno solo adatto è quello, altrimenti lo si sceglie in Battaglia.
// Solo Dart puro. Test: test/characters/sheet/battle_traits_test.dart.
import 'dart:math';
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';
import '../character_scores.dart';
import '../level_up/level_up_owned.dart';
import 'sheet_build.dart';

/// Suppliche legate a un trucchetto: true = solo con tiro per colpire.
const Map<String, bool> _cantripOptions = {'agonizingBlast': false, 'eldritchSpear': false, 'repellingBlast': true};
const String _blade = 'pactOfTheBlade';

/// Lancia occulta: gittata minima del trucchetto e aumento per livello da warlock, in piedi.
const int _spearMin = 10, _spearPerLevel = 30;

/// Un effetto su un attacco: [code] = la frase (l10n attackExtra), [name] = nome da mostrare, [value] = numero.
typedef AttackExtra = ({String code, Map<String, String> name, int value});

/// Una scelta che si fa in Battaglia: a che cosa è legata una supplica ([picks] fra [from]).
class BattleBinding {
  const BattleBinding({required this.code, required this.name, required this.classId, required this.key, required this.picks, required this.from, this.weapon = false});
  final String code;
  final Map<String, String> name;
  final String classId;

  /// Chiave in `classes[].choices`.
  final String key;
  final List<String> picks;
  final List<String> from;

  /// true = [from] sono righe dell'inventario, non trucchetti.
  final bool weapon;
}

class BattleTraits {
  BattleTraits(Character c, CreationCatalog catalog, List<SheetClass> classes, {required List<String> melee}) {
    final scores = finalAbilities(c.base);
    cha = abilityModifier(scores[Ast.cha]!);
    for (final k in classes) {
      for (final f in k.features) {
        attacks = max(attacks, _attacks[f.code] ?? 1);
      }
      for (final s in k.choices) {
        for (final o in s.choice.options.where((o) => s.picks.contains(o.code))) {
          _options[o.code] = (name: o.name, level: k.level, pact: k.data);
          if (_cantripOptions[o.code] case final attack?) {
            final key = choiceKey(o.code, s.choice.level, pick: 'cantrip');
            final from = [
              for (final x in damageCantrips(catalog, c.base.build.spells.cantrips, attack: attack))
                if (o.code != 'eldritchSpear' || _range(catalog, x) >= _spearMin) x,
            ];
            final saved = [for (final x in k.pick.choices[key] ?? const <String>[]) if (from.contains(x)) x];
            bindings.add(BattleBinding(code: o.code, name: o.name, classId: k.pick.id, key: key, from: from, picks: saved.isEmpty && from.length == 1 ? from : saved));
          }
          if (o.code == _blade && melee.isNotEmpty) {
            final key = choiceKey(_blade, s.choice.level, pick: 'weapon');
            bindings.add(BattleBinding(code: _blade, name: o.name, classId: k.pick.id, key: key, from: melee, weapon: true,
                picks: [for (final x in k.pick.choices[key] ?? const <String>[]) if (melee.contains(x)) x]));
          }
        }
      }
    }
    for (final f in sheetFeats(c.base, catalog)) {
      final increased = c.base.build.feats.firstWhere((p) => p.id == f.id).choices['abilities']?.firstOrNull;
      for (final e in ((f.data['effects'] as List?) ?? const []).whereType<Map>()) {
        _feats['${e['code']}'] = (name: f.name, value: scores[Ast.byCode(increased ?? '')] ?? 0);
      }
    }
  }

  static const Map<String, int> _attacks = {'extraAttack': 2, 'twoExtraAttacks': 3, 'threeExtraAttacks': 4};
  static int _range(CreationCatalog c, String id) => switch (c.byId[id]?.data['range']) { {'feet': final num n} => n.toInt(), _ => 0 };

  final Map<String, ({Map<String, String> name, int level, ClassData pact})> _options = {};
  final Map<String, ({Map<String, String> name, int value})> _feats = {};
  final List<BattleBinding> bindings = [];

  /// Attacchi con l'azione Attacco (Attacco extra: conta il più alto, non si sommano).
  int attacks = 1;
  late final int cha;

  bool isPactWeapon(String id) => bindings.any((b) => b.weapon && b.picks.contains(id));
  bool _on(String code, String cantrip) => bindings.any((b) => b.code == code && b.picks.contains(cantrip));

  /// Attacchi con l'arma del patto (Lama assetata, Lama divoratrice).
  int get pactAttacks => max(attacks, _options.containsKey('devouringBlade') ? 3 : (_options.containsKey('thirstingBlade') ? 2 : 1));

  /// Da sommare a ogni tiro di danno del trucchetto (Deflagrazione agonizzante).
  int cantripBonus(String id) => _on('agonizingBlast', id) ? cha : 0;

  /// Piedi in più di gittata (Lancia occulta).
  int cantripRange(String id) => _on('eldritchSpear', id) ? _spearPerLevel * _options['eldritchSpear']!.level : 0;

  /// Il valore minimo di un dado di danno a due mani in mischia; 1 = nessun talento.
  int get twoHandedMinimum => _feats.containsKey('damageDieMinimum') ? 3 : 1;

  AttackExtra? _option(String code, [int value = 0]) => _options[code] == null ? null : (code: code, name: _options[code]!.name, value: value);
  AttackExtra? _feat(String effect, [int? value]) => _feats[effect] == null ? null : (code: effect, name: _feats[effect]!.name, value: value ?? _feats[effect]!.value);

  List<AttackExtra> cantripExtras(String id, {required bool attack}) => [
        for (final code in _cantripOptions.keys)
          if (_on(code, id)) ?_option(code, code == 'agonizingBlast' ? cha : 0),
        if (attack) ..._everyAttack,
      ];

  /// [heavyGrip] = si può tenere a due mani; [light] = arma leggera, [mod] = modificatore ai danni.
  List<AttackExtra> weaponExtras({required bool pact, required bool melee, required bool heavyGrip, required bool light, required int mod}) {
    final warlock = _options['eldritchSmite'];
    final slot = warlock == null ? null : pactSlotLevel(warlock.pact, warlock.level);
    return [
      if (pact) ...[?_option(_blade), if (slot != null) ?_option('eldritchSmite', slot + 1), ?_option('lifedrinker')],
      if (melee && heavyGrip) ?_feat('damageDieMinimum', 3),
      if (light && mod > 0) _feat('lightExtraAttackModifier', mod) ?? (code: 'lightNoModifier', name: const {}, value: mod),
      ?_feat('rollWeaponDamageTwice'),
      ..._everyAttack,
    ];
  }

  List<AttackExtra> get unarmedExtras => [?_feat('punchAndGrab'), ..._everyAttack];
  List<AttackExtra> get _everyAttack => [?_feat('overwhelmingStrike'), ?_feat('peerlessAim')];
}

/// Salva a che cosa è legata la supplica [b]; [picks] vuoto = niente.
Character setBinding(Character c, BattleBinding b, List<String> picks) {
  final build = c.base.build;
  return c.copyWith(base: c.base.copyWith(build: build.copyWith(classes: [
    for (final k in build.classes)
      k.id != b.classId
          ? k
          : ClassPick(k.id, level: k.level, subclass: k.subclass, skills: k.skills, hp: k.hp, choices: {
              for (final e in k.choices.entries) if (e.key != b.key) e.key: e.value,
              if (picks.isNotEmpty) b.key: picks,
            }),
  ])));
}
