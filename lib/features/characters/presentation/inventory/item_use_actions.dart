// PERSONAGGI — i comandi d'USO nel pop-up di una riga (F5.6, 22/12/2026).
// - Cariche (REG033): "Usi rimasti: 7 di 10" e "Usa una carica";
// - Consumabili (REG034): "Usa" toglie un pezzo (all'ultimo la riga sparisce); la Pozione
//   di guarigione mostra "Recuperi 2d4+2 punti ferita" (dato "healing" della voce). Con lo stato
//   di gioco (31/12/2026) i dadi si tirano, come ogni "Tira", e i PF tornano al personaggio;
// - Luci (REG037): Accendi, "Passano 10 minuti", Spegni; il tempo resta salvato nel
//   personaggio; quando si spegne, "Butta via quella consumata".
// Dopo una carica o un consumo, pop-up con "Annulla" (solo quell'azione: character_undo.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../compendium/presentation/browse/light_timer_popup.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../rules/rules.dart';
import '../../../settings/presentation/widgets/gameplay/dice_roll_action.dart';
import '../../domain/character.dart';
import '../../domain/inventory_uses.dart';
import '../../domain/item_effects.dart';
import '../../domain/item_stats.dart';
import '../../providers/character_actions.dart';
import '../../domain/state/sheet_state.dart';
import '../../domain/state/state_actions.dart';
import '../../providers/character_providers.dart';
import '../../providers/game_state_provider.dart';
import '../../providers/sheet_providers.dart';
import '../sheet/sheet_edit.dart';
import 'item_label.dart';

class ItemUseActions extends ConsumerWidget {
  const ItemUseActions({super.key, required this.character, required this.itemId});

  final Character character;
  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final lookup = ref.watch(catalogLookupProvider);
    final item = character.play.items[itemId]!;
    final stats = statsOf(item, lookup);
    if (stats == null || item.personal != null) return const SizedBox.shrink();
    final name = itemLabel(l10n, item, lookup, lang);
    const tall = Size.fromHeight(AtlasLayout.minTouchTarget);
    final text = AtlasText.body.copyWith(color: p.textPrimary);
    String time(int m) => m % 60 == 0 ? l10n.compItemHours(m ~/ 60) : l10n.compItemMinutes(m);
    Widget button(Key key, IconData icon, String label, VoidCallback? onPressed) => Padding(
          padding: const EdgeInsets.only(top: AtlasSpacing.sm),
          child: FilledButton.icon(
            key: key,
            style: FilledButton.styleFrom(minimumSize: tall, backgroundColor: p.primary, foregroundColor: p.onPrimary),
            onPressed: onPressed,
            icon: Icon(icon),
            label: Text(label),
          ),
        );

    final children = <Widget>[];
    final max = stats.maxCharges;
    if (max != null) {
      final left = chargesOf(item, lookup)!;
      children
        ..add(Text(left == 0 ? l10n.itemChargesNone : l10n.itemChargesLeft(left, max), style: text))
        ..add(button(const Key('item-use-charge'), Icons.back_hand_outlined, l10n.compItemUseCharge,
            left == 0 ? null : () => _used(context, ref, (c) => useCharge(c, itemId, lookup), name)));
    }
    final total = stats.lightMinutes;
    if (total != null) {
      final timer = lightTimerOf(character, itemId, lookup);
      if (timer == null) {
        children.add(button(const Key('item-light-on'), Icons.local_fire_department_outlined, l10n.compItemUseLight,
            () => applyCharacterChange(ref, character, (c) => lightOn(c, itemId, lookup))));
      } else {
        children.add(Text(timer.isOut ? l10n.compLightOut : l10n.compLightLeft(time(timer.remainingMinutes)),
            key: const Key('item-light-left'), style: AtlasText.optionTitle.copyWith(color: p.textPrimary)));
        if (timer.needsReminder) children.add(Text(l10n.compLightReminder, style: text));
        if (!timer.isOut) {
          children.add(button(const Key('item-light-pass'), Icons.hourglass_bottom, l10n.compLightPass,
              () => applyCharacterChange(ref, character, (c) => lightAdvance(c, itemId, lightStepMinutes, lookup))));
        } else if (stats.consumable) {
          children.add(button(const Key('item-light-burnt'), Icons.delete_outline, l10n.itemLightBurntOut,
              () => applyCharacterChange(ref, character, (c) {
                    final a = consumeOne(c, itemId);
                    return a.play.items.containsKey(itemId) ? lightOff(a, itemId) : a;
                  })));
        }
        children
          ..add(Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('item-light-off'),
              onPressed: () => applyCharacterChange(ref, character, (c) => lightOff(c, itemId)),
              child: Text(l10n.itemLightOff),
            ),
          ))
          ..add(Text(l10n.itemLightSaved, style: AtlasText.subtitle.copyWith(color: p.textMuted)));
      }
    } else if (stats.consumable) {
      children.add(button(const Key('item-use-consume'), Icons.back_hand_outlined, l10n.compItemUseConsume,
          () => _used(context, ref, (c) => consumeOne(c, itemId), name)));
    }
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AtlasSpacing.sm),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Future<void> _used(BuildContext context, WidgetRef ref, Character Function(Character) use, String name) => useItemNow(context, ref, character, itemId, use, name);
}

/// Applica l'uso e mostra cosa è successo, con "Annulla": dal pop-up della riga e da "Usa" sulla riga.
Future<void> useItemNow(BuildContext context, WidgetRef ref, Character character, String itemId, Character Function(Character) use, String name) async {
  final l10n = context.l10n;
  // Contesto che resta anche se il pop-up della riga si chiude (riga sparita all'ultimo pezzo).
  final root = Navigator.of(context, rootNavigator: true).context;
  final actions = ref.read(characterActionsProvider); // letto ora: dopo il widget può non esserci più
  final play = ref.read(gameStateProvider), row0 = character.play.items[itemId];
  final potion = !play || row0 == null ? null : statsOf(row0, ref.read(catalogLookupProvider))?.healingDice;
  var healed = 0;
  if (potion != null) {
    final d = AttackDamage.of(potion, 0, null);
    final rolled = await rollTotal(context, ref, d.count, d.sides);
    if (rolled == null || !root.mounted) return;
    healed = d.total(rolled);
  }
  final before = ref.read(characterListProvider).value?.byId(character.id) ?? character;
  final after = applyCharacterChange(ref, before, (c) => healed == 0 ? use(c) : heal(use(c), sheetState(c, ref.read(sheetCatalogProvider)), healed));
  if (after == null) return;
  final row = after.play.items[itemId];
  final lookup = ref.read(catalogLookupProvider);
  final max = row == null ? null : statsOf(row, lookup)?.maxCharges;
  final used = before.play.items[itemId];
  final dice = used == null ? null : statsOf(used, lookup)?.healingDice;
  final lines = [
    if (row == null) l10n.itemUsedLast
    else if (max != null && row.quantity == before.play.items[itemId]!.quantity)
      l10n.itemUsedCharge(chargesOf(row, lookup)!, max)
    else
      l10n.itemUsedConsume(row.quantity),
    if (healed > 0) l10n.playPotion(before.base.name, healed) else if (dice != null) l10n.itemHealing(dice),
  ];
  final undo = await showAtlasPopup<bool>(
    root,
    (popupContext) => AtlasPopup(
      icon: Icons.check_circle_outline,
      title: l10n.itemUsedTitle(name),
      message: lines.join('\n\n'),
      actions: [
        TextButton(
            key: const Key('item-undo'), onPressed: () => Navigator.pop(popupContext, true), child: Text(l10n.itemUndo)),
        AtlasPopupButton(text: l10n.commonUnderstood, onPressed: () => Navigator.pop(popupContext, false)),
      ],
    ),
  );
  if (undo != true) return;
  final complete = actions.undo(before, after);
  if (root.mounted) await showAtlasMessage(root, complete ? l10n.itemUndone : l10n.characterUndoPartial);
}
