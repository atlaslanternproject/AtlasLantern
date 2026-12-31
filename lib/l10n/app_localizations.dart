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

  /// No description provided for @commonUnderstood.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get commonUnderstood;

  /// Message shown when tapping a feature that is not ready yet (fantasy tone).
  ///
  /// In en, this message translates to:
  /// **'Coming in a future version: the scribes are still at work.'**
  String get commonComingSoon;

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
  /// **'Adventurer name, portrait and bio'**
  String get settingsProfileSubtitle;

  /// No description provided for @profileBio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get profileBio;

  /// No description provided for @profileBioSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A couple of lines about you (up to 150 characters)'**
  String get profileBioSubtitle;

  /// No description provided for @profileBioHint.
  ///
  /// In en, this message translates to:
  /// **'Write your bio'**
  String get profileBioHint;

  /// No description provided for @profileBioSave.
  ///
  /// In en, this message translates to:
  /// **'Save bio'**
  String get profileBioSave;

  /// No description provided for @profileBioSaved.
  ///
  /// In en, this message translates to:
  /// **'Bio saved.'**
  String get profileBioSaved;

  /// No description provided for @profileMainCharacter.
  ///
  /// In en, this message translates to:
  /// **'Main character'**
  String get profileMainCharacter;

  /// No description provided for @profileMainCharacterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The character that represents your profile'**
  String get profileMainCharacterSubtitle;

  /// No description provided for @profileMainCharacterComingSoon.
  ///
  /// In en, this message translates to:
  /// **'It will arrive together with characters.'**
  String get profileMainCharacterComingSoon;

  /// No description provided for @profilePreview.
  ///
  /// In en, this message translates to:
  /// **'Profile preview'**
  String get profilePreview;

  /// No description provided for @profilePreviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How other players see you'**
  String get profilePreviewSubtitle;

  /// Settings card and Language page title.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Settings card subtitle for Language (fantasy tone).
  ///
  /// In en, this message translates to:
  /// **'Choose the language of your scrolls'**
  String get settingsLanguageSubtitle;

  /// No description provided for @regionalLength.
  ///
  /// In en, this message translates to:
  /// **'Distances'**
  String get regionalLength;

  /// No description provided for @regionalWeight.
  ///
  /// In en, this message translates to:
  /// **'Weights'**
  String get regionalWeight;

  /// No description provided for @regionalDate.
  ///
  /// In en, this message translates to:
  /// **'Date format'**
  String get regionalDate;

  /// No description provided for @regionalMeters.
  ///
  /// In en, this message translates to:
  /// **'Metres'**
  String get regionalMeters;

  /// No description provided for @regionalFeet.
  ///
  /// In en, this message translates to:
  /// **'Feet'**
  String get regionalFeet;

  /// No description provided for @regionalKilograms.
  ///
  /// In en, this message translates to:
  /// **'Kilograms'**
  String get regionalKilograms;

  /// No description provided for @regionalPounds.
  ///
  /// In en, this message translates to:
  /// **'Pounds'**
  String get regionalPounds;

  /// No description provided for @regionalExample.
  ///
  /// In en, this message translates to:
  /// **'Example: {value}'**
  String regionalExample(String value);

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, text, navigation and motion'**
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
  /// **'In-app notices and, later, from your campaigns'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @notifyWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new after an update'**
  String get notifyWhatsNew;

  /// No description provided for @notifyWhatsNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shows once what changed in the new version'**
  String get notifyWhatsNewSubtitle;

  /// No description provided for @notifyUpdate.
  ///
  /// In en, this message translates to:
  /// **'New version available'**
  String get notifyUpdate;

  /// No description provided for @notifyUpdateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'On the website, tells you when a newer version is ready to load'**
  String get notifyUpdateSubtitle;

  /// No description provided for @notifyPush.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get notifyPush;

  /// No description provided for @notifyPushSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sessions and campaign messages'**
  String get notifyPushSubtitle;

  /// No description provided for @notifySecurityEmails.
  ///
  /// In en, this message translates to:
  /// **'Security emails'**
  String get notifySecurityEmails;

  /// No description provided for @notifySecurityEmailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Email verification, forgotten password and email change always arrive: they protect your account'**
  String get notifySecurityEmailsSubtitle;

  /// No description provided for @updateNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'New version available'**
  String get updateNoticeTitle;

  /// No description provided for @updateNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'A newer version of AtlasLantern is ready. Reload to use it: your saved choices stay.'**
  String get updateNoticeBody;

  /// No description provided for @updateNoticeLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateNoticeLater;

  /// No description provided for @updateNoticeReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get updateNoticeReload;

  /// No description provided for @settingsDataPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Data and privacy'**
  String get settingsDataPrivacy;

  /// No description provided for @settingsDataPrivacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your data, backups and privacy notice'**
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

  /// No description provided for @settingsAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get settingsAccessibility;

  /// No description provided for @settingsAccessibilitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Font, colours and contrast'**
  String get settingsAccessibilitySubtitle;

  /// No description provided for @accessibilityColorBlind.
  ///
  /// In en, this message translates to:
  /// **'Colour blindness'**
  String get accessibilityColorBlind;

  /// No description provided for @accessibilityColorBlindSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Suitable palette: symbols always stay next to colors'**
  String get accessibilityColorBlindSubtitle;

  /// No description provided for @colorSampleSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get colorSampleSuccess;

  /// No description provided for @colorSampleError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get colorSampleError;

  /// No description provided for @colorSampleWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get colorSampleWarning;

  /// No description provided for @colorSampleRare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get colorSampleRare;

  /// No description provided for @colorSampleChoice.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get colorSampleChoice;

  /// No description provided for @colorSamplesLater.
  ///
  /// In en, this message translates to:
  /// **'Damage types, rarities and schools of magic will appear here with the compendium.'**
  String get colorSamplesLater;

  /// No description provided for @accessibilityImagesUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Images loaded from outside (maps, portraits) are not changed.'**
  String get accessibilityImagesUnchanged;

  /// No description provided for @accessibilityHighContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get accessibilityHighContrast;

  /// No description provided for @accessibilityHighContrastSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stronger text and borders'**
  String get accessibilityHighContrastSubtitle;

  /// No description provided for @accessibilityVisionNone.
  ///
  /// In en, this message translates to:
  /// **'None (standard colors)'**
  String get accessibilityVisionNone;

  /// No description provided for @accessibilityVisionProtanopia.
  ///
  /// In en, this message translates to:
  /// **'Protanopia (red hard to see)'**
  String get accessibilityVisionProtanopia;

  /// No description provided for @accessibilityVisionDeuteranopia.
  ///
  /// In en, this message translates to:
  /// **'Deuteranopia (green hard to see)'**
  String get accessibilityVisionDeuteranopia;

  /// No description provided for @accessibilityVisionTritanopia.
  ///
  /// In en, this message translates to:
  /// **'Tritanopia (blue and yellow hard to see)'**
  String get accessibilityVisionTritanopia;

  /// No description provided for @accessibilityVisionAchromatopsia.
  ///
  /// In en, this message translates to:
  /// **'Achromatopsia (no colors)'**
  String get accessibilityVisionAchromatopsia;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// No description provided for @diceLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked die'**
  String get diceLocked;

  /// No description provided for @settingsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get settingsSearchHint;

  /// No description provided for @settingsSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get settingsSearchClear;

  /// No description provided for @settingsSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching settings.'**
  String get settingsSearchEmpty;

  /// No description provided for @settingsReset.
  ///
  /// In en, this message translates to:
  /// **'Restore default settings'**
  String get settingsReset;

  /// No description provided for @settingsResetBody.
  ///
  /// In en, this message translates to:
  /// **'Appearance, accessibility and gameplay go back to how they were at the start. Language, account and profile stay as they are.'**
  String get settingsResetBody;

  /// No description provided for @settingsResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get settingsResetConfirm;

  /// No description provided for @settingsResetDone.
  ///
  /// In en, this message translates to:
  /// **'Settings restored.'**
  String get settingsResetDone;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmail;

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
  /// **'Sign-in methods'**
  String get accountLinkedAccounts;

  /// No description provided for @accountLinkedAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Email and password, Google, Discord'**
  String get accountLinkedAccountsSubtitle;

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

  /// No description provided for @accountDates.
  ///
  /// In en, this message translates to:
  /// **'Account created on {created} · Last sign-in {last}'**
  String accountDates(String created, String last);

  /// No description provided for @accountEmailNew.
  ///
  /// In en, this message translates to:
  /// **'New email'**
  String get accountEmailNew;

  /// No description provided for @accountEmailChange.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get accountEmailChange;

  /// No description provided for @accountEmailChangeSent.
  ///
  /// In en, this message translates to:
  /// **'We wrote to {email}: open the link to confirm. Until then your current email stays valid.'**
  String accountEmailChangeSent(String email);

  /// No description provided for @accountEmailNeedsPassword.
  ///
  /// In en, this message translates to:
  /// **'To change your email, first add a password under \"Sign-in methods\".'**
  String get accountEmailNeedsPassword;

  /// No description provided for @accountLinkedDiscord.
  ///
  /// In en, this message translates to:
  /// **'Discord'**
  String get accountLinkedDiscord;

  /// No description provided for @accountMethodAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get accountMethodAdd;

  /// No description provided for @accountMethodRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get accountMethodRemove;

  /// No description provided for @accountMethodAddPassword.
  ///
  /// In en, this message translates to:
  /// **'Add the password'**
  String get accountMethodAddPassword;

  /// No description provided for @accountMethodLast.
  ///
  /// In en, this message translates to:
  /// **'It is your only sign-in method: add another one before removing it.'**
  String get accountMethodLast;

  /// No description provided for @accountMethodRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {method}?'**
  String accountMethodRemoveTitle(String method);

  /// No description provided for @accountMethodRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'You will no longer be able to sign in with {method}. The other methods stay active.'**
  String accountMethodRemoveBody(String method);

  /// No description provided for @accountMethodAdded.
  ///
  /// In en, this message translates to:
  /// **'Done: you can now also sign in with {method}.'**
  String accountMethodAdded(String method);

  /// No description provided for @accountMethodRemoved.
  ///
  /// In en, this message translates to:
  /// **'Done: {method} is no longer linked.'**
  String accountMethodRemoved(String method);

  /// No description provided for @accountDiscordComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Discord sign-in is coming soon: it first needs a service on the Atlas server.'**
  String get accountDiscordComingSoon;

  /// No description provided for @accountErrOtherProfile.
  ///
  /// In en, this message translates to:
  /// **'It already belongs to another Atlas profile: sign in with that one.'**
  String get accountErrOtherProfile;

  /// No description provided for @accountErrInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email: check it and try again.'**
  String get accountErrInvalidEmail;

  /// No description provided for @accountErrSameEmail.
  ///
  /// In en, this message translates to:
  /// **'That is already your current email.'**
  String get accountErrSameEmail;

  /// No description provided for @accountErrRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'For your safety, sign out, sign back in and try again.'**
  String get accountErrRecentLogin;

  /// No description provided for @accountErrPopupBlocked.
  ///
  /// In en, this message translates to:
  /// **'The browser blocked the window: allow pop-ups and try again.'**
  String get accountErrPopupBlocked;

  /// No description provided for @accountErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again shortly.'**
  String get accountErrGeneric;

  /// No description provided for @discordErrCancelled.
  ///
  /// In en, this message translates to:
  /// **'Discord sign-in cancelled.'**
  String get discordErrCancelled;

  /// No description provided for @discordErrInvalidReturn.
  ///
  /// In en, this message translates to:
  /// **'The return from Discord is not valid: try again from the button.'**
  String get discordErrInvalidReturn;

  /// No description provided for @discordErrEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email already belongs to an Atlas profile: sign in the usual way and link Discord in Settings > Account.'**
  String get discordErrEmailTaken;

  /// No description provided for @accountSignOutAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all devices?'**
  String get accountSignOutAllTitle;

  /// No description provided for @accountSignOutAllBody.
  ///
  /// In en, this message translates to:
  /// **'Your session ends on phones, tablets and computers (within one hour at most). You will need to sign in again here too.'**
  String get accountSignOutAllBody;

  /// No description provided for @accountSignOutAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere'**
  String get accountSignOutAllConfirm;

  /// No description provided for @accountSignOutAll.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all devices'**
  String get accountSignOutAll;

  /// No description provided for @accountSignOutAllSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ends your session on phones, tablets and computers'**
  String get accountSignOutAllSubtitle;

  /// No description provided for @accountSignOutAllComingSoon.
  ///
  /// In en, this message translates to:
  /// **'It will arrive together with the service on the Atlas server.'**
  String get accountSignOutAllComingSoon;

  /// No description provided for @commonComingSoonShort.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get commonComingSoonShort;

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
  /// **'Square crop · saved as 512 px JPEG · under 1 MB'**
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
  /// **'Dark, light or like the device'**
  String get appearanceThemeSubtitle;

  /// No description provided for @appearanceThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceThemeDark;

  /// No description provided for @appearanceThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceThemeLight;

  /// No description provided for @appearanceThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as the device'**
  String get appearanceThemeSystem;

  /// No description provided for @appearanceNavigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get appearanceNavigation;

  /// No description provided for @appearanceNavigationSide.
  ///
  /// In en, this message translates to:
  /// **'Side bar'**
  String get appearanceNavigationSide;

  /// No description provided for @appearanceNavigationBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom bar'**
  String get appearanceNavigationBottom;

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

  /// No description provided for @appearanceTexture.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get appearanceTexture;

  /// No description provided for @appearanceTextureParchment.
  ///
  /// In en, this message translates to:
  /// **'Parchment'**
  String get appearanceTextureParchment;

  /// No description provided for @appearanceTextureStone.
  ///
  /// In en, this message translates to:
  /// **'Stone'**
  String get appearanceTextureStone;

  /// No description provided for @appearanceTextureNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get appearanceTextureNone;

  /// No description provided for @previewLabel.
  ///
  /// In en, this message translates to:
  /// **'Preview of the current choices'**
  String get previewLabel;

  /// No description provided for @previewPending.
  ///
  /// In en, this message translates to:
  /// **'Preview: changes apply only after Confirm.'**
  String get previewPending;

  /// No description provided for @previewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewTitle;

  /// No description provided for @previewCardTitle.
  ///
  /// In en, this message translates to:
  /// **'The Lazy Dragon Tavern'**
  String get previewCardTitle;

  /// No description provided for @previewCardBody.
  ///
  /// In en, this message translates to:
  /// **'Perception check'**
  String get previewCardBody;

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

  /// No description provided for @feedbackVibrationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A different pattern for each moment of play'**
  String get feedbackVibrationSubtitle;

  /// No description provided for @feedbackSoundsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Off by default: choose which ones to hear'**
  String get feedbackSoundsSubtitle;

  /// No description provided for @feedbackAllVibrations.
  ///
  /// In en, this message translates to:
  /// **'All vibrations'**
  String get feedbackAllVibrations;

  /// No description provided for @feedbackAllSounds.
  ///
  /// In en, this message translates to:
  /// **'All sounds'**
  String get feedbackAllSounds;

  /// No description provided for @feedbackOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get feedbackOn;

  /// No description provided for @feedbackOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get feedbackOff;

  /// No description provided for @feedbackCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical hit'**
  String get feedbackCritical;

  /// No description provided for @feedbackCriticalPattern.
  ///
  /// In en, this message translates to:
  /// **'Two strong pulses'**
  String get feedbackCriticalPattern;

  /// No description provided for @feedbackFumble.
  ///
  /// In en, this message translates to:
  /// **'Critical failure'**
  String get feedbackFumble;

  /// No description provided for @feedbackFumblePattern.
  ///
  /// In en, this message translates to:
  /// **'One long buzz'**
  String get feedbackFumblePattern;

  /// No description provided for @feedbackDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage taken'**
  String get feedbackDamage;

  /// No description provided for @feedbackDamagePattern.
  ///
  /// In en, this message translates to:
  /// **'Three medium pulses'**
  String get feedbackDamagePattern;

  /// No description provided for @feedbackTap.
  ///
  /// In en, this message translates to:
  /// **'Confirmations and buttons'**
  String get feedbackTap;

  /// No description provided for @feedbackTapPattern.
  ///
  /// In en, this message translates to:
  /// **'One light tap'**
  String get feedbackTapPattern;

  /// No description provided for @feedbackSoundPattern.
  ///
  /// In en, this message translates to:
  /// **'Dedicated sound'**
  String get feedbackSoundPattern;

  /// No description provided for @feedbackTry.
  ///
  /// In en, this message translates to:
  /// **'Try: {name}'**
  String feedbackTry(String name);

  /// No description provided for @feedbackFutureTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get feedbackFutureTurn;

  /// No description provided for @feedbackFutureLevelUp.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get feedbackFutureLevelUp;

  /// No description provided for @feedbackFutureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Coming with campaigns and characters'**
  String get feedbackFutureSubtitle;

  /// No description provided for @feedbackVibrationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This device can\'t vibrate (computer, Windows app, iPhone from the website). Your choices stay saved for when you use your phone.'**
  String get feedbackVibrationUnavailable;

  /// No description provided for @feedbackSoundsLater.
  ///
  /// In en, this message translates to:
  /// **'Sounds will arrive once the files are chosen: meanwhile you can already decide which ones you want.'**
  String get feedbackSoundsLater;

  /// No description provided for @gameplayVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get gameplayVibration;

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

  /// No description provided for @gameplayAnimation.
  ///
  /// In en, this message translates to:
  /// **'Dice animation'**
  String get gameplayAnimation;

  /// No description provided for @gameplayAnimation3d.
  ///
  /// In en, this message translates to:
  /// **'3D'**
  String get gameplayAnimation3d;

  /// No description provided for @gameplayAnimation3dSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The 3D die spins before the result'**
  String get gameplayAnimation3dSubtitle;

  /// No description provided for @gameplayAnimationFast2d.
  ///
  /// In en, this message translates to:
  /// **'Fast 2D'**
  String get gameplayAnimationFast2d;

  /// No description provided for @gameplayAnimationFast2dSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quick numbers, light on every device'**
  String get gameplayAnimationFast2dSubtitle;

  /// No description provided for @applyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply?'**
  String get applyConfirmTitle;

  /// No description provided for @applyConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyConfirmButton;

  /// No description provided for @rollModifier.
  ///
  /// In en, this message translates to:
  /// **'Modifier'**
  String get rollModifier;

  /// No description provided for @rollModifierDown.
  ///
  /// In en, this message translates to:
  /// **'Lower the modifier by 1'**
  String get rollModifierDown;

  /// No description provided for @rollModifierUp.
  ///
  /// In en, this message translates to:
  /// **'Raise the modifier by 1'**
  String get rollModifierUp;

  /// No description provided for @rollPhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical die'**
  String get rollPhysical;

  /// No description provided for @rollCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical!'**
  String get rollCritical;

  /// No description provided for @rollFumble.
  ///
  /// In en, this message translates to:
  /// **'Critical failure'**
  String get rollFumble;

  /// No description provided for @rollModeAdvantage.
  ///
  /// In en, this message translates to:
  /// **'With advantage'**
  String get rollModeAdvantage;

  /// No description provided for @rollModeDisadvantage.
  ///
  /// In en, this message translates to:
  /// **'With disadvantage'**
  String get rollModeDisadvantage;

  /// No description provided for @rollSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get rollSuccess;

  /// No description provided for @rollFailure.
  ///
  /// In en, this message translates to:
  /// **'Failure'**
  String get rollFailure;

  /// No description provided for @rollOutcomeVsDc.
  ///
  /// In en, this message translates to:
  /// **'Against DC {dc}: {outcome}'**
  String rollOutcomeVsDc(int dc, String outcome);

  /// No description provided for @rollDevTitle.
  ///
  /// In en, this message translates to:
  /// **'Engine test (developer)'**
  String get rollDevTitle;

  /// No description provided for @rollModeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get rollModeNormal;

  /// No description provided for @rollModeAdvantageShort.
  ///
  /// In en, this message translates to:
  /// **'Advantage'**
  String get rollModeAdvantageShort;

  /// No description provided for @rollModeDisadvantageShort.
  ///
  /// In en, this message translates to:
  /// **'Disadvantage'**
  String get rollModeDisadvantageShort;

  /// No description provided for @rollDc.
  ///
  /// In en, this message translates to:
  /// **'DC'**
  String get rollDc;

  /// No description provided for @rollDcNone.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get rollDcNone;

  /// No description provided for @rollDcDown.
  ///
  /// In en, this message translates to:
  /// **'Lower the DC'**
  String get rollDcDown;

  /// No description provided for @rollDcUp.
  ///
  /// In en, this message translates to:
  /// **'Raise the DC'**
  String get rollDcUp;

  /// No description provided for @rollDcHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden DC (as the DM may choose)'**
  String get rollDcHidden;

  /// No description provided for @rollDcHiddenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The result shows only Success or Failure'**
  String get rollDcHiddenSubtitle;

  /// No description provided for @rollDevConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions of the roller (ability check)'**
  String get rollDevConditions;

  /// No description provided for @rollSemantic.
  ///
  /// In en, this message translates to:
  /// **'{dice} roll: {detail}. {tag}'**
  String rollSemantic(String dice, String detail, String tag);

  /// No description provided for @rollHistory.
  ///
  /// In en, this message translates to:
  /// **'Roll history'**
  String get rollHistory;

  /// No description provided for @rollHistoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No saved rolls} =1{1 roll, on this device only} other{{count} rolls, on this device only}}'**
  String rollHistoryCount(int count);

  /// No description provided for @rollHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rolls yet. Try a roll above.'**
  String get rollHistoryEmpty;

  /// No description provided for @rollHistoryClear.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get rollHistoryClear;

  /// No description provided for @rollHistoryClearBody.
  ///
  /// In en, this message translates to:
  /// **'The rolls saved on this device will be deleted.'**
  String get rollHistoryClearBody;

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
  /// **'A copy of your characters (coming with characters)'**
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

  /// No description provided for @dataWhatWeStore.
  ///
  /// In en, this message translates to:
  /// **'What we store and where'**
  String get dataWhatWeStore;

  /// No description provided for @dataWhatWeStoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'In plain words'**
  String get dataWhatWeStoreSubtitle;

  /// No description provided for @dataWhatWeStoreBody.
  ///
  /// In en, this message translates to:
  /// **'On the server (Google Firebase, in the European Union):\n• email and how you sign in (password, Google or Discord);\n• username, profile creation date and portrait, if you upload one;\n• your characters, with the text you write and their portraits, if you upload them (only you can see them);\n• your preferences: language, appearance, accessibility, gameplay, alerts and dice mode (so you find them on every device).\n\nOnly on this device:\n• the draft of the character you are creating;\n• navigation, vibration and sounds;\n• roll history, cached images and \"Stay signed in\".\n\nNo ads, no selling of data, no artificial intelligence.'**
  String get dataWhatWeStoreBody;

  /// No description provided for @dataExport.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get dataExport;

  /// No description provided for @dataExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A file with your account, profile and the choices on this device'**
  String get dataExportSubtitle;

  /// No description provided for @dataExportBusy.
  ///
  /// In en, this message translates to:
  /// **'Preparing the file…'**
  String get dataExportBusy;

  /// No description provided for @dataExportSaved.
  ///
  /// In en, this message translates to:
  /// **'File saved: {file}'**
  String dataExportSaved(String file);

  /// No description provided for @dataExportCopied.
  ///
  /// In en, this message translates to:
  /// **'On phones the file can\'t be saved yet: your data was copied to the clipboard, paste it into a note or an email.'**
  String get dataExportCopied;

  /// No description provided for @dataExportFailed.
  ///
  /// In en, this message translates to:
  /// **'I can\'t prepare the file. Check your connection and try again.'**
  String get dataExportFailed;

  /// No description provided for @dataDevice.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get dataDevice;

  /// No description provided for @dataDeviceSpace.
  ///
  /// In en, this message translates to:
  /// **'Space used: {kb} KB'**
  String dataDeviceSpace(String kb);

  /// No description provided for @dataDevicePrefs.
  ///
  /// In en, this message translates to:
  /// **'Preferences (appearance, language, gameplay, notifications)'**
  String get dataDevicePrefs;

  /// No description provided for @dataDeviceHistory.
  ///
  /// In en, this message translates to:
  /// **'Roll history'**
  String get dataDeviceHistory;

  /// No description provided for @dataDeviceImages.
  ///
  /// In en, this message translates to:
  /// **'Images in memory (portraits)'**
  String get dataDeviceImages;

  /// No description provided for @dataSizeKb.
  ///
  /// In en, this message translates to:
  /// **'{kb} KB'**
  String dataSizeKb(String kb);

  /// No description provided for @dataDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'Preferences and roll history take little space; your preferences also have a copy on your account. \"Clear cache\" frees images already loaded (like portraits): your choices and data stay.'**
  String get dataDeviceBody;

  /// No description provided for @dataOnline.
  ///
  /// In en, this message translates to:
  /// **'Online: your data is up to date'**
  String get dataOnline;

  /// No description provided for @dataOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline: some features wait for a connection'**
  String get dataOffline;

  /// No description provided for @dataClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get dataClearCache;

  /// No description provided for @dataCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared.'**
  String get dataCacheCleared;

  /// No description provided for @dataTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get dataTerms;

  /// No description provided for @dataTermsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The rules for using AtlasLantern'**
  String get dataTermsSubtitle;

  /// No description provided for @dataOfflineCompendium.
  ///
  /// In en, this message translates to:
  /// **'Offline compendium'**
  String get dataOfflineCompendium;

  /// No description provided for @dataOfflineCompendiumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download the compendium to use it without a connection'**
  String get dataOfflineCompendiumSubtitle;

  /// No description provided for @dataTrash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get dataTrash;

  /// No description provided for @dataTrashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What you delete stays here for 30 days'**
  String get dataTrashSubtitle;

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'AtlasLantern terms of use (draft, 3 December 2026)\n\nWhat it is\nAtlasLantern is a free app that helps groups play tabletop role-playing games in person. It does not replace the table: decisions stay with the players and the DM.\n\nYour account\nYou are responsible for your account and what you write. Choose a respectful username. You can delete your account at any time from Settings > Account.\n\nFair use\nDo not use the app to harass others, for illegal content or to try to break its security.\n\nGame content\nThe base rules come from the System Reference Document 5.2 (CC-BY-4.0). AtlasLantern is not affiliated with Wizards of the Coast.\n\nAs is\nThe app is offered for free and as is: we do our best, but there may be errors or interruptions.\n\nChanges\nIf these terms change, we will say so in What\'s new.\n\nContact\natlaslanternproject@gmail.com'**
  String get termsBody;

  /// No description provided for @dataPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get dataPermissions;

  /// No description provided for @dataPermissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gallery, camera and what the app uses'**
  String get dataPermissionsSubtitle;

  /// No description provided for @permissionsIntro.
  ///
  /// In en, this message translates to:
  /// **'AtlasLantern asks for a permission only when needed and only after explaining what it is for. You can change your mind at any time.'**
  String get permissionsIntro;

  /// No description provided for @permissionsPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos and gallery'**
  String get permissionsPhotos;

  /// No description provided for @permissionsPhotosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used to choose your portrait'**
  String get permissionsPhotosSubtitle;

  /// No description provided for @permissionsPhotosBody.
  ///
  /// In en, this message translates to:
  /// **'When you choose a picture, your phone\'s gallery opens (on the website, the browser\'s file window). The app only sees the picture you pick, not the others. You can crop it before saving; it is saved as a small JPEG (under 1 MB).'**
  String get permissionsPhotosBody;

  /// No description provided for @permissionsCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get permissionsCamera;

  /// No description provided for @permissionsCameraSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used to take your portrait'**
  String get permissionsCameraSubtitle;

  /// No description provided for @permissionsCameraBody.
  ///
  /// In en, this message translates to:
  /// **'If you choose \"Camera\", the camera app opens for a single photo. The app does not record video and never uses the camera at any other time. On a computer the browser opens the file chooser instead.'**
  String get permissionsCameraBody;

  /// No description provided for @permissionsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionsNotifications;

  /// No description provided for @permissionsNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Not used for now'**
  String get permissionsNotificationsSubtitle;

  /// No description provided for @permissionsNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'AtlasLantern does not send notifications at the moment. If they are needed in the future (for example for sessions), we will ask you first.'**
  String get permissionsNotificationsBody;

  /// No description provided for @permissionsLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get permissionsLocation;

  /// No description provided for @permissionsLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Not used'**
  String get permissionsLocationSubtitle;

  /// No description provided for @permissionsLocationBody.
  ///
  /// In en, this message translates to:
  /// **'AtlasLantern does not use your location.'**
  String get permissionsLocationBody;

  /// No description provided for @permissionsReenable.
  ///
  /// In en, this message translates to:
  /// **'If you denied a permission'**
  String get permissionsReenable;

  /// No description provided for @permissionsReenableBody.
  ///
  /// In en, this message translates to:
  /// **'Android: phone Settings → Apps → AtlasLantern → Permissions.\niPhone: Settings → AtlasLantern → Photos / Camera.\nWebsite: padlock icon next to the address → Site permissions.'**
  String get permissionsReenableBody;

  /// No description provided for @permissionsVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get permissionsVibration;

  /// No description provided for @permissionsVibrationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used when you roll dice'**
  String get permissionsVibrationSubtitle;

  /// No description provided for @permissionsVibrationBody.
  ///
  /// In en, this message translates to:
  /// **'A short vibration on each roll, stronger on crits and fumbles. Turn it off in Settings > Gameplay > Vibration.'**
  String get permissionsVibrationBody;

  /// No description provided for @permissionsOpenDevice.
  ///
  /// In en, this message translates to:
  /// **'Open device settings'**
  String get permissionsOpenDevice;

  /// No description provided for @permissionsOpenDeviceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'To grant or remove AtlasLantern\'s permissions'**
  String get permissionsOpenDeviceSubtitle;

  /// No description provided for @permissionsBrowserLock.
  ///
  /// In en, this message translates to:
  /// **'On the website: lock icon next to the address → Site permissions'**
  String get permissionsBrowserLock;

  /// No description provided for @permStateGranted.
  ///
  /// In en, this message translates to:
  /// **'Allowed by the browser'**
  String get permStateGranted;

  /// No description provided for @permStateDenied.
  ///
  /// In en, this message translates to:
  /// **'Blocked by the browser'**
  String get permStateDenied;

  /// No description provided for @permStatePrompt.
  ///
  /// In en, this message translates to:
  /// **'The browser will ask only if needed'**
  String get permStatePrompt;

  /// No description provided for @permStateUnknown.
  ///
  /// In en, this message translates to:
  /// **'The browser doesn\'t show the status'**
  String get permStateUnknown;

  /// No description provided for @permStatePicker.
  ///
  /// In en, this message translates to:
  /// **'No permission: you pick the image from the system window'**
  String get permStatePicker;

  /// No description provided for @permStateFileWindow.
  ///
  /// In en, this message translates to:
  /// **'No permission: you pick the file from the browser window'**
  String get permStateFileWindow;

  /// No description provided for @permStateAskedWhenUsed.
  ///
  /// In en, this message translates to:
  /// **'Asked only when you take a photo'**
  String get permStateAskedWhenUsed;

  /// No description provided for @permStateNotUsed.
  ///
  /// In en, this message translates to:
  /// **'Not used'**
  String get permStateNotUsed;

  /// No description provided for @permStateNoneNeeded.
  ///
  /// In en, this message translates to:
  /// **'No permission needed'**
  String get permStateNoneNeeded;

  /// No description provided for @permStateBrowserDepends.
  ///
  /// In en, this message translates to:
  /// **'Depends on the browser: most computers don\'t vibrate'**
  String get permStateBrowserDepends;

  /// No description provided for @imageSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture'**
  String get imageSourceTitle;

  /// No description provided for @imageSourceBodyPhone.
  ///
  /// In en, this message translates to:
  /// **'You can take it from the gallery or shoot it with the camera. Your phone may ask for permission: it is only for this picture. You can crop it afterwards.'**
  String get imageSourceBodyPhone;

  /// No description provided for @imageSourceBodyWeb.
  ///
  /// In en, this message translates to:
  /// **'The browser will open a window to choose a file (on a phone you can also take a photo). You can crop it afterwards.'**
  String get imageSourceBodyWeb;

  /// No description provided for @imageSourceGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get imageSourceGallery;

  /// No description provided for @imageSourceCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get imageSourceCamera;

  /// No description provided for @imagePermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get imagePermissionDeniedTitle;

  /// No description provided for @imagePermissionDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Without the permission we cannot open the gallery or the camera. You can turn it back on in your phone settings: Settings → Apps → AtlasLantern → Permissions (on iPhone: Settings → AtlasLantern). The steps are also in Data and privacy → Permissions.'**
  String get imagePermissionDeniedBody;

  /// No description provided for @imagePickError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the picture. Try again.'**
  String get imagePickError;

  /// No description provided for @imageCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop the picture'**
  String get imageCropTitle;

  /// No description provided for @imageCropHint.
  ///
  /// In en, this message translates to:
  /// **'Move and zoom the picture, then choose the area'**
  String get imageCropHint;

  /// No description provided for @imageCropError.
  ///
  /// In en, this message translates to:
  /// **'Could not crop the picture. Try another one.'**
  String get imageCropError;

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
  /// **'AtlasLantern is forged by a small company of players for their own table.\n\nIdea, design, logo and icons: Team AtlasLantern.\n\nRules (CC-BY-4.0):\nQuest\'opera include materiale tratto dal System Reference Document 5.2.1 (\"SRD 5.2.1\") di Wizards of the Coast LLC, disponibile all\'indirizzo https://www.dndbeyond.com/srd. Il SRD 5.2.1 è concesso in licenza ai sensi della licenza di attribuzione 4.0 Internazionale di Creative Commons, disponibile all\'indirizzo https://creativecommons.org/licenses/by/4.0/legalcode.\nThis work includes material from the System Reference Document 5.2.1 (“SRD 5.2.1”) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. The SRD 5.2.1 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.\nUnofficial translation: the Italian SRD 5.2.1 does not contain the example uses of the Stealth and Survival skills. Their Italian texts are a translation by Team AtlasLantern from the English SRD 5.2.1.\n\nAtlasLantern is not affiliated with or endorsed by Wizards of the Coast.\n\n3D dice: \"Dungeons and Dragons Dice Set\" by JayDesigns3D (https://sketchfab.com/JayDesigns), https://sketchfab.com/3d-models/dungeons-and-dragons-dice-set-163950cff9694fe1a686d22fe7737236, CC Attribution 4.0 license (https://creativecommons.org/licenses/by/4.0/). Modified for AtlasLantern (colours and numbers).\n\nFonts: Alegreya, Cinzel and Lexend, SIL Open Font License 1.1.\n\nMade with Flutter and Firebase; the libraries used are listed in Licenses.'**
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

  /// No description provided for @infoVersionDated.
  ///
  /// In en, this message translates to:
  /// **'{version} (build {build}) · {date} · tap for what\'s new'**
  String infoVersionDated(String version, String build, String date);

  /// No description provided for @infoFaq.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get infoFaq;

  /// No description provided for @infoFaqSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answers to the most common questions'**
  String get infoFaqSubtitle;

  /// No description provided for @faqTapToRead.
  ///
  /// In en, this message translates to:
  /// **'Tap to read the answer'**
  String get faqTapToRead;

  /// No description provided for @infoContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get infoContact;

  /// No description provided for @supportSecurity.
  ///
  /// In en, this message translates to:
  /// **'Report a security issue'**
  String get supportSecurity;

  /// No description provided for @supportSecuritySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Found a weak spot? Tell us privately'**
  String get supportSecuritySubtitle;

  /// No description provided for @supportSecuritySubject.
  ///
  /// In en, this message translates to:
  /// **'[AtlasLantern] Security'**
  String get supportSecuritySubject;

  /// No description provided for @supportSecurityBody.
  ///
  /// In en, this message translates to:
  /// **'What you found:\n\nHow to repeat it:\n\nWhat could happen:'**
  String get supportSecurityBody;

  /// No description provided for @supportSecurityWarning.
  ///
  /// In en, this message translates to:
  /// **'Never write passwords or codes: they are not needed.'**
  String get supportSecurityWarning;

  /// No description provided for @supportPrepareEmail.
  ///
  /// In en, this message translates to:
  /// **'Prepare the email'**
  String get supportPrepareEmail;

  /// No description provided for @devMode.
  ///
  /// In en, this message translates to:
  /// **'Developer mode'**
  String get devMode;

  /// No description provided for @devModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check tools for the app developer'**
  String get devModeSubtitle;

  /// No description provided for @devModeOff.
  ///
  /// In en, this message translates to:
  /// **'Developer mode is off.'**
  String get devModeOff;

  /// No description provided for @devModeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Developer mode will come once the server check is active.'**
  String get devModeComingSoon;

  /// No description provided for @devModeDenied.
  ///
  /// In en, this message translates to:
  /// **'Developer mode is reserved for the team.'**
  String get devModeDenied;

  /// No description provided for @devTechInfo.
  ///
  /// In en, this message translates to:
  /// **'Technical information'**
  String get devTechInfo;

  /// No description provided for @devTechInfoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version, platform, screen and switches'**
  String get devTechInfoSubtitle;

  /// No description provided for @devGrid.
  ///
  /// In en, this message translates to:
  /// **'Layout grid'**
  String get devGrid;

  /// No description provided for @devGridSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lines every 8 px, stronger every 48 px (touch targets)'**
  String get devGridSubtitle;

  /// No description provided for @devTestWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'Test: What\'s new'**
  String get devTestWhatsNew;

  /// No description provided for @devTestCritical.
  ///
  /// In en, this message translates to:
  /// **'Test: critical roll'**
  String get devTestCritical;

  /// No description provided for @devTestFumble.
  ///
  /// In en, this message translates to:
  /// **'Test: critical failure'**
  String get devTestFumble;

  /// No description provided for @devTestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shows the element without changing data'**
  String get devTestSubtitle;

  /// No description provided for @devDice3d.
  ///
  /// In en, this message translates to:
  /// **'Prototype: drawn 3D dice'**
  String get devDice3d;

  /// No description provided for @devDice3dSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Roll across the whole screen, with the result on the face. The normal roll does not change.'**
  String get devDice3dSubtitle;

  /// No description provided for @devDice3dResult.
  ///
  /// In en, this message translates to:
  /// **'{dice}: {value}'**
  String devDice3dResult(String dice, int value);

  /// No description provided for @devDice3dClose.
  ///
  /// In en, this message translates to:
  /// **'Tap to close'**
  String get devDice3dClose;

  /// No description provided for @devCompendiumReview.
  ///
  /// In en, this message translates to:
  /// **'Compendium review'**
  String get devCompendiumReview;

  /// No description provided for @devCompendiumReviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check drafts one by one: everyone sees only what you approve'**
  String get devCompendiumReviewSubtitle;

  /// No description provided for @reviewFilterToReview.
  ///
  /// In en, this message translates to:
  /// **'To review'**
  String get reviewFilterToReview;

  /// No description provided for @reviewFilterApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get reviewFilterApproved;

  /// No description provided for @reviewFilterToFix.
  ///
  /// In en, this message translates to:
  /// **'To fix'**
  String get reviewFilterToFix;

  /// No description provided for @reviewFilterAll.
  ///
  /// In en, this message translates to:
  /// **'all'**
  String get reviewFilterAll;

  /// No description provided for @reviewFilterSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get reviewFilterSource;

  /// No description provided for @reviewSourceName.
  ///
  /// In en, this message translates to:
  /// **'{source, select, srd52{SRD 5.2} privato{Private} homebrew{Homebrew} other{{source}}}'**
  String reviewSourceName(String source);

  /// No description provided for @reviewFilterClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get reviewFilterClass;

  /// No description provided for @reviewFilterMissingIt.
  ///
  /// In en, this message translates to:
  /// **'Italian text missing'**
  String get reviewFilterMissingIt;

  /// No description provided for @reviewFilterType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get reviewFilterType;

  /// No description provided for @reviewApproveAll.
  ///
  /// In en, this message translates to:
  /// **'Approve all filtered ({count})'**
  String reviewApproveAll(int count);

  /// No description provided for @reviewApproveAllSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only on this device, then \"Copy reviews\"'**
  String get reviewApproveAllSubtitle;

  /// No description provided for @reviewApproveAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve {count} entries?'**
  String reviewApproveAllTitle(int count);

  /// No description provided for @reviewApproveAllMessage.
  ///
  /// In en, this message translates to:
  /// **'The {count} entries in the filtered list become approved. You can undo right after with \"Undo last multiple approval\".'**
  String reviewApproveAllMessage(int count);

  /// No description provided for @reviewUndoBatch.
  ///
  /// In en, this message translates to:
  /// **'Undo last multiple approval ({count})'**
  String reviewUndoBatch(int count);

  /// No description provided for @reviewUndoBatchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The entries go back to how they were'**
  String get reviewUndoBatchSubtitle;

  /// No description provided for @reviewSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search in Italian or English, also by code'**
  String get reviewSearchHint;

  /// No description provided for @reviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries in this list.'**
  String get reviewEmpty;

  /// No description provided for @reviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String reviewCount(int count);

  /// No description provided for @reviewApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get reviewApprove;

  /// No description provided for @reviewToFix.
  ///
  /// In en, this message translates to:
  /// **'To fix'**
  String get reviewToFix;

  /// No description provided for @reviewUndo.
  ///
  /// In en, this message translates to:
  /// **'Remove my review'**
  String get reviewUndo;

  /// No description provided for @reviewNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'What needs fixing?'**
  String get reviewNoteTitle;

  /// No description provided for @reviewNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Write a note for the fix'**
  String get reviewNoteHint;

  /// No description provided for @reviewNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String reviewNoteLabel(String note);

  /// No description provided for @reviewExport.
  ///
  /// In en, this message translates to:
  /// **'Copy the reviews'**
  String get reviewExport;

  /// No description provided for @reviewExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to report: everything is already in the pack} =1{1 decision to report} other{{count} decisions to report}}'**
  String reviewExportSubtitle(int count);

  /// No description provided for @reviewExportDone.
  ///
  /// In en, this message translates to:
  /// **'Reviews copied. Paste them to Claude: they are published with the compendium script.'**
  String get reviewExportDone;

  /// No description provided for @reviewStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get reviewStatusDraft;

  /// No description provided for @reviewStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get reviewStatusApproved;

  /// No description provided for @reviewStatusPending.
  ///
  /// In en, this message translates to:
  /// **'{status} (to report)'**
  String reviewStatusPending(String status);

  /// No description provided for @reviewLoadError.
  ///
  /// In en, this message translates to:
  /// **'The compendium did not load: a pack is damaged. The rest of the app works; run the compendium script again and republish.'**
  String get reviewLoadError;

  /// No description provided for @devGroupList.
  ///
  /// In en, this message translates to:
  /// **'Group list'**
  String get devGroupList;

  /// No description provided for @devGroupListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who can download the private compendium content (non-SRD)'**
  String get devGroupListSubtitle;

  /// No description provided for @devGroupListComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Available once we publish together the Firestore and Storage rules and the server function (DA-CONFERMARE no. 10).'**
  String get devGroupListComingSoon;

  /// No description provided for @devContrast.
  ///
  /// In en, this message translates to:
  /// **'Icon and contrast check'**
  String get devContrast;

  /// No description provided for @devContrastSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cards, meaning colours and icons with the current style and theme'**
  String get devContrastSubtitle;

  /// No description provided for @devContrastCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get devContrastCards;

  /// No description provided for @devContrastCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Normal card'**
  String get devContrastCardTitle;

  /// No description provided for @devContrastCardSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected card'**
  String get devContrastCardSelected;

  /// No description provided for @devContrastCardBody.
  ///
  /// In en, this message translates to:
  /// **'Description: it must stay readable over the animated background too.'**
  String get devContrastCardBody;

  /// No description provided for @devContrastMeanings.
  ///
  /// In en, this message translates to:
  /// **'Meaning colours'**
  String get devContrastMeanings;

  /// No description provided for @devContrastSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get devContrastSuccess;

  /// No description provided for @devContrastError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get devContrastError;

  /// No description provided for @devContrastWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get devContrastWarning;

  /// No description provided for @devContrastGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get devContrastGold;

  /// No description provided for @devContrastSpells.
  ///
  /// In en, this message translates to:
  /// **'Spell icons'**
  String get devContrastSpells;

  /// No description provided for @devContrastItems.
  ///
  /// In en, this message translates to:
  /// **'Game element icons'**
  String get devContrastItems;

  /// No description provided for @devContrastConditions.
  ///
  /// In en, this message translates to:
  /// **'Condition icons'**
  String get devContrastConditions;

  /// No description provided for @devContrastUi.
  ///
  /// In en, this message translates to:
  /// **'Interface icons'**
  String get devContrastUi;

  /// No description provided for @groupAddHint.
  ///
  /// In en, this message translates to:
  /// **'Username to add'**
  String get groupAddHint;

  /// No description provided for @groupAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get groupAdd;

  /// No description provided for @groupRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the list'**
  String groupRemove(String name);

  /// No description provided for @groupEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody on the list: add your group\'s usernames.'**
  String get groupEmpty;

  /// No description provided for @groupErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'This username does not exist: check the spelling (without @) and try again.'**
  String get groupErrNotFound;

  /// No description provided for @groupErrBadUsername.
  ///
  /// In en, this message translates to:
  /// **'Invalid username: 3 to 20 characters, only letters, numbers and _.'**
  String get groupErrBadUsername;

  /// No description provided for @groupErrNotOwner.
  ///
  /// In en, this message translates to:
  /// **'Only the owner can change the list: turn developer mode on again with your account.'**
  String get groupErrNotOwner;

  /// No description provided for @groupErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'The list was not updated, maybe because of the connection: check the internet and try again.'**
  String get groupErrGeneric;

  /// No description provided for @compItalianComing.
  ///
  /// In en, this message translates to:
  /// **'Italian text coming soon. Meanwhile, here is the SRD 5.2.1 English text:'**
  String get compItalianComing;

  /// No description provided for @compUnofficialText.
  ///
  /// In en, this message translates to:
  /// **'Unofficial translation, not from the Italian SRD (which lacks this entry).'**
  String get compUnofficialText;

  /// No description provided for @compTextComing.
  ///
  /// In en, this message translates to:
  /// **'Text coming soon.'**
  String get compTextComing;

  /// No description provided for @compItalianNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Italian name missing'**
  String get compItalianNameMissing;

  /// No description provided for @compLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get compLevel;

  /// No description provided for @compCantrip.
  ///
  /// In en, this message translates to:
  /// **'Cantrip'**
  String get compCantrip;

  /// No description provided for @compSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get compSchool;

  /// No description provided for @compClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get compClasses;

  /// No description provided for @compCastingTime.
  ///
  /// In en, this message translates to:
  /// **'Casting time'**
  String get compCastingTime;

  /// No description provided for @compRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get compRange;

  /// No description provided for @compComponents.
  ///
  /// In en, this message translates to:
  /// **'Components'**
  String get compComponents;

  /// No description provided for @compDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get compDuration;

  /// No description provided for @compConcentration.
  ///
  /// In en, this message translates to:
  /// **'Concentration'**
  String get compConcentration;

  /// No description provided for @compRitual.
  ///
  /// In en, this message translates to:
  /// **'Ritual'**
  String get compRitual;

  /// No description provided for @compHigherLevels.
  ///
  /// In en, this message translates to:
  /// **'At higher levels'**
  String get compHigherLevels;

  /// No description provided for @compEffects.
  ///
  /// In en, this message translates to:
  /// **'Rule effects'**
  String get compEffects;

  /// No description provided for @compTypeName.
  ///
  /// In en, this message translates to:
  /// **'{type, select, spell{Spell} condition{Condition} ability{Ability} skill{Skill} damage_type{Damage type} coin{Coin} rule{Rule} item{Item} tool{Tool} weapon{Weapon} weapon_property{Weapon property} weapon_mastery{Weapon mastery} armor{Armor} language{Language} feat{Feat} background{Background} spell_action{Roll data} species{Species} class{Class} subclass{Subclass} glossary{Glossary term} equipment_table{Equipment table} monster{Monster} plane{Plane} other{{type}}}'**
  String compTypeName(String type);

  /// No description provided for @ruleAbilityName.
  ///
  /// In en, this message translates to:
  /// **'{code, select, AST001{Strength} AST002{Dexterity} AST003{Constitution} AST004{Intelligence} AST005{Wisdom} AST006{Charisma} other{{code}}}'**
  String ruleAbilityName(String code);

  /// No description provided for @ruleAbilityAbbr.
  ///
  /// In en, this message translates to:
  /// **'{code, select, AST001{STR} AST002{DEX} AST003{CON} AST004{INT} AST005{WIS} AST006{CHA} other{{code}}}'**
  String ruleAbilityAbbr(String code);

  /// No description provided for @ruleCoinAbbr.
  ///
  /// In en, this message translates to:
  /// **'{code, select, MON001{cp} MON002{sp} MON003{ep} MON004{gp} MON005{pp} other{{code}}}'**
  String ruleCoinAbbr(String code);

  /// No description provided for @compAbbr.
  ///
  /// In en, this message translates to:
  /// **'Abbreviation'**
  String get compAbbr;

  /// No description provided for @compCoinValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get compCoinValue;

  /// No description provided for @compItemCategory.
  ///
  /// In en, this message translates to:
  /// **'{category, select, container{Container} light{Light and fire} consumable{Consumable} focus{Spellcasting focus} utility{Gear} camp{Clothes and camp} pack{Equipment pack} mount{Mount} vehicle{Tack and vehicles} ship{Ship} tool{Tool} weapon{Weapon} armor{Armor} other{Item}}'**
  String compItemCategory(String category);

  /// No description provided for @compItemRarity.
  ///
  /// In en, this message translates to:
  /// **'{rarity, select, common{Common} uncommon{Uncommon} rare{Rare} veryRare{Very rare} legendary{Legendary} artifact{Artifact} other{{rarity}}}'**
  String compItemRarity(String rarity);

  /// No description provided for @compItemCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get compItemCategoryLabel;

  /// No description provided for @compItemRarityLabel.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get compItemRarityLabel;

  /// No description provided for @compItemPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get compItemPrice;

  /// No description provided for @compItemExchange.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get compItemExchange;

  /// No description provided for @compItemWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get compItemWeight;

  /// No description provided for @compItemWeightFull.
  ///
  /// In en, this message translates to:
  /// **'{weight} (full)'**
  String compItemWeightFull(String weight);

  /// No description provided for @compItemQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get compItemQuantity;

  /// No description provided for @compItemCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get compItemCapacity;

  /// No description provided for @compItemLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get compItemLight;

  /// No description provided for @compItemLightRadius.
  ///
  /// In en, this message translates to:
  /// **'bright light in a {bright} radius, dim light for {dim} more'**
  String compItemLightRadius(String bright, String dim);

  /// No description provided for @compItemLightCone.
  ///
  /// In en, this message translates to:
  /// **'bright light in a {bright} cone, dim light for {dim} more'**
  String compItemLightCone(String bright, String dim);

  /// No description provided for @compItemHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String compItemHours(int count);

  /// No description provided for @compItemMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String compItemMinutes(int count);

  /// No description provided for @compItemUses.
  ///
  /// In en, this message translates to:
  /// **'Uses'**
  String get compItemUses;

  /// No description provided for @compItemConsumable.
  ///
  /// In en, this message translates to:
  /// **'Consumable'**
  String get compItemConsumable;

  /// No description provided for @compItemAttunement.
  ///
  /// In en, this message translates to:
  /// **'Requires attunement'**
  String get compItemAttunement;

  /// No description provided for @compItemFocusFor.
  ///
  /// In en, this message translates to:
  /// **'Focus for'**
  String get compItemFocusFor;

  /// No description provided for @compUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {value}'**
  String compUpTo(String value);

  /// No description provided for @compOver.
  ///
  /// In en, this message translates to:
  /// **'Over {value}'**
  String compOver(String value);

  /// No description provided for @compNoWeight.
  ///
  /// In en, this message translates to:
  /// **'Weightless'**
  String get compNoWeight;

  /// No description provided for @compItemUseLight.
  ///
  /// In en, this message translates to:
  /// **'Light it'**
  String get compItemUseLight;

  /// No description provided for @compItemUseConsume.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get compItemUseConsume;

  /// No description provided for @compItemUseCharge.
  ///
  /// In en, this message translates to:
  /// **'Use a charge'**
  String get compItemUseCharge;

  /// No description provided for @compItemUseSoon.
  ///
  /// In en, this message translates to:
  /// **'To use it (charges or consuming it), add it to a character\'s inventory and tap it in their sheet: there the use stays saved.'**
  String get compItemUseSoon;

  /// No description provided for @compItemAddInventory.
  ///
  /// In en, this message translates to:
  /// **'Add to inventory'**
  String get compItemAddInventory;

  /// No description provided for @compItemInventorySoon.
  ///
  /// In en, this message translates to:
  /// **'The inventory will come with the character sheet: the scribes are working on it.'**
  String get compItemInventorySoon;

  /// No description provided for @compLightTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}: lit'**
  String compLightTitle(String name);

  /// No description provided for @compLightLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left: {time}'**
  String compLightLeft(String time);

  /// No description provided for @compLightReminder.
  ///
  /// In en, this message translates to:
  /// **'Almost out.'**
  String get compLightReminder;

  /// No description provided for @compLightOut.
  ///
  /// In en, this message translates to:
  /// **'It has gone out.'**
  String get compLightOut;

  /// No description provided for @compLightPass.
  ///
  /// In en, this message translates to:
  /// **'10 minutes pass'**
  String get compLightPass;

  /// No description provided for @compLightManual.
  ///
  /// In en, this message translates to:
  /// **'Time is counted by hand: the DM decides how much passes. The counter is not saved.'**
  String get compLightManual;

  /// No description provided for @compClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get compClose;

  /// No description provided for @compRuleSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get compRuleSource;

  /// No description provided for @compRuleSourcePage.
  ///
  /// In en, this message translates to:
  /// **'SRD 5.2.1, p. {page}'**
  String compRuleSourcePage(int page);

  /// No description provided for @compRuleFolder.
  ///
  /// In en, this message translates to:
  /// **'Engine folder'**
  String get compRuleFolder;

  /// No description provided for @compRuleTest.
  ///
  /// In en, this message translates to:
  /// **'Linked test'**
  String get compRuleTest;

  /// No description provided for @compYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get compYes;

  /// No description provided for @compNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get compNo;

  /// No description provided for @compRangeSelf.
  ///
  /// In en, this message translates to:
  /// **'Self'**
  String get compRangeSelf;

  /// No description provided for @compRangeTouch.
  ///
  /// In en, this message translates to:
  /// **'Touch'**
  String get compRangeTouch;

  /// No description provided for @compRangeSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get compRangeSpecial;

  /// No description provided for @compActionAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get compActionAction;

  /// No description provided for @compActionBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus action'**
  String get compActionBonus;

  /// No description provided for @compActionReaction.
  ///
  /// In en, this message translates to:
  /// **'Reaction'**
  String get compActionReaction;

  /// No description provided for @compVersion.
  ///
  /// In en, this message translates to:
  /// **'{id} · version {version}'**
  String compVersion(String id, int version);

  /// No description provided for @compFactLabel.
  ///
  /// In en, this message translates to:
  /// **'{label}: '**
  String compFactLabel(String label);

  /// No description provided for @compSchoolName.
  ///
  /// In en, this message translates to:
  /// **'{school, select, abjuration{Abjuration} conjuration{Conjuration} divination{Divination} enchantment{Enchantment} evocation{Evocation} illusion{Illusion} necromancy{Necromancy} transmutation{Transmutation} other{{school}}}'**
  String compSchoolName(String school);

  /// No description provided for @compClassName.
  ///
  /// In en, this message translates to:
  /// **'{cls, select, barbarian{Barbarian} bard{Bard} cleric{Cleric} druid{Druid} fighter{Fighter} monk{Monk} paladin{Paladin} ranger{Ranger} rogue{Rogue} sorcerer{Sorcerer} warlock{Warlock} wizard{Wizard} other{{cls}}}'**
  String compClassName(String cls);

  /// No description provided for @compSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search the whole compendium (IT / EN)'**
  String get compSearchHint;

  /// No description provided for @compSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entry found. Try the English name or fewer letters.'**
  String get compSearchEmpty;

  /// No description provided for @compLoadError.
  ///
  /// In en, this message translates to:
  /// **'The compendium didn\'t load: a pack is damaged or missing. Close and reopen the app; if it stays like this, report it from Information.'**
  String get compLoadError;

  /// No description provided for @compRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently opened'**
  String get compRecent;

  /// No description provided for @compCategoryName.
  ///
  /// In en, this message translates to:
  /// **'{category, select, spells{Spells} items{Items} conditions{Conditions} classes{Classes} species{Species} backgrounds{Backgrounds} feats{Feats} monsters{Monsters and creatures} rules{Rules} glossary{Glossary} multiverse{Multiverse} other{{category}}}'**
  String compCategoryName(String category);

  /// No description provided for @compEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String compEntries(int count);

  /// No description provided for @compCategoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}} · sorted by {sort}'**
  String compCategoryCount(int count, String sort);

  /// No description provided for @compLevelShort.
  ///
  /// In en, this message translates to:
  /// **'Lv. {level}'**
  String compLevelShort(int level);

  /// No description provided for @compNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get compNew;

  /// No description provided for @compFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get compFavorite;

  /// No description provided for @compFavoriteOn.
  ///
  /// In en, this message translates to:
  /// **'My pick'**
  String get compFavoriteOn;

  /// No description provided for @compMoreFilters.
  ///
  /// In en, this message translates to:
  /// **'More filters'**
  String get compMoreFilters;

  /// No description provided for @compMoreFiltersCount.
  ///
  /// In en, this message translates to:
  /// **'More filters ({count})'**
  String compMoreFiltersCount(int count);

  /// No description provided for @compClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get compClearFilters;

  /// No description provided for @compDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get compDone;

  /// No description provided for @compSortName.
  ///
  /// In en, this message translates to:
  /// **'{sort, select, name{name} level{level} school{school} recent{recently opened} favoritesFirst{favourites first} other{{sort}}}'**
  String compSortName(String sort);

  /// No description provided for @compSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort: {sort}'**
  String compSortBy(String sort);

  /// No description provided for @compViewList.
  ///
  /// In en, this message translates to:
  /// **'Switch to list'**
  String get compViewList;

  /// No description provided for @compViewGrid.
  ///
  /// In en, this message translates to:
  /// **'Switch to cards'**
  String get compViewGrid;

  /// No description provided for @compSearchIn.
  ///
  /// In en, this message translates to:
  /// **'Search in {category}'**
  String compSearchIn(String category);

  /// No description provided for @compSearchClose.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get compSearchClose;

  /// No description provided for @compFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get compFilters;

  /// No description provided for @compFiltersActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Filters} =1{Filters, 1 active} other{Filters, {count} active}}'**
  String compFiltersActive(int count);

  /// No description provided for @compSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get compSortTitle;

  /// No description provided for @compMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions: sort and view'**
  String get compMoreActions;

  /// No description provided for @compTabRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get compTabRecommended;

  /// No description provided for @compTabRecommendedFor.
  ///
  /// In en, this message translates to:
  /// **'Recommended for {cls}'**
  String compTabRecommendedFor(String cls);

  /// No description provided for @compTabMine.
  ///
  /// In en, this message translates to:
  /// **'My picks'**
  String get compTabMine;

  /// No description provided for @compTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get compTabAll;

  /// No description provided for @compEmptyChooseClass.
  ///
  /// In en, this message translates to:
  /// **'Choose a class with the Class filter: the spells recommended for it appear here.'**
  String get compEmptyChooseClass;

  /// No description provided for @compEmptyFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favourites yet: open a card and tap Favourite.'**
  String get compEmptyFavorites;

  /// No description provided for @compEmptyFilters.
  ///
  /// In en, this message translates to:
  /// **'No entry matches these filters.'**
  String get compEmptyFilters;

  /// No description provided for @compAddToCharacter.
  ///
  /// In en, this message translates to:
  /// **'Add to character'**
  String get compAddToCharacter;

  /// No description provided for @compPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous entry'**
  String get compPrevious;

  /// No description provided for @compNext.
  ///
  /// In en, this message translates to:
  /// **'Next entry'**
  String get compNext;

  /// No description provided for @compCloseSwipe.
  ///
  /// In en, this message translates to:
  /// **'Close · {current} of {total}'**
  String compCloseSwipe(int current, int total);

  /// No description provided for @compChanged2014.
  ///
  /// In en, this message translates to:
  /// **'Changed from 2014'**
  String get compChanged2014;

  /// No description provided for @homePlaceName.
  ///
  /// In en, this message translates to:
  /// **'{place, select, tower{Tower} library{Library} tavern{Tavern} table{Table} other{{place}}}'**
  String homePlaceName(String place);

  /// No description provided for @homePlacePage.
  ///
  /// In en, this message translates to:
  /// **'{place, select, tower{Settings} library{Compendium} tavern{Characters} table{Campaigns} other{{place}}}'**
  String homePlacePage(String place);

  /// No description provided for @homePlaceSpoken.
  ///
  /// In en, this message translates to:
  /// **'{name}: open {page}'**
  String homePlaceSpoken(String name, String page);

  /// No description provided for @homeAvatarSpoken.
  ///
  /// In en, this message translates to:
  /// **'{name}: open characters'**
  String homeAvatarSpoken(String name);

  /// No description provided for @homeNoCharacter.
  ///
  /// In en, this message translates to:
  /// **'No active character'**
  String get homeNoCharacter;

  /// No description provided for @homeDmNotices.
  ///
  /// In en, this message translates to:
  /// **'DM notices'**
  String get homeDmNotices;

  /// No description provided for @homeDmNoticesSoon.
  ///
  /// In en, this message translates to:
  /// **'DM notices will arrive together with campaigns.'**
  String get homeDmNoticesSoon;

  /// No description provided for @homeNextSession.
  ///
  /// In en, this message translates to:
  /// **'Next session'**
  String get homeNextSession;

  /// No description provided for @homeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get homeComingSoon;

  /// No description provided for @homeNextSessionSoon.
  ///
  /// In en, this message translates to:
  /// **'Comes with campaigns'**
  String get homeNextSessionSoon;

  /// No description provided for @homeContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get homeContinue;

  /// No description provided for @homeContinueNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get homeContinueNone;

  /// No description provided for @devModeTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off developer mode'**
  String get devModeTurnOff;

  /// No description provided for @devModeTurnOffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It also turns off when the app restarts'**
  String get devModeTurnOffSubtitle;

  /// No description provided for @faqQ1.
  ///
  /// In en, this message translates to:
  /// **'What is AtlasLantern?'**
  String get faqQ1;

  /// No description provided for @faqA1.
  ///
  /// In en, this message translates to:
  /// **'An app to create and manage D&D 2024 characters and campaigns. It helps the table with rules and math, but the game and the decisions stay with you and the DM.'**
  String get faqA1;

  /// No description provided for @faqQ2.
  ///
  /// In en, this message translates to:
  /// **'Is it free?'**
  String get faqQ2;

  /// No description provided for @faqA2.
  ///
  /// In en, this message translates to:
  /// **'Yes. No ads and no subscriptions.'**
  String get faqA2;

  /// No description provided for @faqQ3.
  ///
  /// In en, this message translates to:
  /// **'Does it use artificial intelligence?'**
  String get faqQ3;

  /// No description provided for @faqA3.
  ///
  /// In en, this message translates to:
  /// **'No. No generated texts, images or stories: everything is written by hand or computed with the rules.'**
  String get faqA3;

  /// No description provided for @faqQ4.
  ///
  /// In en, this message translates to:
  /// **'Is it an official D&D product?'**
  String get faqQ4;

  /// No description provided for @faqA4.
  ///
  /// In en, this message translates to:
  /// **'No. AtlasLantern uses the System Reference Document 5.2 (CC-BY-4.0 license) and is not affiliated with Wizards of the Coast.'**
  String get faqA4;

  /// No description provided for @faqQ5.
  ///
  /// In en, this message translates to:
  /// **'Can I use my real dice?'**
  String get faqQ5;

  /// No description provided for @faqA5.
  ///
  /// In en, this message translates to:
  /// **'Yes. In Gameplay choose \"Manual\": when you tap \"Roll\" a box opens where you type the number you rolled.'**
  String get faqA5;

  /// No description provided for @faqQ6.
  ///
  /// In en, this message translates to:
  /// **'Where is my data stored?'**
  String get faqQ6;

  /// No description provided for @faqA6.
  ///
  /// In en, this message translates to:
  /// **'Account, profile and preferences on Google Firebase, in the European Union; navigation, vibration, sounds and roll history only on this device. You\'ll find a summary in Data and privacy, where you can also export them.'**
  String get faqA6;

  /// No description provided for @faqQ7.
  ///
  /// In en, this message translates to:
  /// **'Does it work offline?'**
  String get faqQ7;

  /// No description provided for @faqA7.
  ///
  /// In en, this message translates to:
  /// **'Partly: choices and dice yes; sign-in and profile need a connection. The offline compendium will come later.'**
  String get faqA7;

  /// No description provided for @faqQ8.
  ///
  /// In en, this message translates to:
  /// **'How do I change language, theme or font?'**
  String get faqQ8;

  /// No description provided for @faqA8.
  ///
  /// In en, this message translates to:
  /// **'In Settings: Language for language and units, Appearance for theme and texture, Accessibility for the Lexend font, colors and contrast.'**
  String get faqA8;

  /// No description provided for @faqQ9.
  ///
  /// In en, this message translates to:
  /// **'How do I delete my account?'**
  String get faqQ9;

  /// No description provided for @faqA9.
  ///
  /// In en, this message translates to:
  /// **'Tower (Settings) > Account > Delete account. Profile, username, portrait and characters, with their portraits, are deleted.'**
  String get faqA9;

  /// No description provided for @faqQ10.
  ///
  /// In en, this message translates to:
  /// **'How do I report a problem?'**
  String get faqQ10;

  /// No description provided for @faqA10.
  ///
  /// In en, this message translates to:
  /// **'Tower (Settings) > Information > Report a problem: write what happened and an email for us is prepared.'**
  String get faqA10;

  /// No description provided for @faqQ11.
  ///
  /// In en, this message translates to:
  /// **'I changed the theme but the app stayed the same: why?'**
  String get faqQ11;

  /// No description provided for @faqA11.
  ///
  /// In en, this message translates to:
  /// **'In Appearance and Accessibility your choices first change only the preview: press «Confirm» to apply them, «Cancel» to go back.'**
  String get faqA11;

  /// No description provided for @faqQ12.
  ///
  /// In en, this message translates to:
  /// **'The verification email doesn\'t arrive: what should I do?'**
  String get faqQ12;

  /// No description provided for @faqA12.
  ///
  /// In en, this message translates to:
  /// **'Check the address shown on the verification page and look in your spam folder. If the address is wrong press «Change it»; otherwise «Resend email». If an error appears, the code in the box helps us understand.'**
  String get faqA12;

  /// No description provided for @faqQ13.
  ///
  /// In en, this message translates to:
  /// **'How do I turn off vibration, or only some vibrations?'**
  String get faqQ13;

  /// No description provided for @faqA13.
  ///
  /// In en, this message translates to:
  /// **'Tower (Settings) > Notifications > Vibration: one switch for all and one for each type (critical, failure, damage, buttons), with «Try» to feel them. The same for Sounds, off by default.'**
  String get faqA13;

  /// No description provided for @faqQ14.
  ///
  /// In en, this message translates to:
  /// **'Why do I find my theme on another device?'**
  String get faqQ14;

  /// No description provided for @faqA14.
  ///
  /// In en, this message translates to:
  /// **'Language, appearance, accessibility, gameplay, alerts and dice mode are saved to your account: when you sign in on another device you find them there. Navigation, vibration, sounds and roll history stay on each device instead, because they depend on the screen or the phone.'**
  String get faqA14;

  /// No description provided for @faqQ15.
  ///
  /// In en, this message translates to:
  /// **'What changes with colour blindness or high contrast?'**
  String get faqQ15;

  /// No description provided for @faqA15.
  ///
  /// In en, this message translates to:
  /// **'Colour blindness changes the colours that carry a meaning (success, error, warning) and those of buttons, switches and fields; achromatopsia removes all colours. High contrast makes secondary texts and borders stronger. Symbols always stay next to the colours. Images uploaded from outside (maps, portraits) are not changed.'**
  String get faqA15;

  /// No description provided for @faqQ16.
  ///
  /// In en, this message translates to:
  /// **'Why does the website use reCAPTCHA?'**
  String get faqQ16;

  /// No description provided for @faqA16.
  ///
  /// In en, this message translates to:
  /// **'It is used by Firebase App Check: it invisibly checks that requests really come from Atlas and not from copied programs. It never asks you to solve an \"I\'m not a robot\" test and has nothing to do with your game data.'**
  String get faqA16;

  /// No description provided for @privacyWebOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open AtlasLantern'**
  String get privacyWebOpenApp;

  /// No description provided for @legalOpenPublic.
  ///
  /// In en, this message translates to:
  /// **'Open the public version'**
  String get legalOpenPublic;

  /// No description provided for @faqQ17.
  ///
  /// In en, this message translates to:
  /// **'Can I read the privacy notice without an account?'**
  String get faqQ17;

  /// No description provided for @faqA17.
  ///
  /// In en, this message translates to:
  /// **'Yes: it is public at atlaslantern.web.app/privacy, in Italian and English. It is the same one you find in Tower (Settings) > Data and privacy.'**
  String get faqA17;

  /// No description provided for @faqQ18.
  ///
  /// In en, this message translates to:
  /// **'Where do I find spells and conditions?'**
  String get faqQ18;

  /// No description provided for @faqA18.
  ///
  /// In en, this message translates to:
  /// **'The compendium holds the 339 spells and 15 conditions of the SRD 5.2.1, with the official Italian and English text, even offline. Search by our name, the SRD name or the English name.'**
  String get faqA18;

  /// No description provided for @faqQ19.
  ///
  /// In en, this message translates to:
  /// **'Can I give the app the style of my class?'**
  String get faqQ19;

  /// No description provided for @faqA19.
  ///
  /// In en, this message translates to:
  /// **'Yes: Tower (Settings) > Appearance > Style. Besides Stone and Parchment there are styles for the 12 classes, each with its own animated background and colour, in dark and light theme. The style applies to the whole app and follows your account; it never changes by itself with your character. With \"Reduce motion\" the background stays still, and colour-vision and high-contrast settings always come first.'**
  String get faqA19;

  /// No description provided for @faqQ20.
  ///
  /// In en, this message translates to:
  /// **'Why are spell icons dark blue in the light theme?'**
  String get faqQ20;

  /// No description provided for @faqA20.
  ///
  /// In en, this message translates to:
  /// **'The icons are drawn light for the dark theme: on a light background they would be hard to see. In the light theme the app uses a second version of the same icon, with the white parts in night blue and slightly darker colours. The drawing and its meaning stay the same.'**
  String get faqA20;

  /// No description provided for @faqQ21.
  ///
  /// In en, this message translates to:
  /// **'Does the animated background slow down my phone?'**
  String get faqQ21;

  /// No description provided for @faqA21.
  ///
  /// In en, this message translates to:
  /// **'No: the scenes are light and redraw at most 30 times per second. If the phone struggles, the scene simplifies itself and moves less often, but the app stays smooth. With \"Reduce motion\" the background stays still.'**
  String get faqA21;

  /// No description provided for @faqQ22.
  ///
  /// In en, this message translates to:
  /// **'Why do cards now have a solid background?'**
  String get faqQ22;

  /// No description provided for @faqA22.
  ///
  /// In en, this message translates to:
  /// **'For easier reading: main texts reach at least the highest recommended contrast (AAA, 7:1) in every style, in dark and light theme. The animated background stays visible between cards.'**
  String get faqA22;

  /// No description provided for @faqQ23.
  ///
  /// In en, this message translates to:
  /// **'Who is Lucien?'**
  String get faqQ23;

  /// No description provided for @faqA23.
  ///
  /// In en, this message translates to:
  /// **'Lucien is Atlas\'s mascot: he welcomes you with a short guide the first time you open the app and now and then leaves a tip, only once. He doesn\'t play for you and doesn\'t write anything of his own: his texts are fixed. You can turn tips off in Tower (Settings) > Gameplay and see the guide again in Tower > Information.'**
  String get faqA23;

  /// No description provided for @faqQ24.
  ///
  /// In en, this message translates to:
  /// **'How does the compendium work?'**
  String get faqQ24;

  /// No description provided for @faqA24.
  ///
  /// In en, this message translates to:
  /// **'From the Library you search the whole compendium (in English too) or open a category. Cards have the colour of their school and its name written on them; you can filter, sort and switch to a list. Tap a card to open it and swipe for the next one. With Favourite you\'ll find it in \"My picks\"; your choices follow you on your other devices. NEW marks new or changed entries you haven\'t opened yet. Entries appear once they\'ve been checked: the others are \"coming soon\".'**
  String get faqA24;

  /// No description provided for @faqQ25.
  ///
  /// In en, this message translates to:
  /// **'How do I use the Map?'**
  String get faqQ25;

  /// No description provided for @faqA25.
  ///
  /// In en, this message translates to:
  /// **'The Map is the main page. Each place opens a part of the app: the Tavern your characters, the Table your campaigns, the Library the compendium and the Tower the settings. The same places are in the navigation bar. Tap the place or its name. At the top you find the active character (the last one opened): tap it to see Hit Points and AC, open the sheet or choose another. Next to it are the next session and \"Continue\", which reopens the last page. If you prefer a list, turn on Tower (Settings) > Appearance > \"Map as a list\".'**
  String get faqA25;

  /// No description provided for @faqQ26.
  ///
  /// In en, this message translates to:
  /// **'Why can some spells be found under another name too?'**
  String get faqQ26;

  /// No description provided for @faqA26.
  ///
  /// In en, this message translates to:
  /// **'We use our own Italian name, but the official SRD 5.2.1 text sometimes uses a different one (for example Piccolo rifugio, called \"Capanna\" in the Italian SRD). You can search with either name, and with the English one too: you always find the same entry.'**
  String get faqA26;

  /// No description provided for @faqQ27.
  ///
  /// In en, this message translates to:
  /// **'Why are the sections named after places (Tavern, Table, Library, Tower)?'**
  String get faqQ27;

  /// No description provided for @faqA27.
  ///
  /// In en, this message translates to:
  /// **'They are the places on the Map of Atlas: the Tavern is your characters, the Table your campaigns, the Library the compendium and the Tower the settings. The bar and the title of each page use the same name, with the function next to it (for example \"Tower · Settings\"). The screen reader always reads both names.'**
  String get faqA27;

  /// No description provided for @faqQ28.
  ///
  /// In en, this message translates to:
  /// **'Does Lucien also explain single pages?'**
  String get faqQ28;

  /// No description provided for @faqA28.
  ///
  /// In en, this message translates to:
  /// **'Yes. The first time you open a page with a guide (for now the Library), Lucien explains it in a few steps and lights up the part he is talking about. \"Skip\" and \"Don\'t show again\" close it for good. To see it again tap the \"?\" at the top. Guides don\'t appear if you turn tips off in Tower (Settings) > Gameplay, and they come back with \"Restore tips\".'**
  String get faqA28;

  /// No description provided for @faqQ29.
  ///
  /// In en, this message translates to:
  /// **'What changes when I pick a class style?'**
  String get faqQ29;

  /// No description provided for @faqA29.
  ///
  /// In en, this message translates to:
  /// **'You pick it in Tower (Settings) > Appearance > Style. Each class has its own background (for example velvet for the Warlock, metal for the Fighter), decorated borders on the sides of the page, its big symbol at the top of the main pages and a glow in its colour when you tap the main buttons. Texts always stay on solid, easy-to-read cards. With \"Reduce animations\" the symbol stays still and the glow does not appear. The Bard stays as it was.'**
  String get faqA29;

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @achievementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Just for memories: no rewards, no deadlines.'**
  String get achievementsSubtitle;

  /// No description provided for @achievementsProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your memories at the table'**
  String get achievementsProfileSubtitle;

  /// No description provided for @achievementsOffNote.
  ///
  /// In en, this message translates to:
  /// **'Achievement notices are off: turn them back on in Tower > Gameplay. Achievements are still recorded.'**
  String get achievementsOffNote;

  /// No description provided for @achievementsSwitch.
  ///
  /// In en, this message translates to:
  /// **'Achievement notices'**
  String get achievementsSwitch;

  /// No description provided for @achievementsSwitchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lucien tells you when you earn one'**
  String get achievementsSwitchSubtitle;

  /// No description provided for @achievementNoticeLabel.
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get achievementNoticeLabel;

  /// No description provided for @achievementGotOn.
  ///
  /// In en, this message translates to:
  /// **'Earned on {date}'**
  String achievementGotOn(String date);

  /// No description provided for @achievementGot.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get achievementGot;

  /// No description provided for @achievementNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get achievementNotYet;

  /// No description provided for @achievementProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {goal}'**
  String achievementProgress(int done, int goal);

  /// No description provided for @achFirstNat20.
  ///
  /// In en, this message translates to:
  /// **'First natural 20'**
  String get achFirstNat20;

  /// No description provided for @achFirstNat20Desc.
  ///
  /// In en, this message translates to:
  /// **'Roll a 20 on the d20, before modifiers'**
  String get achFirstNat20Desc;

  /// No description provided for @achBookworm.
  ///
  /// In en, this message translates to:
  /// **'Bookworm'**
  String get achBookworm;

  /// No description provided for @achBookwormDesc.
  ///
  /// In en, this message translates to:
  /// **'Open 50 compendium entries'**
  String get achBookwormDesc;

  /// No description provided for @achGuideDone.
  ///
  /// In en, this message translates to:
  /// **'Guide completed'**
  String get achGuideDone;

  /// No description provided for @achGuideDoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Reach the end of Lucien\'s guide'**
  String get achGuideDoneDesc;

  /// No description provided for @achFirstSession.
  ///
  /// In en, this message translates to:
  /// **'First session'**
  String get achFirstSession;

  /// No description provided for @achFirstSessionDesc.
  ///
  /// In en, this message translates to:
  /// **'Play the first session of a campaign'**
  String get achFirstSessionDesc;

  /// No description provided for @achHeroBorn.
  ///
  /// In en, this message translates to:
  /// **'A hero is born'**
  String get achHeroBorn;

  /// No description provided for @achHeroBornDesc.
  ///
  /// In en, this message translates to:
  /// **'Create your first character'**
  String get achHeroBornDesc;

  /// No description provided for @achCloseCall.
  ///
  /// In en, this message translates to:
  /// **'Close call'**
  String get achCloseCall;

  /// No description provided for @achCloseCallDesc.
  ///
  /// In en, this message translates to:
  /// **'Succeed on 3 death saving throws'**
  String get achCloseCallDesc;

  /// No description provided for @achVeteran.
  ///
  /// In en, this message translates to:
  /// **'Table veteran'**
  String get achVeteran;

  /// No description provided for @achVeteranDesc.
  ///
  /// In en, this message translates to:
  /// **'Play 10 sessions'**
  String get achVeteranDesc;

  /// No description provided for @faqQ30.
  ///
  /// In en, this message translates to:
  /// **'What are achievements?'**
  String get faqQ30;

  /// No description provided for @faqA30.
  ///
  /// In en, this message translates to:
  /// **'Small memories of your games, with no rewards or deadlines: for example your first natural 20 or 50 compendium entries opened. You find them in Tower (Settings) > Profile > Achievements; when you earn one, Lucien announces it from the top. Notices can be turned off in Tower > Gameplay. They stay only on this device. The ones marked \"coming soon\" will be available when characters and campaigns arrive.'**
  String get faqA30;

  /// No description provided for @faqLucienOpen1.
  ///
  /// In en, this message translates to:
  /// **'Ah, a sensible question.'**
  String get faqLucienOpen1;

  /// No description provided for @faqLucienOpen2.
  ///
  /// In en, this message translates to:
  /// **'Let me keep it short.'**
  String get faqLucienOpen2;

  /// No description provided for @faqLucienOpen3.
  ///
  /// In en, this message translates to:
  /// **'Good question, adventurer.'**
  String get faqLucienOpen3;

  /// No description provided for @faqLucienOpen4.
  ///
  /// In en, this message translates to:
  /// **'I know, I know. Listen.'**
  String get faqLucienOpen4;

  /// No description provided for @faqLucienPart.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String faqLucienPart(int n, int total);

  /// No description provided for @faqQ31.
  ///
  /// In en, this message translates to:
  /// **'Why does Lucien give the answers?'**
  String get faqQ31;

  /// No description provided for @faqA31.
  ///
  /// In en, this message translates to:
  /// **'To make them easier to read: the text appears a little at a time, as if he were speaking. Tap once to see it all and again to close; long answers are split into parts with \"Next\". The answers are always the ones we wrote. With \"Reduce animations\" the whole text appears at once.'**
  String get faqA31;

  /// No description provided for @faqQ32.
  ///
  /// In en, this message translates to:
  /// **'What\'s in Rules, in the Library?'**
  String get faqQ32;

  /// No description provided for @faqA32.
  ///
  /// In en, this message translates to:
  /// **'The basics of the game from the SRD 5.2.1: the six abilities (with their abbreviation, e.g. STR · Strength), the 18 skills with their ability, the 13 damage types and the 5 coins with their value. Each damage type has its own colour and symbol, so you can tell them apart even without telling colours apart. They appear once the owner has approved them in the review.'**
  String get faqA32;

  /// No description provided for @faqQ33.
  ///
  /// In en, this message translates to:
  /// **'How does Atlas do the rules maths?'**
  String get faqQ33;

  /// No description provided for @faqA33.
  ///
  /// In en, this message translates to:
  /// **'Every game rule has its own code (e.g. REG002 = ability modifier), its own file in the program and an automatic test that checks the SRD 5.2.1 example. In the Library, Rules section, every rule shows its formula, an example and the SRD page. Atlas warns but doesn\'t decide: the GM always has the final say.'**
  String get faqA33;

  /// No description provided for @faqQ34.
  ///
  /// In en, this message translates to:
  /// **'Why are some Library entries not visible yet?'**
  String get faqQ34;

  /// No description provided for @faqA34.
  ///
  /// In en, this message translates to:
  /// **'Every new entry (rules, items…) starts as a draft: the owner checks it in the Review and approves it. Only after approval does it appear for everyone, with the next site update. Approvals already published are never lost, not even when changing device.'**
  String get faqA34;

  /// No description provided for @faqQ35.
  ///
  /// In en, this message translates to:
  /// **'What do the frame colours of items mean?'**
  String get faqQ35;

  /// No description provided for @faqA35.
  ///
  /// In en, this message translates to:
  /// **'Mundane items use the colour of their category (containers, light and fire, consumables, foci, gear, clothes and camp); magic items use the colour of their rarity, from common to artifact. The category or rarity name is always written on the card, so you never need the colour to tell them apart. Price and weight come from the rules: weight follows the unit chosen in Settings > Language.'**
  String get faqA35;

  /// No description provided for @faqQ36.
  ///
  /// In en, this message translates to:
  /// **'What stays on the device when I sign out?'**
  String get faqQ36;

  /// No description provided for @faqA36.
  ///
  /// In en, this message translates to:
  /// **'Nothing: when you sign out or delete your account, the app erases everything it had saved on that device (preferences, favourites, recently opened, achievements, roll history, cached images) and starts fresh. Whoever signs in next with another account sees nothing of yours. The choices saved on your account come back the next time you sign in.'**
  String get faqA36;

  /// No description provided for @faqQ37.
  ///
  /// In en, this message translates to:
  /// **'Why does Lucien sometimes become see-through during the guide?'**
  String get faqQ37;

  /// No description provided for @faqA37.
  ///
  /// In en, this message translates to:
  /// **'During the guide Lucien always stays at the bottom left and the bubble goes where it does not cover what is highlighted. If in a step Lucien would cover a highlighted part (for example an item of the bottom bar on a phone), he becomes see-through for that step, so you can see what he is talking about. Long News arrive in parts with \"Next\" and the bubble never leaves the screen.'**
  String get faqA37;

  /// No description provided for @motionAskText.
  ///
  /// In en, this message translates to:
  /// **'Your device asks for less motion. Shall I reduce animations here too? You can change your mind any time in Tower > Appearance > Reduce motion.'**
  String get motionAskText;

  /// No description provided for @motionAskYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, reduce them'**
  String get motionAskYes;

  /// No description provided for @motionAskNo.
  ///
  /// In en, this message translates to:
  /// **'No, keep them'**
  String get motionAskNo;

  /// No description provided for @faqQ38.
  ///
  /// In en, this message translates to:
  /// **'Why did Lucien ask me about animations?'**
  String get faqQ38;

  /// No description provided for @faqA38.
  ///
  /// In en, this message translates to:
  /// **'Your device or browser asks for reduced motion (sometimes it is on without you knowing, for example with power saving). Lucien asks only once: \"Yes\" turns on Reduce motion in the app, \"No\" leaves everything as it is. From then on only the switch in Tower > Appearance decides.'**
  String get faqA38;

  /// No description provided for @faqQ39.
  ///
  /// In en, this message translates to:
  /// **'Why do Stealth and Survival say \"unofficial translation\"?'**
  String get faqQ39;

  /// No description provided for @faqA39.
  ///
  /// In en, this message translates to:
  /// **'The Italian System Reference Document 5.2.1 does not contain the example uses of these two skills: they are missing from its table. So that they are not left in English, we translated them ourselves from the English SRD, and we say so on the card and in the Credits. All other entries use the official text.'**
  String get faqA39;

  /// No description provided for @faqQ40.
  ///
  /// In en, this message translates to:
  /// **'How do I search for an entry inside a Library section?'**
  String get faqQ40;

  /// No description provided for @faqA40.
  ///
  /// In en, this message translates to:
  /// **'In each section (Spells, Items, Rules…) tap the magnifying glass at the top: the field takes the place of the title. Type the Italian or English name, even without capitals or accents: the list updates as you type, together with the chosen filters and sorting, even offline. The x closes the search. The small number on the Filters icon tells you how many filters are active; below the header you see them and can remove them with \"Clear filters\". On phones, if there is not enough room, Sort and cards/list are in the three-dot menu.'**
  String get faqA40;

  /// No description provided for @mascotName.
  ///
  /// In en, this message translates to:
  /// **'Lucien'**
  String get mascotName;

  /// No description provided for @mascotLabel.
  ///
  /// In en, this message translates to:
  /// **'Lucien, Atlas\'s mascot'**
  String get mascotLabel;

  /// No description provided for @guideStep1.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Atlas. I\'m Lucien Vael, warlock by trade and, from today, your guide.'**
  String get guideStep1;

  /// No description provided for @guideStep2.
  ///
  /// In en, this message translates to:
  /// **'This is the map of Atlas. The Tavern takes you to your characters, the Table to your campaigns. You\'ll find the same places in the bar. No rush, they won\'t run away.'**
  String get guideStep2;

  /// No description provided for @guideStep3.
  ///
  /// In en, this message translates to:
  /// **'In the Library you\'ll find the 2024 rules. In the Tower you choose the look, the language and how to roll dice. At the top, \"Continue\" reopens the last page.'**
  String get guideStep3;

  /// No description provided for @guideStep4.
  ///
  /// In en, this message translates to:
  /// **'I\'ll come back when needed. To see this guide again: Settings > Information.'**
  String get guideStep4;

  /// No description provided for @pageGuideSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get pageGuideSkip;

  /// No description provided for @pageGuideNever.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show again'**
  String get pageGuideNever;

  /// No description provided for @pageGuideReplay.
  ///
  /// In en, this message translates to:
  /// **'See this page\'s guide again'**
  String get pageGuideReplay;

  /// No description provided for @pageGuideDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get pageGuideDone;

  /// No description provided for @libraryGuide1.
  ///
  /// In en, this message translates to:
  /// **'From here you search the whole Library: Italian, English or SRD name, even with a typo or two.'**
  String get libraryGuide1;

  /// No description provided for @libraryGuide2.
  ///
  /// In en, this message translates to:
  /// **'Each tile is a section, with its number of entries. Where it says \"Coming soon\" the shelves are still empty.'**
  String get libraryGuide2;

  /// No description provided for @guideStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String guideStepOf(int step, int total);

  /// No description provided for @guideSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip the guide'**
  String get guideSkip;

  /// No description provided for @guideNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get guideNext;

  /// No description provided for @guideStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start'**
  String get guideStart;

  /// No description provided for @tipGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get tipGotIt;

  /// No description provided for @tipSettings.
  ///
  /// In en, this message translates to:
  /// **'Here you set everything up: look, language, dice and account. Search for an item with the field at the top.'**
  String get tipSettings;

  /// No description provided for @tipDice.
  ///
  /// In en, this message translates to:
  /// **'Try a roll below: you can roll your real dice and type the result, or let the app roll.'**
  String get tipDice;

  /// No description provided for @lucienTips.
  ///
  /// In en, this message translates to:
  /// **'Lucien\'s tips'**
  String get lucienTips;

  /// No description provided for @lucienTipsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Small help bubbles, each shown only once'**
  String get lucienTipsSubtitle;

  /// No description provided for @lucienTipsReset.
  ///
  /// In en, this message translates to:
  /// **'Restore tips'**
  String get lucienTipsReset;

  /// No description provided for @lucienTipsResetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Brings back all the tips you already closed'**
  String get lucienTipsResetSubtitle;

  /// No description provided for @lucienTipsResetDone.
  ///
  /// In en, this message translates to:
  /// **'Done: Lucien\'s tips will come back, once each.'**
  String get lucienTipsResetDone;

  /// No description provided for @infoLucienGuide.
  ///
  /// In en, this message translates to:
  /// **'Lucien\'s guide'**
  String get infoLucienGuide;

  /// No description provided for @infoLucienGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See the short first-launch guide again'**
  String get infoLucienGuideSubtitle;

  /// No description provided for @devMascot.
  ///
  /// In en, this message translates to:
  /// **'Lucien test'**
  String get devMascot;

  /// No description provided for @devMascotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The 15 expressions, the speech bubble and the effects'**
  String get devMascotSubtitle;

  /// No description provided for @devMascotLive.
  ///
  /// In en, this message translates to:
  /// **'Eyelids and mouth (experimental)'**
  String get devMascotLive;

  /// No description provided for @devMascotLiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Drawn over the image; only on some expressions'**
  String get devMascotLiveSubtitle;

  /// No description provided for @devMascotTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk'**
  String get devMascotTalk;

  /// No description provided for @devMascotTalkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Moves the experimental mouth'**
  String get devMascotTalkSubtitle;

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

  /// No description provided for @newsIntro.
  ///
  /// In en, this message translates to:
  /// **'I\'ve just leafed through the workshop ledger. Here\'s what changed:'**
  String get newsIntro;

  /// No description provided for @newsSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get newsSkip;

  /// No description provided for @privacyPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'AtlasLantern privacy notice (updated 30 December 2026)\n\nWho we are\nAtlasLantern is a free app for tabletop groups, run by Tommaso Dal Santo (AtlasLantern), the data controller. Contact: atlaslanternproject@gmail.com.\n\nWhat we collect\n• Your email address and how you sign in (email and password, Google or Discord). If you use Discord we only keep the link between your Discord ID and your account.\n• Your username and the date your profile was created.\n• The portrait you choose to upload, if any (resized by the app, at most 1 MB).\n• If you create a character, also the text you write (name, appearance, personality and story). You can export it, and it is deleted with the character or with your account.\n• Your characters\' portraits, if you upload them: one image per character, visible only to you. They are deleted when you remove the portrait, delete the character or delete your account.\n• Your app preferences (language, appearance, accessibility, gameplay, alerts, dice mode), so you find them on every device.\nOn your device only: navigation, vibration, sounds, roll history, \"Stay signed in\" and the last version whose news you have seen.\n\nWhat we never do\nNo advertising, no profiling, no selling of data, no artificial intelligence.\n\nWhere the data lives\nOn Google Firebase services (Authentication, Firestore, Storage, Hosting and server functions in europe-west1, Belgium). On the website we use Google reCAPTCHA Enterprise (Firebase App Check) to block automated requests: Google receives technical data about the browser and device, with no \"I\'m not a robot\" test. Google may keep technical logs (for example the IP address) to run the service. Data location: European Union — profile and username in Firestore region eur3 (Europe), portraits in Cloud Storage region europe-west1 (Belgium).\n\nWhy we use it\nTo let you sign in, to protect the service from abuse and to show your username to other players. Legal basis: providing the service you ask for.\n\nWho can see it\nOther players can see your username. Only you can see your email and profile (and the owner, when you ask for help).\n\nHow long we keep it\nAs long as you have an account. You can delete it from Settings > Account: your profile, username, preferences, portrait, characters with their portraits and Discord link are deleted.\n\nYour rights\nYou can ask to access, correct, delete or receive a copy of your data, and object to its use, by writing to the contact address. You can also complain to your data protection authority.\n\nEmails to support\nIf you write to us, we receive your email address and what you write; the app only adds the version, language and platform.'**
  String get privacyPolicyBody;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get commonLoading;

  /// No description provided for @appearanceHomeList.
  ///
  /// In en, this message translates to:
  /// **'Map as a list'**
  String get appearanceHomeList;

  /// No description provided for @appearanceHomeListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The Map places as cards, without the drawing'**
  String get appearanceHomeListSubtitle;

  /// No description provided for @commonExit.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get commonExit;

  /// No description provided for @commonTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts in a short time: wait a few minutes and try again.'**
  String get commonTooManyAttempts;

  /// No description provided for @commonErrorCode.
  ///
  /// In en, this message translates to:
  /// **'Code: {code}'**
  String commonErrorCode(String code);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navHome;

  /// No description provided for @navCharacters.
  ///
  /// In en, this message translates to:
  /// **'Tavern'**
  String get navCharacters;

  /// No description provided for @navCampaigns.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get navCampaigns;

  /// No description provided for @navCompendium.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navCompendium;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Tower'**
  String get navSettings;

  /// No description provided for @navHomePage.
  ///
  /// In en, this message translates to:
  /// **'main page'**
  String get navHomePage;

  /// No description provided for @navCharactersPage.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get navCharactersPage;

  /// No description provided for @navCampaignsPage.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get navCampaignsPage;

  /// No description provided for @navCompendiumPage.
  ///
  /// In en, this message translates to:
  /// **'2024 rules compendium'**
  String get navCompendiumPage;

  /// No description provided for @navSettingsPage.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettingsPage;

  /// No description provided for @navSpoken.
  ///
  /// In en, this message translates to:
  /// **'{place}, {page}'**
  String navSpoken(String place, String page);

  /// No description provided for @navPageTitle.
  ///
  /// In en, this message translates to:
  /// **'{place} · {page}'**
  String navPageTitle(String place, String page);

  /// No description provided for @appMotto.
  ///
  /// In en, this message translates to:
  /// **'Light the lantern: adventure awaits.'**
  String get appMotto;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBack;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authUsername;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authForgotPassword;

  /// No description provided for @authStaySignedIn.
  ///
  /// In en, this message translates to:
  /// **'Stay signed in'**
  String get authStaySignedIn;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get authSigningIn;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Join the party'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authHaveAccount;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authCreateAccount;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authSignUp;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get authWithGoogle;

  /// No description provided for @authWithDiscord.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Discord'**
  String get authWithDiscord;

  /// No description provided for @authErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password: check them and try again. If you forgot the password, use “Forgot your password?”.'**
  String get authErrorNotFound;

  /// No description provided for @authErrorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password: check it and try again, or use “Forgot your password?”.'**
  String get authErrorWrongPassword;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email: write it in full, for example name@example.com.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorDenied.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed, maybe because of the connection: check your internet and try again.'**
  String get authErrorDenied;

  /// No description provided for @authErrorFillAll.
  ///
  /// In en, this message translates to:
  /// **'Some fields are empty: fill in username, email and both passwords.'**
  String get authErrorFillAll;

  /// No description provided for @authErrorFieldEmpty.
  ///
  /// In en, this message translates to:
  /// **'Fill in this field.'**
  String get authErrorFieldEmpty;

  /// No description provided for @authErrorPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two passwords are different: type the same one twice.'**
  String get authErrorPasswordsMismatch;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account: sign in, or use “Forgot your password?” if you do not remember it.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password too weak: make it longer and add numbers or symbols.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorRavenLost.
  ///
  /// In en, this message translates to:
  /// **'Invalid email: write it in full, for example name@example.com.'**
  String get authErrorRavenLost;

  /// No description provided for @authErrorRegisterFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-up failed, maybe because of the connection: check your internet and try again.'**
  String get authErrorRegisterFailed;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover password'**
  String get authResetTitle;

  /// No description provided for @authResetHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get authResetHint;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'📜 If the email is registered, we have sent you a scroll to recover your password. Check the spam folder too.'**
  String get authResetSent;

  /// No description provided for @authResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send it. Try again.'**
  String get authResetFailed;

  /// No description provided for @createUsernameHeading.
  ///
  /// In en, this message translates to:
  /// **'Choose your adventurer name'**
  String get createUsernameHeading;

  /// No description provided for @createUsernameSaveError.
  ///
  /// In en, this message translates to:
  /// **'Username not saved, maybe because of the connection: check your internet and try again.'**
  String get createUsernameSaveError;

  /// No description provided for @usernameTooShort.
  ///
  /// In en, this message translates to:
  /// **'The username needs at least {min} characters.'**
  String usernameTooShort(int min);

  /// No description provided for @usernameTooLong.
  ///
  /// In en, this message translates to:
  /// **'The username can have at most {max} characters.'**
  String usernameTooLong(int max);

  /// No description provided for @usernameInvalidChars.
  ///
  /// In en, this message translates to:
  /// **'Use only letters without accents, numbers and underscore (_).'**
  String get usernameInvalidChars;

  /// No description provided for @usernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken. Choose another one.'**
  String get usernameTaken;

  /// No description provided for @usernameAlreadyHas.
  ///
  /// In en, this message translates to:
  /// **'You already have a username.'**
  String get usernameAlreadyHas;

  /// No description provided for @usernameNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Sign-in not found. Leave and come back in.'**
  String get usernameNotSignedIn;

  /// No description provided for @googleAuthInProgress.
  ///
  /// In en, this message translates to:
  /// **'Signing in with Google...'**
  String get googleAuthInProgress;

  /// No description provided for @googleAuthBlocked.
  ///
  /// In en, this message translates to:
  /// **'The browser blocked the Google window. Press Try again.'**
  String get googleAuthBlocked;

  /// No description provided for @googleAuthFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed: try again; if it happens again, report the code below.'**
  String get googleAuthFailed;

  /// No description provided for @loadingProfileError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile. Check the connection.'**
  String get loadingProfileError;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email address'**
  String get verifyTitle;

  /// No description provided for @verifySentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent an email to {email}.'**
  String verifySentTo(String email);

  /// No description provided for @verifyWrongAddress.
  ///
  /// In en, this message translates to:
  /// **'Wrong address? Change it'**
  String get verifyWrongAddress;

  /// No description provided for @verifyChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change email address'**
  String get verifyChangeTitle;

  /// No description provided for @verifySignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Your address has changed: sign in again with the new email.'**
  String get verifySignInAgain;

  /// No description provided for @verifyBody.
  ///
  /// In en, this message translates to:
  /// **'Open it and confirm your account before entering the Tavern. If you can\'t find it, check your spam folder too.'**
  String get verifyBody;

  /// No description provided for @verifyDone.
  ///
  /// In en, this message translates to:
  /// **'I have verified it'**
  String get verifyDone;

  /// No description provided for @verifyResend.
  ///
  /// In en, this message translates to:
  /// **'Send the email again'**
  String get verifyResend;

  /// No description provided for @verifyNotYet.
  ///
  /// In en, this message translates to:
  /// **'Your email is not verified yet: open the link we sent you (check the spam folder too), then press “I have verified it”.'**
  String get verifyNotYet;

  /// No description provided for @verifyResent.
  ///
  /// In en, this message translates to:
  /// **'Email sent again: check your inbox, and the spam folder too.'**
  String get verifyResent;

  /// No description provided for @verifyTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts in a short time: wait a few minutes and try again.'**
  String get verifyTooMany;

  /// No description provided for @verifyFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work, maybe because of the connection: check your internet and try again.'**
  String get verifyFailed;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutButton;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave AtlasLantern?'**
  String get logoutTitle;

  /// No description provided for @logoutBody.
  ///
  /// In en, this message translates to:
  /// **'The session will be closed on this device.'**
  String get logoutBody;

  /// No description provided for @logoutStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get logoutStay;

  /// No description provided for @diceChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your die'**
  String get diceChooseTitle;

  /// No description provided for @diceChooseButton.
  ///
  /// In en, this message translates to:
  /// **'Choose die ({dice})'**
  String diceChooseButton(String dice);

  /// No description provided for @diceModelAlt.
  ///
  /// In en, this message translates to:
  /// **'3D die'**
  String get diceModelAlt;

  /// No description provided for @diceModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Dice rolling mode'**
  String get diceModeTitle;

  /// No description provided for @diceModeManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get diceModeManual;

  /// No description provided for @diceModeManualDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the natural result of your physical die.'**
  String get diceModeManualDescription;

  /// No description provided for @diceModeAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get diceModeAutomatic;

  /// No description provided for @diceModeAutomaticDescription.
  ///
  /// In en, this message translates to:
  /// **'AtlasLantern rolls the die for you and shows the natural result.'**
  String get diceModeAutomaticDescription;

  /// No description provided for @diceTestEnterRoll.
  ///
  /// In en, this message translates to:
  /// **'Enter {dice} roll'**
  String diceTestEnterRoll(String dice);

  /// No description provided for @diceTestRange.
  ///
  /// In en, this message translates to:
  /// **'1 - {max}'**
  String diceTestRange(int max);

  /// No description provided for @diceTestOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'The {dice} goes from 1 to {max}'**
  String diceTestOutOfRange(String dice, int max);

  /// No description provided for @diceTestRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll {dice}'**
  String diceTestRoll(String dice);

  /// Intro text on the Language page.
  ///
  /// In en, this message translates to:
  /// **'Choose the language of AtlasLantern: it applies to the whole app and to the emails we send you.'**
  String get languageIntro;

  /// No description provided for @languageSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a language'**
  String get languageSearchHint;

  /// No description provided for @languageNoResults.
  ///
  /// In en, this message translates to:
  /// **'No language found.'**
  String get languageNoResults;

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

  /// No description provided for @accountDeleteOffline.
  ///
  /// In en, this message translates to:
  /// **'You need a connection to delete the account: nothing was deleted. Try again when you are online.'**
  String get accountDeleteOffline;

  /// No description provided for @logoutUnsyncedTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes not saved online yet'**
  String get logoutUnsyncedTitle;

  /// No description provided for @logoutUnsyncedBody.
  ///
  /// In en, this message translates to:
  /// **'This device has changes that have not reached the server yet, or that the server refused. If you sign out now they are lost. Reconnect and try again, or sign out anyway.'**
  String get logoutUnsyncedBody;

  /// No description provided for @logoutUnsyncedRetry.
  ///
  /// In en, this message translates to:
  /// **'Reconnect and try again'**
  String get logoutUnsyncedRetry;

  /// No description provided for @logoutUnsyncedExit.
  ///
  /// In en, this message translates to:
  /// **'Sign out anyway'**
  String get logoutUnsyncedExit;

  /// No description provided for @characterSaveIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'Change not saved'**
  String get characterSaveIssueTitle;

  /// No description provided for @characterSaveIssueBody.
  ///
  /// In en, this message translates to:
  /// **'The change to {name} was not saved online: {reason} It is still on this device: you can try again or let it go.'**
  String characterSaveIssueBody(String name, String reason);

  /// No description provided for @characterSaveReasonInvalid.
  ///
  /// In en, this message translates to:
  /// **'the data goes beyond the app\'s limits (for example more than 300 items).'**
  String get characterSaveReasonInvalid;

  /// No description provided for @characterSaveReasonDenied.
  ///
  /// In en, this message translates to:
  /// **'the server refused it (your sign-in may have expired: sign out and back in).'**
  String get characterSaveReasonDenied;

  /// No description provided for @characterSaveReasonOther.
  ///
  /// In en, this message translates to:
  /// **'the server or the network returned an error.'**
  String get characterSaveReasonOther;

  /// No description provided for @characterUndoPartial.
  ///
  /// In en, this message translates to:
  /// **'Partly undone: some data had already been changed on another device and stays as that device left it.'**
  String get characterUndoPartial;

  /// No description provided for @characterSaveDiscard.
  ///
  /// In en, this message translates to:
  /// **'Let it go'**
  String get characterSaveDiscard;

  /// No description provided for @characterNewShort.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get characterNewShort;

  /// No description provided for @characterNew.
  ///
  /// In en, this message translates to:
  /// **'New character'**
  String get characterNew;

  /// No description provided for @characterCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} characters'**
  String characterCount(int count, int max);

  /// No description provided for @characterLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You already have {max} characters, the maximum. Delete one to create a new one.'**
  String characterLimitReached(int max);

  /// No description provided for @characterEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The Tavern is still empty'**
  String get characterEmptyTitle;

  /// No description provided for @characterEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'The fire is lit: only your first hero is missing.'**
  String get characterEmptyBody;

  /// No description provided for @characterSummary.
  ///
  /// In en, this message translates to:
  /// **'Strength {strength} · {size}'**
  String characterSummary(int strength, String size);

  /// No description provided for @characterSize.
  ///
  /// In en, this message translates to:
  /// **'{size, select, tiny{Tiny} small{Small} medium{Medium} large{Large} huge{Huge} gargantuan{Gargantuan} other{Medium}}'**
  String characterSize(String size);

  /// No description provided for @characterFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit character'**
  String get characterFormEditTitle;

  /// No description provided for @characterFormName.
  ///
  /// In en, this message translates to:
  /// **'Character name'**
  String get characterFormName;

  /// No description provided for @characterFormNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write a name.'**
  String get characterFormNameEmpty;

  /// No description provided for @characterFormStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get characterFormStrength;

  /// No description provided for @characterFormStrengthHelp.
  ///
  /// In en, this message translates to:
  /// **'From 1 to 30: used to work out how much you can carry.'**
  String get characterFormStrengthHelp;

  /// No description provided for @characterFormStrengthDown.
  ///
  /// In en, this message translates to:
  /// **'Lower Strength'**
  String get characterFormStrengthDown;

  /// No description provided for @characterFormStrengthUp.
  ///
  /// In en, this message translates to:
  /// **'Raise Strength'**
  String get characterFormStrengthUp;

  /// No description provided for @characterFormSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get characterFormSize;

  /// No description provided for @characterFormCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get characterFormCreate;

  /// No description provided for @characterFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get characterFormSave;

  /// No description provided for @characterEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get characterEdit;

  /// No description provided for @characterDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get characterDelete;

  /// No description provided for @characterDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String characterDeleteTitle(String name);

  /// No description provided for @characterDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The character and their whole inventory will disappear from all your devices. This can\'t be undone.'**
  String get characterDeleteBody;

  /// No description provided for @characterNotFound.
  ///
  /// In en, this message translates to:
  /// **'This character is gone: maybe it was deleted on another device.'**
  String get characterNotFound;

  /// No description provided for @characterNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This character was saved by a newer version of AtlasLantern: you can look at it, but update the app to change it.'**
  String get characterNewerVersion;

  /// No description provided for @characterLoadError.
  ///
  /// In en, this message translates to:
  /// **'I can\'t read your characters. Check your connection and reopen the page.'**
  String get characterLoadError;

  /// No description provided for @characterMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get characterMoreActions;

  /// No description provided for @characterUnsavedBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change not saved online: tap to decide} other{{count} changes not saved online: tap to decide}}'**
  String characterUnsavedBanner(int count);

  /// No description provided for @characterSectionBase.
  ///
  /// In en, this message translates to:
  /// **'Character details'**
  String get characterSectionBase;

  /// No description provided for @charactersGuide1.
  ///
  /// In en, this message translates to:
  /// **'This is the Tavern, where your characters live. Tap \"New character\": a name, Strength and size are enough to start.'**
  String get charactersGuide1;

  /// No description provided for @charactersGuide2.
  ///
  /// In en, this message translates to:
  /// **'Tap a character to open their sheet, with purse and inventory. You can have up to 20, even without a connection.'**
  String get charactersGuide2;

  /// No description provided for @commonNumberRange.
  ///
  /// In en, this message translates to:
  /// **'Write a whole number from {min} to {max}.'**
  String commonNumberRange(int min, int max);

  /// No description provided for @characterSheetGuide1.
  ///
  /// In en, this message translates to:
  /// **'This is the character sheet. The tabs split sheet, magic, bag, features and story. At the top, the arrow levels your character up; the gear opens the menu: \"Edit character\" (the portrait is there too), this guide and \"Delete\", which always asks first.'**
  String get characterSheetGuide1;

  /// No description provided for @faqQ41.
  ///
  /// In en, this message translates to:
  /// **'How do I create a character?'**
  String get faqQ41;

  /// No description provided for @faqA41.
  ///
  /// In en, this message translates to:
  /// **'Open the Tavern (Characters) and tap \"New character\": write the name, choose Strength (1 to 30, with − and + or by tapping the number) and size, then \"Create\". Their sheet opens. You can have up to 20 characters; from the sheet you change them with \"Edit\" or delete them with the bin. It also works offline: changes are saved online as soon as the network is back. If the server refuses one, \"Change not saved\" appears: you can retry or let it go.'**
  String get faqA41;

  /// No description provided for @characterPurse.
  ///
  /// In en, this message translates to:
  /// **'Purse'**
  String get characterPurse;

  /// No description provided for @characterCoinName.
  ///
  /// In en, this message translates to:
  /// **'{code, select, MON001{Copper} MON002{Silver} MON003{Electrum} MON004{Gold} MON005{Platinum} other{{code}}}'**
  String characterCoinName(String code);

  /// No description provided for @characterCoinLess.
  ///
  /// In en, this message translates to:
  /// **'Remove one coin: {coin}'**
  String characterCoinLess(String coin);

  /// No description provided for @characterCoinMore.
  ///
  /// In en, this message translates to:
  /// **'Add one coin: {coin}'**
  String characterCoinMore(String coin);

  /// No description provided for @characterCoinHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many coins: {coin}?'**
  String characterCoinHowMany(String coin);

  /// No description provided for @characterCoinCount.
  ///
  /// In en, this message translates to:
  /// **'{coin}: {count}'**
  String characterCoinCount(String coin, int count);

  /// No description provided for @characterPurseTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {value} gp'**
  String characterPurseTotal(String value);

  /// No description provided for @characterExchange.
  ///
  /// In en, this message translates to:
  /// **'Change to GP'**
  String get characterExchange;

  /// No description provided for @characterExchangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change everything to gold?'**
  String get characterExchangeTitle;

  /// No description provided for @characterExchangeBody.
  ///
  /// In en, this message translates to:
  /// **'All coins become gold pieces; whatever is left stays in silver and copper. The total value doesn\'t change: {value} gp.'**
  String characterExchangeBody(String value);

  /// No description provided for @characterExchangeDone.
  ///
  /// In en, this message translates to:
  /// **'Already all in gold'**
  String get characterExchangeDone;

  /// No description provided for @characterCoinWeight.
  ///
  /// In en, this message translates to:
  /// **'Count the weight of coins'**
  String get characterCoinWeight;

  /// No description provided for @characterCoinWeightHelp.
  ///
  /// In en, this message translates to:
  /// **'50 coins weigh {weight}: now {coins} coins = {total}. Off at the start: the DM decides.'**
  String characterCoinWeightHelp(String weight, int coins, String total);

  /// No description provided for @characterLoad.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get characterLoad;

  /// No description provided for @characterLoadValue.
  ///
  /// In en, this message translates to:
  /// **'{load} of {capacity}'**
  String characterLoadValue(String load, String capacity);

  /// No description provided for @characterLoadHelp.
  ///
  /// In en, this message translates to:
  /// **'You can carry up to {capacity} (Strength {strength}, size {size}). Drag, lift or push: up to {drag}.'**
  String characterLoadHelp(String capacity, int strength, String size, String drag);

  /// No description provided for @characterLoadOver.
  ///
  /// In en, this message translates to:
  /// **'Over your load: you can only drag, lift or push up to {drag}, with Speed at most {speed}. It\'s only a warning: the DM decides.'**
  String characterLoadOver(String drag, String speed);

  /// No description provided for @characterLoadNoCoins.
  ///
  /// In en, this message translates to:
  /// **'Coins don\'t count (switch off).'**
  String get characterLoadNoCoins;

  /// No description provided for @characterSheetGuide2.
  ///
  /// In en, this message translates to:
  /// **'In the Bag tap Coins to add, remove or change them to gold, and Weight to see your load. If you carry too much you get a warning, but it never blocks anything: the DM decides.'**
  String get characterSheetGuide2;

  /// No description provided for @faqQ42.
  ///
  /// In en, this message translates to:
  /// **'How do the Purse and the Load work?'**
  String get faqQ42;

  /// No description provided for @faqA42.
  ///
  /// In en, this message translates to:
  /// **'In the character sheet, the Purse holds the manual\'s 5 coins: tap − and + or the number to type the amount. The total is always in gold pieces. \"Change to GP\" turns everything into gold and leaves the rest in silver and copper, without changing the value. The Load compares what you carry with the maximum (Strength × 15 lb for Small and Medium sizes): over the limit you see a warning, but the app never blocks anything, the DM decides. Coin weight (50 coins = 1 lb) counts only if you turn on the switch in the Purse.'**
  String get faqA42;

  /// No description provided for @inventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventoryTitle;

  /// No description provided for @inventoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'The inventory is empty. Add items from the Library: open an item and tap \"Add to inventory\".'**
  String get inventoryEmpty;

  /// No description provided for @inventoryAddFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Add from the Library'**
  String get inventoryAddFromLibrary;

  /// No description provided for @inventoryRowQuantity.
  ///
  /// In en, this message translates to:
  /// **'× {count}'**
  String inventoryRowQuantity(int count);

  /// No description provided for @inventoryRowWeight.
  ///
  /// In en, this message translates to:
  /// **'{weight}'**
  String inventoryRowWeight(String weight);

  /// No description provided for @inventoryContents.
  ///
  /// In en, this message translates to:
  /// **'Contents: {contents} of {capacity}'**
  String inventoryContents(String contents, String capacity);

  /// No description provided for @inventoryContainerFull.
  ///
  /// In en, this message translates to:
  /// **'Too full: the contents go over the capacity. It\'s only a warning: the DM decides.'**
  String get inventoryContainerFull;

  /// No description provided for @inventoryMissing.
  ///
  /// In en, this message translates to:
  /// **'Item no longer in the Library ({code})'**
  String inventoryMissing(String code);

  /// No description provided for @inventoryMissingHelp.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer in the Library (or it\'s in the private pack, not available): it stays in the inventory but without weight.'**
  String get inventoryMissingHelp;

  /// No description provided for @inventoryOnPerson.
  ///
  /// In en, this message translates to:
  /// **'On you'**
  String get inventoryOnPerson;

  /// No description provided for @inventoryInside.
  ///
  /// In en, this message translates to:
  /// **'Inside: {name}'**
  String inventoryInside(String name);

  /// No description provided for @inventoryAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to inventory'**
  String get inventoryAddTitle;

  /// No description provided for @inventoryAddCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get inventoryAddCharacter;

  /// No description provided for @inventoryAddWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get inventoryAddWhere;

  /// No description provided for @inventoryAddQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get inventoryAddQuantity;

  /// No description provided for @inventoryAddConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get inventoryAddConfirm;

  /// No description provided for @inventoryAdded.
  ///
  /// In en, this message translates to:
  /// **'Added: {count} × {item} to {name}\'s inventory.'**
  String inventoryAdded(int count, String item, String name);

  /// No description provided for @inventoryNoCharacters.
  ///
  /// In en, this message translates to:
  /// **'To add items you need a character: create one in the Tavern (Characters).'**
  String get inventoryNoCharacters;

  /// No description provided for @inventoryFull.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s inventory is full (300 rows at most) or the quantity goes over 9999.'**
  String inventoryFull(String name);

  /// No description provided for @inventoryLess.
  ///
  /// In en, this message translates to:
  /// **'Remove one'**
  String get inventoryLess;

  /// No description provided for @inventoryMore.
  ///
  /// In en, this message translates to:
  /// **'Add one'**
  String get inventoryMore;

  /// No description provided for @inventoryHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many?'**
  String get inventoryHowMany;

  /// No description provided for @inventoryMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get inventoryMove;

  /// No description provided for @inventoryMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you move it?'**
  String get inventoryMoveTitle;

  /// No description provided for @inventoryRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from inventory'**
  String get inventoryRemove;

  /// No description provided for @inventoryRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {item}?'**
  String inventoryRemoveTitle(String item);

  /// No description provided for @inventoryRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'The row disappears from the inventory. If it\'s a container, what\'s inside stays and goes where the container was.'**
  String get inventoryRemoveBody;

  /// No description provided for @inventoryOpenLibrary.
  ///
  /// In en, this message translates to:
  /// **'Open in the Library'**
  String get inventoryOpenLibrary;

  /// No description provided for @inventoryReadOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get inventoryReadOnly;

  /// No description provided for @characterSheetGuide3.
  ///
  /// In en, this message translates to:
  /// **'Also in the Bag, tap an item to use it (a charge, a potion, a torch), change its quantity, move it or remove it; if you make a mistake there\'s \"Undo\". \"Add an item\" takes it from the Library or lets you write it yourself as a \"Personal item\". Rests, for now, recharge only items.'**
  String get characterSheetGuide3;

  /// No description provided for @faqQ43.
  ///
  /// In en, this message translates to:
  /// **'How do I add and arrange a character\'s items?'**
  String get faqQ43;

  /// No description provided for @faqA43.
  ///
  /// In en, this message translates to:
  /// **'Open an item in the Library and tap \"Add to inventory\": choose the character, where to put it (on you or inside a backpack, a pouch…) and how many. It starts with one pack from the manual, for example 20 arrows. If the same item is already in the same place, the quantity adds up. In the sheet, tap an item to change the quantity, move it (never inside itself) or remove it: if you remove a container, what\'s inside stays. If a container is too full you see a warning, but nothing is blocked: the DM decides.'**
  String get faqA43;

  /// No description provided for @personalItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Personal item'**
  String get personalItemLabel;

  /// No description provided for @personalItemAdd.
  ///
  /// In en, this message translates to:
  /// **'Add personal item'**
  String get personalItemAdd;

  /// No description provided for @personalItemEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit personal item'**
  String get personalItemEdit;

  /// No description provided for @personalItemHelp.
  ///
  /// In en, this message translates to:
  /// **'An item that isn\'t in the Library (a keepsake, a letter…). It stays only in this character\'s inventory.'**
  String get personalItemHelp;

  /// No description provided for @personalItemName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get personalItemName;

  /// No description provided for @personalItemWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight of one piece ({unit})'**
  String personalItemWeight(String unit);

  /// No description provided for @personalItemWeightWrong.
  ///
  /// In en, this message translates to:
  /// **'Write a weight from 0 to {max}, for example 0.5.'**
  String personalItemWeightWrong(String max);

  /// No description provided for @faqQ44.
  ///
  /// In en, this message translates to:
  /// **'What is a \"Personal item\"?'**
  String get faqQ44;

  /// No description provided for @faqA44.
  ///
  /// In en, this message translates to:
  /// **'It\'s an item you write yourself because it isn\'t in the Library: a letter, a keepsake, a trophy. In the sheet tap \"Add personal item\", write the name, the weight of one piece (in kg or lb as in Settings, even 0.5) and the quantity. It counts towards your load and can go inside a container, but it isn\'t a container and has no uses. It stays only in that character\'s inventory: it never appears in the Library.'**
  String get faqA44;

  /// No description provided for @itemChargesLeft.
  ///
  /// In en, this message translates to:
  /// **'Uses left: {left} of {max}'**
  String itemChargesLeft(int left, int max);

  /// No description provided for @itemChargesNone.
  ///
  /// In en, this message translates to:
  /// **'No uses left.'**
  String get itemChargesNone;

  /// No description provided for @itemUsedTitle.
  ///
  /// In en, this message translates to:
  /// **'You used: {item}'**
  String itemUsedTitle(String item);

  /// No description provided for @itemUsedCharge.
  ///
  /// In en, this message translates to:
  /// **'One charge less: {left} of {max} left.'**
  String itemUsedCharge(int left, int max);

  /// No description provided for @itemUsedConsume.
  ///
  /// In en, this message translates to:
  /// **'One piece less: {left} left.'**
  String itemUsedConsume(int left);

  /// No description provided for @itemUsedLast.
  ///
  /// In en, this message translates to:
  /// **'It was the last one: the row was removed from the inventory.'**
  String get itemUsedLast;

  /// No description provided for @itemHealing.
  ///
  /// In en, this message translates to:
  /// **'You regain {dice} hit points: roll the dice and add them up. For now you track hit points yourself: they\'ll come with the full sheet.'**
  String itemHealing(String dice);

  /// No description provided for @itemUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get itemUndo;

  /// No description provided for @itemUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone.'**
  String get itemUndone;

  /// No description provided for @itemLightOff.
  ///
  /// In en, this message translates to:
  /// **'Put out'**
  String get itemLightOff;

  /// No description provided for @itemLightSaved.
  ///
  /// In en, this message translates to:
  /// **'Time is counted by hand (the DM decides) and stays saved in the character.'**
  String get itemLightSaved;

  /// No description provided for @itemLightBurntOut.
  ///
  /// In en, this message translates to:
  /// **'Throw away the burnt one'**
  String get itemLightBurntOut;

  /// No description provided for @restTitle.
  ///
  /// In en, this message translates to:
  /// **'Rests'**
  String get restTitle;

  /// No description provided for @restShort.
  ///
  /// In en, this message translates to:
  /// **'Short rest'**
  String get restShort;

  /// No description provided for @restLong.
  ///
  /// In en, this message translates to:
  /// **'Long rest'**
  String get restLong;

  /// No description provided for @restDawn.
  ///
  /// In en, this message translates to:
  /// **'It\'s dawn'**
  String get restDawn;

  /// No description provided for @restOnlyItems.
  ///
  /// In en, this message translates to:
  /// **'For now these buttons recharge ONLY items with uses. Hit points, Hit Dice and abilities will come with the full sheet: track them yourself, as always the DM decides.'**
  String get restOnlyItems;

  /// No description provided for @restDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items to recharge.} =1{1 item recharged.} other{{count} items recharged.}}'**
  String restDone(int count);

  /// No description provided for @faqQ45.
  ///
  /// In en, this message translates to:
  /// **'How do I use an item and what do the Rest buttons do?'**
  String get faqQ45;

  /// No description provided for @faqA45.
  ///
  /// In en, this message translates to:
  /// **'In the sheet tap the item: if it has uses you see how many are left and \"Use a charge\"; if it\'s a consumable \"Use\" removes one piece (the last one disappears). The Potion of Healing reminds you that you regain 2d4+2 hit points: you roll the dice. Lights can be lit, \"10 minutes pass\" counts time by hand and stays saved. After a use there\'s always \"Undo\", which undoes only that action. \"Short rest\", \"Long rest\" and \"It\'s dawn\" for now recharge ONLY the items that recharge that way: hit points and Hit Dice will come with the full sheet.'**
  String get faqA45;

  /// No description provided for @faqQ46.
  ///
  /// In en, this message translates to:
  /// **'With very large text some sheet commands wrap to a new line: is that normal?'**
  String get faqQ46;

  /// No description provided for @faqA46.
  ///
  /// In en, this message translates to:
  /// **'Yes. When the screen is narrow and the text is very large (for example 200%), commands such as \"Edit\" and the coin − and + buttons move below the name, so nothing goes off screen and everything stays easy to tap.'**
  String get faqA46;

  /// No description provided for @deletionInterruptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Deletion to finish'**
  String get deletionInterruptedTitle;

  /// No description provided for @deletionInterruptedBody.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account stopped halfway (for example with no connection or with the app closed): profile, username and characters are already deleted, but the account still exists. To finish, confirm below.'**
  String get deletionInterruptedBody;

  /// No description provided for @deletionInterruptedKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep the account: choose a new username'**
  String get deletionInterruptedKeep;

  /// No description provided for @faqQ47.
  ///
  /// In en, this message translates to:
  /// **'Deleting my account was interrupted: what happens?'**
  String get faqQ47;

  /// No description provided for @faqA47.
  ///
  /// In en, this message translates to:
  /// **'Nothing serious: the account is deleted last, so you can still sign in. If it stopped after the profile, signing back in on this device shows \"Deletion to finish\": confirm to finish, or keep the account with a new username. On another device the app asks for a username: you can repeat the deletion from Settings > Account.'**
  String get faqA47;

  /// No description provided for @guestBrowseLibrary.
  ///
  /// In en, this message translates to:
  /// **'Browse the Library without signing in'**
  String get guestBrowseLibrary;

  /// No description provided for @guestBarBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re a guest: you only see SRD 5.2.1 content (CC-BY-4.0). For characters, dice and favorites:'**
  String get guestBarBody;

  /// No description provided for @guestSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get guestSignIn;

  /// No description provided for @guestRegister.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get guestRegister;

  /// No description provided for @guestEntrySource.
  ///
  /// In en, this message translates to:
  /// **'Source: System Reference Document 5.2.1 by Wizards of the Coast LLC, CC-BY-4.0 license.'**
  String get guestEntrySource;

  /// No description provided for @signInNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in needed'**
  String get signInNeededTitle;

  /// No description provided for @signInNeededBody.
  ///
  /// In en, this message translates to:
  /// **'To {reason}, sign in with your account or sign up: it\'s free. Meanwhile you can keep browsing the Library.'**
  String signInNeededBody(String reason);

  /// No description provided for @signInNeededLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get signInNeededLater;

  /// No description provided for @signInReasonFavorite.
  ///
  /// In en, this message translates to:
  /// **'save favorites'**
  String get signInReasonFavorite;

  /// No description provided for @signInReasonInventory.
  ///
  /// In en, this message translates to:
  /// **'add items to your characters\' inventory'**
  String get signInReasonInventory;

  /// No description provided for @signInReasonCharacter.
  ///
  /// In en, this message translates to:
  /// **'add entries to your characters'**
  String get signInReasonCharacter;

  /// No description provided for @guestJoin.
  ///
  /// In en, this message translates to:
  /// **'Sign in or sign up'**
  String get guestJoin;

  /// No description provided for @signInReasonGuest.
  ///
  /// In en, this message translates to:
  /// **'use characters, dice and favorites'**
  String get signInReasonGuest;

  /// No description provided for @faqQ48.
  ///
  /// In en, this message translates to:
  /// **'Can I use AtlasLantern without an account?'**
  String get faqQ48;

  /// No description provided for @faqA48.
  ///
  /// In en, this message translates to:
  /// **'Yes, to browse the Library: on the sign-in page tap \"Browse the Library without signing in\". As a guest you only see approved SRD 5.2.1 content, with its source credited, and nothing is saved (no favorites, no recently opened). For characters, dice, favorites and anything that is saved, tap \"Sign in\" or \"Sign up\": it\'s free.'**
  String get faqA48;

  /// No description provided for @faqQ49.
  ///
  /// In en, this message translates to:
  /// **'Does the site work without a connection?'**
  String get faqQ49;

  /// No description provided for @faqA49.
  ///
  /// In en, this message translates to:
  /// **'Yes, after opening it at least once online: the browser keeps a copy of the site (about 30 MB) with the SRD Library, icons and fonts. If you were signed in you\'ll also find your characters; changes are sent when the connection comes back. Online, the latest version always opens. 3D dice work offline only if you already used them online. On iPhone the browser may delete the copy after a few weeks without visits.'**
  String get faqA49;

  /// No description provided for @faqQ50.
  ///
  /// In en, this message translates to:
  /// **'Can I roll dice without a connection?'**
  String get faqQ50;

  /// No description provided for @faqA50.
  ///
  /// In en, this message translates to:
  /// **'Yes. Rolling and the result always work. Without a connection the 3D die may not appear (it shows only if you have already used it online since the last update): in that case you only see the result.'**
  String get faqA50;

  /// No description provided for @faqQ51.
  ///
  /// In en, this message translates to:
  /// **'Why does the high-readability font appear a moment later?'**
  String get faqQ51;

  /// No description provided for @faqA51.
  ///
  /// In en, this message translates to:
  /// **'To open the site faster, the font is downloaded only when you turn it on (Settings > Accessibility). The first time you see the normal font for a moment; then it stays on the device and works without a connection too.'**
  String get faqA51;

  /// No description provided for @compToolKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, artisan{Artisan’s tool} other{Other tool}}'**
  String compToolKind(String kind);

  /// No description provided for @compToolKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Tool type'**
  String get compToolKindLabel;

  /// No description provided for @compToolUtilizeDc.
  ///
  /// In en, this message translates to:
  /// **'Utilize DC'**
  String get compToolUtilizeDc;

  /// No description provided for @compToolCrafts.
  ///
  /// In en, this message translates to:
  /// **'Craft'**
  String get compToolCrafts;

  /// No description provided for @compToolVariantOf.
  ///
  /// In en, this message translates to:
  /// **'Variant of'**
  String get compToolVariantOf;

  /// No description provided for @compToolGroup.
  ///
  /// In en, this message translates to:
  /// **'{group, select, gaming_set{Gaming Set} musical_instrument{Musical Instrument} other{{group}}}'**
  String compToolGroup(String group);

  /// No description provided for @compWeaponGroup.
  ///
  /// In en, this message translates to:
  /// **'{group, select, simple_melee{Simple Melee Weapon} simple_ranged{Simple Ranged Weapon} martial_melee{Martial Melee Weapon} martial_ranged{Martial Ranged Weapon} other{{group}}}'**
  String compWeaponGroup(String group);

  /// No description provided for @compWeaponGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Weapon type'**
  String get compWeaponGroupLabel;

  /// No description provided for @compWeaponDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get compWeaponDamage;

  /// No description provided for @compWeaponDamageValue.
  ///
  /// In en, this message translates to:
  /// **'{dice} ({type})'**
  String compWeaponDamageValue(String dice, String type);

  /// No description provided for @compWeaponVersatile.
  ///
  /// In en, this message translates to:
  /// **'Two-handed damage'**
  String get compWeaponVersatile;

  /// No description provided for @compWeaponProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get compWeaponProperties;

  /// No description provided for @compWeaponRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get compWeaponRange;

  /// No description provided for @compWeaponRangeValue.
  ///
  /// In en, this message translates to:
  /// **'{normal} (long {long})'**
  String compWeaponRangeValue(String normal, String long);

  /// No description provided for @compWeaponAmmo.
  ///
  /// In en, this message translates to:
  /// **'Ammunition'**
  String get compWeaponAmmo;

  /// No description provided for @compWeaponMastery.
  ///
  /// In en, this message translates to:
  /// **'Mastery'**
  String get compWeaponMastery;

  /// No description provided for @compWeaponUsedBy.
  ///
  /// In en, this message translates to:
  /// **'Weapons'**
  String get compWeaponUsedBy;

  /// No description provided for @compArmorGroup.
  ///
  /// In en, this message translates to:
  /// **'{group, select, light{Light Armor} medium{Medium Armor} heavy{Heavy Armor} shield{Shield} other{{group}}}'**
  String compArmorGroup(String group);

  /// No description provided for @compArmorGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Armor type'**
  String get compArmorGroupLabel;

  /// No description provided for @compArmorClass.
  ///
  /// In en, this message translates to:
  /// **'Armor Class (AC)'**
  String get compArmorClass;

  /// No description provided for @compArmorAcDex.
  ///
  /// In en, this message translates to:
  /// **'{base} + Dex modifier'**
  String compArmorAcDex(int base);

  /// No description provided for @compArmorAcDexMax.
  ///
  /// In en, this message translates to:
  /// **'{base} + Dex modifier (max {max})'**
  String compArmorAcDexMax(int base, int max);

  /// No description provided for @compArmorStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get compArmorStrength;

  /// No description provided for @compArmorStealth.
  ///
  /// In en, this message translates to:
  /// **'Stealth'**
  String get compArmorStealth;

  /// No description provided for @compArmorDisadvantage.
  ///
  /// In en, this message translates to:
  /// **'Disadvantage'**
  String get compArmorDisadvantage;

  /// No description provided for @compArmorDon.
  ///
  /// In en, this message translates to:
  /// **'Don'**
  String get compArmorDon;

  /// No description provided for @compArmorDoff.
  ///
  /// In en, this message translates to:
  /// **'Doff'**
  String get compArmorDoff;

  /// No description provided for @compArmorUtilizeAction.
  ///
  /// In en, this message translates to:
  /// **'Utilize action'**
  String get compArmorUtilizeAction;

  /// No description provided for @faqQ52.
  ///
  /// In en, this message translates to:
  /// **'Where do I find weapons, armor and tools?'**
  String get faqQ52;

  /// No description provided for @faqA52.
  ///
  /// In en, this message translates to:
  /// **'In the Library, under Items, with the Category filter (Tool, Weapon, Armor); weapon properties and masteries are under Rules. They are approved SRD 5.2.1 content: visible even without signing in and offline.'**
  String get faqA52;

  /// No description provided for @faqQ53.
  ///
  /// In en, this message translates to:
  /// **'How does the sheet work out Armor Class and rolls?'**
  String get faqQ53;

  /// No description provided for @faqA53.
  ///
  /// In en, this message translates to:
  /// **'Tap a number on the sheet: \"Why this number?\" shows the sum step by step. Armor Class counts the armor and shield you carry on you; magic items and spells are not counted. Weapon attack rolls are not there yet: add them up yourself. The DM always has the last word.'**
  String get faqA53;

  /// No description provided for @faqQ54.
  ///
  /// In en, this message translates to:
  /// **'Why is the blowgun\'s range 7.5 m and not 7 m?'**
  String get faqQ54;

  /// No description provided for @faqA54.
  ///
  /// In en, this message translates to:
  /// **'The app converts the English book\'s feet into metres (25 feet = 7.5 m), like every distance. The Italian SRD table says 7 m: the official text stays, the calculation follows the original. You can switch to feet in Settings > Gameplay.'**
  String get faqA54;

  /// No description provided for @compPackContents.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get compPackContents;

  /// No description provided for @compPackItem.
  ///
  /// In en, this message translates to:
  /// **'{count} × {name}'**
  String compPackItem(int count, String name);

  /// No description provided for @compLanguageRarityLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get compLanguageRarityLabel;

  /// No description provided for @compLanguageRarity.
  ///
  /// In en, this message translates to:
  /// **'{rarity, select, standard{Standard language} rare{Rare language} other{{rarity}}}'**
  String compLanguageRarity(String rarity);

  /// No description provided for @compLanguageRoll.
  ///
  /// In en, this message translates to:
  /// **'1d12 roll'**
  String get compLanguageRoll;

  /// No description provided for @inventoryPackNote.
  ///
  /// In en, this message translates to:
  /// **'You get {container} with all the pack\'s contents inside.'**
  String inventoryPackNote(String container);

  /// No description provided for @faqQ55.
  ///
  /// In en, this message translates to:
  /// **'What happens when I add an equipment pack to the inventory?'**
  String get faqQ55;

  /// No description provided for @faqA55.
  ///
  /// In en, this message translates to:
  /// **'You get its container (the backpack, or the chest for the diplomat\'s pack) with all the items inside, each with its quantity. The pack is not a separate item, so the weight is not counted twice. If not everything fits in the backpack (30 pounds), the heaviest items stay on the character, and the app tells you: the total weight does not change and you can move them as usual.'**
  String get faqA55;

  /// No description provided for @inventoryPackOutside.
  ///
  /// In en, this message translates to:
  /// **'Not everything fit in {container}: {items} carried on the person.'**
  String inventoryPackOutside(String container, String items);

  /// No description provided for @faqQ56.
  ///
  /// In en, this message translates to:
  /// **'Why are some items on my character instead of in the backpack after adding a pack?'**
  String get faqQ56;

  /// No description provided for @faqA56.
  ///
  /// In en, this message translates to:
  /// **'A backpack holds at most 30 pounds. If the pack\'s contents weigh more, the app leaves out the heaviest items (usually the rations) until the rest fits, and tells you. The total weight is the same and you can move them wherever you like, like any item.'**
  String get faqA56;

  /// No description provided for @compFeatCategory.
  ///
  /// In en, this message translates to:
  /// **'{category, select, origin{Origin Feat} general{General Feat} fightingStyle{Fighting Style Feat} epicBoon{Epic Boon Feat} other{{category}}}'**
  String compFeatCategory(String category);

  /// No description provided for @compFeatPrerequisite.
  ///
  /// In en, this message translates to:
  /// **'Prerequisite'**
  String get compFeatPrerequisite;

  /// No description provided for @compFeatNoPrerequisite.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get compFeatNoPrerequisite;

  /// No description provided for @compFeatLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}+'**
  String compFeatLevel(int level);

  /// No description provided for @compFeatAbilityMin.
  ///
  /// In en, this message translates to:
  /// **'{abilities} {min}+'**
  String compFeatAbilityMin(String abilities, int min);

  /// No description provided for @compFeatFeature.
  ///
  /// In en, this message translates to:
  /// **'{feature, select, fightingStyle{Fighting Style Feature} spellcasting{Spellcasting Feature} other{{feature}}}'**
  String compFeatFeature(String feature);

  /// No description provided for @compFeatRepeatable.
  ///
  /// In en, this message translates to:
  /// **'Repeatable'**
  String get compFeatRepeatable;

  /// No description provided for @compFeatIncreaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Ability Score Increase'**
  String get compFeatIncreaseLabel;

  /// No description provided for @compFeatIncreaseAny.
  ///
  /// In en, this message translates to:
  /// **'one of your choice'**
  String get compFeatIncreaseAny;

  /// No description provided for @compFeatIncreaseOne.
  ///
  /// In en, this message translates to:
  /// **'{abilities}: +{amount}, up to {max}'**
  String compFeatIncreaseOne(String abilities, int amount, int max);

  /// No description provided for @compFeatIncreaseSplit.
  ///
  /// In en, this message translates to:
  /// **'+2 to one or +1 to two, up to {max}'**
  String compFeatIncreaseSplit(int max);

  /// No description provided for @compBgAbilities.
  ///
  /// In en, this message translates to:
  /// **'Ability Scores'**
  String get compBgAbilities;

  /// No description provided for @compBgFeat.
  ///
  /// In en, this message translates to:
  /// **'Feat'**
  String get compBgFeat;

  /// No description provided for @compBgSkills.
  ///
  /// In en, this message translates to:
  /// **'Skill Proficiencies'**
  String get compBgSkills;

  /// No description provided for @compBgTool.
  ///
  /// In en, this message translates to:
  /// **'Tool Proficiency'**
  String get compBgTool;

  /// No description provided for @compBgEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment {option}'**
  String compBgEquipment(String option);

  /// No description provided for @compBgChoice.
  ///
  /// In en, this message translates to:
  /// **'one of {items}'**
  String compBgChoice(String items);

  /// No description provided for @compBgSameTool.
  ///
  /// In en, this message translates to:
  /// **'same as above'**
  String get compBgSameTool;

  /// No description provided for @compBgFeatList.
  ///
  /// In en, this message translates to:
  /// **'{feat} ({list})'**
  String compBgFeatList(String feat, String list);

  /// No description provided for @faqQ57.
  ///
  /// In en, this message translates to:
  /// **'How do I choose feats and a background for my character?'**
  String get faqQ57;

  /// No description provided for @faqA57.
  ///
  /// In en, this message translates to:
  /// **'You choose the background when you create the character, with its ability score increases and its feat. Other feats come when you level up: the app shows the ones whose prerequisites you meet.'**
  String get faqA57;

  /// No description provided for @faqQ58.
  ///
  /// In en, this message translates to:
  /// **'When does Lucien\'s guide appear?'**
  String get faqQ58;

  /// No description provided for @faqA58.
  ///
  /// In en, this message translates to:
  /// **'Only the first time you sign in with your account. \"Skip\", \"Don\'t show again\" and the end of the guide mark it as seen for good, even if you sign out and back in or update the app. On another phone or computer it may appear once. To see it again: Tower (Settings) > Information > Lucien\'s guide, or the \"?\" at the top of pages that have a guide.'**
  String get faqA58;

  /// No description provided for @spellRollTitle.
  ///
  /// In en, this message translates to:
  /// **'Roll from the card'**
  String get spellRollTitle;

  /// No description provided for @spellRollDraft.
  ///
  /// In en, this message translates to:
  /// **'Data awaiting approval: visible only in developer mode.'**
  String get spellRollDraft;

  /// No description provided for @spellRollSlot.
  ///
  /// In en, this message translates to:
  /// **'Spell slot'**
  String get spellRollSlot;

  /// No description provided for @spellRollSlotValue.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String spellRollSlotValue(int level);

  /// No description provided for @spellRollCharLevel.
  ///
  /// In en, this message translates to:
  /// **'Character level'**
  String get spellRollCharLevel;

  /// No description provided for @spellRollMod.
  ///
  /// In en, this message translates to:
  /// **'Spellcasting ability modifier'**
  String get spellRollMod;

  /// No description provided for @spellRollModHint.
  ///
  /// In en, this message translates to:
  /// **'Type it yourself, e.g. 3'**
  String get spellRollModHint;

  /// No description provided for @spellRollModMissing.
  ///
  /// In en, this message translates to:
  /// **'This spell adds your spellcasting ability modifier: type it in the field above. The app never makes it up.'**
  String get spellRollModMissing;

  /// No description provided for @spellRollCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical Hit: damage dice rolled twice'**
  String get spellRollCritical;

  /// No description provided for @spellRollDamage.
  ///
  /// In en, this message translates to:
  /// **'Roll damage'**
  String get spellRollDamage;

  /// No description provided for @spellRollHeal.
  ///
  /// In en, this message translates to:
  /// **'Roll healing'**
  String get spellRollHeal;

  /// No description provided for @spellRollTempHp.
  ///
  /// In en, this message translates to:
  /// **'Roll Temporary HP'**
  String get spellRollTempHp;

  /// No description provided for @spellRollResult.
  ///
  /// In en, this message translates to:
  /// **'Roll result'**
  String get spellRollResult;

  /// No description provided for @spellRollInstance.
  ///
  /// In en, this message translates to:
  /// **'Dart or ray {n}'**
  String spellRollInstance(int n);

  /// No description provided for @spellRollLine.
  ///
  /// In en, this message translates to:
  /// **'{what}: {formula} = {total}'**
  String spellRollLine(String what, String formula, int total);

  /// No description provided for @spellRollTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {total}'**
  String spellRollTotal(int total);

  /// No description provided for @spellRollHalf.
  ///
  /// In en, this message translates to:
  /// **'If the target succeeds on the saving throw: {total} (half, rounded down).'**
  String spellRollHalf(int total);

  /// No description provided for @spellRollPerTurn.
  ///
  /// In en, this message translates to:
  /// **'This roll can be made again on later turns: read the text.'**
  String get spellRollPerTurn;

  /// No description provided for @spellRollNotApplied.
  ///
  /// In en, this message translates to:
  /// **'The result isn\'t applied to anyone: read it out at the table, the GM decides.'**
  String get spellRollNotApplied;

  /// No description provided for @spellRollModifierWord.
  ///
  /// In en, this message translates to:
  /// **'mod.'**
  String get spellRollModifierWord;

  /// No description provided for @spellKindHeal.
  ///
  /// In en, this message translates to:
  /// **'Healing'**
  String get spellKindHeal;

  /// No description provided for @spellKindTempHp.
  ///
  /// In en, this message translates to:
  /// **'Temporary HP'**
  String get spellKindTempHp;

  /// No description provided for @spellFactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Roll data (approved separately)'**
  String get spellFactsTitle;

  /// No description provided for @spellFactBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch {n}'**
  String spellFactBatch(int n);

  /// No description provided for @spellFactAttack.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, melee{Melee spell attack} ranged{Ranged spell attack} other{Spell attack}}'**
  String spellFactAttack(String kind);

  /// No description provided for @spellFactSave.
  ///
  /// In en, this message translates to:
  /// **'{ability} saving throw'**
  String spellFactSave(String ability);

  /// No description provided for @spellFactSaveHalf.
  ///
  /// In en, this message translates to:
  /// **'on a success: half damage'**
  String get spellFactSaveHalf;

  /// No description provided for @spellFactRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll {n}'**
  String spellFactRoll(int n);

  /// No description provided for @spellFactAddMod.
  ///
  /// In en, this message translates to:
  /// **'+ spellcasting ability modifier'**
  String get spellFactAddMod;

  /// No description provided for @spellFactPerTurn.
  ///
  /// In en, this message translates to:
  /// **'repeats on later turns (see text)'**
  String get spellFactPerTurn;

  /// No description provided for @spellFactCount.
  ///
  /// In en, this message translates to:
  /// **'Darts or rays'**
  String get spellFactCount;

  /// No description provided for @spellFactUpcast.
  ///
  /// In en, this message translates to:
  /// **'Higher slot (from {from}, every {every})'**
  String spellFactUpcast(int from, int every);

  /// No description provided for @spellFactUpcastAdd.
  ///
  /// In en, this message translates to:
  /// **'roll {n}: +{what}'**
  String spellFactUpcastAdd(int n, String what);

  /// No description provided for @spellFactUpcastCount.
  ///
  /// In en, this message translates to:
  /// **'+{n} darts or rays'**
  String spellFactUpcastCount(int n);

  /// No description provided for @spellFactCantrip.
  ///
  /// In en, this message translates to:
  /// **'{how, select, count{Cantrip: more beams at levels 5, 11 and 17} other{Cantrip: more dice at levels 5, 11 and 17}}'**
  String spellFactCantrip(String how);

  /// No description provided for @spellFactSpellText.
  ///
  /// In en, this message translates to:
  /// **'Spell text (approved, unchanged)'**
  String get spellFactSpellText;

  /// No description provided for @reviewBatchFilter.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get reviewBatchFilter;

  /// No description provided for @faqQ59.
  ///
  /// In en, this message translates to:
  /// **'Can I roll a spell\'s damage from its card?'**
  String get faqQ59;

  /// No description provided for @faqA59.
  ///
  /// In en, this message translates to:
  /// **'Yes, for spells with numbers (damage, healing, Temporary Hit Points), once their roll data is approved. Choose the slot (or the character level for cantrips), type your spellcasting ability modifier if needed and tap \"Roll damage\" or \"Roll healing\". The app explains the result but doesn\'t apply it to anyone: you read it at the table and the GM decides. It also works offline.'**
  String get faqA59;

  /// No description provided for @faqQ60.
  ///
  /// In en, this message translates to:
  /// **'Why do some spells have no roll buttons?'**
  String get faqQ60;

  /// No description provided for @faqA60.
  ///
  /// In en, this message translates to:
  /// **'Buttons are only there for spells with damage, healing or Temporary Hit Points to roll, and only after their data has been checked and approved. Spells whose effects change case by case stay text only: the GM decides by reading the description.'**
  String get faqA60;

  /// No description provided for @spellRollCritRays.
  ///
  /// In en, this message translates to:
  /// **'Critical hit, ray by ray: tap the ones that scored a critical'**
  String get spellRollCritRays;

  /// No description provided for @spellRollCritOnHit.
  ///
  /// In en, this message translates to:
  /// **'A critical doubles only the dice of the hit\'s damage, not those of later turns.'**
  String get spellRollCritOnHit;

  /// No description provided for @spellFactOnHit.
  ///
  /// In en, this message translates to:
  /// **'damage added to a hit: critical allowed'**
  String get spellFactOnHit;

  /// No description provided for @spellTrigger.
  ///
  /// In en, this message translates to:
  /// **'{when, select, hp_over_100{Roll only if the target has more than 100 Hit Points.} teleport_blocked{Roll only if the arrival space is occupied: the teleport fails.} stone_broken{Roll only if the stone is partly destroyed or changes shape; if it is destroyed completely the damage is 50, with no roll.} against_command{Roll only if the target acts against the command, no more than once a day.} wakes_after_failed_save{Roll only when the target wakes up, if it failed the saving throw.} other{Roll only in a specific case: read the text.}}'**
  String spellTrigger(String when);

  /// No description provided for @spellRollCriticalShort.
  ///
  /// In en, this message translates to:
  /// **'critical'**
  String get spellRollCriticalShort;

  /// No description provided for @compSpeciesCreatureTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Creature Type'**
  String get compSpeciesCreatureTypeLabel;

  /// No description provided for @compSpeciesCreatureType.
  ///
  /// In en, this message translates to:
  /// **'{type, select, humanoid{Humanoid} other{{type}}}'**
  String compSpeciesCreatureType(String type);

  /// No description provided for @compSpeciesSizeChoice.
  ///
  /// In en, this message translates to:
  /// **'{sizes}, chosen when you select this species'**
  String compSpeciesSizeChoice(String sizes);

  /// No description provided for @compSpeciesOr.
  ///
  /// In en, this message translates to:
  /// **' or '**
  String get compSpeciesOr;

  /// No description provided for @compSpeciesSpeedLabel.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get compSpeciesSpeedLabel;

  /// No description provided for @compSpeciesDarkvisionLabel.
  ///
  /// In en, this message translates to:
  /// **'Darkvision'**
  String get compSpeciesDarkvisionLabel;

  /// No description provided for @compSpeciesFromLevel.
  ///
  /// In en, this message translates to:
  /// **'from level {level}'**
  String compSpeciesFromLevel(int level);

  /// No description provided for @compSpeciesUsesPb.
  ///
  /// In en, this message translates to:
  /// **'uses equal to your Proficiency Bonus'**
  String get compSpeciesUsesPb;

  /// No description provided for @compSpeciesUses.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 use} other{{n} uses}}'**
  String compSpeciesUses(int n);

  /// No description provided for @compSpeciesRecharge.
  ///
  /// In en, this message translates to:
  /// **'{when, select, shortRest{regained on a Short or Long Rest} longRest{regained on a Long Rest} other{}}'**
  String compSpeciesRecharge(String when);

  /// No description provided for @compSpeciesResist.
  ///
  /// In en, this message translates to:
  /// **'Resistance: {types}'**
  String compSpeciesResist(String types);

  /// No description provided for @compSpeciesResistChoice.
  ///
  /// In en, this message translates to:
  /// **'Resistance to the chosen type'**
  String get compSpeciesResistChoice;

  /// No description provided for @compSpeciesDamageChoice.
  ///
  /// In en, this message translates to:
  /// **'damage of the chosen type'**
  String get compSpeciesDamageChoice;

  /// No description provided for @compSpeciesConditions.
  ///
  /// In en, this message translates to:
  /// **'conditions: {names}'**
  String compSpeciesConditions(String names);

  /// No description provided for @compSpeciesSaves.
  ///
  /// In en, this message translates to:
  /// **'saving throws: {names}'**
  String compSpeciesSaves(String names);

  /// No description provided for @compSpeciesSpellsAt.
  ///
  /// In en, this message translates to:
  /// **'level {level}: {names}'**
  String compSpeciesSpellsAt(int level, String names);

  /// No description provided for @compSpeciesSkillChoice.
  ///
  /// In en, this message translates to:
  /// **'one skill among {names}'**
  String compSpeciesSkillChoice(String names);

  /// No description provided for @compSpeciesAnySkill.
  ///
  /// In en, this message translates to:
  /// **'one skill of your choice'**
  String get compSpeciesAnySkill;

  /// No description provided for @compSpeciesFeat.
  ///
  /// In en, this message translates to:
  /// **'{category} of your choice (recommended: {name})'**
  String compSpeciesFeat(String category, String name);

  /// No description provided for @compSpeciesSpellAbility.
  ///
  /// In en, this message translates to:
  /// **'Spellcasting ability'**
  String get compSpeciesSpellAbility;

  /// No description provided for @compSpeciesAnyOf.
  ///
  /// In en, this message translates to:
  /// **'{names}, your choice'**
  String compSpeciesAnyOf(String names);

  /// No description provided for @compSpeciesSpeedValue.
  ///
  /// In en, this message translates to:
  /// **'Speed {speed}'**
  String compSpeciesSpeedValue(String speed);

  /// No description provided for @compSpeciesDarkvisionValue.
  ///
  /// In en, this message translates to:
  /// **'Darkvision {range}'**
  String compSpeciesDarkvisionValue(String range);

  /// No description provided for @compSpeciesRule.
  ///
  /// In en, this message translates to:
  /// **'rule {name}'**
  String compSpeciesRule(String name);

  /// No description provided for @speciesTraitName.
  ///
  /// In en, this message translates to:
  /// **'{code, select, draconicAncestry{Draconic Ancestry} breathWeapon{Breath Weapon} damageResistance{Damage Resistance} darkvision{Darkvision} draconicFlight{Draconic Flight} elvenLineage{Elven Lineage} feyAncestry{Fey Ancestry} keenSenses{Keen Senses} trance{Trance} gnomishCunning{Gnomish Cunning} gnomishLineage{Gnomish Lineage} giantAncestry{Giant Ancestry} largeForm{Large Form} powerfulBuild{Powerful Build} brave{Brave} halflingNimbleness{Halfling Nimbleness} luck{Luck} naturallyStealthy{Naturally Stealthy} dwarvenResilience{Dwarven Resilience} dwarvenToughness{Dwarven Toughness} stonecunning{Stonecunning} adrenalineRush{Adrenaline Rush} relentlessEndurance{Relentless Endurance} fiendishLegacy{Fiendish Legacy} otherworldlyPresence{Otherworldly Presence} resourceful{Resourceful} skillful{Skillful} versatile{Versatile} other{{code}}}'**
  String speciesTraitName(String code);

  /// No description provided for @speciesOptionName.
  ///
  /// In en, this message translates to:
  /// **'{code, select, black{Black} blue{Blue} brass{Brass} bronze{Bronze} copper{Copper} gold{Gold} green{Green} red{Red} silver{Silver} white{White} drow{Drow} highElf{High Elf} woodElf{Wood Elf} forestGnome{Forest Gnome} rockGnome{Rock Gnome} cloud{Cloud’s Jaunt (Cloud Giant)} fire{Fire’s Burn (Fire Giant)} frost{Frost’s Chill (Frost Giant)} hill{Hill’s Tumble (Hill Giant)} stone{Stone’s Endurance (Stone Giant)} storm{Storm’s Thunder (Storm Giant)} abyssal{Abyssal} chthonic{Chthonic} infernal{Infernal} other{{code}}}'**
  String speciesOptionName(String code);

  /// No description provided for @compSpeciesSeeText.
  ///
  /// In en, this message translates to:
  /// **'see the text'**
  String get compSpeciesSeeText;

  /// No description provided for @compSpeciesHpPerLevel.
  ///
  /// In en, this message translates to:
  /// **'+{n} Hit Point maximum per level'**
  String compSpeciesHpPerLevel(int n);

  /// No description provided for @compSpeciesTremorsense.
  ///
  /// In en, this message translates to:
  /// **'Tremorsense {range}'**
  String compSpeciesTremorsense(String range);

  /// No description provided for @compSpeciesSizeTo.
  ///
  /// In en, this message translates to:
  /// **'size {size}'**
  String compSpeciesSizeTo(String size);

  /// No description provided for @compSpeciesSpeedBonus.
  ///
  /// In en, this message translates to:
  /// **'Speed +{speed}'**
  String compSpeciesSpeedBonus(String speed);

  /// No description provided for @compSpeciesCarryUp.
  ///
  /// In en, this message translates to:
  /// **'carrying capacity of one size larger'**
  String get compSpeciesCarryUp;

  /// No description provided for @compSpeciesAction.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, bonus{Bonus Action} reaction{Reaction} other{}}'**
  String compSpeciesAction(String kind);

  /// No description provided for @compSpeciesPlusMod.
  ///
  /// In en, this message translates to:
  /// **'+ {ability} modifier'**
  String compSpeciesPlusMod(String ability);

  /// No description provided for @compSpeciesSaveDc.
  ///
  /// In en, this message translates to:
  /// **'{save} saving throw, DC 8 + {ability} + Proficiency Bonus'**
  String compSpeciesSaveDc(String save, String ability);

  /// No description provided for @compSpeciesFreeCast.
  ///
  /// In en, this message translates to:
  /// **'spells from level 3 without a slot: {uses}'**
  String compSpeciesFreeCast(String uses);

  /// No description provided for @compSpeciesDiceGrow.
  ///
  /// In en, this message translates to:
  /// **'grows at levels 5, 11 and 17'**
  String get compSpeciesDiceGrow;

  /// No description provided for @faqQ61.
  ///
  /// In en, this message translates to:
  /// **'Where do I choose my character\'s species?'**
  String get faqQ61;

  /// No description provided for @faqA61.
  ///
  /// In en, this message translates to:
  /// **'When you create the character, from Tavern > New character. Species are also in the Library, to read at your own pace. Their traits appear on the sheet, in the \"Features\" tab.'**
  String get faqA61;

  /// No description provided for @faqQ62.
  ///
  /// In en, this message translates to:
  /// **'A table doesn\'t fit on my phone screen: how do I read it?'**
  String get faqQ62;

  /// No description provided for @faqA62.
  ///
  /// In en, this message translates to:
  /// **'If the columns don\'t fit, the table scrolls sideways inside itself: drag it with your finger, the first column stays fixed. If it\'s still not readable (narrow screen or very large text), each row becomes a box with \"header: value\". Screen readers read every cell with its header.'**
  String get faqA62;

  /// No description provided for @compClassHitDie.
  ///
  /// In en, this message translates to:
  /// **'Hit Point Die'**
  String get compClassHitDie;

  /// No description provided for @compClassHpFirst.
  ///
  /// In en, this message translates to:
  /// **'Hit Points at Level 1'**
  String get compClassHpFirst;

  /// No description provided for @compClassHpFirstValue.
  ///
  /// In en, this message translates to:
  /// **'{max} + Constitution modifier'**
  String compClassHpFirstValue(int max);

  /// No description provided for @compClassHpNext.
  ///
  /// In en, this message translates to:
  /// **'Hit Points per Level after 1'**
  String get compClassHpNext;

  /// No description provided for @compClassHpNextValue.
  ///
  /// In en, this message translates to:
  /// **'1d{die} (or {fixed}) + Constitution modifier'**
  String compClassHpNextValue(int die, int fixed);

  /// No description provided for @compClassPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary Ability'**
  String get compClassPrimary;

  /// No description provided for @compClassSaves.
  ///
  /// In en, this message translates to:
  /// **'Saving Throw Proficiencies'**
  String get compClassSaves;

  /// No description provided for @compClassAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get compClassAnd;

  /// No description provided for @compClassOr.
  ///
  /// In en, this message translates to:
  /// **' or '**
  String get compClassOr;

  /// No description provided for @compClassSkillChoice.
  ///
  /// In en, this message translates to:
  /// **'Choose {count}: {list}'**
  String compClassSkillChoice(int count, String list);

  /// No description provided for @compClassSkillAny.
  ///
  /// In en, this message translates to:
  /// **'Choose any {count} skills'**
  String compClassSkillAny(int count);

  /// No description provided for @compClassWeapons.
  ///
  /// In en, this message translates to:
  /// **'Weapon Proficiencies'**
  String get compClassWeapons;

  /// No description provided for @compClassWeapon.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, simple{simple weapons} martial{martial weapons} martialFinesseOrLight{martial weapons that have the Finesse or Light property} martialLight{martial weapons that have the Light property} other{{kind}}}'**
  String compClassWeapon(String kind);

  /// No description provided for @compClassArmorLabel.
  ///
  /// In en, this message translates to:
  /// **'Armor Training'**
  String get compClassArmorLabel;

  /// No description provided for @compClassArmor.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, light{light armor} medium{medium armor} heavy{heavy armor} shields{shields} other{{kind}}}'**
  String compClassArmor(String kind);

  /// No description provided for @compClassNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get compClassNone;

  /// No description provided for @compClassToolKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, instrument{Musical Instruments} artisan{Artisan\'s Tools} other{{kind}}}'**
  String compClassToolKind(String kind);

  /// No description provided for @compClassToolChoice.
  ///
  /// In en, this message translates to:
  /// **'Choose {count}: {kinds}'**
  String compClassToolChoice(int count, String kinds);

  /// No description provided for @compClassFocus.
  ///
  /// In en, this message translates to:
  /// **'{item} ({kind, select, druidic{Druidic Focus} arcane{Arcane Focus} other{{kind}}})'**
  String compClassFocus(String item, String kind);

  /// No description provided for @compClassSubclass.
  ///
  /// In en, this message translates to:
  /// **'Subclass'**
  String get compClassSubclass;

  /// No description provided for @compClassSubclassAt.
  ///
  /// In en, this message translates to:
  /// **'at level {level}'**
  String compClassSubclassAt(int level);

  /// No description provided for @compClassSpellAbility.
  ///
  /// In en, this message translates to:
  /// **'Spellcasting Ability'**
  String get compClassSpellAbility;

  /// No description provided for @compClassCaster.
  ///
  /// In en, this message translates to:
  /// **'Spellcaster'**
  String get compClassCaster;

  /// No description provided for @compClassCasterKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, full{spells up to level 9} half{spells up to level 5} pact{Pact Magic} other{{kind}}}'**
  String compClassCasterKind(String kind);

  /// No description provided for @compClassTable.
  ///
  /// In en, this message translates to:
  /// **'Class Table'**
  String get compClassTable;

  /// No description provided for @compClassLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get compClassLevel;

  /// No description provided for @compClassPb.
  ///
  /// In en, this message translates to:
  /// **'Proficiency Bonus'**
  String get compClassPb;

  /// No description provided for @compClassFeatures.
  ///
  /// In en, this message translates to:
  /// **'Class Features'**
  String get compClassFeatures;

  /// No description provided for @compClassCantrips.
  ///
  /// In en, this message translates to:
  /// **'Cantrips'**
  String get compClassCantrips;

  /// No description provided for @compClassPrepared.
  ///
  /// In en, this message translates to:
  /// **'Prepared Spells'**
  String get compClassPrepared;

  /// No description provided for @compClassSlot.
  ///
  /// In en, this message translates to:
  /// **'Level {level} Slots'**
  String compClassSlot(int level);

  /// No description provided for @compClassPactSlots.
  ///
  /// In en, this message translates to:
  /// **'Spell Slots'**
  String get compClassPactSlots;

  /// No description provided for @compClassSlotLevel.
  ///
  /// In en, this message translates to:
  /// **'Slot Level'**
  String get compClassSlotLevel;

  /// No description provided for @reviewClassFilter.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get reviewClassFilter;

  /// No description provided for @compClassChoice.
  ///
  /// In en, this message translates to:
  /// **'{feature} (level {level})'**
  String compClassChoice(String feature, int level);

  /// No description provided for @faqQ63.
  ///
  /// In en, this message translates to:
  /// **'Where do I find classes and subclasses?'**
  String get faqQ63;

  /// No description provided for @faqA63.
  ///
  /// In en, this message translates to:
  /// **'Library > Classes holds the 12 classes of SRD 5.2.1, visible to everyone, guests and offline included. Subclasses open from their class, in the Subclasses tab; Search everywhere still finds them and says which class they belong to. A class card has tabs: the level Table from 1 to 20, Features (closed rows that open with a tap), Invocations or Metamagic if the class has them, Subclasses and Spells.'**
  String get faqA63;

  /// No description provided for @compClassFeatChoice.
  ///
  /// In en, this message translates to:
  /// **'a {category} of your choice'**
  String compClassFeatChoice(String category);

  /// No description provided for @compClassOptionLevel.
  ///
  /// In en, this message translates to:
  /// **'{name} (level {level}+)'**
  String compClassOptionLevel(String name, int level);

  /// No description provided for @compClassChoiceColumn.
  ///
  /// In en, this message translates to:
  /// **'as many as the {column} column shows, chosen from: {list}'**
  String compClassChoiceColumn(String column, String list);

  /// No description provided for @compClassCountAt.
  ///
  /// In en, this message translates to:
  /// **'{count} from level {level}'**
  String compClassCountAt(int count, String level);

  /// No description provided for @compClassChoiceCounts.
  ///
  /// In en, this message translates to:
  /// **'{counts}, chosen from: {list}'**
  String compClassChoiceCounts(String counts, String list);

  /// No description provided for @compSubclassFeaturesAt.
  ///
  /// In en, this message translates to:
  /// **'Level {level} features'**
  String compSubclassFeaturesAt(int level);

  /// No description provided for @compSubclassSpells.
  ///
  /// In en, this message translates to:
  /// **'Always-prepared spells'**
  String get compSubclassSpells;

  /// No description provided for @compSubclassSpellLevel.
  ///
  /// In en, this message translates to:
  /// **'level {level}: {spells}'**
  String compSubclassSpellLevel(int level, String spells);

  /// No description provided for @compChoiceChange.
  ///
  /// In en, this message translates to:
  /// **'{change, select, never{permanent} levelUp{can be changed when you gain a level} longRest{can be changed after a Long Rest} shortRest{can be changed after a Short or Long Rest} other{{change}}}'**
  String compChoiceChange(String change);

  /// No description provided for @compChoiceWhen.
  ///
  /// In en, this message translates to:
  /// **'{what}; {when}'**
  String compChoiceWhen(String what, String when);

  /// No description provided for @compChoicePerUse.
  ///
  /// In en, this message translates to:
  /// **'Chosen at each use from: {list}. Effects at once: {counts}'**
  String compChoicePerUse(String list, String counts);

  /// No description provided for @compChoicePerUsePool.
  ///
  /// In en, this message translates to:
  /// **'Chosen at each use from: {list}, together with the {feature} effects'**
  String compChoicePerUsePool(String list, String feature);

  /// No description provided for @compChoicePick.
  ///
  /// In en, this message translates to:
  /// **'{pick, select, expertise{Expertise in skills you are proficient in} skill{skill proficiencies} language{languages} weaponMastery{weapon mastery properties of kinds of weapons} spell{spells} beastForm{known Beast forms} damageType{damage type} other{{pick}}}'**
  String compChoicePick(String pick);

  /// No description provided for @compChoicePickCount.
  ///
  /// In en, this message translates to:
  /// **'{count}: {what}'**
  String compChoicePickCount(String count, String what);

  /// No description provided for @compChoiceAmong.
  ///
  /// In en, this message translates to:
  /// **'{what} from: {list}'**
  String compChoiceAmong(String what, String list);

  /// No description provided for @compChoiceSpellLevel.
  ///
  /// In en, this message translates to:
  /// **'level {level} {what}'**
  String compChoiceSpellLevel(String what, int level);

  /// No description provided for @compChoiceColumnCount.
  ///
  /// In en, this message translates to:
  /// **'as many as the {column} column shows'**
  String compChoiceColumnCount(String column);

  /// No description provided for @faqQ64.
  ///
  /// In en, this message translates to:
  /// **'In classes, what do \"permanent\" and \"chosen at each use\" mean?'**
  String get faqQ64;

  /// No description provided for @faqA64.
  ///
  /// In en, this message translates to:
  /// **'Every class choice says when it can be changed, as written in the SRD: \"permanent\" never changes; others change when you gain a level or after a rest. Choices made \"at each use\" (e.g. Brutal Strike) are not fixed: you pick them at the table each time, and the card says how many effects you can use at once. The DM has the final say.'**
  String get faqA64;

  /// No description provided for @characterSizeLine.
  ///
  /// In en, this message translates to:
  /// **'Size: {size}'**
  String characterSizeLine(String size);

  /// No description provided for @faqQ65.
  ///
  /// In en, this message translates to:
  /// **'Why are all my character\'s abilities except Strength 10?'**
  String get faqQ65;

  /// No description provided for @faqA65.
  ///
  /// In en, this message translates to:
  /// **'Until now a character only saved Strength. The other 5 abilities start at 10 and will be chosen with guided creation (standard array, point buy or dice rolled at the table). Strength, size, purse and inventory stay as they were.'**
  String get faqA65;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search everywhere'**
  String get homeSearch;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search everywhere'**
  String get searchTitle;

  /// No description provided for @searchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'In English and Italian, even with typos'**
  String get searchSubtitle;

  /// No description provided for @searchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{1 result} other{{count} results}}'**
  String searchCount(int count);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search an entry, a rule, a word'**
  String get searchHint;

  /// No description provided for @searchModeNames.
  ///
  /// In en, this message translates to:
  /// **'Names only'**
  String get searchModeNames;

  /// No description provided for @searchModeText.
  ///
  /// In en, this message translates to:
  /// **'Also in the text'**
  String get searchModeText;

  /// No description provided for @searchAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get searchAll;

  /// No description provided for @searchOnly.
  ///
  /// In en, this message translates to:
  /// **'Only {name}'**
  String searchOnly(String name);

  /// No description provided for @searchMoreFilters.
  ///
  /// In en, this message translates to:
  /// **'More filters'**
  String get searchMoreFilters;

  /// No description provided for @searchScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Search only in'**
  String get searchScopeTitle;

  /// No description provided for @searchScopeClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get searchScopeClass;

  /// No description provided for @searchScopeType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get searchScopeType;

  /// No description provided for @searchAllClasses.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get searchAllClasses;

  /// No description provided for @searchGroup.
  ///
  /// In en, this message translates to:
  /// **'{group, select, library{Library} rules{Rules} inName{In the name} inText{In the text} other{{group}}}'**
  String searchGroup(String group);

  /// No description provided for @searchAlsoInText.
  ///
  /// In en, this message translates to:
  /// **'Also in the text:'**
  String get searchAlsoInText;

  /// No description provided for @searchSectionLevel.
  ///
  /// In en, this message translates to:
  /// **'{name} (level {level})'**
  String searchSectionLevel(String name, int level);

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchRecentClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchRecentClear;

  /// No description provided for @searchRecentNote.
  ///
  /// In en, this message translates to:
  /// **'Saved only on this device.'**
  String get searchRecentNote;

  /// No description provided for @searchTextMin.
  ///
  /// In en, this message translates to:
  /// **'To search inside the texts, type at least {count} letters.'**
  String searchTextMin(int count);

  /// No description provided for @faqQ66.
  ///
  /// In en, this message translates to:
  /// **'How do I search for a word inside the descriptions?'**
  String get faqQ66;

  /// No description provided for @faqA66.
  ///
  /// In en, this message translates to:
  /// **'Tap the magnifying glass at the top of the Map and choose \"Also in the text\". Entries with that name come first, then the sentences found in the texts, with the word highlighted. With \"More filters\" you search only one class or one type of entry. You need at least 3 letters; it works offline too.'**
  String get faqA66;

  /// No description provided for @classTabTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get classTabTable;

  /// No description provided for @classTabFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get classTabFeatures;

  /// No description provided for @classTabSubclasses.
  ///
  /// In en, this message translates to:
  /// **'Subclasses'**
  String get classTabSubclasses;

  /// No description provided for @classTabSpells.
  ///
  /// In en, this message translates to:
  /// **'Spells'**
  String get classTabSpells;

  /// No description provided for @classIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Level 1 and multiclassing'**
  String get classIntroTitle;

  /// No description provided for @classSubclassChosenAt.
  ///
  /// In en, this message translates to:
  /// **'Chosen at level {level}.'**
  String classSubclassChosenAt(int level);

  /// No description provided for @classNoSubclasses.
  ///
  /// In en, this message translates to:
  /// **'No subclasses to show.'**
  String get classNoSubclasses;

  /// No description provided for @classCantrips.
  ///
  /// In en, this message translates to:
  /// **'Cantrips'**
  String get classCantrips;

  /// No description provided for @classSpellLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String classSpellLevel(int level);

  /// No description provided for @classSpellCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 spell} other{{count} spells}}'**
  String classSpellCount(int count);

  /// No description provided for @diceTestEnterTotal.
  ///
  /// In en, this message translates to:
  /// **'Enter the total of {dice}'**
  String diceTestEnterTotal(String dice);

  /// No description provided for @diceTestRangeTotal.
  ///
  /// In en, this message translates to:
  /// **'{min} - {max}'**
  String diceTestRangeTotal(int min, int max);

  /// No description provided for @diceTestOutOfRangeTotal.
  ///
  /// In en, this message translates to:
  /// **'The total of {dice} goes from {min} to {max}'**
  String diceTestOutOfRangeTotal(String dice, int min, int max);

  /// No description provided for @spellRollRealDice.
  ///
  /// In en, this message translates to:
  /// **'{total} ({dice}, real dice)'**
  String spellRollRealDice(int total, String dice);

  /// No description provided for @faqQ67.
  ///
  /// In en, this message translates to:
  /// **'I chose Manual: how do I roll a spell\'s damage?'**
  String get faqQ67;

  /// No description provided for @faqA67.
  ///
  /// In en, this message translates to:
  /// **'Roll your real dice at the table. Atlas asks for the total of each group of dice (e.g. \"Enter the total of 8d6\", from 8 to 48) and adds fixed numbers and the modifier by itself. It works for every \"Roll\" button in the app; to let Atlas roll, choose Automatic in Tower > Gameplay.'**
  String get faqA67;

  /// No description provided for @classDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Class data'**
  String get classDataTitle;

  /// No description provided for @classDataPreview.
  ///
  /// In en, this message translates to:
  /// **'Hit Die d{die}, proficiencies, equipment'**
  String classDataPreview(int die);

  /// No description provided for @classChoiceSeeTab.
  ///
  /// In en, this message translates to:
  /// **'{count}; see {tab}'**
  String classChoiceSeeTab(String count, String tab);

  /// No description provided for @searchOptionKind.
  ///
  /// In en, this message translates to:
  /// **'{cls, select, warlock{Invocation} sorcerer{Metamagic} other{Option}}'**
  String searchOptionKind(String cls);

  /// No description provided for @creationTitle.
  ///
  /// In en, this message translates to:
  /// **'Create character'**
  String get creationTitle;

  /// No description provided for @creationTryTitle.
  ///
  /// In en, this message translates to:
  /// **'Guided creation (preview)'**
  String get creationTryTitle;

  /// No description provided for @creationTryHint.
  ///
  /// In en, this message translates to:
  /// **'Being tested, developer mode only'**
  String get creationTryHint;

  /// No description provided for @creationMethodLucien.
  ///
  /// In en, this message translates to:
  /// **'First time? Choose \"Guide me\": ten steps, and I\'ll explain every odd word.'**
  String get creationMethodLucien;

  /// No description provided for @creationMethodGuided.
  ///
  /// In en, this message translates to:
  /// **'Guide me'**
  String get creationMethodGuided;

  /// No description provided for @creationMethodGuidedHint.
  ///
  /// In en, this message translates to:
  /// **'Ten steps with explanations and choices from the compendium'**
  String get creationMethodGuidedHint;

  /// No description provided for @creationMethodQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick sheet'**
  String get creationMethodQuick;

  /// No description provided for @creationMethodQuickHint.
  ///
  /// In en, this message translates to:
  /// **'Everything on one page, for those who know the rules'**
  String get creationMethodQuickHint;

  /// No description provided for @creationMethodRandom.
  ///
  /// In en, this message translates to:
  /// **'Random character'**
  String get creationMethodRandom;

  /// No description provided for @creationMethodRandomHint.
  ///
  /// In en, this message translates to:
  /// **'Follows the rules, but fate decides'**
  String get creationMethodRandomHint;

  /// No description provided for @creationMethodReady.
  ///
  /// In en, this message translates to:
  /// **'Ready-made characters'**
  String get creationMethodReady;

  /// No description provided for @creationMethodReadyHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a ready-made hero and play right away'**
  String get creationMethodReadyHint;

  /// No description provided for @creationStepName.
  ///
  /// In en, this message translates to:
  /// **'{step, select, classe{Class} background{Background} specie{Species} lingue{Languages} caratteristiche{Ability Scores} equipaggiamento{Equipment} incantesimi{Spells} aspetto{Appearance} dettagli{Details} riepilogo{Summary} other{Step}}'**
  String creationStepName(String step);

  /// No description provided for @creationStepHint.
  ///
  /// In en, this message translates to:
  /// **'{step, select, classe{Choose your character\'s class.} background{Choose what they did before adventuring.} specie{Choose your species.} lingue{You know Common and two more languages of your choice.} caratteristiche{Assign the numbers to the six abilities.} equipaggiamento{Choose your starting equipment.} incantesimi{Choose your cantrips and spells.} aspetto{As on the second page of the 2014 sheet.} dettagli{Name, personality and story.} riepilogo{Check everything before confirming.} other{}}'**
  String creationStepHint(String step);

  /// No description provided for @creationStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {n}: {name}'**
  String creationStepLabel(int n, String name);

  /// No description provided for @creationDraftNote.
  ///
  /// In en, this message translates to:
  /// **'Draft saved automatically'**
  String get creationDraftNote;

  /// No description provided for @creationBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get creationBack;

  /// No description provided for @creationNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get creationNext;

  /// No description provided for @creationMore.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get creationMore;

  /// No description provided for @creationTextComing.
  ///
  /// In en, this message translates to:
  /// **'Text coming soon'**
  String get creationTextComing;

  /// No description provided for @creationMissingData.
  ///
  /// In en, this message translates to:
  /// **'Some data needed for the calculations is missing: it can be chosen once the entry is complete.'**
  String get creationMissingData;

  /// No description provided for @creationCount.
  ///
  /// In en, this message translates to:
  /// **'{n} of {of}'**
  String creationCount(int n, int of);

  /// No description provided for @creationHitDie.
  ///
  /// In en, this message translates to:
  /// **'Hit Die d{die}'**
  String creationHitDie(int die);

  /// No description provided for @creationSubclasses.
  ///
  /// In en, this message translates to:
  /// **'Subclasses (chosen at level {level})'**
  String creationSubclasses(int level);

  /// No description provided for @creationClassSkills.
  ///
  /// In en, this message translates to:
  /// **'Class skills'**
  String get creationClassSkills;

  /// No description provided for @creationFeat.
  ///
  /// In en, this message translates to:
  /// **'Feat: {name}'**
  String creationFeat(String name);

  /// No description provided for @creationTool.
  ///
  /// In en, this message translates to:
  /// **'Tool of your choice'**
  String get creationTool;

  /// No description provided for @creationIncreases.
  ///
  /// In en, this message translates to:
  /// **'Increases {list}'**
  String creationIncreases(String list);

  /// No description provided for @creationIncreaseTitle.
  ///
  /// In en, this message translates to:
  /// **'How you increase your scores'**
  String get creationIncreaseTitle;

  /// No description provided for @creationIncreaseTwo.
  ///
  /// In en, this message translates to:
  /// **'+2 and +1'**
  String get creationIncreaseTwo;

  /// No description provided for @creationIncreaseThree.
  ///
  /// In en, this message translates to:
  /// **'+1, +1, +1'**
  String get creationIncreaseThree;

  /// No description provided for @creationSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed {value}'**
  String creationSpeed(String value);

  /// No description provided for @creationSpeciesOption.
  ///
  /// In en, this message translates to:
  /// **'Ancestry, lineage or legacy'**
  String get creationSpeciesOption;

  /// No description provided for @creationSpeciesSkill.
  ///
  /// In en, this message translates to:
  /// **'Species skill'**
  String get creationSpeciesSkill;

  /// No description provided for @creationLanguagesStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard languages'**
  String get creationLanguagesStandard;

  /// No description provided for @creationLanguageAlways.
  ///
  /// In en, this message translates to:
  /// **'{name} (always)'**
  String creationLanguageAlways(String name);

  /// No description provided for @creationLanguagesDm.
  ///
  /// In en, this message translates to:
  /// **'If you play in a campaign, ask the DM which languages may be useful. Rare languages only come from features or from the DM.'**
  String get creationLanguagesDm;

  /// No description provided for @creationStandardHint.
  ///
  /// In en, this message translates to:
  /// **'Standard array: {values}. Tap a card to pick its number, or press and drag. In a campaign the GM chooses the method for ability scores.'**
  String creationStandardHint(String values);

  /// No description provided for @creationStarHint.
  ///
  /// In en, this message translates to:
  /// **'The star marks the most important ability for your class.'**
  String get creationStarHint;

  /// No description provided for @creationModifier.
  ///
  /// In en, this message translates to:
  /// **'mod. {value}'**
  String creationModifier(String value);

  /// No description provided for @creationTapToAssign.
  ///
  /// In en, this message translates to:
  /// **'Tap to assign'**
  String get creationTapToAssign;

  /// No description provided for @creationScoreFrom.
  ///
  /// In en, this message translates to:
  /// **'{base} + {bonus} from background'**
  String creationScoreFrom(int base, int bonus);

  /// No description provided for @creationEquipmentClass.
  ///
  /// In en, this message translates to:
  /// **'Class equipment'**
  String get creationEquipmentClass;

  /// No description provided for @creationEquipmentBackground.
  ///
  /// In en, this message translates to:
  /// **'Background equipment'**
  String get creationEquipmentBackground;

  /// No description provided for @creationEquipmentGp.
  ///
  /// In en, this message translates to:
  /// **'{gp} GP'**
  String creationEquipmentGp(int gp);

  /// No description provided for @creationEquipmentPickOne.
  ///
  /// In en, this message translates to:
  /// **'one of your choice'**
  String get creationEquipmentPickOne;

  /// No description provided for @creationEquipmentSameTool.
  ///
  /// In en, this message translates to:
  /// **'the tool chosen before'**
  String get creationEquipmentSameTool;

  /// No description provided for @creationEquipmentChoose.
  ///
  /// In en, this message translates to:
  /// **'To choose'**
  String get creationEquipmentChoose;

  /// No description provided for @creationEquipmentNote.
  ///
  /// In en, this message translates to:
  /// **'Coins can be spent right away on other equipment, together with the DM. Items go into the inventory when you save the character in the Summary.'**
  String get creationEquipmentNote;

  /// No description provided for @creationNeedsStep.
  ///
  /// In en, this message translates to:
  /// **'First choose: {step}.'**
  String creationNeedsStep(String step);

  /// No description provided for @creationCantrips.
  ///
  /// In en, this message translates to:
  /// **'Cantrips'**
  String get creationCantrips;

  /// No description provided for @creationPreparedSpells.
  ///
  /// In en, this message translates to:
  /// **'Prepared spells'**
  String get creationPreparedSpells;

  /// No description provided for @creationSpellbook.
  ///
  /// In en, this message translates to:
  /// **'Spellbook'**
  String get creationSpellbook;

  /// No description provided for @creationPreparedFromBook.
  ///
  /// In en, this message translates to:
  /// **'Prepared spells are chosen from those in the spellbook.'**
  String get creationPreparedFromBook;

  /// No description provided for @creationNoSpells.
  ///
  /// In en, this message translates to:
  /// **'Your class doesn\'t cast spells at level 1: you can go on.'**
  String get creationNoSpells;

  /// No description provided for @creationSpellsShort.
  ///
  /// In en, this message translates to:
  /// **'The Library has {count} entries for this choice, {needed} are needed: ask the DM how to complete it.'**
  String creationSpellsShort(int count, int needed);

  /// No description provided for @creationSpellHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a spell to choose or remove it: you see its short card right away.'**
  String get creationSpellHint;

  /// No description provided for @faqQ68.
  ///
  /// In en, this message translates to:
  /// **'What is \"Guide me\" and where is the character I\'m creating?'**
  String get faqQ68;

  /// No description provided for @faqA68.
  ///
  /// In en, this message translates to:
  /// **'It\'s the guided creation: find it in the Tavern, under \"New character\". It takes you through ten steps, from class to Summary, using only the entries you see in the Library. The draft stays only on this device: clearing the browser data loses it. With \"Confirm\" the character is saved to your account and you\'ll find it in the Tavern.'**
  String get faqA68;

  /// No description provided for @compRuleTextOnly.
  ///
  /// In en, this message translates to:
  /// **'No calculation'**
  String get compRuleTextOnly;

  /// No description provided for @faqQ69.
  ///
  /// In en, this message translates to:
  /// **'What does \"No calculation\" mean on a rule?'**
  String get faqQ69;

  /// No description provided for @faqA69.
  ///
  /// In en, this message translates to:
  /// **'Some rules only explain what happens at the table (for example Alignment or Teleportation): there\'s no number to compute, so the app shows the text and the reason. Rules with a number (DCs, damage, distances) have a tested calculation the app will use on the sheet and in rolls. The GM always has the final word.'**
  String get faqA69;

  /// No description provided for @glossaryHelpLabel.
  ///
  /// In en, this message translates to:
  /// **'What is: {name}?'**
  String glossaryHelpLabel(String name);

  /// No description provided for @glossaryOpenEntry.
  ///
  /// In en, this message translates to:
  /// **'Open the entry: {name}'**
  String glossaryOpenEntry(String name);

  /// No description provided for @faqQ70.
  ///
  /// In en, this message translates to:
  /// **'What is the \"?\" next to some words for?'**
  String get faqQ70;

  /// No description provided for @faqA70.
  ///
  /// In en, this message translates to:
  /// **'It explains the rules term with the glossary definition (for example Saving Throw or Concentration). If the term has a full entry in the Library, you can open it from there. It works offline too. All terms are also in Library > Glossary.'**
  String get faqA70;

  /// No description provided for @compItemCarry.
  ///
  /// In en, this message translates to:
  /// **'Carrying capacity'**
  String get compItemCarry;

  /// No description provided for @compShipSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get compShipSpeed;

  /// No description provided for @compShipCrew.
  ///
  /// In en, this message translates to:
  /// **'Crew'**
  String get compShipCrew;

  /// No description provided for @compShipPassengers.
  ///
  /// In en, this message translates to:
  /// **'Passengers'**
  String get compShipPassengers;

  /// No description provided for @compShipCargo.
  ///
  /// In en, this message translates to:
  /// **'Cargo (tons)'**
  String get compShipCargo;

  /// No description provided for @compShipAc.
  ///
  /// In en, this message translates to:
  /// **'Armor Class'**
  String get compShipAc;

  /// No description provided for @compShipHp.
  ///
  /// In en, this message translates to:
  /// **'Hit Points'**
  String get compShipHp;

  /// No description provided for @compShipThreshold.
  ///
  /// In en, this message translates to:
  /// **'Damage threshold'**
  String get compShipThreshold;

  /// No description provided for @compRollTable.
  ///
  /// In en, this message translates to:
  /// **'Roll on the table ({dice})'**
  String compRollTable(String dice);

  /// No description provided for @compRollTableResult.
  ///
  /// In en, this message translates to:
  /// **'Result: {n}'**
  String compRollTableResult(int n);

  /// No description provided for @compRollTableMissing.
  ///
  /// In en, this message translates to:
  /// **'The table has no row {n}: please report it, it\'s a data error.'**
  String compRollTableMissing(int n);

  /// No description provided for @faqQ71.
  ///
  /// In en, this message translates to:
  /// **'How do I find out what living in town or crafting an item costs?'**
  String get faqQ71;

  /// No description provided for @faqA71.
  ///
  /// In en, this message translates to:
  /// **'Open Library > Items and look for the table you need: Lifestyle Expenses, Food, Drink, and Lodging, Hirelings, Spellcasting Services, Crafting Nonmagical Items, Brewing Potions of Healing or Scribing Spell Scrolls. Prices come from SRD 5.2.1; the DM always has the last word on what is available and at what price.'**
  String get faqA71;

  /// No description provided for @monsterAc.
  ///
  /// In en, this message translates to:
  /// **'Armor Class'**
  String get monsterAc;

  /// No description provided for @monsterHp.
  ///
  /// In en, this message translates to:
  /// **'Hit Points'**
  String get monsterHp;

  /// No description provided for @monsterSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get monsterSpeed;

  /// No description provided for @monsterInitiative.
  ///
  /// In en, this message translates to:
  /// **'Initiative'**
  String get monsterInitiative;

  /// No description provided for @monsterAbilities.
  ///
  /// In en, this message translates to:
  /// **'Abilities'**
  String get monsterAbilities;

  /// No description provided for @monsterScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get monsterScore;

  /// No description provided for @monsterSave.
  ///
  /// In en, this message translates to:
  /// **'Saving throw'**
  String get monsterSave;

  /// No description provided for @monsterSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get monsterSkills;

  /// No description provided for @monsterResistances.
  ///
  /// In en, this message translates to:
  /// **'Resistances'**
  String get monsterResistances;

  /// No description provided for @monsterImmunities.
  ///
  /// In en, this message translates to:
  /// **'Immunities'**
  String get monsterImmunities;

  /// No description provided for @monsterVulnerabilities.
  ///
  /// In en, this message translates to:
  /// **'Vulnerabilities'**
  String get monsterVulnerabilities;

  /// No description provided for @monsterGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get monsterGear;

  /// No description provided for @monsterSenses.
  ///
  /// In en, this message translates to:
  /// **'Senses'**
  String get monsterSenses;

  /// No description provided for @monsterLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get monsterLanguages;

  /// No description provided for @monsterCr.
  ///
  /// In en, this message translates to:
  /// **'Challenge rating'**
  String get monsterCr;

  /// No description provided for @monsterCrValue.
  ///
  /// In en, this message translates to:
  /// **'{cr} (XP {xp}; PB {pb})'**
  String monsterCrValue(String cr, String xp, String pb);

  /// No description provided for @monsterTraits.
  ///
  /// In en, this message translates to:
  /// **'Traits'**
  String get monsterTraits;

  /// No description provided for @monsterActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get monsterActions;

  /// No description provided for @monsterBonusActions.
  ///
  /// In en, this message translates to:
  /// **'Bonus actions'**
  String get monsterBonusActions;

  /// No description provided for @monsterReactions.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get monsterReactions;

  /// No description provided for @monsterUses.
  ///
  /// In en, this message translates to:
  /// **'Uses in play'**
  String get monsterUses;

  /// No description provided for @monsterWildShape.
  ///
  /// In en, this message translates to:
  /// **'Wild Shape from druid level {level}'**
  String monsterWildShape(int level);

  /// No description provided for @monsterFamiliar.
  ///
  /// In en, this message translates to:
  /// **'Find Familiar form'**
  String get monsterFamiliar;

  /// No description provided for @monsterPolymorph.
  ///
  /// In en, this message translates to:
  /// **'Polymorph form'**
  String get monsterPolymorph;

  /// No description provided for @monsterChain.
  ///
  /// In en, this message translates to:
  /// **'Pact of the Chain familiar'**
  String get monsterChain;

  /// No description provided for @monsterAnimate.
  ///
  /// In en, this message translates to:
  /// **'Created with Animate Dead'**
  String get monsterAnimate;

  /// No description provided for @monsterRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get monsterRoll;

  /// No description provided for @monsterRollLabel.
  ///
  /// In en, this message translates to:
  /// **'Roll: {name}'**
  String monsterRollLabel(String name);

  /// No description provided for @monsterRollHit.
  ///
  /// In en, this message translates to:
  /// **'To hit: {formula} = {total}'**
  String monsterRollHit(String formula, int total);

  /// No description provided for @monsterRollCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical hit: damage dice are rolled twice.'**
  String get monsterRollCritical;

  /// No description provided for @monsterRollAlternative.
  ///
  /// In en, this message translates to:
  /// **'The text also has another damage: check when it applies and decide with the DM.'**
  String get monsterRollAlternative;

  /// No description provided for @monsterRollFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed damage: read it in the action text.'**
  String get monsterRollFixed;

  /// No description provided for @monsterSizeName.
  ///
  /// In en, this message translates to:
  /// **'{size, select, tiny{Tiny} small{Small} medium{Medium} large{Large} huge{Huge} gargantuan{Gargantuan} other{{size}}}'**
  String monsterSizeName(String size);

  /// No description provided for @monsterKindName.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, aberration{Aberration} beast{Beast} celestial{Celestial} construct{Construct} dragon{Dragon} elemental{Elemental} fey{Fey} fiend{Fiend} giant{Giant} humanoid{Humanoid} monstrosity{Monstrosity} ooze{Ooze} plant{Plant} undead{Undead} other{{kind}}}'**
  String monsterKindName(String kind);

  /// No description provided for @monsterMoveName.
  ///
  /// In en, this message translates to:
  /// **'{move, select, fly{Fly} swim{Swim} climb{Climb} burrow{Burrow} other{{move}}}'**
  String monsterMoveName(String move);

  /// No description provided for @monsterFilterSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get monsterFilterSize;

  /// No description provided for @monsterFilterKind.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get monsterFilterKind;

  /// No description provided for @monsterFilterMove.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get monsterFilterMove;

  /// No description provided for @monsterFilterWildShape.
  ///
  /// In en, this message translates to:
  /// **'Wild Shape'**
  String get monsterFilterWildShape;

  /// No description provided for @monsterWildShapeAt.
  ///
  /// In en, this message translates to:
  /// **'Level {level} druid'**
  String monsterWildShapeAt(int level);

  /// No description provided for @monsterFilterFamiliar.
  ///
  /// In en, this message translates to:
  /// **'Familiar'**
  String get monsterFilterFamiliar;

  /// No description provided for @monsterCrShort.
  ///
  /// In en, this message translates to:
  /// **'CR'**
  String get monsterCrShort;

  /// No description provided for @faqQ72.
  ///
  /// In en, this message translates to:
  /// **'How do I find Wild Shape or Find Familiar forms?'**
  String get faqQ72;

  /// No description provided for @faqA72.
  ///
  /// In en, this message translates to:
  /// **'Open Library > Monsters and creatures and use the \"Wild Shape\" filter (pick your druid\'s level) or \"Familiar\". Each stat block also says at the bottom how it is used in play, with a link to the class or spell. The DM always has the last word.'**
  String get faqA72;

  /// No description provided for @monsterLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked creatures'**
  String get monsterLinked;

  /// No description provided for @monsterCalledBy.
  ///
  /// In en, this message translates to:
  /// **'Used with'**
  String get monsterCalledBy;

  /// No description provided for @planeViewInner.
  ///
  /// In en, this message translates to:
  /// **'Inner Planes'**
  String get planeViewInner;

  /// No description provided for @planeViewOuter.
  ///
  /// In en, this message translates to:
  /// **'Outer Planes'**
  String get planeViewOuter;

  /// No description provided for @planeViewGates.
  ///
  /// In en, this message translates to:
  /// **'Gate towns'**
  String get planeViewGates;

  /// No description provided for @planeMapLabel.
  ///
  /// In en, this message translates to:
  /// **'Map of the Multiverse: tap a symbol to see what it is'**
  String get planeMapLabel;

  /// No description provided for @planeAlignment.
  ///
  /// In en, this message translates to:
  /// **'Alignment: {value}'**
  String planeAlignment(String value);

  /// No description provided for @planeGateTown.
  ///
  /// In en, this message translates to:
  /// **'Gate town: {name}'**
  String planeGateTown(String name);

  /// No description provided for @planeLeadsTo.
  ///
  /// In en, this message translates to:
  /// **'Leads to: {name}'**
  String planeLeadsTo(String name);

  /// No description provided for @planeOpenEntry.
  ///
  /// In en, this message translates to:
  /// **'Open the entry'**
  String get planeOpenEntry;

  /// No description provided for @planeGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get planeGroupLabel;

  /// No description provided for @planeGroup.
  ///
  /// In en, this message translates to:
  /// **'{group, select, overview{Overview} material{Material Plane and echoes} transitive{Transitive Planes} inner{Inner Planes} paraElemental{Para-elemental Planes} outer{Outer Planes} other{{group}}}'**
  String planeGroup(String group);

  /// No description provided for @planeAlignmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get planeAlignmentsLabel;

  /// No description provided for @planeGateTownLabel.
  ///
  /// In en, this message translates to:
  /// **'Gate town'**
  String get planeGateTownLabel;

  /// No description provided for @planeBetweenLabel.
  ///
  /// In en, this message translates to:
  /// **'Between'**
  String get planeBetweenLabel;

  /// No description provided for @compFeatArmorTraining.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, light{Light Armor training} medium{Medium Armor training} heavy{Heavy Armor training} shields{Shield training} other{training: {kind}}}'**
  String compFeatArmorTraining(String kind);

  /// No description provided for @compFeatIncreaseNoSave.
  ///
  /// In en, this message translates to:
  /// **'(only an ability without saving throw proficiency)'**
  String get compFeatIncreaseNoSave;

  /// No description provided for @compSpeciesForms.
  ///
  /// In en, this message translates to:
  /// **'one form of your choice among {count}'**
  String compSpeciesForms(int count);

  /// No description provided for @compSubclassCasting.
  ///
  /// In en, this message translates to:
  /// **'Spellcasting'**
  String get compSubclassCasting;

  /// No description provided for @compSubclassCastingKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, third{one-third caster, using {ability}} other{using {ability}}}'**
  String compSubclassCastingKind(String kind, String ability);

  /// No description provided for @faqQ73.
  ///
  /// In en, this message translates to:
  /// **'Why can\'t I see the Multiverse category?'**
  String get faqQ73;

  /// No description provided for @faqA73.
  ///
  /// In en, this message translates to:
  /// **'This category uses only content from the group\'s private pack, so it appears only to people who are signed in and on the group list, once the pack has been downloaded (you need a connection the first time). Guests and other accounts don\'t see the category.'**
  String get faqA73;

  /// No description provided for @spellKindDamageChoice.
  ///
  /// In en, this message translates to:
  /// **'of the chosen type ({types})'**
  String spellKindDamageChoice(String types);

  /// No description provided for @spellKindDamageChoiceShort.
  ///
  /// In en, this message translates to:
  /// **'Damage of the chosen type'**
  String get spellKindDamageChoiceShort;

  /// No description provided for @spellKindBonus.
  ///
  /// In en, this message translates to:
  /// **'to add to the roll'**
  String get spellKindBonus;

  /// No description provided for @spellKindPenalty.
  ///
  /// In en, this message translates to:
  /// **'to subtract from the roll'**
  String get spellKindPenalty;

  /// No description provided for @spellRollBonus.
  ///
  /// In en, this message translates to:
  /// **'Roll the die'**
  String get spellRollBonus;

  /// No description provided for @spellRollNoDice.
  ///
  /// In en, this message translates to:
  /// **'No dice to roll: the target makes its roll, the GM decides.'**
  String get spellRollNoDice;

  /// No description provided for @faqQ74.
  ///
  /// In en, this message translates to:
  /// **'Why does a spell say \"No dice to roll\"?'**
  String get faqQ74;

  /// No description provided for @faqA74.
  ///
  /// In en, this message translates to:
  /// **'That spell only calls for a saving throw or an attack roll, with no damage or healing: the card says which roll is needed, the target makes it and the GM decides the effect by reading the description. Buttons appear only when there is really something to roll.'**
  String get faqA74;

  /// No description provided for @unitFoot.
  ///
  /// In en, this message translates to:
  /// **'foot'**
  String get unitFoot;

  /// No description provided for @unitFeet.
  ///
  /// In en, this message translates to:
  /// **'feet'**
  String get unitFeet;

  /// No description provided for @unitMile.
  ///
  /// In en, this message translates to:
  /// **'mile'**
  String get unitMile;

  /// No description provided for @unitMiles.
  ///
  /// In en, this message translates to:
  /// **'miles'**
  String get unitMiles;

  /// No description provided for @unitInch.
  ///
  /// In en, this message translates to:
  /// **'inch'**
  String get unitInch;

  /// No description provided for @unitInches.
  ///
  /// In en, this message translates to:
  /// **'inches'**
  String get unitInches;

  /// No description provided for @unitPound.
  ///
  /// In en, this message translates to:
  /// **'pound'**
  String get unitPound;

  /// No description provided for @unitPounds.
  ///
  /// In en, this message translates to:
  /// **'pounds'**
  String get unitPounds;

  /// No description provided for @unitSquareFeet.
  ///
  /// In en, this message translates to:
  /// **'{n} square feet'**
  String unitSquareFeet(String n);

  /// No description provided for @unitSquareSide.
  ///
  /// In en, this message translates to:
  /// **'a {n}-foot square'**
  String unitSquareSide(String n);

  /// No description provided for @unitRange.
  ///
  /// In en, this message translates to:
  /// **'{a} to {b}'**
  String unitRange(String a, String b);

  /// No description provided for @compLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String compLinkHint(String name);

  /// No description provided for @faqQ75.
  ///
  /// In en, this message translates to:
  /// **'Why are some words in the texts underlined?'**
  String get faqQ75;

  /// No description provided for @faqA75.
  ///
  /// In en, this message translates to:
  /// **'They are names of other compendium entries (spells, conditions, rules, items, feats, creatures): tap them to open their card. Common words, like \"light\" or \"shield\" in their everyday sense, are not linked.'**
  String get faqA75;

  /// No description provided for @compFilterDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage type'**
  String get compFilterDamage;

  /// No description provided for @compFilterSave.
  ///
  /// In en, this message translates to:
  /// **'Saving throw'**
  String get compFilterSave;

  /// No description provided for @compFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get compFavoritesTitle;

  /// No description provided for @compFavoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Starred entries from every category'**
  String get compFavoritesSubtitle;

  /// No description provided for @compFavoritesOpen.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get compFavoritesOpen;

  /// No description provided for @compCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compCompare;

  /// No description provided for @compCompareIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get compCompareIcon;

  /// No description provided for @compCompareWith.
  ///
  /// In en, this message translates to:
  /// **'Compare {name} with…'**
  String compCompareWith(String name);

  /// No description provided for @compCompareSearch.
  ///
  /// In en, this message translates to:
  /// **'Search an entry of the same type'**
  String get compCompareSearch;

  /// No description provided for @compCompareMissing.
  ///
  /// In en, this message translates to:
  /// **'One of the two entries is missing (or not the same type). Go back and pick another one.'**
  String get compCompareMissing;

  /// No description provided for @faqQ76.
  ///
  /// In en, this message translates to:
  /// **'How do I compare two spells, weapons or other entries?'**
  String get faqQ76;

  /// No description provided for @faqA76.
  ///
  /// In en, this message translates to:
  /// **'Open an entry and tap \"Compare\" below the card: pick another entry of the same type from the list (you can search it by name). A table opens with the data of both entries side by side; where an entry has no value you see \"—\". The app doesn\'t say which is better: you decide at the table.'**
  String get faqA76;

  /// No description provided for @devMissing.
  ///
  /// In en, this message translates to:
  /// **'What\'s missing'**
  String get devMissing;

  /// No description provided for @devMissingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The six 100% conditions, chapter by chapter'**
  String get devMissingSubtitle;

  /// No description provided for @devMissingTotal.
  ///
  /// In en, this message translates to:
  /// **'{done} complete entries out of {total}'**
  String devMissingTotal(int done, int total);

  /// No description provided for @devMissingChapter.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String devMissingChapter(int done, int total);

  /// No description provided for @devMissingNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing: chapter complete.'**
  String get devMissingNone;

  /// No description provided for @devMissingLacks.
  ///
  /// In en, this message translates to:
  /// **'missing: {list}'**
  String devMissingLacks(String list);

  /// No description provided for @devNeedText.
  ///
  /// In en, this message translates to:
  /// **'Italian text'**
  String get devNeedText;

  /// No description provided for @devNeedData.
  ///
  /// In en, this message translates to:
  /// **'Data in fields'**
  String get devNeedData;

  /// No description provided for @devNeedIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get devNeedIcon;

  /// No description provided for @devNeedLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get devNeedLinks;

  /// No description provided for @devNeedSearch.
  ///
  /// In en, this message translates to:
  /// **'Search and filters'**
  String get devNeedSearch;

  /// No description provided for @devNeedApproved.
  ///
  /// In en, this message translates to:
  /// **'Approval'**
  String get devNeedApproved;

  /// No description provided for @devChapterSubclasses.
  ///
  /// In en, this message translates to:
  /// **'Subclasses'**
  String get devChapterSubclasses;

  /// No description provided for @devChapterSpellRolls.
  ///
  /// In en, this message translates to:
  /// **'Roll from the card'**
  String get devChapterSpellRolls;

  /// No description provided for @devChapterOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get devChapterOther;

  /// No description provided for @devRulesUnused.
  ///
  /// In en, this message translates to:
  /// **'Rules no screen uses yet'**
  String get devRulesUnused;

  /// No description provided for @devRulesUnusedHint.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}. They get connected with the character sheet, not now.'**
  String devRulesUnusedHint(int n, int total);

  /// No description provided for @devRulesNoEnglish.
  ///
  /// In en, this message translates to:
  /// **'Rules without English text'**
  String get devRulesNoEnglish;

  /// No description provided for @devRulesNoEnglishHint.
  ///
  /// In en, this message translates to:
  /// **'{n}: counted apart, they don\'t block 100% (for now the app is in Italian).'**
  String devRulesNoEnglishHint(int n);

  /// No description provided for @faqQ77.
  ///
  /// In en, this message translates to:
  /// **'How do I know whether the compendium is complete?'**
  String get faqQ77;

  /// No description provided for @faqA77.
  ///
  /// In en, this message translates to:
  /// **'With Developer mode on, open Settings > Developer > What\'s missing. For every chapter you see how many entries are complete and, opening the row, which entries lack text, data, icon, links, search or approval. The page counts by itself and changes nothing.'**
  String get faqA77;

  /// No description provided for @spellRollLabel.
  ///
  /// In en, this message translates to:
  /// **'{label, select, damage_taken{to subtract from the damage taken} max_hp{extra maximum and current Hit Points} other{roll}}'**
  String spellRollLabel(String label);

  /// No description provided for @spellRollNote.
  ///
  /// In en, this message translates to:
  /// **'{note, select, explosion{Explosion, hit or miss: the target and nearby creatures.} next_turn_failed_save{At the end of its next turn, only if the saving throw failed.} start_of_turn{At the start of the turn, no saving throw.} end_of_turn{At the end of the turn.} half_on_miss{Half if the attack misses.} nearby_creatures{The creatures near the target.} other{}}'**
  String spellRollNote(String note);

  /// No description provided for @spellRollApart.
  ///
  /// In en, this message translates to:
  /// **'Separately, not in the total'**
  String get spellRollApart;

  /// No description provided for @spellRollSaveNone.
  ///
  /// In en, this message translates to:
  /// **'If the target succeeds on the saving throw: no damage.'**
  String get spellRollSaveNone;

  /// No description provided for @spellFactNoCrit.
  ///
  /// In en, this message translates to:
  /// **'not doubled on a critical hit'**
  String get spellFactNoCrit;

  /// No description provided for @spellFactNoSave.
  ///
  /// In en, this message translates to:
  /// **'not affected by the saving throw'**
  String get spellFactNoSave;

  /// No description provided for @spellFactApart.
  ///
  /// In en, this message translates to:
  /// **'separate, not in the total'**
  String get spellFactApart;

  /// No description provided for @compRangeUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get compRangeUnlimited;

  /// No description provided for @compRangeSight.
  ///
  /// In en, this message translates to:
  /// **'Sight'**
  String get compRangeSight;

  /// No description provided for @faqQ78.
  ///
  /// In en, this message translates to:
  /// **'Why do some rolls appear \"separately, not in the total\"?'**
  String get faqQ78;

  /// No description provided for @faqA78.
  ///
  /// In en, this message translates to:
  /// **'Because in the rule they are separate damage: for example Ice Knife\'s explosion also hits nearby creatures and has its own saving throw, or some damage only comes on the next turn. The app rolls them and shows them under the total, each with its own sentence, so they aren\'t added by mistake. The GM decides, as always.'**
  String get faqA78;

  /// No description provided for @privateStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Private content on this device'**
  String get privateStatusTitle;

  /// No description provided for @privateOutcome.
  ///
  /// In en, this message translates to:
  /// **'{outcome, select, success{Last check succeeded: {n} private entries on this device.} notMember{This account isn\'t on the Group list: no private content. It is checked again every time the app opens.} permissionDenied{The server denied permission: check that you are signed in and on the Group list.} network{No network or connection lost: what was there stays, it retries next time the app opens.} badHash{A file arrived damaged (wrong fingerprint): what was there stays, it retries next time the app opens.} invalid{A pack failed the checks: what was there stays.} storageFull{Device storage is full: the new packs weren\'t saved, what was there stays.} other{No check yet on this device.}}'**
  String privateOutcome(String outcome, int n);

  /// No description provided for @privateStatusWhen.
  ///
  /// In en, this message translates to:
  /// **'Last check: {when}'**
  String privateStatusWhen(String when);

  /// No description provided for @privateStatusPack.
  ///
  /// In en, this message translates to:
  /// **'{type}: {n} entries'**
  String privateStatusPack(String type, int n);

  /// No description provided for @privateStatusNoPacks.
  ///
  /// In en, this message translates to:
  /// **'No private entries loaded.'**
  String get privateStatusNoPacks;

  /// No description provided for @privateStatusCheckNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get privateStatusCheckNow;

  /// No description provided for @privateStatusChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get privateStatusChecking;

  /// No description provided for @devMissingReal.
  ///
  /// In en, this message translates to:
  /// **'What is really missing'**
  String get devMissingReal;

  /// No description provided for @devMissingLater.
  ///
  /// In en, this message translates to:
  /// **'To do later (they don\'t block 100%)'**
  String get devMissingLater;

  /// No description provided for @compOutsideSrd.
  ///
  /// In en, this message translates to:
  /// **'Not in the SRD'**
  String get compOutsideSrd;

  /// No description provided for @faqQ79.
  ///
  /// In en, this message translates to:
  /// **'The group\'s entries don\'t appear: what do I do?'**
  String get faqQ79;

  /// No description provided for @faqA79.
  ///
  /// In en, this message translates to:
  /// **'Open Settings > Developer > Group list (or ask whoever manages it) and tap \"Check now\": the card tells how the last check went and why, for example no connection or account not on the list. Entries outside the SRD have the \"Not in the SRD\" label.'**
  String get faqA79;

  /// No description provided for @creationStepDone.
  ///
  /// In en, this message translates to:
  /// **'complete'**
  String get creationStepDone;

  /// No description provided for @creationStepProblem.
  ///
  /// In en, this message translates to:
  /// **'something to fix'**
  String get creationStepProblem;

  /// No description provided for @creationGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get creationGo;

  /// No description provided for @creationAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get creationAnd;

  /// No description provided for @creationMoreAbout.
  ///
  /// In en, this message translates to:
  /// **'Learn more: {name}'**
  String creationMoreAbout(String name);

  /// No description provided for @creationFrom.
  ///
  /// In en, this message translates to:
  /// **'{source, select, classe{from your class} background{from your background} specie{from your species} talento{from a feat} privilegio{from a class feature} lingue{from the Languages step} tutti{everyone knows it} other{}}'**
  String creationFrom(String source);

  /// No description provided for @creationChoiceWhat.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, skill{skills} tool{tool} skillOrTool{skills or tools} language{language} expertise{skills with Expertise} spellList{spell list} ability{spellcasting ability} cantrip{cantrips} spell{level 1 spells} other{choice}}'**
  String creationChoiceWhat(String kind);

  /// No description provided for @creationChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}: {what}'**
  String creationChoiceTitle(String name, String what);

  /// No description provided for @creationClassTools.
  ///
  /// In en, this message translates to:
  /// **'Class tools'**
  String get creationClassTools;

  /// No description provided for @creationSpeciesFeat.
  ///
  /// In en, this message translates to:
  /// **'Species Origin feat'**
  String get creationSpeciesFeat;

  /// No description provided for @creationProblemTwice.
  ///
  /// In en, this message translates to:
  /// **'You already have {name} {from}'**
  String creationProblemTwice(String name, String from);

  /// No description provided for @creationProblemGone.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer allowed'**
  String creationProblemGone(String name);

  /// No description provided for @creationProblemFix.
  ///
  /// In en, this message translates to:
  /// **'Pick something else in \"{choice}\" ({step} step).'**
  String creationProblemFix(String choice, String step);

  /// No description provided for @creationFixedTwice.
  ///
  /// In en, this message translates to:
  /// **'You get {name} twice: {a} and {b}'**
  String creationFixedTwice(String name, String a, String b);

  /// No description provided for @creationFixedTwiceHint.
  ///
  /// In en, this message translates to:
  /// **'The public 2024 rules don\'t say how to replace it. You can go on: if you swap it at the table, the GM decides.'**
  String get creationFixedTwiceHint;

  /// No description provided for @creationSuits.
  ///
  /// In en, this message translates to:
  /// **'Good for a {cls}: it raises {list}'**
  String creationSuits(String cls, String list);

  /// No description provided for @creationTheAbility.
  ///
  /// In en, this message translates to:
  /// **'{code, select, AST001{Strength} AST002{Dexterity} AST003{Constitution} AST004{Intelligence} AST005{Wisdom} AST006{Charisma} other{{code}}}'**
  String creationTheAbility(String code);

  /// No description provided for @creationIncreaseTap.
  ///
  /// In en, this message translates to:
  /// **'Tap the +2 one first, then the +1 one.'**
  String get creationIncreaseTap;

  /// No description provided for @creationLanguagesRoll.
  ///
  /// In en, this message translates to:
  /// **'Want to leave it to fate? You can roll a d12 on the Standard Languages table.'**
  String get creationLanguagesRoll;

  /// No description provided for @creationLanguagesRollButton.
  ///
  /// In en, this message translates to:
  /// **'Roll a d12'**
  String get creationLanguagesRollButton;

  /// No description provided for @creationRolledLanguage.
  ///
  /// In en, this message translates to:
  /// **'You rolled {n}: {name}.'**
  String creationRolledLanguage(int n, String name);

  /// No description provided for @creationRolledAgain.
  ///
  /// In en, this message translates to:
  /// **'You rolled {n}: {name}, which you already have. Roll again.'**
  String creationRolledAgain(int n, String name);

  /// No description provided for @creationStarLabel.
  ///
  /// In en, this message translates to:
  /// **'important for your class'**
  String get creationStarLabel;

  /// No description provided for @creationEquipmentPack.
  ///
  /// In en, this message translates to:
  /// **'Pack'**
  String get creationEquipmentPack;

  /// No description provided for @creationEquipmentPackN.
  ///
  /// In en, this message translates to:
  /// **'Pack {letter}'**
  String creationEquipmentPackN(String letter);

  /// No description provided for @creationEquipmentGold.
  ///
  /// In en, this message translates to:
  /// **'Gold coins'**
  String get creationEquipmentGold;

  /// No description provided for @creationEquipmentItems.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 item} other{{n} items}}'**
  String creationEquipmentItems(int n);

  /// No description provided for @creationEquipmentContent.
  ///
  /// In en, this message translates to:
  /// **'Pack contents'**
  String get creationEquipmentContent;

  /// No description provided for @creationRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended to start: {list}'**
  String creationRecommended(String list);

  /// No description provided for @creationSearchSpell.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get creationSearchSpell;

  /// No description provided for @creationSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the search'**
  String get creationSearchClear;

  /// No description provided for @creationSearchNone.
  ///
  /// In en, this message translates to:
  /// **'No spell with this name or in this school.'**
  String get creationSearchNone;

  /// No description provided for @creationAllSchools.
  ///
  /// In en, this message translates to:
  /// **'All schools'**
  String get creationAllSchools;

  /// No description provided for @creationRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String creationRemove(String name);

  /// No description provided for @creationOtherSources.
  ///
  /// In en, this message translates to:
  /// **'From other sources, always ready'**
  String get creationOtherSources;

  /// No description provided for @creationOtherSourcesHint.
  ///
  /// In en, this message translates to:
  /// **'They don\'t count toward your class\'s numbers.'**
  String get creationOtherSourcesHint;

  /// No description provided for @creationSpellHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Book, prepared or known?'**
  String get creationSpellHelpTitle;

  /// No description provided for @creationSpellHelpButton.
  ///
  /// In en, this message translates to:
  /// **'What does it mean?'**
  String get creationSpellHelpButton;

  /// No description provided for @creationCharsLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{You reached the limit} =1{1 character left} other{{n} characters left}}'**
  String creationCharsLeft(int n);

  /// No description provided for @creationPortrait.
  ///
  /// In en, this message translates to:
  /// **'Upload a portrait'**
  String get creationPortrait;

  /// No description provided for @creationSprite.
  ///
  /// In en, this message translates to:
  /// **'Build the sprite from pieces'**
  String get creationSprite;

  /// No description provided for @creationSpriteHint.
  ///
  /// In en, this message translates to:
  /// **'They are ready-made pieces you choose: no AI-generated images.'**
  String get creationSpriteHint;

  /// No description provided for @creationSoonLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} (coming soon)'**
  String creationSoonLabel(String name);

  /// No description provided for @creationNoName.
  ///
  /// In en, this message translates to:
  /// **'No name yet'**
  String get creationNoName;

  /// No description provided for @creationAllOptional.
  ///
  /// In en, this message translates to:
  /// **'All optional: fill it in whenever you like.'**
  String get creationAllOptional;

  /// No description provided for @creationOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get creationOptional;

  /// No description provided for @creationNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Character name'**
  String get creationNameLabel;

  /// No description provided for @creationDetailsNote.
  ///
  /// In en, this message translates to:
  /// **'Optional: they add personality and don\'t change the numbers. You see them and, in a campaign, so does the DM.'**
  String get creationDetailsNote;

  /// No description provided for @creationStoryLabel.
  ///
  /// In en, this message translates to:
  /// **'{field, select, age{Age} height{Height} weight{Weight} eyes{Eyes} skin{Skin} hair{Hair} appearance{Character appearance} personality{Personality traits} ideals{Ideals} bonds{Bonds} flaws{Flaws} backstory{Character backstory} allies{Allies and organizations} alignment{Alignment} other{{field}}}'**
  String creationStoryLabel(String field);

  /// No description provided for @creationClassLevel.
  ///
  /// In en, this message translates to:
  /// **'{name} {level}'**
  String creationClassLevel(String name, int level);

  /// No description provided for @creationAllSet.
  ///
  /// In en, this message translates to:
  /// **'All set'**
  String get creationAllSet;

  /// No description provided for @creationToFinish.
  ///
  /// In en, this message translates to:
  /// **'To be completed'**
  String get creationToFinish;

  /// No description provided for @creationNoSpellsShort.
  ///
  /// In en, this message translates to:
  /// **'None at level 1'**
  String get creationNoSpellsShort;

  /// No description provided for @creationSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Character summary'**
  String get creationSummaryTitle;

  /// No description provided for @creationLooksAndDetails.
  ///
  /// In en, this message translates to:
  /// **'Appearance and details'**
  String get creationLooksAndDetails;

  /// No description provided for @creationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get creationConfirm;

  /// No description provided for @creationMissingWhat.
  ///
  /// In en, this message translates to:
  /// **'{what, select, classe{The class is missing} background{The background is missing} specie{The species is missing} increase{The background score increases are missing} scores{Some ability scores are missing} equipment{An equipment choice is missing} name{The character name is missing} other{A choice is missing}}'**
  String creationMissingWhat(String what);

  /// No description provided for @creationMissingChoice.
  ///
  /// In en, this message translates to:
  /// **'{id, select, book{{n, plural, =1{One spell is missing from the spellbook} other{{n} spells are missing from the spellbook}}} prepared{{n, plural, =1{One prepared spell is missing} other{{n} prepared spells are missing}}} cantrips{{n, plural, =1{One cantrip is missing} other{{n} cantrips are missing}}} languages{{n, plural, =1{One language is missing} other{{n} languages are missing}}} classSkills{{n, plural, =1{One class skill is missing} other{{n} class skills are missing}}} other{To complete: {name}}}'**
  String creationMissingChoice(String id, int n, String name);

  /// No description provided for @creationMissingHave.
  ///
  /// In en, this message translates to:
  /// **'{id, select, other{You chose {have} of {need}}}'**
  String creationMissingHave(String id, int have, int need);

  /// No description provided for @creationNumber.
  ///
  /// In en, this message translates to:
  /// **'{id, select, hp{HP} ac{AC} initiative{Init.} speed{Speed} other{{id}}}'**
  String creationNumber(String id);

  /// No description provided for @creationNumberName.
  ///
  /// In en, this message translates to:
  /// **'{id, select, hp{Hit Points} ac{Armor Class} initiative{Initiative} speed{Speed} other{{id}}}'**
  String creationNumberName(String id);

  /// No description provided for @creationWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why this number?'**
  String get creationWhyTitle;

  /// No description provided for @creationWhyCase.
  ///
  /// In en, this message translates to:
  /// **'{name}, in your case: {value}'**
  String creationWhyCase(String name, String value);

  /// No description provided for @creationWhyFrom.
  ///
  /// In en, this message translates to:
  /// **'Where it comes from'**
  String get creationWhyFrom;

  /// No description provided for @creationWhyValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get creationWhyValue;

  /// No description provided for @creationWhyAbility.
  ///
  /// In en, this message translates to:
  /// **'{name} {score}'**
  String creationWhyAbility(String name, int score);

  /// No description provided for @creationWhyProficiency.
  ///
  /// In en, this message translates to:
  /// **'Proficiency Bonus ({name})'**
  String creationWhyProficiency(String name);

  /// No description provided for @creationWhyHeavyArmor.
  ///
  /// In en, this message translates to:
  /// **'{name}: needs more Strength'**
  String creationWhyHeavyArmor(String name);

  /// No description provided for @creationWhyStep.
  ///
  /// In en, this message translates to:
  /// **'{code, select, hitDie{Highest Hit Die roll} base{Base without armor} other{{code}}}'**
  String creationWhyStep(String code);

  /// No description provided for @creationWhyNote.
  ///
  /// In en, this message translates to:
  /// **'{id, select, hp{Your Hit Point maximum at level 1.} ac{With the armor and shield in your packs, if you wear them. It can change with spells, items or cover.} initiative{Added to the d20 when combat starts.} speed{How far you move on a turn. It can change with spells and conditions.} other{}}'**
  String creationWhyNote(String id);

  /// No description provided for @creationSaveProblem.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, account{You need an account to save the character: sign in or register, the draft stays here.} loading{I can\'t read your characters yet. Check your connection and try again soon: the draft stays here.} invalid{The character has something that can\'t be saved. Check the steps and try again: the draft stays here.} denied{The server didn\'t accept the character. Update the app or reload the page, then try again: the draft stays here.} other{I couldn\'t save the character. Try again soon: the draft stays here.}}'**
  String creationSaveProblem(String reason);

  /// No description provided for @characterFormBuilt.
  ///
  /// In en, this message translates to:
  /// **'This character was made with the guided creation: scores and size come from your choices. For now you can change the name here.'**
  String get characterFormBuilt;

  /// No description provided for @creationHeroName.
  ///
  /// In en, this message translates to:
  /// **'{species} {cls}'**
  String creationHeroName(String species, String cls);

  /// No description provided for @creationReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the draft?'**
  String get creationReplaceTitle;

  /// No description provided for @creationReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'You already have a draft in progress, and only one can be kept. If you continue, the old one is lost.'**
  String get creationReplaceBody;

  /// No description provided for @creationReplaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get creationReplaceConfirm;

  /// No description provided for @creationMethodResume.
  ///
  /// In en, this message translates to:
  /// **'Resume the draft you started'**
  String get creationMethodResume;

  /// No description provided for @creationRestart.
  ///
  /// In en, this message translates to:
  /// **'Discard the draft and start over'**
  String get creationRestart;

  /// No description provided for @creationNameAsk.
  ///
  /// In en, this message translates to:
  /// **'What is their name?'**
  String get creationNameAsk;

  /// No description provided for @creationReadySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Twelve level 1 heroes, one for each class'**
  String get creationReadySubtitle;

  /// No description provided for @creationReadyFilter.
  ///
  /// In en, this message translates to:
  /// **'{id, select, all{All} easy{Easy} fight{Fighters} magic{Spellcasters} other{{id}}}'**
  String creationReadyFilter(String id);

  /// No description provided for @creationReadyDifficulty.
  ///
  /// In en, this message translates to:
  /// **'{id, select, easy{Easy} medium{Medium} hard{Hard} other{{id}}}'**
  String creationReadyDifficulty(String id);

  /// No description provided for @creationReadyDifficultyLabel.
  ///
  /// In en, this message translates to:
  /// **'difficulty: {level}'**
  String creationReadyDifficultyLabel(String level);

  /// No description provided for @creationReadyLine.
  ///
  /// In en, this message translates to:
  /// **'{id, select, CLS001{Hits hard, takes hits even better} CLS002{Helps everyone and knows how to talk} CLS003{Heals and endures} CLS004{Speaks with nature} CLS005{The easiest to play} CLS006{Silent and precise} CLS007{Many spells, few HP} CLS008{Fast, fights bare-handed} CLS009{Protects and punishes} CLS010{Bow and exploration} CLS011{Magic that comes from within} CLS012{Few slots, plenty of character} other{}}'**
  String creationReadyLine(String id);

  /// No description provided for @creationReadyMove.
  ///
  /// In en, this message translates to:
  /// **'{id, select, CLS001_1{Rage before you strike} CLS001_2{Move in and strike with the greataxe} CLS001_3{Stay in front: you can take more hits than your companions} CLS002_1{Give Bardic Inspiration to a companion} CLS002_2{Use Dissonant Whispers against the most dangerous enemy} CLS002_3{If a companion falls, use Healing Word} CLS003_1{Open with Bless on those who attack the most} CLS003_2{Use Sacred Flame from afar, the mace up close} CLS003_3{Keep a slot for Cure Wounds} CLS004_1{Light up enemies with Faerie Fire: your companions hit them more easily} CLS004_2{Attack from afar with Produce Flame} CLS004_3{If they surround you, use Thunderwave} CLS005_1{Move in and strike with the greatsword} CLS005_2{When you are hurt, use Second Wind} CLS005_3{Stay close to those with few Hit Points} CLS006_1{Hide, then attack with the shortbow} CLS006_2{Hit an enemy already fighting a companion: you deal Sneak Attack} CLS006_3{If they reach you, move away and hide again} CLS007_1{At the start of the day cast Mage Armor on yourself} CLS007_2{Stay back and use Fire Bolt} CLS007_3{Use Sleep on a group of enemies, Shield if they hit you} CLS008_1{Attack with the spear, then with an Unarmed Strike} CLS008_2{Act early: Alert helps your Initiative} CLS008_3{Wear no armor: your defense comes from Dexterity and Wisdom} CLS009_1{Hold the front line with sword and shield} CLS009_2{Use Lay On Hands on those about to fall} CLS009_3{Against several close enemies use your Breath Weapon} CLS010_1{Mark an enemy with Hunter\'s Mark} CLS010_2{Shoot the longbow from afar} CLS010_3{Up close use the shortsword and scimitar} CLS011_1{Activate Innate Sorcery before your important spells} CLS011_2{Attack from afar with Sorcerous Burst} CLS011_3{If enemies are close and grouped, use Burning Hands} CLS012_1{Cast Mage Armor on yourself with your invocation} CLS012_2{Put Hex on the strongest enemy} CLS012_3{Blast it from afar with Eldritch Blast} other{}}'**
  String creationReadyMove(String id);

  /// No description provided for @creationReadyError.
  ///
  /// In en, this message translates to:
  /// **'I can\'t read the ready characters. Reload the page or restart the app; meanwhile you can use \"Guide me\".'**
  String get creationReadyError;

  /// No description provided for @creationReadyCopyTitle.
  ///
  /// In en, this message translates to:
  /// **'You get a copy'**
  String get creationReadyCopyTitle;

  /// No description provided for @creationReadyCopyBody.
  ///
  /// In en, this message translates to:
  /// **'We prepare them by hand with the 2024 rules and check them one by one. You can change your copy as you like.'**
  String get creationReadyCopyBody;

  /// No description provided for @creationReadyLevel.
  ///
  /// In en, this message translates to:
  /// **'Level 1, {background} background'**
  String creationReadyLevel(String background);

  /// No description provided for @creationMovesTitle.
  ///
  /// In en, this message translates to:
  /// **'How to play it, in three moves'**
  String get creationMovesTitle;

  /// No description provided for @creationGearTitle.
  ///
  /// In en, this message translates to:
  /// **'What they carry'**
  String get creationGearTitle;

  /// No description provided for @creationMoveLine.
  ///
  /// In en, this message translates to:
  /// **'{name}: {numbers}'**
  String creationMoveLine(String name, String numbers);

  /// No description provided for @creationMoveHit.
  ///
  /// In en, this message translates to:
  /// **'{bonus} to hit'**
  String creationMoveHit(String bonus);

  /// No description provided for @creationMoveDc.
  ///
  /// In en, this message translates to:
  /// **'DC {dc} {ability}'**
  String creationMoveDc(int dc, String ability);

  /// No description provided for @creationMoveDamage.
  ///
  /// In en, this message translates to:
  /// **'{dice} damage'**
  String creationMoveDamage(String dice);

  /// No description provided for @creationMoveDamageType.
  ///
  /// In en, this message translates to:
  /// **'{dice} {type} damage'**
  String creationMoveDamageType(String dice, String type);

  /// No description provided for @creationMoveHeal.
  ///
  /// In en, this message translates to:
  /// **'heals {dice}'**
  String creationMoveHeal(String dice);

  /// No description provided for @creationReadyPlay.
  ///
  /// In en, this message translates to:
  /// **'Play right away'**
  String get creationReadyPlay;

  /// No description provided for @creationReadyLooks.
  ///
  /// In en, this message translates to:
  /// **'Change name and appearance'**
  String get creationReadyLooks;

  /// No description provided for @creationReadyAll.
  ///
  /// In en, this message translates to:
  /// **'Change everything else'**
  String get creationReadyAll;

  /// No description provided for @creationReadyNote.
  ///
  /// In en, this message translates to:
  /// **'This copy is yours: the original stays the same for everyone.'**
  String get creationReadyNote;

  /// No description provided for @creationRandomRules.
  ///
  /// In en, this message translates to:
  /// **'First choose the rules of the game'**
  String get creationRandomRules;

  /// No description provided for @creationRandomResult.
  ///
  /// In en, this message translates to:
  /// **'Lock what you like, reroll the rest'**
  String get creationRandomResult;

  /// No description provided for @creationRandomMode.
  ///
  /// In en, this message translates to:
  /// **'{id, select, balanced{Balanced} wild{Completely random} choose{I choose a part} other{{id}}}'**
  String creationRandomMode(String id);

  /// No description provided for @creationRandomModeHint.
  ///
  /// In en, this message translates to:
  /// **'{id, select, balanced{Recommended. Fate picks the class, then a fitting background, scores and equipment} wild{Any combination the rules allow, even the strangest} choose{You set class, species or background. Fate decides the rest} other{}}'**
  String creationRandomModeHint(String id);

  /// No description provided for @creationRandomFix.
  ///
  /// In en, this message translates to:
  /// **'{id, select, class{Class} species{Species} background{Background} other{{id}}}'**
  String creationRandomFix(String id);

  /// No description provided for @creationRandomFate.
  ///
  /// In en, this message translates to:
  /// **'Fate decides'**
  String get creationRandomFate;

  /// No description provided for @creationRandomHow.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get creationRandomHow;

  /// No description provided for @creationRandomHowTitle.
  ///
  /// In en, this message translates to:
  /// **'{id, select, rules{Always follows the 2024 rules} scores{Scores from the Standard Array} gear{Equipment already chosen} story{It doesn\'t decide the story} other{}}'**
  String creationRandomHowTitle(String id);

  /// No description provided for @creationRandomHowBody.
  ///
  /// In en, this message translates to:
  /// **'{id, select, rules{If two choices don\'t fit together, it rolls another} scores{15, 14, 13, 12, 10, 8. In Balanced the highest goes to the class ability} gear{The class and background packs} story{You write name, appearance, personality and bonds} other{}}'**
  String creationRandomHowBody(String id);

  /// No description provided for @creationRandomRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll the dice'**
  String get creationRandomRoll;

  /// No description provided for @creationRandomRow.
  ///
  /// In en, this message translates to:
  /// **'{id, select, classe{Class} specie{Species} background{Background} punteggi{Scores} abilita{Skills} other{{id}}}'**
  String creationRandomRow(String id);

  /// No description provided for @creationRandomLock.
  ///
  /// In en, this message translates to:
  /// **'{state, select, on{Locked} other{Lock}}'**
  String creationRandomLock(String state);

  /// No description provided for @creationRandomMore.
  ///
  /// In en, this message translates to:
  /// **'{names} and {n} more'**
  String creationRandomMore(String names, int n);

  /// No description provided for @creationRandomLockNote.
  ///
  /// In en, this message translates to:
  /// **'Scores depend on the background and skills on class, species and background: locking them locks those too.'**
  String get creationRandomLockNote;

  /// No description provided for @creationRandomLucien.
  ///
  /// In en, this message translates to:
  /// **'Chance has good taste, now and then.'**
  String get creationRandomLucien;

  /// No description provided for @creationRandomKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this character'**
  String get creationRandomKeep;

  /// No description provided for @creationRandomAgain.
  ///
  /// In en, this message translates to:
  /// **'Reroll the rest'**
  String get creationRandomAgain;

  /// No description provided for @creationRandomNote.
  ///
  /// In en, this message translates to:
  /// **'Before saving you go through the Summary: there you write the name and can still change anything.'**
  String get creationRandomNote;

  /// No description provided for @creationGuide1.
  ///
  /// In en, this message translates to:
  /// **'\"Guide me\" is ten steps. Every choice is explained, and I tell you what is missing before you save.'**
  String get creationGuide1;

  /// No description provided for @creationGuide2.
  ///
  /// In en, this message translates to:
  /// **'Already know the rules? Quick sheet. Want to try your luck? Random. In a hurry? Take a ready character.'**
  String get creationGuide2;

  /// No description provided for @creationGuide3.
  ///
  /// In en, this message translates to:
  /// **'There is only one draft and it stays on this device. You can stop whenever you want and pick it up from here.'**
  String get creationGuide3;

  /// No description provided for @faqQ80.
  ///
  /// In en, this message translates to:
  /// **'How do I create a character?'**
  String get faqQ80;

  /// No description provided for @faqA80.
  ///
  /// In en, this message translates to:
  /// **'Four ways, all with the same 2024 rules at level 1: \"Guide me\" in ten steps, \"Quick sheet\" on one page, \"Random character\" and \"Ready characters\". They all end with \"Confirm\", which saves the character and opens its sheet. Open it from the Tavern with \"New character\"; you need an account.'**
  String get faqA80;

  /// No description provided for @faqQ81.
  ///
  /// In en, this message translates to:
  /// **'Where is the character draft kept?'**
  String get faqQ81;

  /// No description provided for @faqA81.
  ///
  /// In en, this message translates to:
  /// **'Only on the device you are using, saved by itself at every choice. It doesn\'t move to your other devices and is lost if you clear the browser or app data. There is only one: the app asks before replacing it. After \"Confirm\" the character is saved to your account and the draft disappears.'**
  String get faqA81;

  /// No description provided for @faqQ82.
  ///
  /// In en, this message translates to:
  /// **'Why is only the Standard Array available for scores?'**
  String get faqQ82;

  /// No description provided for @faqA82.
  ///
  /// In en, this message translates to:
  /// **'For now the app only uses the Standard Array of the 2024 rules (15, 14, 13, 12, 10, 8): it\'s the same for everyone and there are no rolls or purchases to check. The background then adds +2 and +1, or +1 to three abilities. Rolling dice and Point Buy are in the rules, but not in the app yet.'**
  String get faqA82;

  /// No description provided for @portraitChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get portraitChange;

  /// No description provided for @portraitRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get portraitRemove;

  /// No description provided for @portraitLocalNote.
  ///
  /// In en, this message translates to:
  /// **'The image stays on this device until you press Confirm.'**
  String get portraitLocalNote;

  /// No description provided for @portraitDeviceFull.
  ///
  /// In en, this message translates to:
  /// **'There isn\'t enough space on this device to keep the image. Free up some space, or add the portrait after creating the character: on the sheet, gear > Edit.'**
  String get portraitDeviceFull;

  /// No description provided for @portraitNotSent.
  ///
  /// In en, this message translates to:
  /// **'Your character is safe, but the portrait change didn\'t get online. For now it stays on this device: check your connection and try again.'**
  String get portraitNotSent;

  /// No description provided for @portraitWaiting.
  ///
  /// In en, this message translates to:
  /// **'Portrait on its way online: for now you only see it on this device.'**
  String get portraitWaiting;

  /// No description provided for @faqQ83.
  ///
  /// In en, this message translates to:
  /// **'How do I add a portrait to my character?'**
  String get faqQ83;

  /// No description provided for @faqA83.
  ///
  /// In en, this message translates to:
  /// **'While creating it, in the Appearance step, or later from its sheet: tap the gear, then \"Edit\" and \"Upload a portrait\", pick the image and crop it to the frame. Use \"Change\" and \"Remove\", in the same place, whenever you like. During creation the image stays on your device and goes online only after \"Confirm\". Only you can see it, and it is deleted with the character. The app doesn\'t create images: it uses the ones you already have.'**
  String get faqA83;

  /// No description provided for @creationSpellShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all and search ({count})'**
  String creationSpellShowAll(int count);

  /// No description provided for @creationGearMore.
  ///
  /// In en, this message translates to:
  /// **'And {count} more things'**
  String creationGearMore(int count);

  /// No description provided for @creationReadyMoveNote.
  ///
  /// In en, this message translates to:
  /// **'{id, select, CLS001_1{Bonus Action: more damage and Resistance to physical damage} CLS001_3{Your Hit Point Die is the d12, the highest of all} CLS002_1{Bonus Action: if they fail a D20 Test, they add 1d6} CLS003_1{Up to three creatures: +1d4 to attack rolls and saving throws} CLS005_2{Bonus Action: regain 1d10 + 1 HP} CLS005_3{Enemies will have to get past you} CLS006_2{Once per turn: 1d6 extra damage} CLS006_3{Hiding takes your action: look for good cover} CLS007_1{Without armor your AC becomes 13 + Dexterity} CLS008_2{Add your Proficiency Bonus to Initiative} CLS008_3{With no armor or shield your AC is 10 + Dexterity + Wisdom} CLS009_2{Bonus Action: 5 HP to share out, back after a Long Rest} CLS009_3{Instead of one attack: 1d10 damage in a cone or a line} CLS010_1{Bonus Action: 1d6 extra damage each time you hit it} CLS011_1{Bonus Action, 1 minute: DC +1 and Advantage on spell attacks} CLS012_1{Without a spell slot: your AC becomes 13 + Dexterity} CLS012_2{Bonus Action: 1d6 extra damage each time you hit it} other{}}'**
  String creationReadyMoveNote(String id);

  /// No description provided for @sheetTabName.
  ///
  /// In en, this message translates to:
  /// **'{tab, select, scheda{Sheet} magia{Magic} borsa{Bag} privilegi{Features} storia{Story} other{}}'**
  String sheetTabName(String tab);

  /// No description provided for @sheetMenu.
  ///
  /// In en, this message translates to:
  /// **'Sheet menu'**
  String get sheetMenu;

  /// No description provided for @sheetDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete character'**
  String get sheetDelete;

  /// No description provided for @sheetSpellOrigin.
  ///
  /// In en, this message translates to:
  /// **'{origin, select, classe{Class} sottoclasse{Subclass} specie{Species} supplica{Invocation} privilegio{Feature} talento{Feat} aggiunto{Added by hand} other{}}'**
  String sheetSpellOrigin(String origin);

  /// No description provided for @sheetSpellLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String sheetSpellLevel(int level);

  /// No description provided for @sheetSpellLevelShort.
  ///
  /// In en, this message translates to:
  /// **'{level}'**
  String sheetSpellLevelShort(int level);

  /// No description provided for @sheetSpellGone.
  ///
  /// In en, this message translates to:
  /// **'Spell not available'**
  String get sheetSpellGone;

  /// No description provided for @sheetSpellGoneBody.
  ///
  /// In en, this message translates to:
  /// **'{id}: it isn\'t in your Library right now. It stays saved in the character.'**
  String sheetSpellGoneBody(String id);

  /// No description provided for @sheetSpellState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, book{In the book} prepared{Prepared} always{Always prepared} cantrip{Known cantrip} other{}}'**
  String sheetSpellState(String state);

  /// No description provided for @sheetSpellGroup.
  ///
  /// In en, this message translates to:
  /// **'{state, select, book{In the book, not prepared today} prepared{Prepared} always{Always prepared} cantrip{Known cantrips} other{}}'**
  String sheetSpellGroup(String state);

  /// No description provided for @sheetSpellView.
  ///
  /// In en, this message translates to:
  /// **'{view, select, prepared{Prepared} book{In the book} all{All} other{}}'**
  String sheetSpellView(String view);

  /// No description provided for @sheetSpellOriginTitle.
  ///
  /// In en, this message translates to:
  /// **'Where from'**
  String get sheetSpellOriginTitle;

  /// No description provided for @sheetSpellOriginHint.
  ///
  /// In en, this message translates to:
  /// **'The coloured label tells where each spell comes from.'**
  String get sheetSpellOriginHint;

  /// No description provided for @sheetSpellFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a label to see only those.'**
  String get sheetSpellFilterHint;

  /// No description provided for @sheetSpellFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No spell with this label here.'**
  String get sheetSpellFilterEmpty;

  /// No description provided for @sheetSpellsNone.
  ///
  /// In en, this message translates to:
  /// **'This character doesn\'t cast spells. If it learns one from a feat or its species, you will find it here.'**
  String get sheetSpellsNone;

  /// No description provided for @sheetSpellsEmpty.
  ///
  /// In en, this message translates to:
  /// **'This character can cast spells, but none is saved yet.'**
  String get sheetSpellsEmpty;

  /// No description provided for @sheetSpellsNoClass.
  ///
  /// In en, this message translates to:
  /// **'This character has no class: it was made with the short form, before guided creation. To get spells and slots, create a new one from the Tavern.'**
  String get sheetSpellsNoClass;

  /// No description provided for @sheetClassGone.
  ///
  /// In en, this message translates to:
  /// **'This character\'s class isn\'t in your Library right now: slots and other numbers can\'t be worked out. Your choices stay saved.'**
  String get sheetClassGone;

  /// No description provided for @sheetSlots.
  ///
  /// In en, this message translates to:
  /// **'Spell slots'**
  String get sheetSlots;

  /// No description provided for @sheetSlotsPact.
  ///
  /// In en, this message translates to:
  /// **'Spell slots, Pact Magic'**
  String get sheetSlotsPact;

  /// No description provided for @sheetSlotsSpoken.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 slot} other{{count} slots}} of level {level}'**
  String sheetSlotsSpoken(int count, int level);

  /// No description provided for @sheetSlotsHint.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, pact{In total. They return after a Short or Long Rest.} other{In total. They return after a Long Rest.}}'**
  String sheetSlotsHint(String kind);

  /// No description provided for @sheetSpellDc.
  ///
  /// In en, this message translates to:
  /// **'DC {dc}'**
  String sheetSpellDc(int dc);

  /// No description provided for @sheetSpellAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack {bonus}'**
  String sheetSpellAttack(String bonus);

  /// No description provided for @sheetSpellAbility.
  ///
  /// In en, this message translates to:
  /// **'{ability}: {who}'**
  String sheetSpellAbility(String ability, String who);

  /// No description provided for @sheetSpellDcName.
  ///
  /// In en, this message translates to:
  /// **'Your spell save DC'**
  String get sheetSpellDcName;

  /// No description provided for @sheetSpellDcNote.
  ///
  /// In en, this message translates to:
  /// **'The number enemies must reach on their saving throw to resist your spell.'**
  String get sheetSpellDcNote;

  /// No description provided for @sheetSpellAttackName.
  ///
  /// In en, this message translates to:
  /// **'Spell attack'**
  String get sheetSpellAttackName;

  /// No description provided for @sheetSpellAttackNote.
  ///
  /// In en, this message translates to:
  /// **'Added to the d20 when a spell calls for an attack roll.'**
  String get sheetSpellAttackNote;

  /// No description provided for @sheetWhyStep.
  ///
  /// In en, this message translates to:
  /// **'{code, select, spellBase{Base of every DC} proficiencyBonus{Proficiency Bonus} base{Base without armor} hitDie{Hit Die at maximum} laterDice{Hit Dice of the levels after the first} laterFixed{Fixed value of levels without a saved roll} expertise{Expertise: double proficiency} thaumaturge{Thaumaturge: Wisdom, at least +1} magician{Magician: Wisdom, at least +1} passiveBase{Base of every passive check} scoreStart{Starting score} scoreMax{Maximum 20} scoreFixed{Manual correction} other{{code}}}'**
  String sheetWhyStep(String code);

  /// No description provided for @sheetMeaningTitle.
  ///
  /// In en, this message translates to:
  /// **'What does it mean?'**
  String get sheetMeaningTitle;

  /// No description provided for @sheetMeaningState.
  ///
  /// In en, this message translates to:
  /// **'The state'**
  String get sheetMeaningState;

  /// No description provided for @sheetMeaningOrigin.
  ///
  /// In en, this message translates to:
  /// **'Where it comes from'**
  String get sheetMeaningOrigin;

  /// No description provided for @sheetMeaningStateBody.
  ///
  /// In en, this message translates to:
  /// **'{state, select, book{It is written in the spellbook. To cast it you must prepare it first.} prepared{Ready to cast. You have a maximum number.} always{Ready, and it doesn\'t count towards the maximum.} cantrip{Cast it whenever you like, without a slot.} other{}}'**
  String sheetMeaningStateBody(String state);

  /// No description provided for @sheetMeaningOriginName.
  ///
  /// In en, this message translates to:
  /// **'{origin, select, classe{From the class} sottoclasse{From the subclass} specie{From the species} supplica{From an invocation} privilegio{From a class feature} talento{From a feat} aggiunto{Added by hand} other{}}'**
  String sheetMeaningOriginName(String origin);

  /// No description provided for @sheetMeaningOriginBody.
  ///
  /// In en, this message translates to:
  /// **'{origin, select, classe{Chosen from your class list. They count towards the maximum.} sottoclasse{Granted by the subclass. Always prepared.} specie{Granted by species traits: the trait text tells how many times you can cast them without a slot.} supplica{They follow the rule written in the invocation.} privilegio{They follow the rule written in the feature.} talento{For example Magic Initiate: once without a slot per Long Rest, or using slots.} aggiunto{You added it from the Library: it isn\'t on your class list. It counts towards the maximum.} other{}}'**
  String sheetMeaningOriginBody(String origin);

  /// No description provided for @sheetMeaningNote.
  ///
  /// In en, this message translates to:
  /// **'In the 2024 rules \"known\" applies only to cantrips: other spells are prepared. In 2014 the Warlock had known spells instead.'**
  String get sheetMeaningNote;

  /// No description provided for @faqQ84.
  ///
  /// In en, this message translates to:
  /// **'Where do I find my character\'s spells?'**
  String get faqQ84;

  /// No description provided for @faqA84.
  ///
  /// In en, this message translates to:
  /// **'On its sheet, in the \"Magic\" tab: cantrips, prepared, always prepared and, for those with a spellbook, the ones not prepared. The coloured label tells where each comes from (class, species, feat…); \"What does it mean?\" explains the words. Tap a spell to open its card. The slots shown are the totals: for now, keep track of used ones at the table.'**
  String get faqA84;

  /// No description provided for @sheetHpMax.
  ///
  /// In en, this message translates to:
  /// **'Max HP'**
  String get sheetHpMax;

  /// No description provided for @sheetProficiency.
  ///
  /// In en, this message translates to:
  /// **'Proficiency Bonus'**
  String get sheetProficiency;

  /// No description provided for @sheetProficiencyShort.
  ///
  /// In en, this message translates to:
  /// **'Prof.'**
  String get sheetProficiencyShort;

  /// No description provided for @sheetNumberNote.
  ///
  /// In en, this message translates to:
  /// **'{id, select, hp{These are your maximum Hit Points. For now, keep track of the remaining ones yourself.} ac{The inventory does not say yet what you are wearing: the armor and shield you carry on you that give the highest AC are counted. Magic items and spells are not.} initiative{Added to the d20 when combat starts.} speed{How far you move in a turn. Spells and conditions can change it.} pb{Added to checks, attacks and saving throws you are proficient in. It depends on the character\'s level.} other{}}'**
  String sheetNumberNote(String id);

  /// No description provided for @sheetAbilityNote.
  ///
  /// In en, this message translates to:
  /// **'A score of {score} gives a modifier of {mod}: subtract 10, divide by 2 and round down.'**
  String sheetAbilityNote(int score, String mod);

  /// No description provided for @sheetSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get sheetSkills;

  /// No description provided for @sheetSaves.
  ///
  /// In en, this message translates to:
  /// **'Saving Throws'**
  String get sheetSaves;

  /// No description provided for @sheetSaveName.
  ///
  /// In en, this message translates to:
  /// **'Saving Throw: {name}'**
  String sheetSaveName(String name);

  /// No description provided for @sheetAllChecks.
  ///
  /// In en, this message translates to:
  /// **'All and saving throws'**
  String get sheetAllChecks;

  /// No description provided for @sheetAllChecksWide.
  ///
  /// In en, this message translates to:
  /// **'All skills and saving throws'**
  String get sheetAllChecksWide;

  /// No description provided for @sheetChecksBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the sheet'**
  String get sheetChecksBack;

  /// No description provided for @sheetChecksHint.
  ///
  /// In en, this message translates to:
  /// **'A check mark means proficiency, two mean Expertise. Tap a row to see where the number comes from.'**
  String get sheetChecksHint;

  /// No description provided for @sheetSkillNote.
  ///
  /// In en, this message translates to:
  /// **'Added to the d20 when you make a check with this skill.'**
  String get sheetSkillNote;

  /// No description provided for @sheetSaveNote.
  ///
  /// In en, this message translates to:
  /// **'Added to the d20 when you make this saving throw. Magic items are not counted.'**
  String get sheetSaveNote;

  /// No description provided for @sheetPassivePerception.
  ///
  /// In en, this message translates to:
  /// **'Passive Perception'**
  String get sheetPassivePerception;

  /// No description provided for @sheetPassiveNote.
  ///
  /// In en, this message translates to:
  /// **'The DM uses it to know whether you notice something without rolling.'**
  String get sheetPassiveNote;

  /// No description provided for @sheetSense.
  ///
  /// In en, this message translates to:
  /// **'{id, select, darkvision{Darkvision} tremorsense{Tremorsense} truesight{Truesight} other{{id}}}'**
  String sheetSense(String id);

  /// No description provided for @sheetSenses.
  ///
  /// In en, this message translates to:
  /// **'Senses'**
  String get sheetSenses;

  /// No description provided for @sheetSensesFold.
  ///
  /// In en, this message translates to:
  /// **'Senses, languages and resistances'**
  String get sheetSensesFold;

  /// No description provided for @sheetLanguagesResistances.
  ///
  /// In en, this message translates to:
  /// **'Languages and resistances'**
  String get sheetLanguagesResistances;

  /// No description provided for @sheetNoLanguages.
  ///
  /// In en, this message translates to:
  /// **'No saved languages'**
  String get sheetNoLanguages;

  /// No description provided for @sheetResistances.
  ///
  /// In en, this message translates to:
  /// **'Resistance: {list}'**
  String sheetResistances(String list);

  /// No description provided for @sheetIncomplete.
  ///
  /// In en, this message translates to:
  /// **'This character has no class or species: it was made with the short form. You see what is there; a dash marks what is missing.'**
  String get sheetIncomplete;

  /// No description provided for @sheetNumbersGone.
  ///
  /// In en, this message translates to:
  /// **'This character\'s class or species is not in your Library right now: some numbers cannot be calculated. Your data stays saved.'**
  String get sheetNumbersGone;

  /// No description provided for @sheetWhyAbilityLevels.
  ///
  /// In en, this message translates to:
  /// **'{name} {score}, for {level} levels'**
  String sheetWhyAbilityLevels(String name, int score, int level);

  /// No description provided for @sheetWhyLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String sheetWhyLevel(String level);

  /// No description provided for @sheetFeaturesIncomplete.
  ///
  /// In en, this message translates to:
  /// **'This character has no class or species saved yet: only the features that can be worked out appear here.'**
  String get sheetFeaturesIncomplete;

  /// No description provided for @sheetFeaturesGone.
  ///
  /// In en, this message translates to:
  /// **'Not found in the Library: {codes}. Their features can\'t be shown.'**
  String sheetFeaturesGone(String codes);

  /// No description provided for @sheetNoSubclass.
  ///
  /// In en, this message translates to:
  /// **'Subclass not chosen yet: its features will appear here.'**
  String get sheetNoSubclass;

  /// No description provided for @sheetChosen.
  ///
  /// In en, this message translates to:
  /// **'Chosen: {names}'**
  String sheetChosen(String names);

  /// No description provided for @sheetTraitOf.
  ///
  /// In en, this message translates to:
  /// **'Trait: {species}'**
  String sheetTraitOf(String species);

  /// No description provided for @sheetFeatFrom.
  ///
  /// In en, this message translates to:
  /// **'{source, select, species{From species} background{From background} classFeature{From class} other{Feat}}'**
  String sheetFeatFrom(String source);

  /// No description provided for @sheetStoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not written yet'**
  String get sheetStoryEmpty;

  /// No description provided for @sheetStoryNote.
  ///
  /// In en, this message translates to:
  /// **'All optional: the words are yours. What you write is saved automatically.'**
  String get sheetStoryNote;

  /// No description provided for @inventoryFilter.
  ///
  /// In en, this message translates to:
  /// **'{filter, select, all{All} person{On you} consumables{Consumables} containers{Containers} other{}}'**
  String inventoryFilter(String filter);

  /// No description provided for @inventoryFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items here.'**
  String get inventoryFilterEmpty;

  /// No description provided for @inventoryAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get inventoryAddItem;

  /// No description provided for @inventoryOpen.
  ///
  /// In en, this message translates to:
  /// **'Show contents'**
  String get inventoryOpen;

  /// No description provided for @inventoryClose.
  ///
  /// In en, this message translates to:
  /// **'Hide contents'**
  String get inventoryClose;

  /// No description provided for @bagCoins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get bagCoins;

  /// No description provided for @bagCoinsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to change them'**
  String get bagCoinsHint;

  /// No description provided for @bagWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get bagWeight;

  /// No description provided for @bagWeightValue.
  ///
  /// In en, this message translates to:
  /// **'{load} / {capacity}'**
  String bagWeightValue(String load, String capacity);

  /// No description provided for @bagWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Only a warning: the DM decides'**
  String get bagWeightHint;

  /// No description provided for @bagValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get bagValue;

  /// No description provided for @bagValueHint.
  ///
  /// In en, this message translates to:
  /// **'Items and coins'**
  String get bagValueHint;

  /// No description provided for @bagValueDetail.
  ///
  /// In en, this message translates to:
  /// **'Coins: {coins}. Items: {items}, at the rulebook price. Personal items have no price and don\'t count. What they sell for is up to the DM.'**
  String bagValueDetail(String coins, String items);

  /// No description provided for @faqQ85.
  ///
  /// In en, this message translates to:
  /// **'How do I change my character\'s story?'**
  String get faqQ85;

  /// No description provided for @faqA85.
  ///
  /// In en, this message translates to:
  /// **'Open its sheet, \"Story\" tab, and write in the frames: appearance, traits, ideals, bonds, flaws, backstory, allies and alignment. It saves by itself when you pause. The app never writes for you.'**
  String get faqA85;

  /// No description provided for @sheetSpeciesAndFeats.
  ///
  /// In en, this message translates to:
  /// **'Species and feats'**
  String get sheetSpeciesAndFeats;

  /// No description provided for @levelUpTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} reaches level {level}'**
  String levelUpTitle(String name, int level);

  /// No description provided for @levelUpOpen.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get levelUpOpen;

  /// No description provided for @levelStepName.
  ///
  /// In en, this message translates to:
  /// **'{step, select, classe{Class} hp{Hit Points} news{New} other{Confirm}}'**
  String levelStepName(String step);

  /// No description provided for @levelStepNumbered.
  ///
  /// In en, this message translates to:
  /// **'{n}. {name}'**
  String levelStepNumbered(int n, String name);

  /// No description provided for @levelStepSpoken.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of 4: {name}'**
  String levelStepSpoken(int n, String name);

  /// No description provided for @levelWhichClass.
  ///
  /// In en, this message translates to:
  /// **'Which class?'**
  String get levelWhichClass;

  /// No description provided for @levelMoreSpells.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 more spell} other{{n} more spells}}'**
  String levelMoreSpells(int n);

  /// No description provided for @levelMoreCantrips.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 more cantrip} other{{n} more cantrips}}'**
  String levelMoreCantrips(int n);

  /// No description provided for @levelMoreBook.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 new spell in the book} other{{n} new spells in the book}}'**
  String levelMoreBook(int n);

  /// No description provided for @levelMoreHp.
  ///
  /// In en, this message translates to:
  /// **'Hit Points'**
  String get levelMoreHp;

  /// No description provided for @levelSpellsFromTo.
  ///
  /// In en, this message translates to:
  /// **'{what, select, cantrips{From {from} to {to} cantrips.} book{From {from} to {to} in the book.} other{From {from} to {to} prepared.}}'**
  String levelSpellsFromTo(String what, int from, int to);

  /// No description provided for @levelSpellMax.
  ///
  /// In en, this message translates to:
  /// **'Up to level {level}.'**
  String levelSpellMax(int level);

  /// No description provided for @levelHpAverage.
  ///
  /// In en, this message translates to:
  /// **'Average: {n}'**
  String levelHpAverage(int n);

  /// No description provided for @levelHpRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll 1d{sides}'**
  String levelHpRoll(int sides);

  /// No description provided for @levelHpGain.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{+1 Hit Point} other{+{n} Hit Points}}'**
  String levelHpGain(int n);

  /// No description provided for @levelHpFromAverage.
  ///
  /// In en, this message translates to:
  /// **'{n} average'**
  String levelHpFromAverage(int n);

  /// No description provided for @levelHpFromDie.
  ///
  /// In en, this message translates to:
  /// **'{n} from the die'**
  String levelHpFromDie(int n);

  /// No description provided for @levelHpFromCon.
  ///
  /// In en, this message translates to:
  /// **'{n} Constitution'**
  String levelHpFromCon(String n);

  /// No description provided for @levelHpFromOther.
  ///
  /// In en, this message translates to:
  /// **'{n} from species, class and feats'**
  String levelHpFromOther(String n);

  /// No description provided for @levelHpMinimum.
  ///
  /// In en, this message translates to:
  /// **'You always gain at least 1 Hit Point.'**
  String get levelHpMinimum;

  /// No description provided for @levelHpFromTo.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to}'**
  String levelHpFromTo(int from, int to);

  /// No description provided for @levelHpRollHint.
  ///
  /// In en, this message translates to:
  /// **'Roll the Hit Die: the result becomes part of your Hit Points.'**
  String get levelHpRollHint;

  /// No description provided for @levelHpRollReal.
  ///
  /// In en, this message translates to:
  /// **'Enter your d{sides} result'**
  String levelHpRollReal(int sides);

  /// No description provided for @levelHpChoose.
  ///
  /// In en, this message translates to:
  /// **'Average or die: decide together at the table.'**
  String get levelHpChoose;

  /// No description provided for @levelNewFeatures.
  ///
  /// In en, this message translates to:
  /// **'New features'**
  String get levelNewFeatures;

  /// No description provided for @levelNothingNew.
  ///
  /// In en, this message translates to:
  /// **'No new features at this level.'**
  String get levelNothingNew;

  /// No description provided for @levelChoices.
  ///
  /// In en, this message translates to:
  /// **'To choose'**
  String get levelChoices;

  /// No description provided for @levelSubclass.
  ///
  /// In en, this message translates to:
  /// **'Subclass'**
  String get levelSubclass;

  /// No description provided for @levelIncreaseTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}: scores'**
  String levelIncreaseTitle(String name);

  /// No description provided for @levelIncreaseTwo.
  ///
  /// In en, this message translates to:
  /// **'+2 to one'**
  String get levelIncreaseTwo;

  /// No description provided for @levelIncreaseOneOne.
  ///
  /// In en, this message translates to:
  /// **'+1 to two'**
  String get levelIncreaseOneOne;

  /// No description provided for @levelScoreFromTo.
  ///
  /// In en, this message translates to:
  /// **'from {from} to {to}'**
  String levelScoreFromTo(int from, int to);

  /// No description provided for @levelScoreMax.
  ///
  /// In en, this message translates to:
  /// **'already at the maximum'**
  String get levelScoreMax;

  /// No description provided for @levelSpellsTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}: spells'**
  String levelSpellsTitle(String name);

  /// No description provided for @levelSwapTitle.
  ///
  /// In en, this message translates to:
  /// **'Want to change something?'**
  String get levelSwapTitle;

  /// No description provided for @levelSwap.
  ///
  /// In en, this message translates to:
  /// **'{what, select, cantrips{Replace a cantrip} other{Replace a spell}}'**
  String levelSwap(String what);

  /// No description provided for @levelSwapFeature.
  ///
  /// In en, this message translates to:
  /// **'Replace: {name}'**
  String levelSwapFeature(String name);

  /// No description provided for @levelOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get levelOptional;

  /// No description provided for @levelSwapOut.
  ///
  /// In en, this message translates to:
  /// **'Which one do you give up?'**
  String get levelSwapOut;

  /// No description provided for @levelSwapIn.
  ///
  /// In en, this message translates to:
  /// **'Which one do you take instead?'**
  String get levelSwapIn;

  /// No description provided for @levelSwapDone.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String levelSwapDone(String from, String to);

  /// No description provided for @levelSwapHalf.
  ///
  /// In en, this message translates to:
  /// **'You give up {from}: choose what to take instead.'**
  String levelSwapHalf(String from);

  /// No description provided for @levelMissing.
  ///
  /// In en, this message translates to:
  /// **'To complete: {what}.'**
  String levelMissing(String what);

  /// No description provided for @levelTableWhat.
  ///
  /// In en, this message translates to:
  /// **'What changes'**
  String get levelTableWhat;

  /// No description provided for @levelTableBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get levelTableBefore;

  /// No description provided for @levelTableAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get levelTableAfter;

  /// No description provided for @levelRow.
  ///
  /// In en, this message translates to:
  /// **'{row, select, level{Level} hp{Hit Points} hitDice{Hit Dice} cantrips{Cantrips} prepared{Prepared spells} book{Spells in the book} pact{Pact slots} slots{Spell slots} proficiency{Proficiency} dc{Spell save DC} ac{Armor Class} initiative{Initiative} speed{Speed} other{}}'**
  String levelRow(String row);

  /// No description provided for @levelSlotsOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of level {level}'**
  String levelSlotsOf(int count, int level);

  /// No description provided for @levelYourChoices.
  ///
  /// In en, this message translates to:
  /// **'Your choices'**
  String get levelYourChoices;

  /// No description provided for @levelUndoHint.
  ///
  /// In en, this message translates to:
  /// **'After confirming you can still undo: right away from the next page, or later from the sheet, with the gear > Edit, on this device.'**
  String get levelUndoHint;

  /// No description provided for @levelDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelDoneTitle(int level);

  /// No description provided for @levelDoneLine.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s lantern shines brighter.'**
  String levelDoneLine(String name);

  /// No description provided for @levelDoneHp.
  ///
  /// In en, this message translates to:
  /// **'{n} HP'**
  String levelDoneHp(String n);

  /// No description provided for @levelBackToSheet.
  ///
  /// In en, this message translates to:
  /// **'Back to the sheet'**
  String get levelBackToSheet;

  /// No description provided for @levelUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo the level up'**
  String get levelUndo;

  /// No description provided for @levelUndone.
  ///
  /// In en, this message translates to:
  /// **'Level up undone: the character is back to the previous level.'**
  String get levelUndone;

  /// No description provided for @levelBlocked.
  ///
  /// In en, this message translates to:
  /// **'{why, select, max{This character is already at level 20, the maximum.} none{Leveling up needs a class: this character has none saved.} many{For now you can only level up with a single class.} readonly{This character was saved by a newer version: update the app to level up.} invalid{The leveled-up character exceeds an app limit: check your choices.} other{This character\'s class is not in your Library: without its data I cannot work out the new level.}}'**
  String levelBlocked(String why);

  /// No description provided for @faqQ86.
  ///
  /// In en, this message translates to:
  /// **'How do I level up my character?'**
  String get faqQ86;

  /// No description provided for @faqA86.
  ///
  /// In en, this message translates to:
  /// **'Open the sheet and tap the arrow at the top. In four steps the app lets you choose Hit Points (average or die), features, feats and new spells, then shows what changes before you confirm. If you made a mistake, tap \"Undo the level up\" on the final page, or later gear > Edit > \"Undo the last level up\". For now it works with a single class.'**
  String get faqA86;

  /// No description provided for @portraitRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the portrait?'**
  String get portraitRemoveTitle;

  /// No description provided for @portraitRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'The portrait of {name} will be deleted and the class symbol will take its place. This can\'t be undone, but you can upload another one whenever you like.'**
  String portraitRemoveBody(String name);

  /// No description provided for @portraitNow.
  ///
  /// In en, this message translates to:
  /// **'The portrait changes right away, even without tapping \"Save\".'**
  String get portraitNow;

  /// No description provided for @imageOpenLarge.
  ///
  /// In en, this message translates to:
  /// **'{name}: open full size'**
  String imageOpenLarge(String name);

  /// No description provided for @imageClose.
  ///
  /// In en, this message translates to:
  /// **'Close the image'**
  String get imageClose;

  /// No description provided for @faqQ87.
  ///
  /// In en, this message translates to:
  /// **'Can I see a portrait larger?'**
  String get faqQ87;

  /// No description provided for @faqA87.
  ///
  /// In en, this message translates to:
  /// **'Yes: tap the portrait on the character sheet or in Edit, or your photo in Tower (Settings) > Profile. Zoom with two fingers, the mouse wheel or a double tap. To close, tap the X or outside the image.'**
  String get faqA87;

  /// No description provided for @libraryAddNoCharacters.
  ///
  /// In en, this message translates to:
  /// **'To add an entry you need a character: create one in the Tavern (Characters).'**
  String get libraryAddNoCharacters;

  /// No description provided for @libraryPlace.
  ///
  /// In en, this message translates to:
  /// **'{place, select, cantrips{Cantrips} prepared{Prepared} book{Spellbook} feat{Feats} other{}}'**
  String libraryPlace(String place);

  /// No description provided for @libraryAdded.
  ///
  /// In en, this message translates to:
  /// **'{entry}: added to {name}, {place, select, cantrips{among the cantrips} prepared{among the prepared spells} book{in the spellbook} feat{among the feats} other{}}.'**
  String libraryAdded(String entry, String name, String place);

  /// No description provided for @libraryAlready.
  ///
  /// In en, this message translates to:
  /// **'{name} already has it {place, select, cantrips{among the cantrips} prepared{among the prepared spells} book{in the spellbook} feat{among the feats} other{}}.'**
  String libraryAlready(String name, String place);

  /// No description provided for @libraryWarning.
  ///
  /// In en, this message translates to:
  /// **'{code, select, noClass{This character has no saved class: the app can\'t check list, number and level.} noMagic{By the rules the {cls} class doesn\'t cast spells.} offList{It isn\'t on the {cls} spell list.} tooHigh{It\'s a level {n} spell: the {cls} class for now reaches {max, plural, =0{cantrips only} other{level {max}}}.} over{You would have {n}: the {cls} maximum at this level is {max}.} notInBook{It isn\'t in the spellbook: usually you only prepare those written there.} prerequisite{The character doesn\'t meet the prerequisites written in the feat.} other{}}'**
  String libraryWarning(String code, String cls, int n, int max);

  /// No description provided for @libraryWarnFree.
  ///
  /// In en, this message translates to:
  /// **'You can add it anyway: it\'s up to you and the DM.'**
  String get libraryWarnFree;

  /// No description provided for @libraryAddAnyway.
  ///
  /// In en, this message translates to:
  /// **'Add anyway'**
  String get libraryAddAnyway;

  /// No description provided for @libraryFull.
  ///
  /// In en, this message translates to:
  /// **'No room left: {name} already has the highest number of entries the app can save. Remove one from the sheet and try again.'**
  String libraryFull(String name);

  /// No description provided for @libraryRemoveFrom.
  ///
  /// In en, this message translates to:
  /// **'{place, select, cantrips{Remove from cantrips} prepared{Remove from prepared} book{Remove from the spellbook} feat{Remove the feat} other{}}'**
  String libraryRemoveFrom(String place);

  /// No description provided for @libraryRemoved.
  ///
  /// In en, this message translates to:
  /// **'{entry}: removed from {name}\'s sheet.'**
  String libraryRemoved(String entry, String name);

  /// No description provided for @levelUndoLast.
  ///
  /// In en, this message translates to:
  /// **'Undo the last level up'**
  String get levelUndoLast;

  /// No description provided for @levelUndoAsk.
  ///
  /// In en, this message translates to:
  /// **'{name} goes back to level {level}. Here is what changes:'**
  String levelUndoAsk(String name, int level);

  /// No description provided for @levelTableNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get levelTableNow;

  /// No description provided for @levelUndoOut.
  ///
  /// In en, this message translates to:
  /// **'Going away:'**
  String get levelUndoOut;

  /// No description provided for @levelUndoBack.
  ///
  /// In en, this message translates to:
  /// **'Coming back:'**
  String get levelUndoBack;

  /// No description provided for @levelUndoKeeps.
  ///
  /// In en, this message translates to:
  /// **'Bag, coins, story, portrait and what you added after levelling up stay as they are.'**
  String get levelUndoKeeps;

  /// No description provided for @levelUndoNotHere.
  ///
  /// In en, this message translates to:
  /// **'The last level up can only be undone on the device where you did it and until you sign out: there is no copy here of how it was before.'**
  String get levelUndoNotHere;

  /// No description provided for @homeProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your hero'**
  String get homeProfileTitle;

  /// No description provided for @homeOpenSheet.
  ///
  /// In en, this message translates to:
  /// **'Open the sheet'**
  String get homeOpenSheet;

  /// No description provided for @homeChooseActive.
  ///
  /// In en, this message translates to:
  /// **'Choose the active character'**
  String get homeChooseActive;

  /// No description provided for @homeCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'You have no character yet: create one in the Tavern and you\'ll find it here, with hit points and level.'**
  String get homeCreateFirst;

  /// No description provided for @homeGoTavern.
  ///
  /// In en, this message translates to:
  /// **'Go to the Tavern'**
  String get homeGoTavern;

  /// No description provided for @homeLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String homeLevel(int n);

  /// No description provided for @homeHp.
  ///
  /// In en, this message translates to:
  /// **'HP {n}'**
  String homeHp(int n);

  /// No description provided for @levelUndoStay.
  ///
  /// In en, this message translates to:
  /// **'Stay at level {level}'**
  String levelUndoStay(int level);

  /// No description provided for @faqQ88.
  ///
  /// In en, this message translates to:
  /// **'How do I add a spell or a feat to a character?'**
  String get faqQ88;

  /// No description provided for @faqA88.
  ///
  /// In en, this message translates to:
  /// **'Open the entry in the Library and tap \"Add to character\": choose the character and, if needed, where to put it. The app warns you if it isn\'t on the class list, is too high level or goes over the number, but it\'s up to you and the DM. Feats with choices are taken when levelling up, so the button isn\'t there. To remove a spell, tap it in the sheet\'s Magic tab; an added feat is removed from the Features tab.'**
  String get faqA88;

  /// No description provided for @faqQ89.
  ///
  /// In en, this message translates to:
  /// **'Why can\'t I undo the last level up?'**
  String get faqQ89;

  /// No description provided for @faqA89.
  ///
  /// In en, this message translates to:
  /// **'How the character was before levelling up is kept only on the device where you did it, until you sign out. On another phone or computer, or after another change to the class, the app can\'t go back without risking mistakes, so it doesn\'t offer it. Only the last level up can be undone, once.'**
  String get faqA89;

  /// No description provided for @sheetMode.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, battle{Battle} other{Explore}}'**
  String sheetMode(String mode);

  /// No description provided for @attackTitle.
  ///
  /// In en, this message translates to:
  /// **'Attacks'**
  String get attackTitle;

  /// No description provided for @attackUnarmed.
  ///
  /// In en, this message translates to:
  /// **'Unarmed Strike'**
  String get attackUnarmed;

  /// No description provided for @attackTimes.
  ///
  /// In en, this message translates to:
  /// **'{n} beams'**
  String attackTimes(int n);

  /// No description provided for @attackEach.
  ///
  /// In en, this message translates to:
  /// **'{damage} per beam'**
  String attackEach(String damage);

  /// No description provided for @attackTwoHands.
  ///
  /// In en, this message translates to:
  /// **'two-handed {dice}'**
  String attackTwoHands(String dice);

  /// No description provided for @attackRange.
  ///
  /// In en, this message translates to:
  /// **'range {range}'**
  String attackRange(String range);

  /// No description provided for @attackDc.
  ///
  /// In en, this message translates to:
  /// **'DC {dc}, {ability} saving throw'**
  String attackDc(int dc, String ability);

  /// No description provided for @attackTrouble.
  ///
  /// In en, this message translates to:
  /// **'{code, select, heavyWeapon{Disadvantage: heavy weapon and a score below 13} untrainedArmor{Disadvantage: armor without training} other{}}'**
  String attackTrouble(String code);

  /// No description provided for @attackNoSpells.
  ///
  /// In en, this message translates to:
  /// **'You can\'t cast spells while wearing armor without training.'**
  String get attackNoSpells;

  /// No description provided for @attackExtra.
  ///
  /// In en, this message translates to:
  /// **'{code, select, agonizingBlast{+{n} to each damage roll, already counted} eldritchSpear{longer range, already counted} repellingBlast{if you hit a Large or smaller creature you can push it {push}} pactOfTheBlade{you can deal Necrotic, Psychic or Radiant damage instead of the weapon\'s type} eldritchSmite{once per turn when you hit, you can expend a pact slot to deal {n}d8 Force damage and knock a Huge or smaller target Prone} lifedrinker{once per turn when you hit, an extra 1d6 Necrotic, Psychic or Radiant damage, and you can expend a Hit Die to heal} damageDieMinimum{with two hands, a 1 or 2 on a damage die counts as 3. With real dice count it yourself} lightExtraAttackModifier{the extra attack with a Light weapon keeps the +{n} to damage} lightNoModifier{On the extra attack with a Light weapon don\'t add the +{n} to damage} rollWeaponDamageTwice{once per turn when you hit, roll the weapon\'s damage dice twice and use either result} punchAndGrab{once per turn when you hit with the Attack action, you can deal damage and grapple} overwhelmingStrike{you ignore Resistance to Bludgeoning, Piercing and Slashing damage. On a natural 20 you can deal {n} extra damage} peerlessAim{when you miss you can hit instead, once until the start of your next turn} other{}}'**
  String attackExtra(String code, String push, int n);

  /// No description provided for @attackPerAction.
  ///
  /// In en, this message translates to:
  /// **'{n} attacks per action'**
  String attackPerAction(int n);

  /// No description provided for @attackBinding.
  ///
  /// In en, this message translates to:
  /// **'{name}: {target}'**
  String attackBinding(String name, String target);

  /// No description provided for @attackBindMissing.
  ///
  /// In en, this message translates to:
  /// **'choose'**
  String get attackBindMissing;

  /// No description provided for @attackBindNone.
  ///
  /// In en, this message translates to:
  /// **'None of these'**
  String get attackBindNone;

  /// No description provided for @attackBindAsk.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, weapon{Which weapon is bound to the pact? It uses Charisma when higher.} other{Which cantrip is it bound to?}}'**
  String attackBindAsk(String kind);

  /// No description provided for @attackDcShort.
  ///
  /// In en, this message translates to:
  /// **'DC {dc} {ability}'**
  String attackDcShort(int dc, String ability);

  /// No description provided for @attackDiceChip.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, manual{Real dice} other{In-app dice}}'**
  String attackDiceChip(String mode);

  /// No description provided for @sheetProficiencyWide.
  ///
  /// In en, this message translates to:
  /// **'Proficiency'**
  String get sheetProficiencyWide;

  /// No description provided for @prepareChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get prepareChange;

  /// No description provided for @checkAutoFail.
  ///
  /// In en, this message translates to:
  /// **'With the active conditions this saving throw fails automatically.'**
  String get checkAutoFail;

  /// No description provided for @checkDmDecides.
  ///
  /// In en, this message translates to:
  /// **'The DM decides whether it is enough.'**
  String get checkDmDecides;

  /// No description provided for @inventoryHealing.
  ///
  /// In en, this message translates to:
  /// **'Restores {dice} HP'**
  String inventoryHealing(String dice);

  /// No description provided for @attackNote.
  ///
  /// In en, this message translates to:
  /// **'Level, abilities, proficiencies, and the Library\'s invocations and feats are counted. Masteries and magic items aren\'t yet: add them yourself.'**
  String get attackNote;

  /// No description provided for @attackNone.
  ///
  /// In en, this message translates to:
  /// **'Attacks need a class that is in the Library.'**
  String get attackNone;

  /// No description provided for @attackHands.
  ///
  /// In en, this message translates to:
  /// **'How do you hold it?'**
  String get attackHands;

  /// No description provided for @attackOneHand.
  ///
  /// In en, this message translates to:
  /// **'One hand'**
  String get attackOneHand;

  /// No description provided for @attackBothHands.
  ///
  /// In en, this message translates to:
  /// **'Two hands'**
  String get attackBothHands;

  /// No description provided for @attackDiceMode.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, manual{Real dice: you enter the results. Change it in Tower, Gameplay.} other{The app rolls. Change it in Tower, Gameplay.}}'**
  String attackDiceMode(String mode);

  /// No description provided for @itemWear.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, weapon{Wield} other{Wear}}'**
  String itemWear(String kind);

  /// No description provided for @itemUnwear.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, weapon{Put away} other{Take off}}'**
  String itemUnwear(String kind);

  /// No description provided for @itemWorn.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, weapon{In hand} other{Worn}}'**
  String itemWorn(String kind);

  /// No description provided for @itemWearTime.
  ///
  /// In en, this message translates to:
  /// **'{min, plural, =0{It takes the Utilize action.} =1{It takes 1 minute.} other{It takes {min} minutes.}}'**
  String itemWearTime(int min);

  /// No description provided for @itemUntrained.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, shield{You lack shield training: your AC doesn\'t increase.} other{You lack training with this armor: disadvantage on Strength and Dexterity checks, saves and attacks, and no spellcasting.}}'**
  String itemUntrained(String kind);

  /// No description provided for @sheetAcChosen.
  ///
  /// In en, this message translates to:
  /// **'The armor and shield you marked as worn in the Bag are counted. Magic items and spells aren\'t.'**
  String get sheetAcChosen;

  /// No description provided for @prepareOpen.
  ///
  /// In en, this message translates to:
  /// **'Change prepared spells'**
  String get prepareOpen;

  /// No description provided for @prepareTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you prepare?'**
  String get prepareTitle;

  /// No description provided for @prepareCount.
  ///
  /// In en, this message translates to:
  /// **'{n} of {max}'**
  String prepareCount(int n, int max);

  /// No description provided for @prepareFrom.
  ///
  /// In en, this message translates to:
  /// **'{book, select, yes{Choose from your spellbook.} other{Choose from your class list.}} Always-prepared spells aren\'t listed and don\'t count.'**
  String prepareFrom(String book);

  /// No description provided for @prepareWhen.
  ///
  /// In en, this message translates to:
  /// **'{when, select, levelUp{Normally you replace one when you gain a level.} restOne{Normally you replace one after a Long Rest.} other{Normally you change them when you finish a Long Rest.}}'**
  String prepareWhen(String when);

  /// No description provided for @prepareOver.
  ///
  /// In en, this message translates to:
  /// **'That\'s more than the maximum. You can still save: the DM decides.'**
  String get prepareOver;

  /// No description provided for @prepareEmpty.
  ///
  /// In en, this message translates to:
  /// **'The spellbook is empty: add spells from the Library.'**
  String get prepareEmpty;

  /// No description provided for @prepareDone.
  ///
  /// In en, this message translates to:
  /// **'Prepared spells updated.'**
  String get prepareDone;

  /// No description provided for @prepareLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many to save: the app limit is 40.'**
  String get prepareLimit;

  /// No description provided for @faqQ90.
  ///
  /// In en, this message translates to:
  /// **'How do I tell the app which armor I\'m wearing?'**
  String get faqQ90;

  /// No description provided for @faqA90.
  ///
  /// In en, this message translates to:
  /// **'In the Bag tap the armor or shield, then \"Wear\": from then on Armor Class counts only what you marked, even if it\'s lower. Weapons are wielded the same way and go to the top of the attacks. Until you mark anything, the app picks the armor on you with the highest AC.'**
  String get faqA90;

  /// No description provided for @faqQ91.
  ///
  /// In en, this message translates to:
  /// **'What is in Battle?'**
  String get faqQ91;

  /// No description provided for @faqA91.
  ///
  /// In en, this message translates to:
  /// **'In the Sheet tab tap \"Battle\": you\'ll find the weapons on you, damaging cantrips and the Unarmed Strike, with the bonus or DC already worked out. \"Roll\" uses the dice chosen in Tower > Gameplay, real or in-app, and doesn\'t remove anyone\'s Hit Points: you read the result at the table. Invocations and Library feats that change your attacks are counted; masteries and magic items aren\'t yet.'**
  String get faqA91;

  /// No description provided for @faqQ93.
  ///
  /// In en, this message translates to:
  /// **'How do I roll a skill or a saving throw?'**
  String get faqQ93;

  /// No description provided for @faqA93.
  ///
  /// In en, this message translates to:
  /// **'In the Sheet tab tap its name: you see where the number comes from and, below, \"Roll\". It also works for abilities and Initiative. The app uses the dice chosen in Tower > Gameplay and shows the total: the DM decides whether it is enough.'**
  String get faqA93;

  /// No description provided for @faqQ92.
  ///
  /// In en, this message translates to:
  /// **'When can I change my prepared spells?'**
  String get faqQ92;

  /// No description provided for @faqA92.
  ///
  /// In en, this message translates to:
  /// **'Whenever you like, from Magic > \"Change\", next to \"Prepared\". The app reminds you of your class rule (after a Long Rest or when you level up) and how many you can have, but never blocks you: the DM decides. After saving you can undo.'**
  String get faqA92;

  /// No description provided for @playUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo: {label}'**
  String playUndo(String label);

  /// No description provided for @playHp.
  ///
  /// In en, this message translates to:
  /// **'Hit Points'**
  String get playHp;

  /// No description provided for @playTemp.
  ///
  /// In en, this message translates to:
  /// **'Temporary HP'**
  String get playTemp;

  /// No description provided for @playTempShort.
  ///
  /// In en, this message translates to:
  /// **'temp'**
  String get playTempShort;

  /// No description provided for @playHpOf.
  ///
  /// In en, this message translates to:
  /// **'{max} HP'**
  String playHpOf(int max);

  /// No description provided for @playHpSpoken.
  ///
  /// In en, this message translates to:
  /// **'{now} Hit Points of {max}'**
  String playHpSpoken(int now, int max);

  /// No description provided for @playHpUnknown.
  ///
  /// In en, this message translates to:
  /// **'Hit Points: can\'t be calculated'**
  String get playHpUnknown;

  /// No description provided for @playTempSpoken.
  ///
  /// In en, this message translates to:
  /// **'{n} Temporary Hit Points'**
  String playTempSpoken(int n);

  /// No description provided for @playAmountTitle.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, damage{How much damage?} heal{How many HP regained?} temp{How many Temporary HP?} other{How many Temporary HP to remove?}}'**
  String playAmountTitle(String kind);

  /// No description provided for @playAmountConfirm.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, damage{Lose {n} HP} heal{Regain {n} HP} temp{Set {n}} other{Remove {n}}}'**
  String playAmountConfirm(String kind, int n);

  /// No description provided for @playDid.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, damage{{n} damage} heal{{n} HP regained} temp{{n} Temporary HP} other{{n} Temporary HP removed}}'**
  String playDid(String kind, int n);

  /// No description provided for @playPadBack.
  ///
  /// In en, this message translates to:
  /// **'Delete the last digit'**
  String get playPadBack;

  /// No description provided for @playTypesAll.
  ///
  /// In en, this message translates to:
  /// **'Other types'**
  String get playTypesAll;

  /// No description provided for @playResisted.
  ///
  /// In en, this message translates to:
  /// **'You have Resistance to {type}: {n} damage becomes {half}. If the DM rules otherwise, clear the type.'**
  String playResisted(String type, int n, int half);

  /// No description provided for @playCritical.
  ///
  /// In en, this message translates to:
  /// **'It was a Critical Hit (counts as two failures)'**
  String get playCritical;

  /// No description provided for @playTempKeeps.
  ///
  /// In en, this message translates to:
  /// **'You already have {n} Temporary HP: they don\'t add up, the higher value stays.'**
  String playTempKeeps(int n);

  /// No description provided for @playConcentrationWarning.
  ///
  /// In en, this message translates to:
  /// **'You are Concentrating on {spell}: after the damage roll Constitution, DC {dc}.'**
  String playConcentrationWarning(String spell, int dc);

  /// No description provided for @playConcentrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Concentration'**
  String get playConcentrationTitle;

  /// No description provided for @playConcentrationAsk.
  ///
  /// In en, this message translates to:
  /// **'{adv, select, yes{Roll Constitution with Advantage (Eldritch Mind) against DC {dc}: d20 {bonus}. If you fail, {spell} ends.} other{Roll Constitution against DC {dc}: d20 {bonus}. If you fail, {spell} ends.}}'**
  String playConcentrationAsk(String spell, int dc, String bonus, String adv);

  /// No description provided for @playLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get playLater;

  /// No description provided for @playConcentrationKept.
  ///
  /// In en, this message translates to:
  /// **'Concentration kept'**
  String get playConcentrationKept;

  /// No description provided for @playConcentrationLost.
  ///
  /// In en, this message translates to:
  /// **'Concentration lost'**
  String get playConcentrationLost;

  /// No description provided for @playConcentrationResult.
  ///
  /// In en, this message translates to:
  /// **'{kept, select, kept{{roll} against DC {dc}. {spell} stays active.} other{{roll} against DC {dc}. {spell} ends.}}'**
  String playConcentrationResult(String roll, int dc, String spell, String kept);

  /// No description provided for @playConcentrationLostLabel.
  ///
  /// In en, this message translates to:
  /// **'Concentration lost'**
  String get playConcentrationLostLabel;

  /// No description provided for @playConcentrationEndLabel.
  ///
  /// In en, this message translates to:
  /// **'Concentration ended'**
  String get playConcentrationEndLabel;

  /// No description provided for @playConcentrationOn.
  ///
  /// In en, this message translates to:
  /// **'Concentrating on {spell}'**
  String playConcentrationOn(String spell);

  /// No description provided for @playEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get playEnd;

  /// No description provided for @playClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get playClose;

  /// No description provided for @playDeathTitle.
  ///
  /// In en, this message translates to:
  /// **'Death Saving Throws'**
  String get playDeathTitle;

  /// No description provided for @playDeathOk.
  ///
  /// In en, this message translates to:
  /// **'Successes'**
  String get playDeathOk;

  /// No description provided for @playDeathFail.
  ///
  /// In en, this message translates to:
  /// **'Failures'**
  String get playDeathFail;

  /// No description provided for @playDeathMarksLabel.
  ///
  /// In en, this message translates to:
  /// **'Death Saving Throws'**
  String get playDeathMarksLabel;

  /// No description provided for @playDeathLabel.
  ///
  /// In en, this message translates to:
  /// **'Death Saving Throw'**
  String get playDeathLabel;

  /// No description provided for @playDeathOnlyDown.
  ///
  /// In en, this message translates to:
  /// **'They light up only at 0 HP.'**
  String get playDeathOnlyDown;

  /// No description provided for @playDeathHint.
  ///
  /// In en, this message translates to:
  /// **'Death Saving Throws appear here only when you are at 0 HP.'**
  String get playDeathHint;

  /// No description provided for @playDeathRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll the d20'**
  String get playDeathRoll;

  /// No description provided for @playHealed.
  ///
  /// In en, this message translates to:
  /// **'I was healed'**
  String get playHealed;

  /// No description provided for @playDownTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is down'**
  String playDownTitle(String name);

  /// No description provided for @playDeadTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is dead'**
  String playDeadTitle(String name);

  /// No description provided for @playDownBody.
  ///
  /// In en, this message translates to:
  /// **'{state, select, stable{Three successes: you are Stable. You stay at 0 Hit Points and Unconscious until healed.} dead{Three failures. What happens now is up to the DM.} other{0 Hit Points. At the start of each of your turns roll a d20.}}'**
  String playDownBody(String state);

  /// No description provided for @playInstantDeath.
  ///
  /// In en, this message translates to:
  /// **'The damage left after 0 equals or exceeds your Hit Point maximum: by the rules it is instant death. The DM decides.'**
  String get playInstantDeath;

  /// No description provided for @playRevived.
  ///
  /// In en, this message translates to:
  /// **'Natural 20! You regain 1 Hit Point.'**
  String get playRevived;

  /// No description provided for @playEndurance.
  ///
  /// In en, this message translates to:
  /// **'Relentless Endurance: stay at 1 HP'**
  String get playEndurance;

  /// No description provided for @playDownOpen.
  ///
  /// In en, this message translates to:
  /// **'Roll a Death Save'**
  String get playDownOpen;

  /// No description provided for @playLeftOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {max} left'**
  String playLeftOf(int n, int max);

  /// No description provided for @playOf.
  ///
  /// In en, this message translates to:
  /// **'of {max}'**
  String playOf(int max);

  /// No description provided for @playCountLess.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get playCountLess;

  /// No description provided for @playCountMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get playCountMore;

  /// No description provided for @playSlotGroup.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, pact{Pact, level {level}} other{Slots, level {level}}}'**
  String playSlotGroup(String kind, int level);

  /// No description provided for @playSlotsAsk.
  ///
  /// In en, this message translates to:
  /// **'How many slots are left?'**
  String get playSlotsAsk;

  /// No description provided for @playSlotsLabel.
  ///
  /// In en, this message translates to:
  /// **'spell slots'**
  String get playSlotsLabel;

  /// No description provided for @playSlotsHint.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, pact{They return on a Short or Long Rest.} both{Pact slots return on a Short or Long Rest, the others on a Long Rest.} other{They return on a Long Rest.}} Tap to adjust.'**
  String playSlotsHint(String kind);

  /// No description provided for @playConditionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Active conditions'**
  String get playConditionsTitle;

  /// No description provided for @playConditionsPopup.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get playConditionsPopup;

  /// No description provided for @playConditionsNone.
  ///
  /// In en, this message translates to:
  /// **'No conditions.'**
  String get playConditionsNone;

  /// No description provided for @playConditionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add condition'**
  String get playConditionAdd;

  /// No description provided for @playExhaustion.
  ///
  /// In en, this message translates to:
  /// **'Exhaustion {level}'**
  String playExhaustion(int level);

  /// No description provided for @playExhaustionEffect.
  ///
  /// In en, this message translates to:
  /// **'−{n} to every d20, Speed reduced'**
  String playExhaustionEffect(int n);

  /// No description provided for @playExhaustionAsk.
  ///
  /// In en, this message translates to:
  /// **'What level are you at? At 6 you die.'**
  String get playExhaustionAsk;

  /// No description provided for @playChangeLevel.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get playChangeLevel;

  /// No description provided for @playDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get playDuration;

  /// No description provided for @playDurationHint.
  ///
  /// In en, this message translates to:
  /// **'Optional, e.g. 1 minute'**
  String get playDurationHint;

  /// No description provided for @playApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get playApply;

  /// No description provided for @playCast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get playCast;

  /// No description provided for @playCastHow.
  ///
  /// In en, this message translates to:
  /// **'With which slot?'**
  String get playCastHow;

  /// No description provided for @playCastNote.
  ///
  /// In en, this message translates to:
  /// **'Atlas suggests, you confirm.'**
  String get playCastNote;

  /// No description provided for @playWaySlot.
  ///
  /// In en, this message translates to:
  /// **'{slot} ({n} left)'**
  String playWaySlot(String slot, int n);

  /// No description provided for @playWayUse.
  ///
  /// In en, this message translates to:
  /// **'{name}, no slot ({n} left)'**
  String playWayUse(String name, int n);

  /// No description provided for @playWayFree.
  ///
  /// In en, this message translates to:
  /// **'No slot'**
  String get playWayFree;

  /// No description provided for @playWayRitual.
  ///
  /// In en, this message translates to:
  /// **'As a Ritual (10 more minutes)'**
  String get playWayRitual;

  /// No description provided for @playCastNone.
  ///
  /// In en, this message translates to:
  /// **'{why, select, book{It is in the book but not prepared today: change it from the prepared spells button.} other{You have no slots left for this spell. They return with a rest.}}'**
  String playCastNone(String why);

  /// No description provided for @playCastMoves.
  ///
  /// In en, this message translates to:
  /// **'You are already maintaining {spell}: casting this moves your Concentration here.'**
  String playCastMoves(String spell);

  /// No description provided for @playCastDone.
  ///
  /// In en, this message translates to:
  /// **'{how, select, slot{{name}: one slot spent.} use{{name}: one use spent.} ritual{{name} cast as a Ritual: no slot spent.} other{{name} cast: no slot spent.}}'**
  String playCastDone(String name, String how);

  /// No description provided for @playUseDetail.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, one{1 use} other{{max} uses}}, {short, select, all{back with a Short or Long Rest} one{one back with a Short Rest, all with a Long Rest} other{back with a Long Rest}}'**
  String playUseDetail(int max, String short);

  /// No description provided for @playUsesAsk.
  ///
  /// In en, this message translates to:
  /// **'How many uses are left?'**
  String get playUsesAsk;

  /// No description provided for @playPoolAsk.
  ///
  /// In en, this message translates to:
  /// **'How many points do you spend?'**
  String get playPoolAsk;

  /// No description provided for @playUseHealed.
  ///
  /// In en, this message translates to:
  /// **'{name}, {n} HP'**
  String playUseHealed(String name, int n);

  /// No description provided for @playUses.
  ///
  /// In en, this message translates to:
  /// **'Feature uses'**
  String get playUses;

  /// No description provided for @playOtherUses.
  ///
  /// In en, this message translates to:
  /// **'Other uses'**
  String get playOtherUses;

  /// No description provided for @playRecoveryAsk.
  ///
  /// In en, this message translates to:
  /// **'Choose the slots to regain: {budget} levels in total, {left} left. Used at the end of a Short Rest.'**
  String playRecoveryAsk(int budget, int left);

  /// No description provided for @playRecoveryNone.
  ///
  /// In en, this message translates to:
  /// **'You have no spent slots to regain.'**
  String get playRecoveryNone;

  /// No description provided for @playInspiration.
  ///
  /// In en, this message translates to:
  /// **'Heroic Inspiration'**
  String get playInspiration;

  /// No description provided for @playInspirationShort.
  ///
  /// In en, this message translates to:
  /// **'Inspiration'**
  String get playInspirationShort;

  /// No description provided for @playInspirationSpoken.
  ///
  /// In en, this message translates to:
  /// **'{on, select, yes{Heroic Inspiration: you have it} other{Heroic Inspiration: you don\'t have it}}'**
  String playInspirationSpoken(String on);

  /// No description provided for @playRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get playRestTitle;

  /// No description provided for @playRestRestores.
  ///
  /// In en, this message translates to:
  /// **'Restores'**
  String get playRestRestores;

  /// No description provided for @playRestAll.
  ///
  /// In en, this message translates to:
  /// **'All: {what}'**
  String playRestAll(String what);

  /// No description provided for @playRestNothing.
  ///
  /// In en, this message translates to:
  /// **'You are already at full: nothing to restore.'**
  String get playRestNothing;

  /// No description provided for @playHitDice.
  ///
  /// In en, this message translates to:
  /// **'Hit Dice'**
  String get playHitDice;

  /// No description provided for @playRestItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get playRestItems;

  /// No description provided for @playRestExhaustion.
  ///
  /// In en, this message translates to:
  /// **'Goes down 1 level'**
  String get playRestExhaustion;

  /// No description provided for @playRestInspiration.
  ///
  /// In en, this message translates to:
  /// **'You gain it by finishing the rest'**
  String get playRestInspiration;

  /// No description provided for @playRestEnds.
  ///
  /// In en, this message translates to:
  /// **'These end'**
  String get playRestEnds;

  /// No description provided for @playRestDown.
  ///
  /// In en, this message translates to:
  /// **'You are at 0 Hit Points: you need at least 1 to start a rest.'**
  String get playRestDown;

  /// No description provided for @playRestStart.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, long{Start Long Rest} other{Start Short Rest}}'**
  String playRestStart(String kind);

  /// No description provided for @playRestNote.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, long{At least 8 hours, 6 of them asleep. Conditions stay: the table decides when they end. You can undo.} other{At least 1 hour. You can undo.}}'**
  String playRestNote(String kind);

  /// No description provided for @playRation.
  ///
  /// In en, this message translates to:
  /// **'Use 1 ration'**
  String get playRation;

  /// No description provided for @playOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get playOptional;

  /// No description provided for @playDiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Spend Hit Dice for HP'**
  String get playDiceTitle;

  /// No description provided for @playDiceNote.
  ///
  /// In en, this message translates to:
  /// **'Each die: result {con} from Constitution, at least 1. It takes an hour of rest.'**
  String playDiceNote(String con);

  /// No description provided for @playDieLabel.
  ///
  /// In en, this message translates to:
  /// **'1d{die}, {n} HP'**
  String playDieLabel(int die, int n);

  /// No description provided for @playRestDawnNote.
  ///
  /// In en, this message translates to:
  /// **'\"It\'s dawn\" recharges only the items that return at dawn.'**
  String get playRestDawnNote;

  /// No description provided for @playPotion.
  ///
  /// In en, this message translates to:
  /// **'{name} regains {n} Hit Points.'**
  String playPotion(String name, int n);

  /// No description provided for @playAttackState.
  ///
  /// In en, this message translates to:
  /// **'{code, select, disadvantage{Disadvantage from conditions} advantage{Advantage from conditions} noActions{A condition keeps you from acting} other{}}'**
  String playAttackState(String code);

  /// No description provided for @playAttackExhaustion.
  ///
  /// In en, this message translates to:
  /// **'Exhaustion: {n} to the d20, already counted'**
  String playAttackExhaustion(int n);

  /// No description provided for @playSpeedNow.
  ///
  /// In en, this message translates to:
  /// **'Now {now} because of conditions or Exhaustion, instead of {base}.'**
  String playSpeedNow(String now, String base);

  /// No description provided for @playHpNote.
  ///
  /// In en, this message translates to:
  /// **'These are your maximum Hit Points. Track the current ones with − and +.'**
  String get playHpNote;

  /// No description provided for @pdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Sheet as PDF'**
  String get pdfTitle;

  /// No description provided for @pdfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name}, paper style with the 2024 rules'**
  String pdfSubtitle(Object name);

  /// No description provided for @pdfFooter.
  ///
  /// In en, this message translates to:
  /// **'AtlasLantern, 2024 rules'**
  String get pdfFooter;

  /// No description provided for @pdfPage.
  ///
  /// In en, this message translates to:
  /// **'Page {n}'**
  String pdfPage(Object n);

  /// No description provided for @pdfName.
  ///
  /// In en, this message translates to:
  /// **'Character name'**
  String get pdfName;

  /// No description provided for @pdfClass.
  ///
  /// In en, this message translates to:
  /// **'Class and level'**
  String get pdfClass;

  /// No description provided for @pdfBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get pdfBackground;

  /// No description provided for @pdfPlayer.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get pdfPlayer;

  /// No description provided for @pdfSpecies.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get pdfSpecies;

  /// No description provided for @pdfXp.
  ///
  /// In en, this message translates to:
  /// **'Experience points'**
  String get pdfXp;

  /// No description provided for @pdfScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get pdfScore;

  /// No description provided for @pdfSave.
  ///
  /// In en, this message translates to:
  /// **'Saving throw'**
  String get pdfSave;

  /// No description provided for @pdfProficiency.
  ///
  /// In en, this message translates to:
  /// **'Proficiency Bonus'**
  String get pdfProficiency;

  /// No description provided for @pdfHp.
  ///
  /// In en, this message translates to:
  /// **'Current Hit Points'**
  String get pdfHp;

  /// No description provided for @pdfHpMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum: {n}'**
  String pdfHpMax(Object n);

  /// No description provided for @pdfHpTemp.
  ///
  /// In en, this message translates to:
  /// **'Temporary Hit Points'**
  String get pdfHpTemp;

  /// No description provided for @pdfDeath.
  ///
  /// In en, this message translates to:
  /// **'Death saves'**
  String get pdfDeath;

  /// No description provided for @pdfWeapons.
  ///
  /// In en, this message translates to:
  /// **'Weapons'**
  String get pdfWeapons;

  /// No description provided for @pdfWeaponName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get pdfWeaponName;

  /// No description provided for @pdfWeaponBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get pdfWeaponBonus;

  /// No description provided for @pdfEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get pdfEquipment;

  /// No description provided for @pdfFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features and traits'**
  String get pdfFeatures;

  /// No description provided for @pdfFeats.
  ///
  /// In en, this message translates to:
  /// **'Feats'**
  String get pdfFeats;

  /// No description provided for @pdfProficiencies.
  ///
  /// In en, this message translates to:
  /// **'Languages and proficiencies'**
  String get pdfProficiencies;

  /// No description provided for @pdfResistances.
  ///
  /// In en, this message translates to:
  /// **'resistance: {list}'**
  String pdfResistances(Object list);

  /// No description provided for @pdfMoreFeatures.
  ///
  /// In en, this message translates to:
  /// **'More features and traits'**
  String get pdfMoreFeatures;

  /// No description provided for @pdfTreasure.
  ///
  /// In en, this message translates to:
  /// **'Treasure'**
  String get pdfTreasure;

  /// No description provided for @pdfLoad.
  ///
  /// In en, this message translates to:
  /// **'Total weight'**
  String get pdfLoad;

  /// No description provided for @pdfQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get pdfQuantity;

  /// No description provided for @pdfPlace.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get pdfPlace;

  /// No description provided for @pdfWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get pdfWeight;

  /// No description provided for @pdfConcentration.
  ///
  /// In en, this message translates to:
  /// **'Concentrating on'**
  String get pdfConcentration;

  /// No description provided for @pdfReadySpells.
  ///
  /// In en, this message translates to:
  /// **'Ready spells'**
  String get pdfReadySpells;

  /// No description provided for @pdfFamiliar.
  ///
  /// In en, this message translates to:
  /// **'Familiar'**
  String get pdfFamiliar;

  /// No description provided for @pdfRituals.
  ///
  /// In en, this message translates to:
  /// **'Rituals'**
  String get pdfRituals;

  /// No description provided for @pdfModifier.
  ///
  /// In en, this message translates to:
  /// **'Modifier'**
  String get pdfModifier;

  /// No description provided for @pdfDc.
  ///
  /// In en, this message translates to:
  /// **'DC'**
  String get pdfDc;

  /// No description provided for @pdfAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get pdfAttack;

  /// No description provided for @pdfPactSlots.
  ///
  /// In en, this message translates to:
  /// **'Pact slots'**
  String get pdfPactSlots;

  /// No description provided for @pdfTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get pdfTotal;

  /// No description provided for @pdfSlots.
  ///
  /// In en, this message translates to:
  /// **'Spell slots: write the total, mark the ones used'**
  String get pdfSlots;

  /// No description provided for @pdfColLevel.
  ///
  /// In en, this message translates to:
  /// **'Lvl'**
  String get pdfColLevel;

  /// No description provided for @pdfColTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get pdfColTime;

  /// No description provided for @pdfColRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get pdfColRoll;

  /// No description provided for @pdfColEffect.
  ///
  /// In en, this message translates to:
  /// **'Damage and effect'**
  String get pdfColEffect;

  /// No description provided for @pdfColComponents.
  ///
  /// In en, this message translates to:
  /// **'Comp.'**
  String get pdfColComponents;

  /// No description provided for @pdfColSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get pdfColSource;

  /// No description provided for @pdfCantrip.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get pdfCantrip;

  /// No description provided for @pdfTempShort.
  ///
  /// In en, this message translates to:
  /// **'temporary HP'**
  String get pdfTempShort;

  /// No description provided for @pdfRangeSelf.
  ///
  /// In en, this message translates to:
  /// **'Self'**
  String get pdfRangeSelf;

  /// No description provided for @pdfSpellTable.
  ///
  /// In en, this message translates to:
  /// **'Cantrips and ready spells'**
  String get pdfSpellTable;

  /// No description provided for @pdfBookOnly.
  ///
  /// In en, this message translates to:
  /// **'In the book, not ready'**
  String get pdfBookOnly;

  /// No description provided for @pdfLegend.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get pdfLegend;

  /// No description provided for @pdfLegendText.
  ///
  /// In en, this message translates to:
  /// **'C (level) cantrip. C (column) concentration. R ritual. Components: V verbal, S somatic, M material. Roll: +7 is the attack bonus, WIS 15 is the saving throw with its DC. Damage at the spell\'s base level.'**
  String get pdfLegendText;

  /// No description provided for @pdfInclude.
  ///
  /// In en, this message translates to:
  /// **'What to include'**
  String get pdfInclude;

  /// No description provided for @pdfPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, sheet{Main sheet} story{Appearance and story} spells{Spells} bag{Full bag} blank{Blank rows for new spells} other{{part}}}'**
  String pdfPart(String part);

  /// No description provided for @pdfSheetName.
  ///
  /// In en, this message translates to:
  /// **'{part, select, sheet{Sheet} story{Story} spells{Spells} bag{Bag} other{{part}}}'**
  String pdfSheetName(String part);

  /// No description provided for @pdfColor.
  ///
  /// In en, this message translates to:
  /// **'In color'**
  String get pdfColor;

  /// No description provided for @pdfMono.
  ///
  /// In en, this message translates to:
  /// **'Black and white'**
  String get pdfMono;

  /// No description provided for @pdfBlankNote.
  ///
  /// In en, this message translates to:
  /// **'Blank rows are left free to write by hand.'**
  String get pdfBlankNote;

  /// No description provided for @pdfNothing.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one page.'**
  String get pdfNothing;

  /// No description provided for @pdfTapNote.
  ///
  /// In en, this message translates to:
  /// **'Tap a page to see it large.'**
  String get pdfTapNote;

  /// No description provided for @pdfDownload.
  ///
  /// In en, this message translates to:
  /// **'Download the PDF'**
  String get pdfDownload;

  /// No description provided for @pdfBusy.
  ///
  /// In en, this message translates to:
  /// **'Preparing the PDF…'**
  String get pdfBusy;

  /// No description provided for @pdfPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get pdfPrint;

  /// No description provided for @pdfReady.
  ///
  /// In en, this message translates to:
  /// **'The PDF is ready'**
  String get pdfReady;

  /// No description provided for @pdfPrintNote.
  ///
  /// In en, this message translates to:
  /// **'It opens in another browser tab: choose Print there.'**
  String get pdfPrintNote;

  /// No description provided for @pdfOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pdfOpen;

  /// No description provided for @pdfSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {file}'**
  String pdfSaved(Object file);

  /// No description provided for @pdfOnlySite.
  ///
  /// In en, this message translates to:
  /// **'The file can\'t be saved on this device. Open AtlasLantern in the browser and download the PDF there.'**
  String get pdfOnlySite;

  /// No description provided for @pdfFailed.
  ///
  /// In en, this message translates to:
  /// **'The PDF couldn\'t be prepared. Try again, perhaps with fewer pages: the character hasn\'t changed.'**
  String get pdfFailed;

  /// No description provided for @faqQ94.
  ///
  /// In en, this message translates to:
  /// **'Can I print the sheet?'**
  String get faqQ94;

  /// No description provided for @faqA94.
  ///
  /// In en, this message translates to:
  /// **'Yes: the sheet\'s gear > Sheet as PDF. Choose the pages, in color or black and white, then download or print. Current Hit Points and used slots are left blank to mark in pencil. A text too long for its box ends with \"…\". The text in the PDF can\'t be selected.'**
  String get faqA94;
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
