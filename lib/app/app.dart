// Widget principale (nome visibile "Atlas"): tema, carattere e dimensione del testo (Aspetto), lingua
// (testi tradotti) e router (con il controllo di accesso).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/atlas_typography.dart';
import '../core/widgets/brand/atlas_brand.dart';
import '../core/widgets/layout/atlas_texture.dart';
import '../features/settings/provider/appearance_provider.dart';
import '../features/settings/provider/language_provider.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';

class AtlasLanternApp extends ConsumerWidget {
  const AtlasLanternApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance = ref.watch(appearanceProvider);
    final font = appearance.dyslexiaFont ? atlasDyslexiaFont : null;
    return MaterialApp.router(
      title: atlasShortName,
      // Tema: scuro (predefinito), chiaro o come il dispositivo, con il carattere
      // per la dislessia se attivo (Impostazioni > Aspetto).
      theme: buildAppTheme(fontFamily: font, light: true),
      darkTheme: buildAppTheme(fontFamily: font),
      themeMode: switch (appearance.themeMode) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      },
      // Lingua scelta in Impostazioni > Lingua (salvata sul dispositivo).
      locale: ref.watch(languageProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      // Dimensione del testo (100–130 %) per tutta l'app, come AmaterasuTrip.
      // "Riduci animazioni": scelta in Aspetto OPPURE impostazione del dispositivo;
      // i widget la leggono con MediaQuery.disableAnimationsOf(context).
      builder: (context, child) {
        final device = MediaQuery.of(context);
        return MediaQuery(
          data: device.copyWith(
            textScaler: TextScaler.linear(appearance.textScale / 100),
            disableAnimations: device.disableAnimations || appearance.reduceMotion,
          ),
          // Texture dello sfondo scelta in Aspetto (AtlasBackground la legge da qui).
          child: AtlasTextureScope(kind: appearance.texture, child: child!),
        );
      },
    );
  }
}
