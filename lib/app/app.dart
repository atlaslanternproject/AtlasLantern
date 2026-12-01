// Widget principale: tema, lingua (testi tradotti) e router (con il controllo di accesso).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../features/settings/provider/language_provider.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';

class AtlasLanternApp extends ConsumerWidget {
  const AtlasLanternApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'AtlasLantern',
      theme: appTheme,
      // Lingua scelta in Impostazioni > Lingua (salvata sul dispositivo).
      locale: ref.watch(languageProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
