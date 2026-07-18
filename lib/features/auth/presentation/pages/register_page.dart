import 'package:flutter/material.dart';

import '../../../../core/widgets/layout/atlas_background.dart';
import '../../../../core/widgets/layout/atlas_hero.dart';
import '../widgets/register_card.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: AtlasBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                AtlasHero(),

                SizedBox(height: 12),

                RegisterCard(),

                SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}