import 'package:flutter/material.dart';
import 'dice_mode_selector.dart';
import 'dice_test_section.dart';
class GameplayModule extends StatelessWidget {
  const GameplayModule({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        DiceModeSelector(),
        SizedBox(
          height: 20,
        ),
        DiceTestSection(),
      ],
    );
  }
}