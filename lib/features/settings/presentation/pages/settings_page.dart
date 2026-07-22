import 'package:atlaslantern_flutter/features/settings/presentation/widgets/gameplay/dice_mode_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/about/about_module.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/layout/atlas_background.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_tile.dart';
import '../widgets/account/logout_button.dart';
import '../../../../core/dice/dice_mode.dart';
import '../../provider/settings_provider.dart';
String diceModeLabel(DiceMode mode) {
  switch (mode) {
    case DiceMode.automatic:
      return 'Automatico';

    case DiceMode.manual:
      return 'Manuale';
  }
}
class SettingsPage extends ConsumerWidget {
  const SettingsPage({
    super.key,
  });
  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
    ) {
    ref.watch(
      settingsLoaderProvider,
    );
    return Scaffold(
      body: AtlasBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Impostazioni',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              SettingsSection(
                title: 'Aspetto',
                icon: Icons.palette_outlined,
                child: Column(
                  children: [
                    SettingsTitle(
                      icon: Icons.dark_mode_outlined,
                      title: 'Tema',
                      subtitle: 'Tema scuro',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SettingsSection(
                title: 'Gameplay',
                icon: Icons.casino_outlined,
                child: Column(
                  children:[
                    const DiceModeSelector(),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SettingsSection(
                title: 'Account',
                icon: Icons.person_outline,
                child: Column(
                  children: [
                    const LogoutButton(),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const AboutModule()
            ],
          ),
        ),
      ),
    );
  }
}