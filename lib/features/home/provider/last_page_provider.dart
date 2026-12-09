// "Continua da dove eri" (Q11-4, 09/12/2026): l'ultima pagina aperta, salvata SOLO sul
// dispositivo (chiave home.lastPage.v1). È un indirizzo dell'app (es. /compendium/spells,
// /settings/appearance) oppure una voce della navigazione ("tab:3" = Compendio).
// La registra la cornice comune (app/main_shell.dart). Letta in main.dart prima di
// aprire l'app, come le altre preferenze. La Home e le pagine d'accesso non contano.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/app_routes.dart';
import '../../settings/data/local_settings_storage.dart';
import '../../settings/provider/settings_provider.dart';

/// Chiave del salvataggio (non cambiarla).
const String lastPageKey = 'home.lastPage.v1';

/// Prefisso delle voci della navigazione.
const String lastPageTab = 'tab:';

/// true se [location] è una pagina da ricordare.
bool rememberPage(String location) =>
    location.startsWith(AppRoutes.compendium) ||
    location.startsWith('/settings') ||
    location.startsWith(lastPageTab);

Future<String?> loadSavedLastPage(LocalSettingsStorage s) async {
  final v = await s.readString(lastPageKey);
  return v != null && rememberPage(v) ? v : null;
}

final initialLastPageProvider = Provider<String?>((ref) => null);

final lastPageProvider = NotifierProvider<LastPageController, String?>(
  LastPageController.new,
);

class LastPageController extends Notifier<String?> {
  @override
  String? build() => ref.read(initialLastPageProvider);

  /// Ricorda [location] se è una pagina da ricordare e non è già quella salvata.
  Future<void> record(String location) async {
    if (!rememberPage(location) || location == state) return;
    state = location;
    await ref
        .read(localSettingsStorageProvider)
        .writeString(lastPageKey, location);
  }

  /// Dopo l'eliminazione dell'account.
  Future<void> clear() async {
    state = null;
    await ref.read(localSettingsStorageProvider).writeString(lastPageKey, '');
  }
}
