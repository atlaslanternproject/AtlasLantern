import 'package:flutter/material.dart';

import '../../../../core/widgets/layout/atlas_background.dart';
import '../../../../core/widgets/layout/atlas_hero.dart';
import '../widgets/login_card.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({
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
                LoginCard(),
                SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}