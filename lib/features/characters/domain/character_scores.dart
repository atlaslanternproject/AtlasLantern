// PERSONAGGI — i 6 punteggi FINALI, funzione UNICA (30/12/2026): li usano la tabella delle
// caratteristiche, il carico, gli avvisi dell'inventario e il riassunto nell'elenco.
// Nel personaggio sono salvati i punteggi di partenza (SCHEMA-PERSONAGGIO-2.md, scelta 1A); qui
// si sommano, in quest'ordine:
// 1. gli aumenti del background (REG054);
// 2. gli aumenti dei talenti (choices "abilities": ogni codice vale +1, REG053);
// 3. gli aumenti di un privilegio di classe (Campione primordiale: scelte [classIncreaseKey]);
// 4. le correzioni a mano (overrides "abilities.AST001"), che vincono su tutto: decide il DM.
// Un aumento non porta oltre 20; per i doni epici il talento salva il suo massimo (30) nella
// scelta [abilityMaxKey] (level_up_result.dart).
// Un personaggio senza costruzione ha gli stessi numeri di partenza. Solo Dart puro.
import '../../../rules/rules.dart';
import 'character.dart';

/// Scelta di un talento con il massimo dei suoi aumenti (es. ["30"]); assente = 20.
const String abilityMaxKey = 'abilityMax';

/// Aumento salvato con un privilegio di classe del 20º livello: codici ripetuti, e il suo massimo.
const String classIncreaseKey = 'classAbilities';
const String classIncreaseMaxKey = 'classAbilityMax';

({List<String> codes, int max})? classIncrease(ClassPick c) => switch (c.choices[classIncreaseKey]) {
      final codes? => (codes: codes, max: int.tryParse(c.choices[classIncreaseMaxKey]?.firstOrNull ?? '') ?? backgroundIncreaseMax),
      null => null,
    };

/// Percorso della correzione a mano di un punteggio.
String abilityOverridePath(Ast a) => 'abilities.${a.code}';

Map<Ast, int> finalAbilities(CharacterBase base) {
  final out = base.abilities;
  void raise(String code, int by, [int max = backgroundIncreaseMax]) {
    final a = Ast.byCode(code);
    if (a == null) return;
    final now = out[a]!;
    // Se un punteggio di partenza è già oltre 20 (scritto dal DM), l'aumento non lo abbassa.
    out[a] = now >= max ? now : (now + by).clamp(now, max);
  }

  base.build.background?.increase.forEach((code, by) => raise(code, by));
  for (final f in base.build.feats) {
    final max = int.tryParse(f.choices[abilityMaxKey]?.firstOrNull ?? '') ?? backgroundIncreaseMax;
    for (final code in f.choices['abilities'] ?? const <String>[]) {
      raise(code, 1, max);
    }
  }
  for (final c in base.build.classes) {
    if (classIncrease(c) case final inc?) {
      for (final code in inc.codes) {
        raise(code, 1, inc.max);
      }
    }
  }
  for (final a in Ast.values) {
    final fix = base.build.overrides.where((o) => o.path == abilityOverridePath(a)).lastOrNull?.value;
    if (fix is int && isValidAbilityScore(fix)) out[a] = fix;
  }
  return out;
}

/// Forza finale: serve al carico (REG031).
int finalStrength(CharacterBase base) => finalAbilities(base)[Ast.str]!;
