// PERSONAGGI — sezione "Riposi" della scheda (F5.6, 22/12/2026, decisione del proprietario).
// Tre pulsanti: "Riposo breve", "Riposo lungo", "È l'alba". Per ora ricaricano SOLO gli
// oggetti con usi (REG033: il riposo lungo ricarica anche quelli "riposo breve"), e la
// sezione lo dice chiaramente: punti ferita e Dadi Vita arriveranno con la scheda completa
// (REG021–REG022 già scritte). Dopo: quanti oggetti sono tornati pieni, con "Annulla".
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../rules/rules.dart';
import '../../domain/character.dart';
import '../../domain/inventory_uses.dart';
import '../../domain/item_effects.dart';
import '../../providers/character_actions.dart';
import '../../providers/character_providers.dart';
import 'sheet_edit.dart';
import 'sheet_section.dart';

class RestSection extends ConsumerWidget {
  const RestSection({super.key, required this.character});

  final Character character;

  Future<void> _rest(BuildContext context, WidgetRef ref, RechargeEvent event) async {
    final l10n = context.l10n;
    final lookup = ref.read(catalogLookupProvider);
    final actions = ref.read(characterActionsProvider);
    final before = ref.read(characterListProvider).value?.byId(character.id) ?? character;
    final after = applyCharacterChange(ref, before, (c) => rechargeItems(c, event, lookup));
    if (after == null) return;
    final count = rechargeableCount(before, after);
    if (count == 0) {
      await showAtlasMessage(context, l10n.restDone(0));
      return;
    }
    final undo = await showAtlasPopup<bool>(
      context,
      (popupContext) => AtlasPopup(
        icon: Icons.bedtime_outlined,
        message: '${l10n.restDone(count)}\n\n${l10n.restOnlyItems}',
        actions: [
          TextButton(
              key: const Key('rest-undo'), onPressed: () => Navigator.pop(popupContext, true), child: Text(l10n.itemUndo)),
          AtlasPopupButton(text: l10n.commonUnderstood, onPressed: () => Navigator.pop(popupContext, false)),
        ],
      ),
    );
    if (undo != true) return;
    final complete = actions.undo(before, after);
    if (context.mounted) await showAtlasMessage(context, complete ? l10n.itemUndone : l10n.characterUndoPartial);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    const tall = Size(AtlasLayout.minTouchTarget, AtlasLayout.minTouchTarget);
    Widget button(Key key, IconData icon, String label, RechargeEvent event) => OutlinedButton.icon(
          key: key,
          style: OutlinedButton.styleFrom(minimumSize: tall),
          onPressed: () => _rest(context, ref, event),
          icon: Icon(icon),
          label: Text(label),
        );
    return SheetSection(
      icon: const Icon(Icons.bedtime_outlined),
      title: l10n.restTitle,
      children: [
        Text(l10n.restOnlyItems, key: const Key('rest-only-items'), style: AtlasText.body.copyWith(color: p.textSecondary)),
        const SizedBox(height: AtlasSpacing.sm),
        Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
          button(const Key('rest-short'), Icons.hourglass_bottom, l10n.restShort, RechargeEvent.shortRest),
          button(const Key('rest-long'), Icons.bedtime_outlined, l10n.restLong, RechargeEvent.longRest),
          button(const Key('rest-dawn'), Icons.wb_twilight, l10n.restDawn, RechargeEvent.dawn),
        ]),
      ],
    );
  }
}
