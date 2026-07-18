import 'package:flutter/material.dart';

class AtlasHero extends StatelessWidget {
  const AtlasHero({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SizedBox(height: 32),

        SizedBox(
          height: 180,
        ),

        SizedBox(height: 20),
      ],
    );
  }
}