// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get commonConfirm => 'Conferma';

  @override
  String get commonBack => 'Indietro';

  @override
  String get commonComingSoon => 'Funzionalità in arrivo nelle prossime versioni: gli scribi ci stanno lavorando.';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAccountSubtitle => 'Email, password e accesso';

  @override
  String get settingsProfile => 'Profilo';

  @override
  String get settingsProfileSubtitle => 'Il tuo nome d\'avventuriero e il ritratto';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLanguageSubtitle => 'Scegli la lingua delle tue pergamene';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get settingsAppearanceSubtitle => 'Tema, dimensione del testo e carattere';

  @override
  String get settingsGameplay => 'Gameplay';

  @override
  String get settingsGameplaySubtitle => 'Dadi e preferenze di gioco';

  @override
  String get settingsNotifications => 'Notifiche';

  @override
  String get settingsNotificationsSubtitle => 'Messaggi dalle tue campagne';

  @override
  String get settingsNotificationsComingSoon => 'Le notifiche arriveranno con le campagne.';

  @override
  String get settingsDataPrivacy => 'Dati e privacy';

  @override
  String get settingsDataPrivacySubtitle => 'Backup e informativa privacy';

  @override
  String get settingsInformation => 'Informazioni';

  @override
  String get settingsInformationSubtitle => 'Versione, novità, crediti e licenze';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountEmailSubtitle => 'La tua email attuale';

  @override
  String get accountPassword => 'Password';

  @override
  String get accountPasswordSubtitle => 'Cambia la tua parola segreta';

  @override
  String get accountLinkedAccounts => 'Account collegati';

  @override
  String get accountLinkedAccountsSubtitle => 'Accesso con email e Google';

  @override
  String get accountSession => 'Sessione';

  @override
  String get accountSessionSubtitle => 'Dove hai effettuato l\'accesso';

  @override
  String get accountDelete => 'Elimina account';

  @override
  String get accountDeleteSubtitle => 'Lascia il regno per sempre';

  @override
  String get profileUsername => 'Username';

  @override
  String get profileUsernameSubtitle => 'Il tuo nome pubblico d\'avventuriero';

  @override
  String get profilePhoto => 'Ritratto';

  @override
  String get profilePhotoSubtitle => 'La tua immagine del profilo';

  @override
  String get appearanceTheme => 'Tema';

  @override
  String get appearanceThemeSubtitle => 'Chiaro o scuro';

  @override
  String get appearanceTextSize => 'Dimensione del testo';

  @override
  String get appearanceTextSizeSubtitle => 'Rendi le pergamene più facili da leggere';

  @override
  String get appearanceDyslexiaFont => 'Carattere per la dislessia';

  @override
  String get appearanceDyslexiaFontSubtitle => 'Usa Lexend in tutta l\'app';

  @override
  String get appearanceReduceMotion => 'Riduci animazioni';

  @override
  String get appearanceReduceMotionSubtitle => 'Meno effetti in movimento';

  @override
  String get gameplayUnits => 'Unità di misura';

  @override
  String get gameplayUnitsSubtitle => 'Metri o piedi';

  @override
  String get gameplaySounds => 'Suoni';

  @override
  String get gameplaySoundsSubtitle => 'Suoni dei dadi e del tavolo';

  @override
  String get gameplayVibration => 'Vibrazione';

  @override
  String get gameplayVibrationSubtitle => 'Senti il dado che rotola';

  @override
  String get gameplayBeginnerMode => 'Modalità principiante';

  @override
  String get gameplayBeginnerModeSubtitle => 'Più spiegazioni per i nuovi avventurieri';

  @override
  String get dataPrivacyPolicy => 'Informativa privacy';

  @override
  String get dataPrivacyPolicySubtitle => 'Come custodiamo i tuoi dati';

  @override
  String get dataBackup => 'Backup ed esportazione';

  @override
  String get dataBackupSubtitle => 'Salva una copia dei tuoi personaggi';

  @override
  String get dataImport => 'Importa';

  @override
  String get dataImportSubtitle => 'Recupera una copia salvata';

  @override
  String get languageIntro => 'Scegli la lingua di AtlasLantern. La scelta resta su questo dispositivo.';

  @override
  String languageName(String languageCode) {
    String _temp0 = intl.Intl.selectLogic(
      languageCode,
      {
        'it': 'Italiano',
        'en': 'English',
        'other': 'Lingua',
      },
    );
    return '$_temp0';
  }

  @override
  String get languageSaved => 'Lingua cambiata: le pergamene sono state riscritte.';
}
