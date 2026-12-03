// Sottopagina Impostazioni > Accessibilità (nuova, 03/12/2026):
// - Carattere per la dislessia (Lexend): spostato qui da Aspetto, stesso dato;
// - Daltonismo e Alto contrasto: "in arrivo" fino al loro sotto-passo.
// Le scelte si salvano con le altre di Aspetto (appearance_provider.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../provider/appearance_provider.dart';
import '../widgets/settings_preview_card.dart';
import '../widgets/settings_subpage.dart';

class AccessibilitySettingsPage extends ConsumerWidget {
  const AccessibilitySettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final a = ref.watch(appearanceProvider);
    void save(bool on) =>
        ref.read(appearanceProvider.notifier).update(a.copyWith(dyslexiaFont: on));
    return SettingsSubpage(
      title: l10n.settingsAccessibility,
      subtitle: l10n.settingsAccessibilitySubtitle,
      children: [
        // Anteprima dal vivo (stessa di Aspetto).
        const SettingsPreviewCard(),
        AtlasSettingsCard(
          icon: Icons.font_download_outlined,
          title: l10n.appearanceDyslexiaFont,
          subtitle: l10n.appearanceDyslexiaFontSubtitle,
          onTap: () => save(!a.dyslexiaFont),
          trailing: Switch(
            value: a.dyslexiaFont,
            activeThumbColor: context.atlas.primary,
            onChanged: save,
          ),
        ),
        AtlasSettingsCard(
          icon: Icons.palette_outlined,
          title: l10n.accessibilityColorBlind,
          subtitle: l10n.accessibilityColorBlindSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.contrast,
          title: l10n.accessibilityHighContrast,
          subtitle: l10n.accessibilityHighContrastSubtitle,
          comingSoon: true,
        ),
      ],
    );
  }
}
