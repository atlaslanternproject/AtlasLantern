// PERSONAGGI — pop-up di una riga dell'inventario (F5.5, 22/12/2026; usi in F5.6).
// Legge il personaggio DAL VIVO (così dopo ogni tocco mostra i valori nuovi e, se la riga
// sparisce da un altro dispositivo, si chiude). Comandi: quantità con − e + (o scritta),
// "Sposta" (Addosso o un contenitore valido, mai dentro sé stesso), "Apri nella
// Biblioteca", "Togli dall'inventario" (Lucien serio; il contenuto di un contenitore
// resta), "Modifica" per gli oggetti personali (F5.5b). Usi (cariche, consumabili con
// Annulla, luci) in item_use_actions.dart (F5.6); indossare e impugnare in item_wear_action.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../compendium/presentation/browse/entry_viewer.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/inputs/atlas_number_popup.dart';
import '../../../../core/widgets/inputs/atlas_number_stepper.dart';
import '../../domain/character.dart';
import '../../domain/character_limits.dart';
import '../../domain/inventory_actions.dart';
import '../../domain/inventory_tree.dart';
import '../../providers/character_providers.dart';
import '../sheet/sheet_edit.dart';
import 'item_label.dart';
import 'item_move_popup.dart';
import 'item_use_actions.dart';
import 'item_wear_action.dart';
import 'personal_item_popup.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';

Future<void> showItemActions(BuildContext context, WidgetRef ref, Character character, String itemId,
        {required bool editable}) =>
    showAtlasPopup<void>(
        context, (_) => _ItemActions(characterId: character.id, itemId: itemId, editable: editable));

class _ItemActions extends ConsumerWidget {
  const _ItemActions({required this.characterId, required this.itemId, required this.editable});

  final String characterId;
  final String itemId;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final lookup = ref.watch(catalogLookupProvider);
    final c = ref.watch(characterListProvider).value?.byId(characterId);
    final item = c?.play.items[itemId];
    if (c == null || item == null) {
      // La riga non c'è più (tolta qui, consumata o da un altro dispositivo): si chiude
      // QUESTO pop-up (non quello in cima, es. "Hai usato…" con Annulla).
      final route = ModalRoute.of(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route != null && route.isActive) route.navigator?.removeRoute(route);
      });
      return const SizedBox.shrink();
    }
    final name = itemLabel(l10n, item, lookup, lang);
    final box = c.play.items[item.containerId];
    final where = box == null ? l10n.inventoryOnPerson : l10n.inventoryInside(itemLabel(l10n, box, lookup, lang));
    final original = lookup(item.ref);
    void change(Character Function(Character) fn) => applyCharacterChange(ref, c, fn);

    Future<void> remove() async {
      final ok = await showAtlasConfirm(context,
          title: l10n.inventoryRemoveTitle(name),
          message: l10n.inventoryRemoveBody,
          confirmText: l10n.inventoryRemove,
          destructive: true);
      if (ok) change((c) => removeItem(c, itemId));
    }

    final canMove = editable && (item.containerId != null || moveTargets(c, itemId, lookup).isNotEmpty);
    const wide = Size.fromHeight(AtlasLayout.minTouchTarget);
    return AtlasPopup(
      title: name,
      message: where,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AtlasSpacing.sm),
          Center(
            child: AtlasNumberStepper(
              key: const Key('item-quantity'),
              value: item.quantity,
              min: 1,
              max: maxItemQuantity,
              enabled: editable,
              decreaseLabel: l10n.inventoryLess,
              increaseLabel: l10n.inventoryMore,
              valueLabel: '${l10n.inventoryAddQuantity} ${item.quantity}',
              onChanged: (v) => change((c) => setQuantity(c, itemId, v)),
              onTapValue: () async {
                final n = await showAtlasNumberInput(context,
                    title: l10n.inventoryHowMany, initial: item.quantity, min: 1, max: maxItemQuantity);
                if (n != null) change((c) => setQuantity(c, itemId, n));
              },
            ),
          ),
          if (editable) ItemWearAction(character: c, itemId: itemId),
          if (editable) ItemUseActions(character: c, itemId: itemId), // F5.6
          if (canMove) ...[
            const SizedBox(height: AtlasSpacing.sm),
            OutlinedButton.icon(
              key: const Key('item-move'),
              style: OutlinedButton.styleFrom(minimumSize: wide),
              onPressed: () => showItemMove(context, ref, c, itemId),
              icon: const AtlasIcon(AtlasIcons.setMove),
              label: Text(l10n.inventoryMove),
            ),
          ],
          if (editable && item.personal != null) ...[
            const SizedBox(height: AtlasSpacing.sm),
            OutlinedButton.icon(
              key: const Key('item-edit-personal'),
              style: OutlinedButton.styleFrom(minimumSize: wide),
              onPressed: () => showPersonalItemForm(context, c, itemId: itemId),
              icon: const AtlasIcon(AtlasIcons.setEdit),
              label: Text(l10n.personalItemEdit),
            ),
          ],
          if (original != null && item.personal == null) ...[
            const SizedBox(height: AtlasSpacing.sm),
            OutlinedButton.icon(
              key: const Key('item-open'),
              style: OutlinedButton.styleFrom(minimumSize: wide),
              onPressed: () => openEntryViewer(context, [original], 0),
              icon: const AtlasIcon(AtlasIcons.navCompendium),
              label: Text(l10n.inventoryOpenLibrary),
            ),
          ],
        ],
      ),
      actions: [
        if (editable)
          TextButton(key: const Key('item-remove'), onPressed: remove, child: Text(l10n.inventoryRemove)),
        AtlasPopupButton(text: l10n.compClose, onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}
