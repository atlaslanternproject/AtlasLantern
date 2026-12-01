// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonBack => 'Back';

  @override
  String get commonComingSoon => 'Coming in a future version: the scribes are still at work.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAccountSubtitle => 'Email, password and access';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsProfileSubtitle => 'Your adventurer name and portrait';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSubtitle => 'Choose the tongue of your scrolls';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAppearanceSubtitle => 'Theme, text size and font';

  @override
  String get settingsGameplay => 'Gameplay';

  @override
  String get settingsGameplaySubtitle => 'Dice and table preferences';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsSubtitle => 'Messages from your campaigns';

  @override
  String get settingsNotificationsComingSoon => 'Notifications will arrive with the campaigns.';

  @override
  String get settingsDataPrivacy => 'Data and privacy';

  @override
  String get settingsDataPrivacySubtitle => 'Backups and privacy notice';

  @override
  String get settingsInformation => 'Information';

  @override
  String get settingsInformationSubtitle => 'Version, news, credits and licences';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountEmailSubtitle => 'Your current email';

  @override
  String get accountPassword => 'Password';

  @override
  String get accountPasswordSubtitle => 'Change your secret word';

  @override
  String get accountLinkedAccounts => 'Linked accounts';

  @override
  String get accountLinkedAccountsSubtitle => 'Email and Google access';

  @override
  String get accountSession => 'Session';

  @override
  String get accountSessionSubtitle => 'Where you are signed in';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeleteSubtitle => 'Leave the realm for good';

  @override
  String get profileUsername => 'Username';

  @override
  String get profileUsernameSubtitle => 'Your public adventurer name';

  @override
  String get profilePhoto => 'Portrait';

  @override
  String get profilePhotoSubtitle => 'Your profile picture';

  @override
  String get appearanceTheme => 'Theme';

  @override
  String get appearanceThemeSubtitle => 'Light or dark';

  @override
  String get appearanceTextSize => 'Text size';

  @override
  String get appearanceTextSizeSubtitle => 'Make the scrolls easier to read';

  @override
  String get appearanceDyslexiaFont => 'Dyslexia-friendly font';

  @override
  String get appearanceDyslexiaFontSubtitle => 'Use Lexend throughout the app';

  @override
  String get appearanceReduceMotion => 'Reduce animations';

  @override
  String get appearanceReduceMotionSubtitle => 'Fewer moving effects';

  @override
  String get gameplayUnits => 'Units of measure';

  @override
  String get gameplayUnitsSubtitle => 'Metres or feet';

  @override
  String get gameplaySounds => 'Sounds';

  @override
  String get gameplaySoundsSubtitle => 'Dice and table sounds';

  @override
  String get gameplayVibration => 'Vibration';

  @override
  String get gameplayVibrationSubtitle => 'Feel the dice roll';

  @override
  String get gameplayBeginnerMode => 'Beginner mode';

  @override
  String get gameplayBeginnerModeSubtitle => 'Extra guidance for new adventurers';

  @override
  String get dataPrivacyPolicy => 'Privacy notice';

  @override
  String get dataPrivacyPolicySubtitle => 'How we keep your data';

  @override
  String get dataBackup => 'Backup and export';

  @override
  String get dataBackupSubtitle => 'Save a copy of your characters';

  @override
  String get dataImport => 'Import';

  @override
  String get dataImportSubtitle => 'Bring back a saved copy';

  @override
  String get languageIntro => 'Choose the language of AtlasLantern. Your choice is kept on this device.';

  @override
  String languageName(String languageCode) {
    String _temp0 = intl.Intl.selectLogic(
      languageCode,
      {
        'it': 'Italiano',
        'en': 'English',
        'other': 'Language',
      },
    );
    return '$_temp0';
  }

  @override
  String get languageSaved => 'Language changed: the scrolls have been rewritten.';
}
