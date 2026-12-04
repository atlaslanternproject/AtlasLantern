// Sottopagina Impostazioni > Accessibilità (03/12/2026; Alto contrasto approvato):
// - Carattere per la dislessia (Lexend), stesso dato di Aspetto;
// - Daltonismo: tavolozza nessuna / protanopia / deuteranopia / tritanopia /
//   acromatopsia (core/theme/atlas_palette_adapt.dart); i simboli restano sempre;
// - Alto contrasto: testi secondari e bordi più marcati.
// 04/12/2026: anteprima con Conferma/Annulla (appearance_draft.dart, stesso modulo di
// Aspetto) + prova del daltonismo con i simboli (color_vision_samples.dart).
// Le immagini caricate da fuori (mappe, ritratti) NON vengono modificate: la
// tavolozza cambia solo i colori del tema.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_palette_adapt.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../widgets/appearance_draft.dart';
import '../widgets/color_vision_samples.dart';
import '../widgets/settings_option_tile.dart';
import '../widgets/settings_subpage.dart';

class AccessibilitySettingsPage extends ConsumerStatefulWidget {
  const AccessibilitySettingsPage({super.key});

  @override
  ConsumerState<AccessibilitySettingsPage> createState() => _AccessibilitySettingsPageState();
}

class _AccessibilitySettingsPageState extends ConsumerState<AccessibilitySettingsPage>
    with AppearanceDraftMixin {
  bool _visionOpen = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = draft;
    String visionName(String mode) => switch (mode) {
          colorVisionProtanopia => l10n.accessibilityVisionProtanopia,
          colorVisionDeuteranopia => l10n.accessibilityVisionDeuteranopia,
          colorVisionTritanopia => l10n.accessibilityVisionTritanopia,
          colorVisionAchromatopsia => l10n.accessibilityVisionAchromatopsia,
          _ => l10n.accessibilityVisionNone,
        };
    final muted = TextStyle(color: context.atlas.textMuted);
    return SettingsSubpage(
      title: l10n.settingsAccessibility,
      subtitle: l10n.settingsAccessibilitySubtitle,
      children: [
        AppearanceDraftPreview(draft: a, below: const ColorVisionSamples()),
        AppearanceDraftActions(changed: changed, onConfirm: confirm, onCancel: cancel),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setFont,
          title: l10n.appearanceDyslexiaFont,
          subtitle: l10n.appearanceDyslexiaFontSubtitle,
          onTap: () => setDraft(a.copyWith(dyslexiaFont: !a.dyslexiaFont)),
          trailing: Switch(
            value: a.dyslexiaFont,
            activeThumbColor: context.atlas.primary,
            onChanged: (on) => setDraft(a.copyWith(dyslexiaFont: on)),
          ),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setColorVision,
          title: l10n.accessibilityColorBlind,
          subtitle: visionName(a.colorVision),
          expanded: _visionOpen,
          onTap: () => setState(() => _visionOpen = !_visionOpen),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
              child: Text(
                  '${l10n.accessibilityColorBlindSubtitle}. ${l10n.accessibilityImagesUnchanged}',
                  style: muted),
            ),
            for (final mode in colorVisionModes)
              Padding(
                padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
                child: SettingsOptionTile(
                  title: visionName(mode),
                  selected: mode == a.colorVision,
                  onTap: () => setDraft(a.copyWith(colorVision: mode)),
                ),
              ),
          ],
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setContrast,
          title: l10n.accessibilityHighContrast,
          subtitle: l10n.accessibilityHighContrastSubtitle,
          onTap: () => setDraft(a.copyWith(highContrast: !a.highContrast)),
          trailing: Switch(
            value: a.highContrast,
            activeThumbColor: context.atlas.primary,
            onChanged: (on) => setDraft(a.copyWith(highContrast: on)),
          ),
        ),
      ],
    );
  }
}
