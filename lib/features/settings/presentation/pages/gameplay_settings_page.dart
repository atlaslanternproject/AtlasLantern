import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/gameplay/gameplay_module.dart';
import '../../../../core/widgets/layout/atlas_background.dart';
import '../../../../core/widgets/navigation/atlas_settings_header.dart';
class GameplaySettingsPage extends StatelessWidget {
  const GameplaySettingsPage({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AtlasBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AtlasSettingsHeader(
                title: 'Gameplay',
                subtitle:
                    'Modalità e preferenze di gioco',
                onBack: () {
                  context.pop();
                },
              ),
              const SizedBox(
                height: 24,
              ),
              const GameplayModule(),
            ],
          ),
        ),
      ),
    );
  }
}