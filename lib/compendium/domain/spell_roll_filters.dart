// COMPENDIO — filtri degli INCANTESIMI per tipo di danno e tiro salvezza (29/12/2026, Parte 8).
// I valori vengono dai dati di tiro (SAZ, spell_action.dart), mai dai testi: un incantesimo senza
// dati non compare con questi filtri. Quando si sceglie un valore, il filtro tiene già l'elenco dei
// codici degli incantesimi che vanno bene ([ids]), così il confronto resta in Dart puro.
// Non si salva tra un avvio e l'altro (gli altri filtri sì).
import '../../rules/incantesimi/spell_action.dart';
import 'compendium_entry.dart';

class SpellRollFilters {
  const SpellRollFilters({this.damage, this.save, this.ids});

  /// Tipo di danno (DMG…) e caratteristica del tiro salvezza (AST…).
  final String? damage;
  final String? save;

  /// Incantesimi che vanno bene; null = nessun filtro.
  final Set<String>? ids;

  int get active => (damage == null ? 0 : 1) + (save == null ? 0 : 1);

  bool matches(CompendiumEntry e) => ids == null || ids!.contains(e.id);

  /// Nuovo filtro con [damage]/[save] scelti, calcolato sui dati di tiro [actions] (incantesimo → dati).
  static SpellRollFilters of(Map<String, SpellAction> actions, {String? damage, String? save}) {
    if (damage == null && save == null) return const SpellRollFilters();
    return SpellRollFilters(
      damage: damage,
      save: save,
      ids: {
        for (final MapEntry(key: spell, value: a) in actions.entries)
          if ((damage == null || damagesOf(a).contains(damage)) && (save == null || a.save?.code == save)) spell,
      },
    );
  }
}

/// Tipi di danno di un incantesimo (anche quelli a scelta).
Set<String> damagesOf(SpellAction a) => {
      for (final r in a.rolls) ...[if (r.damage != null) r.damage!.code, ...r.damageOptions.map((d) => d.code)],
    };
