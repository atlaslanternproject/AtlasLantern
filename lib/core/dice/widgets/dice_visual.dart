import 'package:flutter/material.dart';
import '../dice_type.dart';
class DiceVisual extends StatelessWidget {
  const DiceVisual({
    super.key,
    required this.type,
  });
  final DiceType type;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        color:
            const Color(0xff162235),
        borderRadius:
            BorderRadius.circular(28),
        border:
            Border.all(
              color:
                  const Color(0xffD4AF37),
              width:
                  3,
            ),
        boxShadow: const [
          BoxShadow(
            color:
                Colors.black54,
            blurRadius:
                20,
            spreadRadius:
                5,
          ),
        ],
      ),
      child: Center(
        child: Text(
          type.name.toUpperCase(),
          style:
              const TextStyle(
            color:
                Colors.white,
            fontSize:
                30,
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),
    );
  }
}