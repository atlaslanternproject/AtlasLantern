// Home con la navigazione principale (Home, Personaggi, Campagne, Compendio,
// Impostazioni): barra in basso sul telefono, laterale su tablet e computer
// (core/widgets/navigation/atlas_navigation.dart).
// Le prime quattro pagine sono segnaposto (testi nei file di traduzione, nav…).
import 'package:flutter/material.dart';
import '../../../../core/changelog/whats_new.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/navigation/atlas_navigation.dart';
import '../../../settings/presentation/pages/settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Segnaposto (in maiuscolo come prima) finché le pagine non esistono.
    final pages = [
      Center(child: Text(l10n.navHome.toUpperCase())),
      Center(child: Text(l10n.navCharacters.toUpperCase())),
      Center(child: Text(l10n.navCampaigns.toUpperCase())),
      Center(child: Text(l10n.navCompendium.toUpperCase())),
      const SettingsPage(),
    ];
    return AtlasNavigation(
      currentIndex: currentIndex,
      onTap: (index) => setState(() => currentIndex = index),
      // Dopo un aggiornamento mostra una volta le Novità (whats_new.dart).
      child: WhatsNewGate(child: pages[currentIndex]),
    );
  }
}
