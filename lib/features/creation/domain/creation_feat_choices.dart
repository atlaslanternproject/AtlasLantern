// CREAZIONE — scelte interne di un TALENTO, lette dai suoi dati (30/12/2026): vale per i talenti
// SRD (Iniziato alla magia, Abile) e per quelli privati con gli stessi campi:
//   data.spellLists [codici delle liste], data.spellcastingAbility [AST…]
//   effects: {code: "cantrips", count, list?}, {code: "level1Spell", count, list?, ritual?},
//            {code: "proficiencies", count, kinds: ["skill" | "tool" | "artisan" | "instrument" | "gaming"], from?}
// Un effetto senza `count` non chiede niente (es. un talento privato ancora da completare).
// Le chiavi sono quelle dello schema 2: spellList, spellAbility, cantrips, spell, proficiencies.
// Solo Dart puro.
import '../../../compendium/domain/compendium_entry.dart';
import 'creation_catalog.dart';
import 'creation_choice.dart';
import 'creation_draft.dart';
import 'creation_steps.dart';

/// Scelte del talento [feat]; le chiavi nella bozza iniziano con [prefix]. [fixedList] = lista di
/// incantesimi già decisa (dal background).
List<CreationChoice> featChoices(CompendiumEntry feat, String prefix, CreationStep step, CreationDraft d, CreationCatalog c, {String? fixedList}) {
  CreationChoice choice(String key, ChoiceKind kind, int count, List<String> from) =>
      CreationChoice(id: '$prefix$key', step: step, source: GrantSource.talento, kind: kind, count: count, from: from, title: feat.name);
  final lists = [for (final l in (feat.data['spellLists'] as List?) ?? const []) '$l'];
  final abilities = [for (final a in (feat.data['spellcastingAbility'] as List?) ?? const []) '$a'];
  final list = fixedList ?? d.picks('${prefix}spellList').firstOrNull;
  final out = <CreationChoice>[
    if (lists.isNotEmpty && fixedList == null) choice('spellList', ChoiceKind.spellList, 1, lists),
    if (abilities.length > 1) choice('spellAbility', ChoiceKind.ability, 1, abilities),
  ];
  for (final e in ((feat.data['effects'] as List?) ?? const []).whereType<Map>()) {
    final count = (e['count'] as num?)?.toInt() ?? 0;
    if (count < 1) continue;
    final from = e['list'] as String? ?? list;
    // Con una lista ancora da scegliere gli incantesimi compaiono dopo.
    final waiting = lists.isNotEmpty && from == null;
    switch (e['code']) {
      case 'cantrips' when !waiting:
        out.add(choice('cantrips', ChoiceKind.cantrip, count, c.spells(0, list: from)));
      case 'level1Spell' when !waiting:
        out.add(choice('spell', ChoiceKind.spell, count, c.spells(1, list: from, ritual: e['ritual'] == true)));
      case 'proficiencies':
        final kinds = [for (final k in (e['kinds'] as List?) ?? const []) '$k'];
        final fixed = [for (final x in (e['from'] as List?) ?? const []) '$x'];
        out.add(choice('proficiencies', ChoiceKind.skillOrTool, count, fixed.isNotEmpty
            ? [for (final x in fixed) if (c.byId.containsKey(x)) x]
            : [
                if (kinds.contains('skill')) ...c.idsOf('skill'),
                if (kinds.contains('tool')) ...c.idsOf('tool') else for (final k in kinds) ...c.toolsOf(k),
              ]));
    }
  }
  return out;
}
