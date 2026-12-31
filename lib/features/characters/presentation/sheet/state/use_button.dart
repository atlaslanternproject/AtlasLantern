// SCHEDA, STATO DI GIOCO — "Usa" di un privilegio (disegno "scheda-privilegi", 31/12/2026). Accanto c'è
// quanti ne restano: il tocco li corregge a mano. "Usa" chiede quanti punti spendere dove sono
// tanti (Imposizione delle mani, Punti stregoneria, Punti focus), fa scegliere gli slot da ridare
// (Recupero arcano) e tira il dado di Secondo fiato. Regole: domain/state/state_powers.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/dice/dice_type.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../settings/presentation/widgets/gameplay/dice_roll_action.dart';
import '../../../domain/state/sheet_state.dart';
import '../../../domain/state/sheet_uses.dart';
import '../../../domain/state/state_actions.dart';
import '../../../domain/state/state_powers.dart';
import '../../../providers/sheet_providers.dart';
import 'count_popup.dart';
import 'play_change.dart';
import 'recovery_popup.dart';
import 'use_names.dart';

/// Riserve di punti: "Usa" chiede quanti.
const Set<String> _pools = {'layOnHands', 'fontOfMagic', 'monksFocus'};

Future<void> spendFeature(BuildContext context, WidgetRef ref, String id, SheetUse u) async {
  final c = currentCharacter(ref, id);
  if (c == null) return;
  final l10n = context.l10n, catalog = ref.read(sheetCatalogProvider), name = useName(context, catalog, u);
  var amount = 1, healing = 0;
  var slots = const <String, int>{};
  if (_pools.contains(u.key)) {
    final n = await showCountPopup(context, title: name, value: 1, min: 1, max: u.left, message: l10n.playPoolAsk, confirm: l10n.compItemUseConsume);
    if (n == null) return;
    amount = n;
  } else if (slotBudget(c, catalog, u) case final budget?) {
    final picked = await showRecoveryPopup(context, title: name, budget: budget, groups: recoverable(sheetState(c, catalog)));
    if (picked == null) return;
    slots = picked;
  } else if (useHealing(c, catalog, u) case final h?) {
    final r = await rollDice(context, ref, DiceType.values.firstWhere((d) => d.sides == h.sides), modifier: h.bonus);
    if (r == null) return;
    healing = r.result.total;
  }
  playChange(ref, id, healing > 0 ? l10n.playUseHealed(name, healing) : name, (c, v) => spendUse(c, catalog, v, u, amount: amount, slots: slots, healing: healing));
}

class UseControls extends ConsumerWidget {
  const UseControls({super.key, required this.characterId, required this.use, required this.editable});

  final String characterId;
  final SheetUse use;
  final bool editable;

  Future<void> _fix(BuildContext context, WidgetRef ref) async {
    final name = useName(context, ref.read(sheetCatalogProvider), use);
    final n = await showCountPopup(context, title: name, value: use.left, max: use.max, message: context.l10n.playUsesAsk);
    if (n != null && n != use.left) playChange(ref, characterId, name, (c, _) => setUsesLeft(c, use.key, use.max, n));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n, p = context.atlas, name = useName(context, ref.watch(sheetCatalogProvider), use);
    const size = Size(AtlasLayout.minTouchTarget, AtlasLayout.minTouchTarget);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Semantics(
        label: '$name: ${l10n.playLeftOf(use.left, use.max)}',
        excludeSemantics: true,
        button: editable,
        child: TextButton(
          key: Key('use-count-${use.key}'),
          style: TextButton.styleFrom(minimumSize: size, foregroundColor: p.textPrimary),
          onPressed: editable ? () => _fix(context, ref) : null,
          child: Text('${use.left}/${use.max}'),
        ),
      ),
      if (editable)
        FilledButton(
          key: Key('use-${use.key}'),
          style: FilledButton.styleFrom(minimumSize: size, backgroundColor: p.gold, foregroundColor: p.readableOn(p.gold)),
          onPressed: use.left == 0 ? null : () => spendFeature(context, ref, characterId, use),
          child: Text(l10n.compItemUseConsume, semanticsLabel: '${l10n.compItemUseConsume}: $name'),
        ),
    ]);
  }
}
