// CREAZIONE — i dodici PERSONAGGI PRONTI (30/12/2026), uno per classe: assets/creation/ready.json.
// Ogni personaggio è una bozza già completa (solo codici SRD, manca il nome): sceglierne uno ne
// fa una COPIA nella bozza, l'originale non cambia mai. Le tre mosse e la frase sono nei testi
// tradotti (creationReadyMove, creationReadyLine); [moves] dice di quale arma o incantesimo
// mostrare i numeri, che calcola l'app (creation_attacks.dart).
// Il controllo di tutti e dodici è in test/creation/ready_test.dart. Solo Dart puro.
import 'creation_draft.dart';
import 'creation_draft_codec.dart';

enum ReadyDifficulty { easy, medium, hard }

enum ReadyKind { fight, magic }

class ReadyCharacter {
  const ReadyCharacter({required this.difficulty, required this.kind, required this.moves, required this.draft, required this.scores, required this.hp});

  final ReadyDifficulty difficulty;
  final ReadyKind kind;

  /// Voce del compendio di ogni mossa ('' = nessuna).
  final List<String> moves;
  final CreationDraft draft;

  /// Valori attesi, solo per il controllo.
  final Map<String, int> scores;
  final int hp;

  String get id => draft.classId!;
}

List<ReadyCharacter> readyFromJson(Map<String, Object?> j) => [
      for (final c in (j['characters']! as List).cast<Map<String, Object?>>())
        ReadyCharacter(
          difficulty: ReadyDifficulty.values.byName('${c['difficulty']}'),
          kind: ReadyKind.values.byName('${c['kind']}'),
          moves: [for (final m in c['moves']! as List) '$m'],
          draft: draftFromJson(c['draft']! as Map<String, Object?>),
          scores: ((c['expected']! as Map)['scores'] as Map).cast<String, int>(),
          hp: (c['expected']! as Map)['hp'] as int,
        ),
    ];
