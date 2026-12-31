// SCHEDA, STATO DI GIOCO — "è a terra" (disegno "morte", 31/12/2026): i tiri contro la morte (REG020) con
// il d20 comune, "Sono stato curato" e i segni che si possono correggere con un tocco. Con la Tenacia
// implacabile (Orco) propone di restare a 1 PF. Se è morto lo dice e basta: decide il DM.
// [DeathMarks] = i due gruppi di tre cerchi, usati anche nel riquadro della Battaglia.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/dice/dice_type.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../rules/rules.dart';
import '../../../../settings/presentation/widgets/gameplay/dice_roll_action.dart';
import '../../../domain/state/sheet_state.dart';
import '../../../domain/state/state_actions.dart';
import '../../../domain/state/state_effects.dart';
import '../../../providers/character_providers.dart';
import '../../../providers/portrait_providers.dart';
import '../../../providers/sheet_providers.dart';
import 'amount_pad.dart';
import 'hp_flow.dart';
import 'play_change.dart';

/// Tenacia implacabile (SPC008): una volta per riposo lungo resta a 1 PF invece che a 0.
const String _endurance = 'relentlessEndurance';

class DeathMarks extends ConsumerWidget {
  const DeathMarks({super.key, required this.characterId, required this.view, required this.active});

  final String characterId;
  final SheetState view;

  /// Si possono toccare (solo a 0 PF).
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n, p = context.atlas, saves = view.saves;
    Widget line(String id, String label, int count, Color color, IconData icon, DeathSaves Function(int n) set) => Row(children: [
          Expanded(child: Text(label, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2))),
          Semantics(
            label: '$label: $count / 3',
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 1; i <= 3; i++)
                IconButton(
                  key: Key('death-$id-$i'),
                  tooltip: '$label: $i',
                  constraints: const BoxConstraints(minWidth: AtlasLayout.minTouchTarget, minHeight: AtlasLayout.minTouchTarget),
                  // Toccando l'ultimo segnato lo toglie.
                  onPressed: active ? () => playChange(ref, characterId, l10n.playDeathMarksLabel, (c, _) => setDeathSaves(c, set(count == i ? i - 1 : i))) : null,
                  icon: Icon(i <= count ? icon : Icons.circle_outlined, color: active ? color : p.textMuted, size: 30),
                ),
            ]),
          ),
        ]);
    return Column(children: [
      line('ok', l10n.playDeathOk, saves.successes, p.success, Icons.check_circle_outline, (n) => DeathSaves(successes: n, failures: saves.failures)),
      line('fail', l10n.playDeathFail, saves.failures, p.error, Icons.cancel_outlined, (n) => DeathSaves(successes: saves.successes, failures: n)),
    ]);
  }
}

Future<void> showDeathPopup(BuildContext context, String id, {bool instant = false}) =>
    showAtlasPopup<void>(context, (_) => _DeathPopup(characterId: id, instant: instant, page: context));

class _DeathPopup extends ConsumerWidget {
  const _DeathPopup({required this.characterId, required this.instant, required this.page});

  final String characterId;

  /// Morte istantanea per danno enorme (REG019).
  final bool instant;

  /// La schermata sotto, per aprire il tastierino quando questo pop-up si chiude.
  final BuildContext page;

  Future<void> _roll(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n, c = currentCharacter(ref, characterId);
    if (c == null) return;
    final penalty = StateEffects(c.play.state, ref.read(sheetCatalogProvider)).d20;
    final r = await rollDice(context, ref, DiceType.d20, modifier: penalty);
    if (r == null || !context.mounted) return;
    late DeathState state;
    playChange(ref, characterId, l10n.playDeathLabel, (c, v) {
      final x = rollDeathSave(c, v, r.result.naturalRoll, penalty: penalty);
      state = x.state;
      return x.character;
    });
    if (state == DeathState.revived) {
      Navigator.pop(context);
      await showAtlasMessage(page, l10n.playRevived);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n, p = context.atlas, catalog = ref.watch(sheetCatalogProvider);
    final c = ref.watch(characterListProvider).value?.byId(characterId);
    if (c == null) return const SizedBox.shrink();
    final view = sheetState(c, catalog), portrait = ref.watch(characterPortraitProvider(characterId));
    final state = view.saves.state, stable = state == DeathState.stable, over = view.dead || stable || !view.down;
    final endurance = view.uses.where((u) => u.key == _endurance && u.left > 0).firstOrNull;
    return AtlasPopup(
      icon: portrait == null ? Icons.heart_broken_outlined : null,
      title: view.dead ? l10n.playDeadTitle(c.base.name) : l10n.playDownTitle(c.base.name),
      message: instant ? l10n.playInstantDeath : l10n.playDownBody(view.dead ? 'dead' : (stable ? 'stable' : 'down')),
      content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (portrait != null) ...[
          const SizedBox(height: AtlasSpacing.md),
          Center(child: CircleAvatar(radius: 42, backgroundColor: p.error, child: CircleAvatar(radius: 40, backgroundColor: p.surface, foregroundImage: portrait))),
        ],
        const SizedBox(height: AtlasSpacing.md),
        DeathMarks(characterId: characterId, view: view, active: view.down),
        if (!over) ...[
          const SizedBox(height: AtlasSpacing.sm),
          FilledButton.icon(
            key: const Key('death-roll'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget), backgroundColor: p.primary, foregroundColor: p.onPrimary),
            onPressed: () => _roll(context, ref),
            icon: const Icon(Icons.casino_outlined),
            label: Text(l10n.playDeathRoll),
          ),
          if (endurance != null && view.saves.failures == 0 && view.saves.successes == 0) ...[
            const SizedBox(height: AtlasSpacing.sm),
            OutlinedButton(
              key: const Key('death-endurance'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
              onPressed: () {
                playChange(ref, characterId, l10n.playEndurance, (c, v) => setUsesLeft(heal(c, v, 1), endurance.key, endurance.max, endurance.left - 1));
                Navigator.pop(context);
              },
              child: Text(l10n.playEndurance, textAlign: TextAlign.center),
            ),
          ],
        ],
        const SizedBox(height: AtlasSpacing.sm),
        OutlinedButton(
          key: const Key('death-healed'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
          onPressed: () {
            Navigator.pop(context);
            changeHitPoints(page, ref, characterId, AmountKind.heal);
          },
          child: Text(l10n.playHealed),
        ),
      ]),
      actions: [TextButton(key: const Key('death-close'), onPressed: () => Navigator.pop(context), child: Text(l10n.playClose))],
    );
  }
}
