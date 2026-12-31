// SCHEDA — linguetta SCHEDA (disegni "scheda" e "scheda-abilita", 30/12/2026): mette in fila
// testata, numeri, caratteristiche, abilità, sensi e riposi. Sul computer testata, numeri e riposi
// stanno nella colonna di sinistra, sempre in vista ([OverviewSide]); a destra il resto
// ([OverviewTab]). Un personaggio nato con il modulo breve non ha classe né specie: si vede ciò che
// c'è e una frase dice cosa manca. In "Battaglia" ([battle], 31/12/2026) al posto di abilità e sensi
// ci sono gli attacchi con "Tira" e gli slot. Con lo stato di gioco (gameStateProvider) si segnano PF,
// slot, condizioni, morte e ispirazione: i pezzi sono in ../state/ e li mette insieme play_parts.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/widgets/brand/atlas_loader.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../settings/provider/regional_provider.dart';
import '../../../domain/character.dart';
import '../../../domain/sheet/sheet_casting.dart';
import '../../../domain/sheet/sheet_skills.dart';
import '../../../domain/state/state_effects.dart';
import '../../../providers/game_state_provider.dart';
import '../../../providers/sheet_providers.dart';
import '../battle/attacks_section.dart';
import '../rest_section.dart';
import '../sheet_frame.dart';
import '../sheet_why.dart';
import '../spells/spell_labels.dart';
import '../spells/spell_numbers.dart';
import '../state/play_parts.dart';
import 'checks_section.dart';
import 'head_section.dart';
import 'numbers_section.dart';
import 'senses_section.dart';

Widget _column(List<Widget> children, {double gap = AtlasSpacing.sm}) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, w) in children.indexed) ...[if (i > 0) SizedBox(height: gap), w],
    ]);

String Function(int) _feet(WidgetRef ref) {
  final f = ref.watch(atlasFormatsProvider);
  return (v) => '${v < 0 ? '−' : ''}${f.length(v.abs().toDouble())}';
}

/// Testata, numeri, caratteristiche e riposi: la colonna di sinistra del computer.
class OverviewSide extends ConsumerWidget {
  const OverviewSide({super.key, required this.character, required this.editable, required this.battle, required this.onBattle});

  final Character character;
  final bool editable;
  final bool battle;
  final ValueChanged<bool> onBattle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(sheetReadyProvider)) return const Center(child: AtlasLoader());
    final why = SheetWhy.of(context, character, ref.watch(sheetCatalogProvider), ref: ref, effects: _effects(ref, character));
    final play = ref.watch(gameStateProvider) ? PlayParts(context, ref, character, editable: editable, wide: true) : null;
    final n = NumbersSection(context, character, why, feet: _feet(ref), effects: play?.effects ?? const StateEffects.none(), inspiration: play?.inspiration);
    return _column([
      HeadSection(character: character, hitPoints: play?.hitPoints(n.whyHitPoints) ?? n.hitPoints, battle: battle, onBattle: onBattle),
      n.main(wide: true),
      n.abilities(wide: true),
      if (editable) RestSection(character: character), // F5.6
    ]);
  }
}

/// Condizioni e Indebolimento, solo con lo stato di gioco acceso.
StateEffects _effects(WidgetRef ref, Character c) =>
    ref.watch(gameStateProvider) ? StateEffects(c.play.state, ref.watch(sheetCatalogProvider)) : const StateEffects.none();

class OverviewTab extends ConsumerWidget {
  const OverviewTab({super.key, required this.character, required this.editable, required this.battle, required this.onBattle, required this.allChecks, required this.onAllChecks});

  final Character character;
  final bool editable;

  final bool battle;
  final ValueChanged<bool> onBattle;

  /// Aperta la pagina con tutte le abilità e i tiri salvezza.
  final bool allChecks;
  final ValueChanged<bool> onAllChecks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(sheetReadyProvider)) return const Center(child: AtlasLoader());
    final l10n = context.l10n;
    final wide = SheetFrame.isWide(context);
    final catalog = ref.watch(sheetCatalogProvider);
    final why = SheetWhy.of(context, character, catalog, ref: ref, effects: _effects(ref, character));
    final feet = _feet(ref);
    final skills = sheetSkills(character.base, catalog);
    final checks = ChecksSection(context, why, skills);
    if (allChecks) return checks.all(wide: wide, onBack: () => onAllChecks(false));

    final b = character.base.build;
    final gone = b.classes.any((c) => catalog.classData(c.id) == null) || (b.species != null && catalog.speciesData(b.species!.id) == null);
    final notes = [
      if (b.classes.isEmpty || b.species == null)
        AtlasErrorBox(key: const Key('sheet-incomplete'), message: l10n.sheetIncomplete, info: true)
      else if (gone)
        AtlasErrorBox(key: const Key('sheet-gone'), message: l10n.sheetNumbersGone, info: true),
    ];
    final proficient = checks.proficient(wide: wide, onAll: () => onAllChecks(true));
    final senses = SensesSection(character: character, why: why, passive: skills.passivePerception, feet: feet, wide: wide);
    final play = ref.watch(gameStateProvider) ? PlayParts(context, ref, character, editable: editable, wide: wide) : null;
    final fight = [
      AttacksSection(character: character, feet: feet, editable: editable),
      if (play != null)
        ...play.battle
      else
        for (final s in sheetSlots(character.base, catalog)) SpellSlotsCard(slots: s, labels: SpellLabels.of(context, catalog)),
    ];
    if (wide) {
      if (battle) return _column([...notes, ...fight], gap: AtlasSpacing.md);
      return _column([
        ...notes,
        ...?play?.explore,
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: proficient), const SizedBox(width: AtlasSpacing.md), Expanded(child: senses)]),
      ]);
    }
    final n = NumbersSection(context, character, why, feet: feet, effects: play?.effects ?? const StateEffects.none(), inspiration: play?.inspiration);
    return _column([
      HeadSection(character: character, hitPoints: play?.hitPoints(n.whyHitPoints) ?? n.hitPoints, battle: battle, onBattle: onBattle),
      n.main(wide: false),
      n.abilities(wide: false),
      ...notes,
      if (battle) ...fight else ...[...?play?.explore, proficient, senses],
      if (editable) RestSection(character: character), // F5.6
    ]);
  }
}
