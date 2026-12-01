import 'package:atlaslantern_flutter/features/settings/presentation/widgets/about/about_module.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/layout/atlas_background.dart';
import '../../provider/settings_provider.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_tile.dart';
import '../widgets/account/logout_button.dart';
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
              const SizedBox(
                height: 24,
              ),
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
              const SizedBox(
                height: 20,
              ),
              // Lingua (sotto-passo 1). Il menu a card arriva nel sotto-passo 2.
              SettingsSection(
                title: context.l10n.settingsLanguage,
                icon: Icons.language,
                child: SettingsTitle(
                  icon: Icons.translate,
                  title: context.l10n.settingsLanguage,
                  subtitle: context.l10n.settingsLanguageSubtitle,
                  onTap: () => context.push(AppRoutes.languageSettings),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              SettingsSection(
                title: 'Gameplay',
                icon: Icons.casino_outlined,
                child: Column(
                  children: [
                    SettingsTitle(
                      icon: Icons.casino_outlined,
                      title: 'Lancio dei dadi',
                      subtitle: 'Modalità e preferenze di lancio',
                      onTap: () {
                        context.push(
                          '/settings/gameplay',
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              SettingsSection(
                title: 'Account',
                icon: Icons.person_outline,
                child: Column(
                  children: [
                    const LogoutButton(),
                  ],
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              const AboutModule(),
            ],
          ),
        ),
      ),
    );
  }
}