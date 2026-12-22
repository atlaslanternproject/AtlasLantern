// PERSONAGGI — pop-up "Dove lo sposti?" (F5.5, 22/12/2026): Addosso o uno dei contenitori
// in cui la riga può stare (inventory_tree.dart, moveTargets: mai dentro sé stessa o un suo
// contenuto). Un tocco sposta e chiude. Se il contenitore diventa troppo pieno: solo avviso.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../domain/character.dart';
import '../../domain/inventory_actions.dart';
import '../../domain/inventory_tree.dart';
import '../../providers/character_providers.dart';
import '../sheet/sheet_edit.dart';
import 'item_label.dart';

Future<void> showItemMove(BuildContext context, WidgetRef ref, Character c, String itemId) async {
  final l10n = context.l10n;
  final lang = Localizations.localeOf(context).languageCode;
  final lookup = ref.read(catalogLookupProvider);
  final current = c.play.items[itemId]?.containerId;
  final targets = moveTargets(c, itemId, lookup);
  final picked = await showAtlasPopup<(String?,)>(
    context,
    (popupContext) => AtlasPopup(
      title: l10n.inventoryMoveTitle,
      content: Padding(
        padding: const EdgeInsets.only(top: AtlasSpacing.md),
        child: Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
          ChoiceChip(
            key: const Key('move-person'),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            label: Text(l10n.inventoryOnPerson),
            selected: current == null,
            onSelected: (_) => Navigator.pop(popupContext, (null,)),
          ),
          for (final id in targets)
            ChoiceChip(
              key: Key('move-$id'),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              label: Text(itemLabel(l10n, c.play.items[id]!, lookup, lang)),
              selected: current == id,
              onSelected: (_) => Navigator.pop(popupContext, (id,)),
            ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(popupContext), child: Text(l10n.commonCancel)),
      ],
    ),
  );
  if (picked == null || picked.$1 == current) return;
  applyCharacterChange(ref, c, (c) => moveItem(c, itemId, picked.$1, lookup));
}
