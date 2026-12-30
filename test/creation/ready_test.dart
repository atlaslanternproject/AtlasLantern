// I dodici personaggi pronti (30/12/2026): ognuno passa TUTTI i controlli dei dieci passi, ha i
// punteggi e i PF attesi, diventa un personaggio valido e si rilegge uguale.
// Se fallisce: assets/creation/ready.json o i dati della voce indicata (non correggere da soli:
// il file l'ha preparato il progetto, segnalarlo).
import 'dart:convert';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_scores.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_validation.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_missing.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_numbers.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_prune.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft_codec.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_result.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_steps.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_view.dart';
import 'package:flutter_test/flutter_test.dart';
import '../characters/character_helpers.dart' show seeded;
import 'creation_helpers.dart';
import 'ready_drafts.dart';

void main() {
  late CreationCatalog catalog;
  setUpAll(() async => catalog = CreationCatalog((await loadCompendium()).byId.values));

  test('dodici, uno per classe', () {
    expect({for (final c in readyCharacters()) c.id}, {for (var i = 1; i <= 12; i++) 'CLS${'$i'.padLeft(3, '0')}'});
  });

  for (final ready in readyCharacters()) {
    test('${ready.id}: completo, punteggi e PF attesi, si salva e si rilegge uguale', () {
      final v = CreationView(ready.draft.withName('Prova'), catalog);
      expect([for (final m in creationMissing(v)) '${m.step.name} ${m.what} ${m.choice?.id} ${m.have}/${m.need}'], isEmpty);
      expect([for (final p in v.problems) '${p.choice.id} ${p.id} ${p.by?.source}'], isEmpty);
      expect(v.done, CreationStep.values.toSet());
      expect(jsonEncode(draftToJson(pruneDraft(v.draft, catalog))), jsonEncode(draftToJson(v.draft)), reason: 'niente da togliere');
      expect(v.scores, ready.scores);
      expect(creationNumbers(v).hp!.value, ready.hp);
      expect(ready.moves, hasLength(3));
      expect(ready.moves.where((m) => m.isNotEmpty && !catalog.byId.containsKey(m)), isEmpty);

      final c = characterFromDraft(v, id: 'c1', lang: 'it', random: seeded());
      expect(validateCharacter(c), isEmpty);
      final doc = jsonEncode(encodeCharacter(c));
      final again = decodeCharacter('c1', jsonDecode(doc) as Map<String, Object?>);
      expect(jsonEncode(encodeCharacter(again)), doc);
      expect({for (final e in finalAbilities(again.base).entries) e.key.code: e.value}, ready.scores);
    });
  }
}
