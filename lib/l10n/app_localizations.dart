import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it')
  ];

  /// Generic confirm button.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// Tooltip of the back arrow.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Message shown when tapping a feature that is not ready yet (fantasy tone).
  ///
  /// In en, this message translates to:
  /// **'Coming in a future version: the scribes are still at work.'**
  String get commonComingSoon;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Email, password and access'**
  String get settingsAccountSubtitle;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfile;

  /// No description provided for @settingsProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your adventurer name and portrait'**
  String get settingsProfileSubtitle;

  /// Settings card and Language page title.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Settings card subtitle for Language (fantasy tone).
  ///
  /// In en, this message translates to:
  /// **'Choose the tongue of your scrolls'**
  String get settingsLanguageSubtitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, text size and font'**
  String get settingsAppearanceSubtitle;

  /// No description provided for @settingsGameplay.
  ///
  /// In en, this message translates to:
  /// **'Gameplay'**
  String get settingsGameplay;

  /// No description provided for @settingsGameplaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dice and table preferences'**
  String get settingsGameplaySubtitle;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Messages from your campaigns'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @settingsNotificationsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Notifications will arrive with the campaigns.'**
  String get settingsNotificationsComingSoon;

  /// No description provided for @settingsDataPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Data and privacy'**
  String get settingsDataPrivacy;

  /// No description provided for @settingsDataPrivacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Backups and privacy notice'**
  String get settingsDataPrivacySubtitle;

  /// No description provided for @settingsInformation.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get settingsInformation;

  /// No description provided for @settingsInformationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version, news, credits and licences'**
  String get settingsInformationSubtitle;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmail;

  /// No description provided for @accountEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your current email'**
  String get accountEmailSubtitle;

  /// No description provided for @accountEmailVerified.
  ///
  /// In en, this message translates to:
  /// **'verified'**
  String get accountEmailVerified;

  /// No description provided for @accountEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'not verified yet'**
  String get accountEmailNotVerified;

  /// No description provided for @accountPasswordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get accountPasswordCurrent;

  /// No description provided for @accountPasswordNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get accountPasswordNew;

  /// No description provided for @accountPasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get accountPasswordConfirm;

  /// No description provided for @accountPasswordSave.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get accountPasswordSave;

  /// No description provided for @accountPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Done: your new secret word guards the gate.'**
  String get accountPasswordChanged;

  /// No description provided for @accountPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'The current password does not open the gate.'**
  String get accountPasswordWrong;

  /// No description provided for @accountPasswordWeak.
  ///
  /// In en, this message translates to:
  /// **'The new password is too weak: use at least 6 characters.'**
  String get accountPasswordWeak;

  /// No description provided for @accountPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two new passwords do not match.'**
  String get accountPasswordMismatch;

  /// No description provided for @accountPasswordTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a few minutes.'**
  String get accountPasswordTooMany;

  /// No description provided for @accountPasswordGenericError.
  ///
  /// In en, this message translates to:
  /// **'Could not change the password. Try again.'**
  String get accountPasswordGenericError;

  /// No description provided for @accountPasswordGoogleOnly.
  ///
  /// In en, this message translates to:
  /// **'You sign in with Google: your password is managed by your Google account.'**
  String get accountPasswordGoogleOnly;

  /// No description provided for @accountPasswordResetLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot it? Send me a recovery scroll'**
  String get accountPasswordResetLink;

  /// No description provided for @accountPasswordResetSent.
  ///
  /// In en, this message translates to:
  /// **'If the email is registered, a recovery scroll is on its way. Check the spam folder too.'**
  String get accountPasswordResetSent;

  /// No description provided for @accountLinkedEmail.
  ///
  /// In en, this message translates to:
  /// **'Email and password'**
  String get accountLinkedEmail;

  /// No description provided for @accountLinkedGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get accountLinkedGoogle;

  /// No description provided for @accountLinkedActive.
  ///
  /// In en, this message translates to:
  /// **'linked'**
  String get accountLinkedActive;

  /// No description provided for @accountLinkedNotActive.
  ///
  /// In en, this message translates to:
  /// **'not linked'**
  String get accountLinkedNotActive;

  /// No description provided for @accountSessionLastSignIn.
  ///
  /// In en, this message translates to:
  /// **'Last sign-in on this device'**
  String get accountSessionLastSignIn;

  /// No description provided for @accountSessionCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get accountSessionCreated;

  /// No description provided for @accountPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountPassword;

  /// No description provided for @accountPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Change your secret word'**
  String get accountPasswordSubtitle;

  /// No description provided for @accountLinkedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Linked accounts'**
  String get accountLinkedAccounts;

  /// No description provided for @accountLinkedAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Email and Google access'**
  String get accountLinkedAccountsSubtitle;

  /// No description provided for @accountSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get accountSession;

  /// No description provided for @accountSessionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where you are signed in'**
  String get accountSessionSubtitle;

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// No description provided for @accountDeleteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the realm for good'**
  String get accountDeleteSubtitle;

  /// No description provided for @accountDeleteWarning.
  ///
  /// In en, this message translates to:
  /// **'Your profile and your username will be erased for good. This cannot be undone.'**
  String get accountDeleteWarning;

  /// No description provided for @accountDeleteGoogleNote.
  ///
  /// In en, this message translates to:
  /// **'You will confirm with your Google account.'**
  String get accountDeleteGoogleNote;

  /// No description provided for @accountDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account for good'**
  String get accountDeleteButton;

  /// No description provided for @accountDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the realm for good?'**
  String get accountDeleteConfirmTitle;

  /// No description provided for @accountDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your account, profile and username will be deleted. Nothing can bring them back.'**
  String get accountDeleteConfirmBody;

  /// No description provided for @accountDeleteConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get accountDeleteConfirmYes;

  /// No description provided for @accountDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the account. Try again.'**
  String get accountDeleteError;

  /// No description provided for @profileUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get profileUsername;

  /// No description provided for @profileUsernameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your public adventurer name'**
  String get profileUsernameSubtitle;

  /// No description provided for @profileUsernameChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change username'**
  String get profileUsernameChangeTitle;

  /// No description provided for @profileUsernameChanged.
  ///
  /// In en, this message translates to:
  /// **'Done: the heralds now call you by your new name.'**
  String get profileUsernameChanged;

  /// No description provided for @profileUsernameChangeError.
  ///
  /// In en, this message translates to:
  /// **'Could not change the username. Try again.'**
  String get profileUsernameChangeError;

  /// No description provided for @profileUsernameValue.
  ///
  /// In en, this message translates to:
  /// **'@{username}'**
  String profileUsernameValue(String username);

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get profilePhoto;

  /// No description provided for @profilePhotoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile picture'**
  String get profilePhotoSubtitle;

  /// No description provided for @profilePhotoChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture'**
  String get profilePhotoChoose;

  /// No description provided for @profilePhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get profilePhotoRemove;

  /// No description provided for @profilePhotoLimits.
  ///
  /// In en, this message translates to:
  /// **'JPEG, PNG or WebP · resized to 512 px · under 1 MB'**
  String get profilePhotoLimits;

  /// No description provided for @profilePhotoTooBig.
  ///
  /// In en, this message translates to:
  /// **'This picture is too heavy even after resizing: choose a smaller one.'**
  String get profilePhotoTooBig;

  /// No description provided for @profilePhotoError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the portrait. Try again.'**
  String get profilePhotoError;

  /// No description provided for @appearanceTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get appearanceTheme;

  /// No description provided for @appearanceThemeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Light or dark'**
  String get appearanceThemeSubtitle;

  /// No description provided for @appearanceThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceThemeDark;

  /// No description provided for @appearanceThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light (preview)'**
  String get appearanceThemeLight;

  /// No description provided for @appearanceTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get appearanceTextSize;

  /// No description provided for @appearanceTextSizeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Make the scrolls easier to read'**
  String get appearanceTextSizeSubtitle;

  /// No description provided for @appearanceTextSizeValue.
  ///
  /// In en, this message translates to:
  /// **'{percent} %'**
  String appearanceTextSizeValue(int percent);

  /// No description provided for @appearanceDyslexiaFont.
  ///
  /// In en, this message translates to:
  /// **'Dyslexia-friendly font'**
  String get appearanceDyslexiaFont;

  /// No description provided for @appearanceDyslexiaFontSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use Lexend throughout the app'**
  String get appearanceDyslexiaFontSubtitle;

  /// No description provided for @appearanceReduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce animations'**
  String get appearanceReduceMotion;

  /// No description provided for @appearanceReduceMotionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fewer moving effects'**
  String get appearanceReduceMotionSubtitle;

  /// No description provided for @gameplayUnits.
  ///
  /// In en, this message translates to:
  /// **'Units of measure'**
  String get gameplayUnits;

  /// No description provided for @gameplayUnitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Metres or feet'**
  String get gameplayUnitsSubtitle;

  /// No description provided for @gameplaySounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get gameplaySounds;

  /// No description provided for @gameplaySoundsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dice and table sounds'**
  String get gameplaySoundsSubtitle;

  /// No description provided for @gameplayVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get gameplayVibration;

  /// No description provided for @gameplayVibrationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Feel the dice roll'**
  String get gameplayVibrationSubtitle;

  /// No description provided for @gameplayBeginnerMode.
  ///
  /// In en, this message translates to:
  /// **'Beginner mode'**
  String get gameplayBeginnerMode;

  /// No description provided for @gameplayBeginnerModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Extra guidance for new adventurers'**
  String get gameplayBeginnerModeSubtitle;

  /// No description provided for @dataPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get dataPrivacyPolicy;

  /// No description provided for @dataPrivacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'How we keep your data'**
  String get dataPrivacyPolicySubtitle;

  /// No description provided for @dataBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup and export'**
  String get dataBackup;

  /// No description provided for @dataBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save a copy of your characters'**
  String get dataBackupSubtitle;

  /// No description provided for @dataImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get dataImport;

  /// No description provided for @dataImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bring back a saved copy'**
  String get dataImportSubtitle;

  /// No description provided for @infoVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get infoVersion;

  /// No description provided for @infoVersionValue.
  ///
  /// In en, this message translates to:
  /// **'{version} (build {build}) · tap to see what\'s new'**
  String infoVersionValue(String version, String build);

  /// No description provided for @infoNews.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get infoNews;

  /// No description provided for @infoNewsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every version, newest first'**
  String get infoNewsSubtitle;

  /// No description provided for @infoNewsEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · {date}'**
  String infoNewsEntryTitle(String version, String date);

  /// No description provided for @infoCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get infoCredits;

  /// No description provided for @infoCreditsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who forged AtlasLantern'**
  String get infoCreditsSubtitle;

  /// No description provided for @infoCreditsBody.
  ///
  /// In en, this message translates to:
  /// **'AtlasLantern is forged by a small fellowship of players for their own table.\n\nIdea, design, logo, icons and 3D dice: the AtlasLantern team.\n\nBuilt with Flutter and Firebase.'**
  String get infoCreditsBody;

  /// No description provided for @infoLicenses.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get infoLicenses;

  /// No description provided for @infoLicensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Libraries, font and 3D dice'**
  String get infoLicensesSubtitle;

  /// No description provided for @supportBug.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get supportBug;

  /// No description provided for @supportBugSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Something broke? Send a raven to the scribes'**
  String get supportBugSubtitle;

  /// No description provided for @supportBugSubject.
  ///
  /// In en, this message translates to:
  /// **'[AtlasLantern] Problem report'**
  String get supportBugSubject;

  /// No description provided for @supportBugBody.
  ///
  /// In en, this message translates to:
  /// **'What happened?\n\nWhat were you doing just before?\n\nWhat did you expect?'**
  String get supportBugBody;

  /// No description provided for @supportIdea.
  ///
  /// In en, this message translates to:
  /// **'Suggest an idea'**
  String get supportIdea;

  /// No description provided for @supportIdeaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share a spark for the next versions'**
  String get supportIdeaSubtitle;

  /// No description provided for @supportIdeaSubject.
  ///
  /// In en, this message translates to:
  /// **'[AtlasLantern] Idea'**
  String get supportIdeaSubject;

  /// No description provided for @supportIdeaBody.
  ///
  /// In en, this message translates to:
  /// **'My idea:\n\nWhy it would help at the table:'**
  String get supportIdeaBody;

  /// No description provided for @supportNoMailApp.
  ///
  /// In en, this message translates to:
  /// **'No mail app found. Write to {address}'**
  String supportNoMailApp(String address);

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s new in {version}'**
  String whatsNewTitle(String version);

  /// Button closing the What's new panel (fantasy tone).
  ///
  /// In en, this message translates to:
  /// **'Onward!'**
  String get whatsNewClose;

  /// Full privacy notice text. DRAFT to be approved by the owner.
  ///
  /// In en, this message translates to:
  /// **'AtlasLantern privacy notice (draft, 1 December 2026)\n\nWho we are\nAtlasLantern is a free app for tabletop groups, run by [OWNER: TO BE COMPLETED]. Contact: atlaslanternproject@gmail.com.\n\nWhat we collect\n• Your email address and how you sign in (email and password, or Google).\n• Your username and the date your profile was created.\n• In the future, the portrait you choose to upload.\nOn your device only: language, appearance choices, dice mode, \"Stay signed in\" and the last version whose news you have seen.\n\nWhat we never do\nNo advertising, no profiling, no selling of data, no artificial intelligence.\n\nWhere the data lives\nOn Google Firebase services (Authentication, Firestore, Hosting). Google may keep technical logs (for example the IP address) to run the service. Data location: TO BE VERIFIED.\n\nWhy we use it\nTo let you sign in and to show your username to other players. Legal basis: providing the service you ask for.\n\nWho can see it\nOther players can see your username. Only you can see your email and profile (and the owner, when you ask for help).\n\nHow long we keep it\nAs long as you have an account. When you delete it, your profile and username are deleted.\n\nYour rights\nYou can ask to access, correct, delete or receive a copy of your data, and object to its use, by writing to the contact address. You can also complain to your data protection authority.\n\nEmails to support\nIf you write to us, we receive your email address and what you write; the app only adds the version, language and platform.'**
  String get privacyPolicyBody;

  /// Intro text on the Language page.
  ///
  /// In en, this message translates to:
  /// **'Choose the language of AtlasLantern. Your choice is kept on this device.'**
  String get languageIntro;

  /// Name of a language, always written in that language.
  ///
  /// In en, this message translates to:
  /// **'{languageCode, select, it {Italiano} en {English} other {Language}}'**
  String languageName(String languageCode);

  /// Message after saving a new language (fantasy tone).
  ///
  /// In en, this message translates to:
  /// **'Language changed: the scrolls have been rewritten.'**
  String get languageSaved;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'it': return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
