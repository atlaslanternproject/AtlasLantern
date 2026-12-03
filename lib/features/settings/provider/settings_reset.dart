// "Ripristina impostazioni predefinite" (UNICO punto, decisione del 03/12/2026):
// Aspetto, Accessibilità, Gameplay, unità e formato della data tornano come all'inizio.
// NON si toccano: lingua, account, profilo e dati personali.
// Quando si aggiunge una preferenza nuova: rimetterla al predefinito anche qui.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dice/dice_mode.dart';
import '../domain/appearance_settings.dart';
import '../domain/gameplay_settings.dart';
import '../domain/notification_settings.dart';
import '../domain/regional_settings.dart';
import 'appearance_provider.dart';
import 'gameplay_provider.dart';
import 'notification_provider.dart';
import 'regional_provider.dart';
import 'settings_provider.dart';

Future<void> resetAllSettings(WidgetRef ref) async {
  await ref.read(appearanceProvider.notifier).update(const AppearanceSettings());
  await ref.read(regionalProvider.notifier).update(const RegionalSettings());
  await ref.read(settingsControllerProvider.notifier).setDiceMode(DiceMode.manual);
  // Animazione, vibrazione e conferma; lo storico dei tiri NON si cancella qui.
  await ref.read(gameplayProvider.notifier).update(const GameplaySettings());
  await ref.read(notificationProvider.notifier).update(const NotificationSettings());
}
