// Sottopagina Impostazioni > Aspetto: Tema, Dimensione del testo (100–130 %,
// si apre sul posto), Riduci animazioni (interruttore; vale anche l'impostazione del dispositivo),
// Navigazione (solo tablet e computer: barra laterale o in basso, 03/12/2026).
// Il carattere per la dislessia (Lexend) è in Accessibilità (03/12/2026).
// In cima l'anteprima dal vivo; Texture dello sfondo (pergamena predefinita,
// pietra, nessuna); Compendio a elenco/griglia "in arrivo".
// Le scelte si salvano subito sul dispositivo (appearance_provider.dart).
// Tema: Scuro (predefinito), Chiaro, Come il dispositivo.
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_spacing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../domain/appearance_settings.dart';
import '../../provider/appearance_provider.dart';
import '../../../../core/theme/atlas_texture_kinds.dart';
import '../widgets/settings_option_tile.dart';
import '../widgets/settings_preview_card.dart';
import '../widgets/settings_subpage.dart';

class AppearanceSettingsPage extends ConsumerStatefulWidget {
  const AppearanceSettingsPage({super.key});

  @override
  ConsumerState<AppearanceSettingsPage> createState() =>
      _AppearanceSettingsPageState();
}

class _AppearanceSettingsPageState
    extends ConsumerState<AppearanceSettingsPage> {
  bool _textSizeOpen = false;
  bool _themeOpen = false;
  bool _navigationOpen = false;
  bool _textureOpen = false;

  void _save(AppearanceSettings value) =>
      ref.read(appearanceProvider.notifier).update(value);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = ref.watch(appearanceProvider);
    String themeName(String mode) => switch (mode) {
          'light' => l10n.appearanceThemeLight,
          'system' => l10n.appearanceThemeSystem,
          _ => l10n.appearanceThemeDark,
        };
    String textureName(String kind) => switch (kind) {
          textureStone => l10n.appearanceTextureStone,
          textureNone => l10n.appearanceTextureNone,
          _ => l10n.appearanceTextureParchment,
        };
    String navigationName(String nav) => nav == AppearanceSettings.navigationBottom
        ? l10n.appearanceNavigationBottom
        : l10n.appearanceNavigationSide;
    // La scelta della navigazione conta solo dove c'è la barra laterale.
    final showNavigation =
        AtlasLayout.sideNavWidth(MediaQuery.sizeOf(context).width) > 0;
    return SettingsSubpage(
      title: l10n.settingsAppearance,
      subtitle: l10n.settingsAppearanceSubtitle,
      children: [
        const SettingsPreviewCard(),
        AtlasSettingsCard(
          icon: Icons.dark_mode_outlined,
          title: l10n.appearanceTheme,
          subtitle: themeName(a.themeMode),
          expanded: _themeOpen,
          onTap: () => setState(() => _themeOpen = !_themeOpen),
          children: [
            for (final mode in AppearanceSettings.themeModes)
              Padding(
                padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
                child: SettingsOptionTile(
                  title: themeName(mode),
                  selected: mode == a.themeMode,
                  onTap: () => _save(a.copyWith(themeMode: mode)),
                ),
              ),
          ],
        ),
        AtlasSettingsCard(
          icon: Icons.texture,
          title: l10n.appearanceTexture,
          subtitle: textureName(a.texture),
          expanded: _textureOpen,
          onTap: () => setState(() => _textureOpen = !_textureOpen),
          children: [
            for (final kind in textureKinds)
              Padding(
                padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
                child: SettingsOptionTile(
                  title: textureName(kind),
                  selected: kind == a.texture,
                  onTap: () => _save(a.copyWith(texture: kind)),
                ),
              ),
          ],
        ),
        if (showNavigation)
          AtlasSettingsCard(
            icon: Icons.view_sidebar_outlined,
            title: l10n.appearanceNavigation,
            subtitle: navigationName(a.navigation),
            expanded: _navigationOpen,
            onTap: () => setState(() => _navigationOpen = !_navigationOpen),
            children: [
              for (final nav in AppearanceSettings.navigations)
                Padding(
                  padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
                  child: SettingsOptionTile(
                    title: navigationName(nav),
                    selected: nav == a.navigation,
                    onTap: () => _save(a.copyWith(navigation: nav)),
                  ),
                ),
            ],
          ),
        AtlasSettingsCard(
          icon: Icons.format_size,
          title: l10n.appearanceTextSize,
          // Scelta attuale come descrizione, come in AmaterasuTrip.
          subtitle: l10n.appearanceTextSizeValue(a.textScale),
          expanded: _textSizeOpen,
          onTap: () => setState(() => _textSizeOpen = !_textSizeOpen),
          children: [
            for (final scale in AppearanceSettings.textScales)
              Padding(
                padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
                child: SettingsOptionTile(
                  title: l10n.appearanceTextSizeValue(scale),
                  selected: scale == a.textScale,
                  onTap: () => _save(a.copyWith(textScale: scale)),
                ),
              ),
          ],
        ),
        AtlasSettingsCard(
          icon: Icons.motion_photos_off_outlined,
          title: l10n.appearanceReduceMotion,
          // Se il dispositivo chiede già meno animazioni, lo si dice.
          subtitle: MediaQuery.of(context).disableAnimations && !a.reduceMotion
              ? l10n.appearanceReduceMotionDevice
              : l10n.appearanceReduceMotionSubtitle,
          onTap: () => _save(a.copyWith(reduceMotion: !a.reduceMotion)),
          trailing: Switch(
            value: a.reduceMotion,
            activeThumbColor: context.atlas.primary,
            onChanged: (on) => _save(a.copyWith(reduceMotion: on)),
          ),
        ),
        AtlasSettingsCard(
          icon: Icons.grid_view,
          title: l10n.appearanceCompendiumView,
          subtitle: l10n.appearanceCompendiumViewSubtitle,
          comingSoon: true,
        ),
      ],
    );
  }
}
