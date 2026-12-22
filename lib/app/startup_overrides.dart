// Valori salvati sul dispositivo letti all'avvio (lingua, Aspetto, scelte del compendio…),
// passati all'app come override. Si rileggono anche al riavvio dopo l'uscita
// dall'account (restartable_app.dart): dopo la pulizia tornano i valori iniziali.
// Se una scelta non si carica all'avvio: aggiungerla qui.
import 'package:flutter_riverpod/misc.dart' show Override;
import '../compendium/providers/compendium_choices_providers.dart';
import '../features/home/provider/last_page_provider.dart';
import '../features/mascot/provider/mascot_provider.dart';
import '../features/settings/data/local_settings_storage.dart';
import '../features/settings/provider/appearance_provider.dart';
import '../features/settings/provider/feedback_provider.dart';
import '../features/settings/provider/gameplay_provider.dart';
import '../features/settings/provider/language_provider.dart';
import '../features/settings/provider/notification_provider.dart';
import '../features/settings/provider/regional_provider.dart';

Future<List<Override>> loadStartupOverrides() async {
  final storage = LocalSettingsStorage();
  return [
    initialLanguageProvider.overrideWithValue(await loadSavedLanguage(storage)),
    initialAppearanceProvider.overrideWithValue(await loadSavedAppearance(storage)),
    initialRegionalProvider.overrideWithValue(await loadSavedRegional(storage)),
    initialGameplayProvider.overrideWithValue(await loadSavedGameplay(storage)),
    initialNotificationProvider.overrideWithValue(await loadSavedNotifications(storage)),
    initialFeedbackProvider.overrideWithValue(await loadSavedFeedback(storage)),
    initialMascotProvider.overrideWithValue(await loadSavedMascot(storage)),
    initialCompendiumChoicesProvider.overrideWithValue(await loadSavedCompendiumChoices(storage)),
    initialCompendiumHistoryProvider.overrideWithValue(await loadSavedCompendiumHistory(storage)),
    initialLastPageProvider.overrideWithValue(await loadSavedLastPage(storage)),
  ];
}
