// PERSONAGGI — sezione "Riposi" della scheda (F5.6, 22/12/2026, decisione del proprietario).
// Tre pulsanti: "Riposo breve", "Riposo lungo", "È l'alba". Per ora ricaricano SOLO gli
// oggetti con usi (REG033: il riposo lungo ricarica anche quelli "riposo breve"), e la
// sezione lo dice chiaramente: punti ferita e Dadi Vita arriveranno con la scheda completa
// (REG021–REG022 già scritte). Dal 30/12/2026 i pulsanti sono in fila come nei disegni e la frase
// sta sotto. Con lo stato di gioco acceso (31/12/2026) i due riposi aprono la pagina Riposo
// (state/rest_page.dart), che ridà tutto; "È l'alba" resta per gli oggetti. Dopo: quanti oggetti sono tornati pieni, con "Annulla".
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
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
import '../../providers/game_state_provider.dart';
import 'sheet_edit.dart';
import 'sheet_tile.dart';
import 'overview/checks_section.dart' show sheetButton;

/// Larghezza minima di un pulsante con il testo normale (sotto: uno per riga).
const double _buttonMin = 130;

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
        message: ref.read(gameStateProvider) ? l10n.restDone(count) : '${l10n.restDone(count)}\n\n${l10n.restOnlyItems}',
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
    final play = ref.watch(gameStateProvider);
    Widget button(String id, IconData icon, String label, RechargeEvent event) => sheetButton(context,
        key: Key('rest-$id'),
        text: label,
        icon: Icon(icon),
        onPressed: () => play && event != RechargeEvent.dawn
            ? context.push(AppRoutes.characterRest(character.id, long: event == RechargeEvent.longRest))
            : _rest(context, ref, event));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SheetTileRow(min: _buttonMin, children: [
        button('short', Icons.hourglass_bottom, l10n.restShort, RechargeEvent.shortRest),
        button('long', Icons.bedtime_outlined, l10n.restLong, RechargeEvent.longRest),
      ]),
      const SizedBox(height: AtlasSpacing.sm),
      button('dawn', Icons.wb_twilight, l10n.restDawn, RechargeEvent.dawn),
      const SizedBox(height: AtlasSpacing.sm),
      Text(play ? l10n.playRestDawnNote : l10n.restOnlyItems, key: const Key('rest-only-items'), style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
    ]);
  }
}
