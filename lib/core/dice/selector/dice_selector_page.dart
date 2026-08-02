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
  State<DiceSelectorPage> createState() =>
      _DiceSelectorPageState();
}
class _DiceSelectorPageState
    extends State<DiceSelectorPage> {
  late PageController controller;
  bool isDiceAvailable(
    DiceType type,
  ) {
    switch(type) {
      case DiceType.d20:
        return true;
      default:
        return false;
    }
  }
  late int index;
  @override
  void initState() {
    super.initState();
    index = DicePicker.all.indexOf(widget.initialDice);
    controller =
        PageController(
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
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          const Color(0xff08111F),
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
                itemCount: DicePicker.all.length,
                onPageChanged: (value) {
                  setState(() {
                    index = value;
                  });
                },
                itemBuilder: (context, i) {
                  final selected =
                      i == index;
                  return AnimatedScale(
                    scale:
                        selected
                            ? 1.25
                            : .75,
                    duration:
                        const Duration(
                          milliseconds: 250,
                        ),
                    child: Opacity(
                      opacity:
                          selected
                              ? 1
                              : .45,
                      child: Stack(
                        alignment:
                            Alignment.center,
                        children: [
                          DiceVisual(
                            type: DicePicker.all[i],
                          ),
                          if(!isDiceAvailable(
                            DicePicker.all[i],
                          ))
                            Container(
                              width: 150,
                              height: 150,
                              decoration:
                                  BoxDecoration(
                                color:
                                    Colors.black45,
                                borderRadius:
                                    BorderRadius.circular(
                                      28,
                                    ),
                              ),
                              child:
                                  const Icon(
                                Icons.lock_outline,
                                color:
                                    Color(0xffD4AF37),
                                size:
                                    40,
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
              DicePicker.all[index]
                  .name
                  .toUpperCase(),
              style:
                  const TextStyle(
                color:
                    Color(0xffD4AF37),
                fontSize:
                    26,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 30,
            ),
            ElevatedButton(
              onPressed: () {
                if(!isDiceAvailable(
                  DicePicker.all[index],
                )) {
                  return;
                }
                widget.onSelected(
                  DicePicker.all[index],
                );
                Navigator.pop(
                  context,
                );
              },
              child:
                  const Text(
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