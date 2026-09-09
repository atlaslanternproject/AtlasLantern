import 'package:flutter/material.dart';
import '../dice_type.dart';
import '../widgets/dice_visual.dart';
import '../dice_picker.dart';
class DiceSelectorPage extends StatefulWidget {
  const DiceSelectorPage({
    super.key,
    required this.initialDice,
    required this.onSelected,
  });
  final DiceType initialDice;
  final Function(DiceType) onSelected;
  @override
  State<DiceSelectorPage> createState() => _DiceSelectorPageState();
}
class _DiceSelectorPageState extends State<DiceSelectorPage> {
  late PageController controller;
  static const int _loopCount = 10000;
  late int index;
  bool isDiceAvailable(DiceType type) {
    switch (type) {
      case DiceType.d4:
      case DiceType.d6:
      case DiceType.d8:
      case DiceType.d10:
      case DiceType.d12:
      case DiceType.d20:
        return true;
      case DiceType.d3:
      case DiceType.d100:
        return false;
    }
  }
  DiceType getDiceAt(int page) {
    return DicePicker.all[page % DicePicker.all.length];
  }
  @override
  void initState() {
    super.initState();
    final initialDiceIndex =
        DicePicker.all.indexOf(widget.initialDice);
    index = _loopCount ~/ 2 + initialDiceIndex;
    controller = PageController(
      initialPage: index,
      viewportFraction: .55,
    );
  }
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final currentDice = getDiceAt(index);
    return Scaffold(
      backgroundColor: const Color(0xff08111F),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(
              height: 30,
            ),
            const Text(
              "Scegli il dado",
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 50,
            ),
            Expanded(
              child: PageView.builder(
                controller: controller,
                itemCount: _loopCount,
                onPageChanged: (value) {
                  setState(() {
                    index = value;
                  });
                },
                itemBuilder: (context, i) {
                  final dice = getDiceAt(i);
                  final selected = i == index;
                  return AnimatedScale(
                    scale: selected ? 1.25 : .75,
                    duration: const Duration(
                      milliseconds: 250,
                    ),
                    child: Opacity(
                      opacity: selected ? 1 : .45,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          DiceVisual(
                            type: dice,
                            selected: selected,
                          ),
                          if (!isDiceAvailable(dice))
                            Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                color: Colors.black45,
                                borderRadius:
                                    BorderRadius.circular(28),
                              ),
                              child: const Icon(
                                Icons.lock_outline,
                                color: Color(0xffD4AF37),
                                size: 40,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Text(
              currentDice.name.toUpperCase(),
              style: const TextStyle(
                color: Color(0xffD4AF37),
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 30,
            ),
            ElevatedButton(
              onPressed: () {
                if (!isDiceAvailable(currentDice)) {
                  return;
                }
                widget.onSelected(currentDice);
                Navigator.pop(context);
              },
              child: const Text(
                "Conferma",
              ),
            ),
            const SizedBox(
              height: 40,
            ),
          ],
        ),
      ),
    );
  }
}