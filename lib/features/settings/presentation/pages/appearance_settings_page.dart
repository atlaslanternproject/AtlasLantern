// Sottopagina Impostazioni > Aspetto: Tema, Dimensione del testo, Carattere per
// la dislessia (Lexend), Riduci animazioni.
// Oggi "in arrivo": Dimensione del testo e Lexend nel sotto-passo 4, Tema nel 5.
// Riduci animazioni resta "in arrivo" (decisione del 01/12/2026).
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../widgets/settings_subpage.dart';

class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSubpage(
      title: l10n.settingsAppearance,
      subtitle: l10n.settingsAppearanceSubtitle,
      children: [
        AtlasSettingsCard(
          icon: Icons.dark_mode_outlined,
          title: l10n.appearanceTheme,
          subtitle: l10n.appearanceThemeSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.format_size,
          title: l10n.appearanceTextSize,
          subtitle: l10n.appearanceTextSizeSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.font_download_outlined,
          title: l10n.appearanceDyslexiaFont,
          subtitle: l10n.appearanceDyslexiaFontSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.motion_photos_off_outlined,
          title: l10n.appearanceReduceMotion,
          subtitle: l10n.appearanceReduceMotionSubtitle,
          comingSoon: true,
        ),
      ],
    );
  }
}
