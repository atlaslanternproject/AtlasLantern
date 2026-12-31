// STATO DI GIOCO — gli usi limitati del personaggio al suo livello (31/12/2026): privilegi di classe e
// sottoclasse e Suppliche (class_uses.dart), tratti della specie (REG062), incantesimi della specie
// una volta al giorno, talenti. La chiave è quella salvata in play.state.uses: il codice del
// privilegio o della voce, quindi due classi con lo stesso privilegio (Incanalare divinità) lo dividono,
// come dice la regola della multiclasse (SRD 5.2.1). Nomi: features_tab.dart. Solo Dart puro.
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';
import '../character_scores.dart';
import '../sheet/sheet_build.dart';

enum UseSource { feature, option, trait, speciesOption, spell, feat }

class SheetUse {
  const SheetUse(this.key, this.source, this.entryId, {required this.max, required this.spent, this.short = ShortRestUses.none});

  /// Chiave in play.state.uses.
  final String key;
  final UseSource source;

  /// Classe, sottoclasse, specie o talento da cui arriva (per il nome).
  final String entryId;
  final int max;

  /// Usi spesi, fra 0 e [max].
  final int spent;
  final ShortRestUses short;

  int get left => max - spent;

  /// Quanti ne tornano con un riposo.
  int back({required bool long}) => long || short == ShortRestUses.all ? spent : (short == ShortRestUses.one && spent > 0 ? 1 : 0);
}

List<SheetUse> sheetUses(Character c, CreationCatalog catalog) {
  final base = c.base, spent = c.play.state.uses, scores = finalAbilities(base), out = <String, SheetUse>{};
  final level = base.build.level.clamp(1, 20);
  void add(String key, UseSource source, String entryId, int max, ShortRestUses short) {
    if (max <= 0) return;
    // Lo stesso privilegio da due classi: vale il numero più alto, non la somma.
    if (out[key] case final x? when x.max >= max) return;
    out[key] = SheetUse(key, source, entryId, max: max, spent: (spent[key] ?? 0).clamp(0, max), short: short);
  }

  for (final k in sheetClasses(base, catalog)) {
    final all = [...k.features, ...k.subclassFeatures];
    for (final f in {for (final f in all) f.code}) {
      final u = featureUses[f];
      if (u == null) continue;
      final max = u.max(
        level: k.level,
        columnValue: u.column == null ? null : classColumnAt(k.data, u.column!, k.level),
        mod: u.ability == null ? 0 : abilityModifier(scores[u.ability]!),
        rows: all.where((x) => x.code == f).length,
      );
      add(f, UseSource.feature, k.features.any((x) => x.code == f) ? k.pick.id : k.pick.subclass!, max, all.any((x) => x.code == u.shortFrom) ? ShortRestUses.all : u.short);
    }
    for (final o in k.options) {
      if (optionUses[o.code] case final u?) add(o.code, UseSource.option, k.pick.id, u.max(level: k.level), u.short);
    }
  }

  ShortRestUses short(Recharge r) => r == Recharge.shortRest ? ShortRestUses.all : ShortRestUses.none;
  final pick = base.build.species, species = pick == null ? null : catalog.speciesData(pick.id);
  if (species != null) {
    // Lignaggio elfico e Retaggio immondo: "una volta ciascuno" vale per i loro incantesimi, contati sotto.
    final perSpell = species.options.any((o) => o.spells.isNotEmpty);
    for (final t in speciesTraitsAt(species, level)) {
      if (perSpell && t.code == species.choiceTrait) continue;
      if (speciesMaxUses(t.uses, level) case final n?) add(t.code, UseSource.trait, pick!.id, n, short(t.uses.recharge));
    }
    final option = species.options.where((o) => o.code == pick!.option).firstOrNull;
    if (option != null) {
      if (speciesMaxUses(option.uses, level) case final n?) add(option.code, UseSource.speciesOption, pick!.id, n, short(option.uses.recharge));
      for (final MapEntry(:key, :value) in option.spells.entries) {
        if (key > level || option.uses.limited) continue;
        for (final s in value) {
          if (!speciesSpellAtWill(s)) add(s, UseSource.spell, pick!.id, 1, ShortRestUses.none);
        }
      }
    }
  }
  for (final id in {for (final f in base.build.feats) f.id}) {
    if (featUses[id] case final u?) {
      // Un talento preso più volte (Iniziato alla magia) ha un uso per ogni volta.
      add(id, UseSource.feat, id, u.max(level: level) * base.build.feats.where((f) => f.id == id).length, u.short);
    }
  }
  return out.values.toList();
}
