import '../widgets/about/about_module.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/layout/atlas_background.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_tile.dart';
import '../widgets/account/logout_button.dart';
class SettingsPage extends StatelessWidget {
  const SettingsPage({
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
                  children: [
                    SettingsTitle(
                      icon: Icons.casino,
                      title: 'Lancio dadi',
                      subtitle: 'Automatico',
                    ),
                    SettingsTitle(
                      icon: Icons.straighten,
                      title: 'Sistema misura',
                      subtitle: 'Metri',
                    ),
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