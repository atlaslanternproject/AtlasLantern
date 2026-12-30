// SALI DI LIVELLO — aiuti dei test (30/12/2026): sale di un livello scegliendo sempre le prime voci
// ammesse, come farebbe un giocatore che tocca le prime caselle. Solo voci SRD.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/level_up/level_up_result.dart';
import 'package:atlaslantern_flutter/features/characters/domain/level_up/level_up_view.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_choice.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft.dart';
import 'package:flutter_test/flutter_test.dart';

LevelUpView levelView(CharacterBase b, CreationCatalog c, [CreationDraft d = const CreationDraft()]) => LevelUpView(d, c, b);

LevelUpView pick(LevelUpView v, String slot, List<String> codes) =>
    LevelUpView(cleanLevelDraft(LevelUpView(v.draft.withPicks(slot, codes), v.catalog, v.base)), v.catalog, v.base);

/// Completa tutte le scelte obbligatorie.
LevelUpView complete(LevelUpView start) {
  var v = start;
  for (var i = 0; i < 40 && v.missing.isNotEmpty; i++) {
    final c = v.missing.first;
    var codes = c.id == 'feat.abilities'
        ? [for (final o in v.increase!.options.first) ...List.filled(o, c.from.first)]
        : v.freeOf(c).take(v.needed(c)).toList();
    if (c.kind == ChoiceKind.feat && c.id == 'feat' && c.from.contains('TLN009')) codes = ['TLN009'];
    v = pick(v, c.id, codes);
  }
  expect(v.missing.map((c) => '${c.id} ${v.draft.picks(c.id)} ${c.from.length}'), isEmpty, reason: '${v.pick.id} al livello ${v.level}');
  return v;
}

CharacterBase levelUp(CharacterBase b, CreationCatalog c, {int? die}) => result(complete(levelView(b, c)), die: die);
