// Sottopagina Impostazioni > Accessibilità (03/12/2026):
// - Carattere per la dislessia (Lexend): spostato qui da Aspetto, stesso dato;
// - Daltonismo: tavolozza nessuna / protanopia / deuteranopia / tritanopia /
//   acromatopsia (colori in core/theme/atlas_palette_adapt.dart); i simboli
//   accanto ai colori con un significato restano sempre;
// - Alto contrasto: testi secondari e bordi più marcati (vale anche se è acceso
//   sul dispositivo: app.dart).
// Le scelte si salvano con le altre di Aspetto (appearance_provider.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_palette_adapt.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../domain/appearance_settings.dart';
import '../../provider/appearance_provider.dart';
import '../widgets/settings_option_tile.dart';
import '../widgets/settings_preview_card.dart';
import '../widgets/settings_subpage.dart';

class AccessibilitySettingsPage extends ConsumerStatefulWidget {
  const AccessibilitySettingsPage({super.key});

  @override
  ConsumerState<AccessibilitySettingsPage> createState() =>
      _AccessibilitySettingsPageState();
}

class _AccessibilitySettingsPageState
    extends ConsumerState<AccessibilitySettingsPage> {
  bool _visionOpen = false;

  void _save(AppearanceSettings value) =>
      ref.read(appearanceProvider.notifier).update(value);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = ref.watch(appearanceProvider);
    String visionName(String mode) => switch (mode) {
          colorVisionProtanopia => l10n.accessibilityVisionProtanopia,
          colorVisionDeuteranopia => l10n.accessibilityVisionDeuteranopia,
          colorVisionTritanopia => l10n.accessibilityVisionTritanopia,
          colorVisionAchromatopsia => l10n.accessibilityVisionAchromatopsia,
          _ => l10n.accessibilityVisionNone,
        };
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
          onTap: () => _save(a.copyWith(dyslexiaFont: !a.dyslexiaFont)),
          trailing: Switch(
            value: a.dyslexiaFont,
            activeThumbColor: context.atlas.primary,
            onChanged: (on) => _save(a.copyWith(dyslexiaFont: on)),
          ),
        ),
        AtlasSettingsCard(
          icon: Icons.palette_outlined,
          title: l10n.accessibilityColorBlind,
          subtitle: visionName(a.colorVision),
          expanded: _visionOpen,
          onTap: () => setState(() => _visionOpen = !_visionOpen),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
              child: Text(l10n.accessibilityColorBlindSubtitle,
                  style: TextStyle(color: context.atlas.textMuted)),
            ),
            for (final mode in colorVisionModes)
              Padding(
                padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
                child: SettingsOptionTile(
                  title: visionName(mode),
                  selected: mode == a.colorVision,
                  onTap: () => _save(a.copyWith(colorVision: mode)),
                ),
              ),
          ],
        ),
        AtlasSettingsCard(
          icon: Icons.contrast,
          title: l10n.accessibilityHighContrast,
          subtitle: l10n.accessibilityHighContrastSubtitle,
          onTap: () => _save(a.copyWith(highContrast: !a.highContrast)),
          trailing: Switch(
            value: a.highContrast,
            activeThumbColor: context.atlas.primary,
            onChanged: (on) => _save(a.copyWith(highContrast: on)),
          ),
        ),
      ],
    );
  }
}
