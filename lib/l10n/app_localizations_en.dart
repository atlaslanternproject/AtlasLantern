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
  String get commonCancel => 'Cancel';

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
  String get accountEmailVerified => 'verified';

  @override
  String get accountEmailNotVerified => 'not verified yet';

  @override
  String get accountPasswordCurrent => 'Current password';

  @override
  String get accountPasswordNew => 'New password';

  @override
  String get accountPasswordConfirm => 'Confirm new password';

  @override
  String get accountPasswordSave => 'Change password';

  @override
  String get accountPasswordChanged => 'Done: your new secret word guards the gate.';

  @override
  String get accountPasswordWrong => 'The current password does not open the gate.';

  @override
  String get accountPasswordWeak => 'The new password is too weak: use at least 6 characters.';

  @override
  String get accountPasswordMismatch => 'The two new passwords do not match.';

  @override
  String get accountPasswordTooMany => 'Too many attempts. Try again in a few minutes.';

  @override
  String get accountPasswordGenericError => 'Could not change the password. Try again.';

  @override
  String get accountPasswordGoogleOnly => 'You sign in with Google: your password is managed by your Google account.';

  @override
  String get accountPasswordResetLink => 'Forgot it? Send me a recovery scroll';

  @override
  String get accountPasswordResetSent => 'If the email is registered, a recovery scroll is on its way. Check the spam folder too.';

  @override
  String get accountLinkedEmail => 'Email and password';

  @override
  String get accountLinkedGoogle => 'Google';

  @override
  String get accountLinkedActive => 'linked';

  @override
  String get accountLinkedNotActive => 'not linked';

  @override
  String get accountSessionLastSignIn => 'Last sign-in on this device';

  @override
  String get accountSessionCreated => 'Account created';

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
  String get accountDeleteWarning => 'Your profile and your username will be erased for good. This cannot be undone.';

  @override
  String get accountDeleteGoogleNote => 'You will confirm with your Google account.';

  @override
  String get accountDeleteButton => 'Delete my account for good';

  @override
  String get accountDeleteConfirmTitle => 'Leave the realm for good?';

  @override
  String get accountDeleteConfirmBody => 'Your account, profile and username will be deleted. Nothing can bring them back.';

  @override
  String get accountDeleteConfirmYes => 'Delete';

  @override
  String get accountDeleteError => 'Could not delete the account. Try again.';

  @override
  String get profileUsername => 'Username';

  @override
  String get profileUsernameSubtitle => 'Your public adventurer name';

  @override
  String get profileUsernameChangeTitle => 'Change username';

  @override
  String get profileUsernameChanged => 'Done: the heralds now call you by your new name.';

  @override
  String get profileUsernameChangeError => 'Could not change the username. Try again.';

  @override
  String profileUsernameValue(String username) {
    return '@$username';
  }

  @override
  String get profilePhoto => 'Portrait';

  @override
  String get profilePhotoSubtitle => 'Your profile picture';

  @override
  String get profilePhotoChoose => 'Choose a picture';

  @override
  String get profilePhotoRemove => 'Remove';

  @override
  String get profilePhotoLimits => 'JPEG, PNG or WebP · resized to 512 px · under 1 MB';

  @override
  String get profilePhotoTooBig => 'This picture is too heavy even after resizing: choose a smaller one.';

  @override
  String get profilePhotoError => 'Could not save the portrait. Try again.';

  @override
  String get appearanceTheme => 'Theme';

  @override
  String get appearanceThemeSubtitle => 'Light or dark';

  @override
  String get appearanceThemeDark => 'Dark';

  @override
  String get appearanceThemeLight => 'Light (preview)';

  @override
  String get appearanceTextSize => 'Text size';

  @override
  String get appearanceTextSizeSubtitle => 'Make the scrolls easier to read';

  @override
  String appearanceTextSizeValue(int percent) {
    return '$percent %';
  }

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
  String get infoVersion => 'Version';

  @override
  String infoVersionValue(String version, String build) {
    return '$version (build $build) · tap to see what\'s new';
  }

  @override
  String get infoNews => 'What\'s new';

  @override
  String get infoNewsSubtitle => 'Every version, newest first';

  @override
  String infoNewsEntryTitle(String version, String date) {
    return 'Version $version · $date';
  }

  @override
  String get infoCredits => 'Credits';

  @override
  String get infoCreditsSubtitle => 'Who forged AtlasLantern';

  @override
  String get infoCreditsBody => 'AtlasLantern is forged by a small fellowship of players for their own table.\n\nIdea, design, logo, icons and 3D dice: the AtlasLantern team.\n\nBuilt with Flutter and Firebase.';

  @override
  String get infoLicenses => 'Licences';

  @override
  String get infoLicensesSubtitle => 'Libraries, font and 3D dice';

  @override
  String get supportBug => 'Report a problem';

  @override
  String get supportBugSubtitle => 'Something broke? Send a raven to the scribes';

  @override
  String get supportBugSubject => '[AtlasLantern] Problem report';

  @override
  String get supportBugBody => 'What happened?\n\nWhat were you doing just before?\n\nWhat did you expect?';

  @override
  String get supportIdea => 'Suggest an idea';

  @override
  String get supportIdeaSubtitle => 'Share a spark for the next versions';

  @override
  String get supportIdeaSubject => '[AtlasLantern] Idea';

  @override
  String get supportIdeaBody => 'My idea:\n\nWhy it would help at the table:';

  @override
  String supportNoMailApp(String address) {
    return 'No mail app found. Write to $address';
  }

  @override
  String whatsNewTitle(String version) {
    return 'What\'s new in $version';
  }

  @override
  String get whatsNewClose => 'Onward!';

  @override
  String get privacyPolicyBody => 'AtlasLantern privacy notice (draft, 1 December 2026)\n\nWho we are\nAtlasLantern is a free app for tabletop groups, run by [OWNER: TO BE COMPLETED]. Contact: atlaslanternproject@gmail.com.\n\nWhat we collect\n• Your email address and how you sign in (email and password, or Google).\n• Your username and the date your profile was created.\n• In the future, the portrait you choose to upload.\nOn your device only: language, appearance choices, dice mode, \"Stay signed in\" and the last version whose news you have seen.\n\nWhat we never do\nNo advertising, no profiling, no selling of data, no artificial intelligence.\n\nWhere the data lives\nOn Google Firebase services (Authentication, Firestore, Hosting). Google may keep technical logs (for example the IP address) to run the service. Data location: TO BE VERIFIED.\n\nWhy we use it\nTo let you sign in and to show your username to other players. Legal basis: providing the service you ask for.\n\nWho can see it\nOther players can see your username. Only you can see your email and profile (and the owner, when you ask for help).\n\nHow long we keep it\nAs long as you have an account. When you delete it, your profile and username are deleted.\n\nYour rights\nYou can ask to access, correct, delete or receive a copy of your data, and object to its use, by writing to the contact address. You can also complain to your data protection authority.\n\nEmails to support\nIf you write to us, we receive your email address and what you write; the app only adds the version, language and platform.';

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
