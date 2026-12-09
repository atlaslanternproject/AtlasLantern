// Sottopagina Impostazioni > Aspetto (approvata: Tema, Dimensione del testo, Riduci animazioni).
// 04/12/2026: anteprima con "Conferma"/"Annulla" (appearance_draft.dart): le scelte
// cambiano prima solo l'anteprima, l'app cambia con Conferma. Icone del proprietario
// su ogni riga; voci chiuse all'apertura (una aperta alla volta).
// 08/12/2026: "Texture" diventa "Stile" (Pietra, Pergamena, Nessuno + 12 classi:
// core/theme/atlas_style.dart); l'anteprima mostra lo stile animato.
// Righe: Tema, Stile, Navigazione (solo tablet e computer), Dimensione del testo,
// Riduci animazioni, Home a elenco (Q11-4), Formato della data (spostato da Lingua; vale subito, non è
// nell'anteprima). La vista del compendio NON è qui: andrà nei filtri del compendio.
// Il carattere per la dislessia (Lexend) è in Accessibilità.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_style.dart';
import '../../../../core/theme/atlas_texture_kinds.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../domain/appearance_settings.dart';
import '../widgets/appearance_draft.dart';
import '../widgets/regional_settings_section.dart';
import '../widgets/settings_option_tile.dart';
import '../widgets/settings_subpage.dart';

class AppearanceSettingsPage extends ConsumerStatefulWidget {
  const AppearanceSettingsPage({super.key});

  @override
  ConsumerState<AppearanceSettingsPage> createState() => _AppearanceSettingsPageState();
}

class _AppearanceSettingsPageState extends ConsumerState<AppearanceSettingsPage>
    with AppearanceDraftMixin {
  // Una sola card aperta alla volta; all'inizio tutte chiuse.
  String? _open;

  /// Card con un elenco di scelte (stesso aspetto per tutte).
  Widget _choices<V>({
    required String id,
    required String icon,
    required String title,
    required String subtitle,
    required List<V> options,
    required String Function(V) label,
    required V selected,
    required AppearanceSettings Function(V) apply,
  }) =>
      AtlasSettingsCard(
        iconAsset: icon,
        title: title,
        subtitle: subtitle,
        expanded: _open == id,
        onTap: () => setState(() => _open = _open == id ? null : id),
        children: [
          for (final o in options)
            Padding(
              padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
              child: SettingsOptionTile(
                title: label(o),
                selected: o == selected,
                onTap: () => setDraft(apply(o)),
              ),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = draft;
    String themeName(String mode) => switch (mode) {
          'light' => l10n.appearanceThemeLight,
          'system' => l10n.appearanceThemeSystem,
          _ => l10n.appearanceThemeDark,
        };
    // Stili delle classi: stesso nome della classe del compendio (compClassName).
    String textureName(String kind) => switch (kind) {
          textureStone => l10n.appearanceTextureStone,
          textureNone => l10n.appearanceTextureNone,
          textureParchment => l10n.appearanceTextureParchment,
          _ => l10n.compClassName(kind),
        };
    String navigationName(String nav) => nav == AppearanceSettings.navigationBottom
        ? l10n.appearanceNavigationBottom
        : l10n.appearanceNavigationSide;
    // La scelta della navigazione conta solo dove c'è la barra laterale.
    final showNavigation = AtlasLayout.sideNavWidth(MediaQuery.sizeOf(context).width) > 0;
    return SettingsSubpage(
      title: l10n.settingsAppearance,
      subtitle: l10n.settingsAppearanceSubtitle,
      children: [
        AppearanceDraftPreview(draft: a),
        AppearanceDraftActions(changed: changed, onConfirm: confirm, onCancel: cancel),
        _choices(
          id: 'theme',
          icon: AtlasIcons.setTheme,
          title: l10n.appearanceTheme,
          subtitle: themeName(a.themeMode),
          options: AppearanceSettings.themeModes,
          label: themeName,
          selected: a.themeMode,
          apply: (m) => a.copyWith(themeMode: m),
        ),
        _choices(
          id: 'texture',
          icon: AtlasIcons.setTexture,
          title: l10n.appearanceTexture,
          subtitle: textureName(a.texture),
          options: atlasStyleIds,
          label: textureName,
          selected: a.texture,
          apply: (k) => a.copyWith(texture: k),
        ),
        if (showNavigation)
          _choices(
            id: 'navigation',
            icon: AtlasIcons.setNavigation,
            title: l10n.appearanceNavigation,
            subtitle: navigationName(a.navigation),
            options: AppearanceSettings.navigations,
            label: navigationName,
            selected: a.navigation,
            apply: (n) => a.copyWith(navigation: n),
          ),
        _choices(
          id: 'textSize',
          icon: AtlasIcons.setTextSize,
          title: l10n.appearanceTextSize,
          subtitle: l10n.appearanceTextSizeValue(a.textScale),
          options: AppearanceSettings.textScales,
          label: l10n.appearanceTextSizeValue,
          selected: a.textScale,
          apply: (s) => a.copyWith(textScale: s),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setAnimations,
          title: l10n.appearanceReduceMotion,
          // Se il dispositivo chiede già meno animazioni, lo si dice.
          subtitle: MediaQuery.of(context).disableAnimations && !a.reduceMotion
              ? l10n.appearanceReduceMotionDevice
              : l10n.appearanceReduceMotionSubtitle,
          onTap: () => setDraft(a.copyWith(reduceMotion: !a.reduceMotion)),
          trailing: Switch(
            value: a.reduceMotion,
            activeThumbColor: context.atlas.primary,
            onChanged: (on) => setDraft(a.copyWith(reduceMotion: on)),
          ),
        ),
        // Q11-4: la Home come elenco di card invece della mappa.
        AtlasSettingsCard(
          key: const Key('appearance-home-list'),
          iconAsset: AtlasIcons.navHome,
          title: l10n.appearanceHomeList,
          subtitle: l10n.appearanceHomeListSubtitle,
          onTap: () => setDraft(a.copyWith(homeList: !a.homeList)),
          trailing: Switch(
            value: a.homeList,
            activeThumbColor: context.atlas.primary,
            onChanged: (on) => setDraft(a.copyWith(homeList: on)),
          ),
        ),
        const RegionalSettingsSection(kinds: RegionalSettingsSection.dateKinds),
      ],
    );
  }
}
