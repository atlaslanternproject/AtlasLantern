// Pop-up "dado fisico": il giocatore scrive il numero uscito sul suo dado
// (da 1 al numero di facce, dice_type.dart). Restituisce il numero, o null se annulla.
// 28/12/2026: con [count] > 1 (es. 8d6 della carta di un incantesimo) si scrive il TOTALE dei
// dadi, da [count] a [count] × facce.
// Cornice: pop-up comune (atlas_popup.dart). Testi nei file di traduzione.
import 'package:flutter/material.dart';
import '../../../../../core/dice/dice_type.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';

Future<int?> showManualRollPopup(BuildContext context, DiceType dice, {int count = 1}) {
  final min = count;
  final max = count * dice.sides;
  final name = count == 1 ? dice.name : '$count${dice.name}';
  final controller = TextEditingController();
  String? error;
  return showAtlasPopup<int>(
    context,
    (context) => StatefulBuilder(
      builder: (context, setPopupState) {
        final l10n = context.l10n;
        return AtlasPopup(
          title: count == 1 ? l10n.diceTestEnterRoll(name) : l10n.diceTestEnterTotal(name),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: TextStyle(color: context.atlas.textPrimary),
            decoration: InputDecoration(
              hintText: count == 1 ? l10n.diceTestRange(max) : l10n.diceTestRangeTotal(min, max),
              errorText: error,
            ),
            onChanged: (_) {
              if (error != null) setPopupState(() => error = null);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.commonCancel),
            ),
            AtlasPopupButton(
              text: l10n.commonConfirm,
              onPressed: () {
                final value = int.tryParse(controller.text);
                if (value == null || value < min || value > max) {
                  setPopupState(() => error = count == 1 ? l10n.diceTestOutOfRange(name, max) : l10n.diceTestOutOfRangeTotal(name, min, max));
                  return;
                }
                Navigator.pop(context, value);
              },
            ),
          ],
        );
      },
    ),
  );
}
