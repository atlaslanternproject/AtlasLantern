// Home: mostra la pagina della voce scelta nella navigazione principale (dal 09/12/2026
// i luoghi: Mappa, Taverna = Personaggi, Tavolo = Campagne, Biblioteca = Compendio,
// Torre = Impostazioni; titoli "luogo · funzione" come la barra). La navigazione (barra in basso
// o laterale) è nella cornice comune app/main_shell.dart; la voce scelta è in
// navIndexProvider.
// Compendio: CompendiumHomePage (Q11-3). Personaggi: CharactersPage (F5.3, la Taverna).
// Campagne è ancora un segnaposto (testi nei file di traduzione, nav…);
// Home: dal 09/12/2026 (Q11-4) la mappa con i cinque luoghi (home_dashboard.dart); prima
// mostrava il marchio di Atlas con il motto (atlas_brand.dart, usato ancora altrove).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/main_shell.dart';
import '../../../../core/changelog/whats_new.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/layout/atlas_background.dart';
import '../../../../compendium/presentation/browse/compendium_home_page.dart';
import '../../../characters/presentation/characters_page.dart';
import '../../../mascot/presentation/lucien_guide_gate.dart';
import '../home_dashboard.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../settings/provider/notification_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final index = ref.watch(navIndexProvider);
    // Segnaposto (in maiuscolo come prima) finché le pagine non esistono.
    // Sfondo con la texture di Aspetto anche qui (ok del proprietario, 07/12/2026).
    Widget page(Widget child) => AtlasBackground(child: Center(child: child));
    final pages = [
      const HomeDashboard(), // Q11-4: la mappa
      const CharactersPage(), // F5.3: la Taverna
      page(Text(l10n.navPageTitle(l10n.navCampaigns, l10n.navCampaignsPage).toUpperCase())),
      const CompendiumHomePage(), // Q11-3: la Biblioteca
      const SettingsPage(),
    ];
    // Le scelte di Impostazioni > Notifiche decidono quali avvisi mostrare.
    final notices = ref.watch(notificationProvider);
    // Q11-2: la guida di Lucien (prima apertura dell'account) sta sopra la Home; dopo,
    // una volta per versione, Lucien presenta le Novità (lucien_guide_gate.dart).
    return LucienGuideGate(
      showNews: notices.whatsNew,
      child: WhatsNewGate(
        showUpdates: notices.updateNotice,
        child: pages[index],
      ),
    );
  }
}
