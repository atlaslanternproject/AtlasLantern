// Base comune di tutte le sottopagine delle impostazioni (come in AmaterasuTrip):
// sfondo Atlas, intestazione con freccia indietro, elenco delle voci con la
// stessa distanza. Ogni sottopagina passa solo titolo, sottotitolo e voci.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/layout/atlas_background.dart';
import '../../../../core/widgets/navigation/atlas_settings_header.dart';

class SettingsSubpage extends StatelessWidget {
  const SettingsSubpage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AtlasBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AtlasSpacing.md),
            children: [
              AtlasSettingsHeader(
                title: title,
                subtitle: subtitle,
                onBack: () => context.pop(),
              ),
              // Stessa distanza tra tutte le voci (come le card di Amaterasu).
              for (final child in children) ...[
                child,
                const SizedBox(height: AtlasSpacing.sm),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
