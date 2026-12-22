// Impostazioni → Gioco: modulo che raccoglie scelta del dado, modo di tiro e prova.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/dice/dice_type.dart';
import '../../../../../core/dice/dice_type_provider.dart';
import '../../../../../core/dice/selector/dice_selector_page.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import 'dice_mode_selector.dart';
import 'dice_test_section.dart';
class GameplayModule extends ConsumerWidget {
  const GameplayModule({
    super.key,
  });
  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    final selected =
        ref.watch(
          diceTypeProvider,
        );
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.stretch,
      children: [
        const DiceModeSelector(),
        const SizedBox(height: AtlasSpacing.lg),
        ElevatedButton.icon(
          icon:
              const Icon(
                Icons.casino,
              ),
          label:
              Text(
                context.l10n.diceChooseButton(selected.name),
              ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) {
                  return DiceSelectorPage(
                    initialDice:
                        selected,
                    onSelected:
                        (DiceType die) {
                      ref
                          .read(
                            diceTypeProvider.notifier,
                          )
                          .select(
                            die,
                          );
                    },
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: AtlasSpacing.lg),
        const DiceTestSection(),
      ],
    );
  }
}