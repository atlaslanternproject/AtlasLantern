import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/dice/dice_provider.dart';
import '../../../../../core/dice/dice_type.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../provider/settings_provider.dart';
import '../../../../../core/dice/dice_mode.dart';
import '../../../../../core/dice/dice_type_provider.dart';
class DiceTestSection extends ConsumerStatefulWidget {
  const DiceTestSection({
    super.key,
  });
  @override
  ConsumerState<DiceTestSection> createState() =>
      _DiceTestSectionState();
}
class _DiceTestSectionState
    extends ConsumerState<DiceTestSection> {
  int? result;
  DiceMode get selectedMode =>
      ref.watch(settingsControllerProvider);
  DiceType get selectedDice =>
      ref.watch(diceTypeProvider);
  void _rollDice() {
    if (selectedMode == DiceMode.automatic) {
      final roll =
          ref
              .read(diceServiceProvider)
              .roll(
                selectedDice,
              );
      setState(() {
        result = roll.total;
      });
    } else {
      _manualRoll();
    }
  }
  void _manualRoll() {
    final controller =
        TextEditingController();
    String? error;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (
            context,
            dialogSetState,
          ) {
            final maxValue =
                switch(selectedDice) {
                  DiceType.d3 => 3,
                  DiceType.d4 => 4,
                  DiceType.d6 => 6,
                  DiceType.d8 => 8,
                  DiceType.d10 => 10,
                  DiceType.d12 => 12,
                  DiceType.d20 => 20,
                  DiceType.d100 => 100,
                };
            return AlertDialog(
              backgroundColor:
                  context.atlas.diceDialog,
              shape:
                  RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
              title:
                  Text(
                    context.l10n.diceTestEnterRoll(selectedDice.name),
                    style:
                        TextStyle(
                      color:
                          context.atlas.textPrimary,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
              content:
                  TextField(
                    controller:
                        controller,
                    keyboardType:
                        TextInputType.number,
                    style:
                        TextStyle(
                      color:
                          context.atlas.textPrimary,
                    ),
                    decoration:
                        InputDecoration(
                      hintText:
                          context.l10n.diceTestRange(maxValue),
                      errorText:
                          error,
                    ),
                    onChanged: (_) {
                      if(error != null) {
                        dialogSetState(() {
                          error = null;
                        });
                      }
                    },
                  ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child:
                      Text(
                    context.l10n.commonCancel,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final value =
                        int.tryParse(
                          controller.text,
                        );
                    if(value == null ||
                       value < 1 ||
                       value > maxValue) {
                      dialogSetState(() {
                        error =
                            context.l10n.diceTestOutOfRange(selectedDice.name, maxValue);
                      });
                      return;
                    }
                    setState(() {
                      result =
                          value;
                    });
                    Navigator.pop(context);
                  },
                  child:
                      Text(
                    context.l10n.commonConfirm,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          icon:
              const Icon(
                Icons.casino,
              ),
          label:
              Text(
                context.l10n.diceTestRoll(selectedDice.name),
              ),
          onPressed:
              _rollDice,
        ),
        if(result != null) ...[
          const SizedBox(
            height:
                20,
          ),
          Container(
            padding:
                const EdgeInsets.all(20),
            decoration:
                BoxDecoration(
              color:
                  context.atlas.primary
                      .withValues(
                        alpha:
                            .2,
                      ),
              borderRadius:
                  BorderRadius.circular(
                    16,
                  ),
              border:
                  Border.all(
                    color:
                        context.atlas.primary,
                  ),
            ),
            child:
                Column(
                  children: [
                    Text(
                      context.l10n.diceTestNaturalResult,
                      style:
                          TextStyle(
                        color:
                            context.atlas.textSecondary,
                      ),
                    ),
                    const SizedBox(
                      height:
                          8,
                    ),
                    Text(
                      "$result",
                      style:
                          TextStyle(
                        color:
                            context.atlas.textPrimary,
                        fontSize:
                            42,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ],
                ),
          ),
        ],
      ],
    );
  }
}