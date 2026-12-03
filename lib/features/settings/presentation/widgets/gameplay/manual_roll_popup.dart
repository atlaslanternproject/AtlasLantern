// Pop-up "dado fisico": il giocatore scrive il numero uscito sul suo dado
// (da 1 al numero di facce, dice_type.dart). Restituisce il numero, o null se annulla.
// Cornice: pop-up comune (atlas_popup.dart). Testi nei file di traduzione.
import 'package:flutter/material.dart';
import '../../../../../core/dice/dice_type.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';

Future<int?> showManualRollPopup(BuildContext context, DiceType dice) {
  final controller = TextEditingController();
  String? error;
  return showAtlasPopup<int>(
    context,
    (context) => StatefulBuilder(
      builder: (context, setPopupState) {
        final l10n = context.l10n;
        return AtlasPopup(
          title: l10n.diceTestEnterRoll(dice.name),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: TextStyle(color: context.atlas.textPrimary),
            decoration: InputDecoration(
              hintText: l10n.diceTestRange(dice.sides),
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
                if (value == null || value < 1 || value > dice.sides) {
                  setPopupState(() => error = l10n.diceTestOutOfRange(dice.name, dice.sides));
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
