// COMPENDIO — filtri dei MOSTRI (29/12/2026, Parte 4): grado di sfida, taglia, tipo, movimento
// (volo, nuoto…), "Forma selvatica al livello" (le creature che un druido di quel livello può
// assumere) e "Famiglio" (forme di Trova famiglio). Un solo campo in EntryFilters (monster), così
// il file dei filtri resta piccolo. Dati letti da domain/monster.dart. Solo Dart puro.
import 'compendium_entry.dart';
import 'monster.dart';

class MonsterFilters {
  const MonsterFilters({this.cr, this.size, this.kind, this.move, this.wildShapeLevel, this.familiar});

  /// Grado di sfida com'è scritto ("1/4", "2").
  final String? cr;
  final String? size;
  final String? kind;
  final String? move;

  /// Livello del druido (2, 4, 8): solo le creature con Forma selvatica da quel livello in giù.
  final int? wildShapeLevel;
  final bool? familiar;

  int get active => [cr, size, kind, move, wildShapeLevel, familiar].where((v) => v != null).length;

  bool matches(CompendiumEntry e) {
    if (active == 0) return true;
    if (e.type != monsterType) return false;
    final ws = wildShapeMinLevel(e);
    return (cr == null || '${e.data['gs']}' == cr) &&
        (size == null || monsterSize(e) == size) &&
        (kind == null || monsterKind(e) == kind) &&
        (move == null || monsterMovesOf(e).contains(move)) &&
        (wildShapeLevel == null || (ws != null && ws <= wildShapeLevel!)) &&
        (familiar == null || isFamiliarForm(e) == familiar);
  }

  MonsterFilters copyWith({
    String? Function()? cr,
    String? Function()? size,
    String? Function()? kind,
    String? Function()? move,
    int? Function()? wildShapeLevel,
    bool? Function()? familiar,
  }) => MonsterFilters(
    cr: cr == null ? this.cr : cr(),
    size: size == null ? this.size : size(),
    kind: kind == null ? this.kind : kind(),
    move: move == null ? this.move : move(),
    wildShapeLevel: wildShapeLevel == null ? this.wildShapeLevel : wildShapeLevel(),
    familiar: familiar == null ? this.familiar : familiar(),
  );

  Map<String, Object> toMap() => {
    'cr': ?cr,
    'size': ?size,
    'kind': ?kind,
    'move': ?move,
    'wildShapeLevel': ?wildShapeLevel,
    'familiar': ?familiar,
  };

  /// Valori rotti o sconosciuti = nessun filtro.
  factory MonsterFilters.fromMap(Object? raw) {
    if (raw is! Map) return const MonsterFilters();
    T? as<T>(Object? v) => v is T ? v : null;
    return MonsterFilters(
      cr: as<String>(raw['cr']),
      size: monsterSizes.contains(raw['size']) ? raw['size'] as String : null,
      kind: monsterTypes.contains(raw['kind']) ? raw['kind'] as String : null,
      move: monsterMoves.contains(raw['move']) ? raw['move'] as String : null,
      wildShapeLevel: wildShapeLevels.contains(raw['wildShapeLevel']) ? raw['wildShapeLevel'] as int : null,
      familiar: as<bool>(raw['familiar']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MonsterFilters &&
      other.cr == cr &&
      other.size == size &&
      other.kind == kind &&
      other.move == move &&
      other.wildShapeLevel == wildShapeLevel &&
      other.familiar == familiar;

  @override
  int get hashCode => Object.hash(cr, size, kind, move, wildShapeLevel, familiar);
}
