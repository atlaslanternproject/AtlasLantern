// Widget principale (nome visibile "Atlas"): tema, carattere e dimensione del testo (Aspetto), lingua
// (testi tradotti) e router (con il controllo di accesso).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/atlas_typography.dart';
import '../core/theme/dyslexia_font_loader.dart';
import '../core/widgets/brand/atlas_brand.dart';
import '../core/widgets/layout/atlas_texture.dart';
import '../core/widgets/layout/dev_grid_overlay.dart';
import '../features/achievements/presentation/achievement_notice.dart';
import '../features/settings/data/account_preferences_sync.dart';
import '../features/settings/provider/appearance_provider.dart';
import '../features/settings/provider/dev_mode_provider.dart';
import '../features/settings/provider/language_provider.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';

class AtlasLanternApp extends ConsumerWidget {
  const AtlasLanternApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Preferenze salvate sull'account (A7, 04/12/2026): attivo solo con un accesso.
    ref.watch(accountPreferencesSyncProvider);
    final appearance = ref.watch(appearanceProvider);
    final font = appearance.dyslexiaFont ? atlasDyslexiaFont : null;
    // Lexend si scarica solo se è acceso (23/12/2026): dyslexia_font_loader.dart.
    if (font != null) loadDyslexiaFont();
    ThemeData theme({bool light = false, bool contrast = false}) => buildAppTheme(
          fontFamily: font,
          light: light,
          colorVision: appearance.colorVision,
          highContrast: contrast || appearance.highContrast,
          style: appearance.texture,
          reduceMotion: appearance.reduceMotion,
        );
    return MaterialApp.router(
      title: atlasShortName,
      // Tema: scuro (predefinito), chiaro o come il dispositivo, con il carattere
      // per la dislessia se attivo (Impostazioni > Aspetto), tavolozza per il
      // daltonismo e alto contrasto (Impostazioni > Accessibilità). Le versioni
      // "highContrast" valgono se l'alto contrasto è acceso sul dispositivo.
      theme: theme(light: true),
      darkTheme: theme(),
      highContrastTheme: theme(light: true, contrast: true),
      highContrastDarkTheme: theme(contrast: true),
      themeMode: switch (appearance.themeMode) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      },
      // Lingua scelta in Impostazioni > Lingua (sul dispositivo e sull'account).
      locale: ref.watch(languageProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      // Dimensione del testo (100–130 %) per tutta l'app, come AmaterasuTrip.
      // "Riduci animazioni": comanda SOLO l'interruttore dell'app in Aspetto (prove del
      // 09/12/2026: su un PC le animazioni di Windows/browser spente fermavano gli sfondi
      // anche con l'interruttore spento). I widget la leggono con
      // MediaQuery.disableAnimationsOf(context).
      builder: (context, child) {
        final device = MediaQuery.of(context);
        return MediaQuery(
          data: device.copyWith(
            textScaler: TextScaler.linear(appearance.textScale / 100),
            disableAnimations: appearance.reduceMotion,
          ),
          // Stile scelto in Aspetto (sfondo, segni e scena animata: AtlasBackground lo
          // legge da qui; i colori sono già nel tema).
          // Griglia di controllo della modalità sviluppatore (spenta di base).
          child: AtlasTextureScope(
            kind: appearance.texture,
            // Avvisi dei traguardi (Q11-6): Lucien scende dall'alto sopra ogni pagina.
            child: DevGridOverlay(
                enabled: ref.watch(devModeProvider).grid, child: AchievementNoticeHost(child: child!)),
          ),
        );
      },
    );
  }
}
