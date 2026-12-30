// PERSONAGGI — i 6 punteggi FINALI, funzione UNICA (30/12/2026): li usano la tabella delle
// caratteristiche, il carico, gli avvisi dell'inventario e il riassunto nell'elenco.
// Nel personaggio sono salvati i punteggi di partenza (SCHEMA-PERSONAGGIO-2.md, scelta 1A); qui
// si sommano, in quest'ordine:
// 1. gli aumenti del background (REG054);
// 2. gli aumenti dei talenti (choices "abilities": ogni codice vale +1, REG053);
// 3. le correzioni a mano (overrides "abilities.AST001"), che vincono su tutto: decide il DM.
// Un aumento non porta oltre 20. I doni epici (fino a 30) arriveranno con "Sali di livello".
// Un personaggio senza costruzione ha gli stessi numeri di partenza. Solo Dart puro.
import '../../../rules/rules.dart';
import 'character.dart';

/// Percorso della correzione a mano di un punteggio.
String abilityOverridePath(Ast a) => 'abilities.${a.code}';

Map<Ast, int> finalAbilities(CharacterBase base) {
  final out = base.abilities;
  void raise(String code, int by) {
    final a = Ast.byCode(code);
    if (a == null) return;
    final now = out[a]!;
    // Se un punteggio di partenza è già oltre 20 (scritto dal DM), l'aumento non lo abbassa.
    out[a] = now >= backgroundIncreaseMax ? now : (now + by).clamp(now, backgroundIncreaseMax);
  }

  base.build.background?.increase.forEach(raise);
  for (final f in base.build.feats) {
    for (final code in f.choices['abilities'] ?? const <String>[]) {
      raise(code, 1);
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
