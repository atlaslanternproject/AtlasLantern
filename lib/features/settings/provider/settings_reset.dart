// "Ripristina impostazioni predefinite" (UNICO punto, decisione del 03/12/2026):
// Aspetto, Accessibilità, Gameplay, unità, formato della data e suggerimenti di Lucien
// tornano come all'inizio.
// NON si toccano: lingua, account, profilo e dati personali.
// Quando si aggiunge una preferenza nuova: rimetterla al predefinito anche qui.
// clearDeviceDataAfterDeletion (04/12/2026): dopo l'eliminazione dell'account si
// cancellano anche le preferenze e lo storico dei tiri sul dispositivo (resta la lingua).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import '../../../core/dice/dice_mode.dart';
import '../domain/appearance_settings.dart';
import '../domain/feedback_settings.dart';
import '../domain/gameplay_settings.dart';
import '../domain/notification_settings.dart';
import '../domain/regional_settings.dart';
import 'appearance_provider.dart';
import '../../../compendium/domain/compendium_choices.dart';
import '../../../compendium/providers/compendium_choices_providers.dart';
import '../../home/provider/last_page_provider.dart';
import '../../mascot/provider/mascot_provider.dart';
import 'feedback_provider.dart';
import 'gameplay_provider.dart';
import 'notification_provider.dart';
import 'regional_provider.dart';
import 'roll_history_provider.dart';
import 'settings_provider.dart';

/// Legge un provider: va bene sia `ref.read` sia `container.read`.
typedef ProviderReader = T Function<T>(ProviderListenable<T> provider);

Future<void> resetAllSettings(WidgetRef ref) => _resetAll(ref.read);

/// Dopo l'eliminazione dell'account: si usa il "container" perché la pagina
/// può già essere chiusa (il router porta al login).
Future<void> clearDeviceDataAfterDeletion(ProviderContainer container) async {
  await _resetAll(container.read);
  await container.read(rollHistoryProvider.notifier).clear();
  await container.read(mascotProvider.notifier).reset();
  // Compendio: preferiti, scelte e cronologia (Q11-3).
  await container.read(compendiumChoicesProvider.notifier).update(const CompendiumChoices());
  await container.read(compendiumHistoryProvider.notifier).clear();
  // Home: "Continua da dove eri" (Q11-4).
  await container.read(lastPageProvider.notifier).clear();
}

Future<void> _resetAll(ProviderReader read) async {
  await read(appearanceProvider.notifier).update(const AppearanceSettings());
  await read(regionalProvider.notifier).update(const RegionalSettings());
  await read(settingsControllerProvider.notifier).setDiceMode(DiceMode.manual);
  // Animazione, vibrazione e conferma; lo storico dei tiri NON si cancella qui.
  await read(gameplayProvider.notifier).update(const GameplaySettings());
  await read(notificationProvider.notifier).update(const NotificationSettings());
  await read(feedbackProvider.notifier).update(const FeedbackSettings());
  // Lucien: suggerimenti accesi e di nuovo da mostrare (la guida resta vista).
  await read(mascotProvider.notifier).resetTips();
}
