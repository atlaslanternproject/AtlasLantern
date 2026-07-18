import 'package:flutter/material.dart';

class AtlasHero extends StatelessWidget {
  const AtlasHero({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return Column(

      children: [

        const SizedBox(height: 32),

        Image.asset(
          "assets/logo/atlas_logo.png",
          width: 180,
          fit: BoxFit.contain,
        ),

        const SizedBox(height: 28),

        Image.asset(
          "assets/hero/lantern.png",
          height: 220,
          fit: BoxFit.contain,
        ),

        const SizedBox(height: 20),

      ],

    );

  }
}