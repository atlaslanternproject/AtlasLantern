// Cornice delle pagine dopo l'accesso (Home e tutte le sottopagine delle
// impostazioni, "Scegli il dado" compreso): contiene la navigazione principale
// (AtlasNavigation), così su tablet e computer la barra laterale non sparisce mai.
// La usa router.dart (ShellRoute). La voce attiva è in [navIndexProvider].
// Se la voce evidenziata è sbagliata in una sottopagina: guardare _activeIndex.
// Ospiti (22/12/2026): niente navigazione, la cornice guest_shell.dart (solo Biblioteca).
// Barra sempre presente sul telefono (24/12/2026): toccare una voce da una sottopagina (o
// da una carta aperta sopra la pagina) chiude ciò che sta sopra e porta alla pagina
// principale della voce. Dalle pagine dei personaggi, se ci sono modifiche non salvate
// online, prima compare l'avviso "Modifica non salvata" (come dentro la Taverna).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/widgets/navigation/atlas_navigation.dart';
import '../features/mascot/presentation/guide/guide_steps.dart';
import '../features/mascot/presentation/guide/guide_target.dart';
import '../features/home/provider/last_page_provider.dart';
import '../features/settings/domain/appearance_settings.dart';
import '../features/settings/provider/appearance_provider.dart';
import '../features/auth/providers/guest_provider.dart';
import '../features/characters/data/save_issue_store.dart';
import '../features/characters/presentation/save_issue_message.dart';
import 'app_routes.dart';
import 'guest_shell.dart';

/// Posizione di "Impostazioni" nella navigazione (atlas_nav_destinations.dart).
const int settingsNavIndex = 4;

/// Posizione di "Personaggi" (F5.3: la scheda del personaggio resta evidenziata lì).
const int charactersNavIndex = 1;

/// Posizione di "Compendio" (Q11-3: le sue pagine restano evidenziate lì).
const int compendiumNavIndex = 3;

/// Navigatore delle pagine dentro la cornice (router.dart, ShellRoute): serve a chiudere le
/// pagine aperte sopra (carta del compendio, scelta del dado) quando si tocca la barra.
final GlobalKey<NavigatorState> shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

/// Voce scelta nella navigazione principale. Si azzera quando la cornice si
/// chiude (es. uscita dall'account): al prossimo accesso si riparte dalla Home.
final navIndexProvider = NotifierProvider.autoDispose<NavIndexController, int>(
  NavIndexController.new,
);

class NavIndexController extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.location, required this.child});

  /// Percorso della pagina mostrata (es. /home, /settings/account).
  final String location;
  final Widget child;

  bool get _isMainPage => location == AppRoutes.home;

  /// Nelle sottopagine delle impostazioni resta evidenziata "Impostazioni"
  /// (anche se la pagina si apre direttamente dall'indirizzo, sul sito).
  int _activeIndex(int chosen) => location.startsWith('/settings')
      ? settingsNavIndex
      : location.startsWith(AppRoutes.compendium)
      ? compendiumNavIndex
      : location.startsWith(AppRoutes.characters)
      ? charactersNavIndex
      : chosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(isGuestProvider)) return GuestShell(child: child);
    final chosen = ref.watch(navIndexProvider);
    final navigation = ref.watch(appearanceProvider.select((a) => a.navigation));
    // Q11-4: "Continua da dove eri" ricorda l'ultima sottopagina aperta (last_page_provider.dart).
    if (!_isMainPage) Future.microtask(() => ref.read(lastPageProvider.notifier).record(location));
    return AtlasNavigation(
      currentIndex: _activeIndex(chosen),
      preferSideBar: navigation == AppearanceSettings.navigationSide,
      // Le voci si possono illuminare nella guida di Lucien (es. Biblioteca e Torre).
      wrapItem: (i, item) => GuideTarget(id: GuideTargets.nav(i), child: item),
      onTap: (index) async {
        // Modifiche dei personaggi non salvate online: si decide prima di uscire.
        final issues = ref.read(saveIssuesProvider);
        if (location.startsWith(AppRoutes.characters) && issues.isNotEmpty) {
          await showSaveIssue(context, ref, issues.first);
          if (!context.mounted) return;
        }
        // Chiude le pagine aperte sopra (carta aperta, scelta del dado…): restano solo
        // quelle del router (route con una Page).
        shellNavigatorKey.currentState?.popUntil((r) => r.settings is Page);
        ref.read(navIndexProvider.notifier).select(index);
        if (index >= compendiumNavIndex) ref.read(lastPageProvider.notifier).record('$lastPageTab$index');
        // Da una sottopagina si torna alla pagina principale della voce scelta.
        if (!_isMainPage) context.go(AppRoutes.home);
      },
      child: child,
    );
  }
}
