// Finestra per scegliere il dado.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import 'package:flutter/material.dart';
import '../dice_type.dart';
class DiceSelectorDialog extends StatelessWidget {
  const DiceSelectorDialog({
    super.key,
    required this.onSelected,
  });
  final Function(DiceType) onSelected;
  @override
  Widget build(BuildContext context) {
    final dice = [
      DiceType.d4,
      DiceType.d6,
      DiceType.d8,
      DiceType.d10,
      DiceType.d12,
      DiceType.d20,
      DiceType.d100,
    ];
    return Dialog(
      backgroundColor: const Color(0xff14233C),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Scegli il dado",
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 24,
            ),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: dice.map(
                (die) {
                  final available =
                      die == DiceType.d20;
                  return GestureDetector(
                    onTap: available
                        ? () {
                            onSelected(die);
                            Navigator.pop(context);
                          }
                        : null,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: available
                            ? const Color(0xffDDE8F4)
                            : Colors.white12,
                        borderRadius:
                            BorderRadius.circular(18),
                        border: Border.all(
                          color: available
                              ? const Color(0xffD4AF37)
                              : Colors.white24,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          available
                              ? die.name.toUpperCase()
                              : "Soon",
                          style: TextStyle(
                            color: available
                                ? const Color(0xffD4AF37)
                                : Colors.white38,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ).toList(),
            ),
          ],
        ),
      ),
    );
  }
}