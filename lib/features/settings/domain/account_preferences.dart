// Preferenze salvate sull'ACCOUNT (decisione del 04/12/2026): così le ritrovi su ogni
// dispositivo. Documento Firestore players/{uid}/settings/preferences (regole V2).
// Sull'account: aspetto (senza la navigazione), lingua, unità e data, gameplay,
// avvisi di Notifiche, modalità di tiro; dal 08/12/2026 (Q11-3) le scelte del compendio
// (vista, ordinamento, filtri, preferiti) nel campo "compendium".
// Restano SOLO sul dispositivo: navigazione, vibrazione, suoni, cache, storico dei tiri.
// Qui solo come si impacchetta e si legge il documento (nessuna chiamata a Firebase).
import '../../../compendium/domain/compendium_choices.dart';
import '../../../core/dice/dice_mode.dart';
import 'appearance_settings.dart';
import 'gameplay_settings.dart';
import 'notification_settings.dart';
import 'regional_settings.dart';

class AccountPreferences {
  const AccountPreferences({
    required this.appearance,
    required this.language,
    required this.regional,
    required this.gameplay,
    required this.notifications,
    required this.diceMode,
    this.compendium,
  });

  final AppearanceSettings appearance;
  final String language;
  final RegionalSettings regional;
  final GameplaySettings gameplay;
  final NotificationSettings notifications;
  final DiceMode diceMode;

  /// Scelte del compendio; null = il documento non le ha ancora (restano quelle del dispositivo).
  final CompendiumChoices? compendium;

  /// Documento da salvare (navigazione esclusa: dipende dallo schermo).
  Map<String, Object> toMap() => {
        'appearance': appearance.toMap()..remove('navigation'),
        'language': language,
        'regional': regional.toMap(),
        'gameplay': gameplay.toMap(),
        'notifications': notifications.toMap(),
        'diceMode': diceMode.name,
        'compendium': ?compendium?.toMap(),
      };

  /// Legge il documento; [localNavigation] resta quella del dispositivo.
  /// Valori mancanti o rotti → predefiniti (come per le preferenze locali).
  static AccountPreferences fromMap(Map<String, dynamic> map, {required String localNavigation}) {
    Map<String, dynamic>? part(String key) {
      final v = map[key];
      return v is Map ? Map<String, dynamic>.from(v) : null;
    }

    return AccountPreferences(
      appearance:
          AppearanceSettings.fromMap(part('appearance')).copyWith(navigation: localNavigation),
      language: map['language'] is String ? map['language'] as String : '',
      regional: RegionalSettings.fromMap(part('regional')),
      gameplay: GameplaySettings.fromMap(part('gameplay')),
      notifications: NotificationSettings.fromMap(part('notifications')),
      diceMode: map['diceMode'] == DiceMode.automatic.name ? DiceMode.automatic : DiceMode.manual,
      compendium: part('compendium') == null ? null : CompendiumChoices.fromMap(part('compendium')),
    );
  }
}
