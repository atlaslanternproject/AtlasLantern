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
  String get commonUnderstood => 'Got it';

  @override
  String get commonComingSoon => 'Coming in a future version: the scribes are still at work.';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAccountSubtitle => 'Email, password and access';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsProfileSubtitle => 'Adventurer name, portrait and bio';

  @override
  String get profileBio => 'Bio';

  @override
  String get profileBioSubtitle => 'A couple of lines about you (up to 150 characters)';

  @override
  String get profileBioHint => 'Write your bio';

  @override
  String get profileBioSave => 'Save bio';

  @override
  String get profileBioSaved => 'Bio saved.';

  @override
  String get profileMainCharacter => 'Main character';

  @override
  String get profileMainCharacterSubtitle => 'The character that represents your profile';

  @override
  String get profileMainCharacterComingSoon => 'It will arrive together with characters.';

  @override
  String get profilePreview => 'Profile preview';

  @override
  String get profilePreviewSubtitle => 'How other players see you';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSubtitle => 'Choose the language of your scrolls';

  @override
  String get regionalLength => 'Distances';

  @override
  String get regionalWeight => 'Weights';

  @override
  String get regionalDate => 'Date format';

  @override
  String get regionalMeters => 'Metres';

  @override
  String get regionalFeet => 'Feet';

  @override
  String get regionalKilograms => 'Kilograms';

  @override
  String get regionalPounds => 'Pounds';

  @override
  String regionalExample(String value) {
    return 'Example: $value';
  }

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAppearanceSubtitle => 'Theme, text, navigation and motion';

  @override
  String get settingsGameplay => 'Gameplay';

  @override
  String get settingsGameplaySubtitle => 'Dice and table preferences';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsSubtitle => 'In-app notices and, later, from your campaigns';

  @override
  String get notifyWhatsNew => 'What\'s new after an update';

  @override
  String get notifyWhatsNewSubtitle => 'Shows once what changed in the new version';

  @override
  String get notifyUpdate => 'New version available';

  @override
  String get notifyUpdateSubtitle => 'On the website, tells you when a newer version is ready to load';

  @override
  String get notifyPush => 'Push notifications';

  @override
  String get notifyPushSubtitle => 'Sessions and campaign messages';

  @override
  String get notifySecurityEmails => 'Security emails';

  @override
  String get notifySecurityEmailsSubtitle => 'Email verification, forgotten password and email change always arrive: they protect your account';

  @override
  String get updateNoticeTitle => 'New version available';

  @override
  String get updateNoticeBody => 'A newer version of AtlasLantern is ready. Reload to use it: your saved choices stay.';

  @override
  String get updateNoticeLater => 'Later';

  @override
  String get updateNoticeReload => 'Reload';

  @override
  String get settingsDataPrivacy => 'Data and privacy';

  @override
  String get settingsDataPrivacySubtitle => 'Your data, backups and privacy notice';

  @override
  String get settingsInformation => 'Information';

  @override
  String get settingsInformationSubtitle => 'Version, news, credits and licences';

  @override
  String get settingsAccessibility => 'Accessibility';

  @override
  String get settingsAccessibilitySubtitle => 'Font, colours and contrast';

  @override
  String get accessibilityColorBlind => 'Colour blindness';

  @override
  String get accessibilityColorBlindSubtitle => 'Suitable palette: symbols always stay next to colors';

  @override
  String get colorSampleSuccess => 'Success';

  @override
  String get colorSampleError => 'Error';

  @override
  String get colorSampleWarning => 'Warning';

  @override
  String get colorSampleRare => 'Rare';

  @override
  String get colorSampleChoice => 'Selected';

  @override
  String get colorSamplesLater => 'Damage types, rarities and schools of magic will appear here with the compendium.';

  @override
  String get accessibilityImagesUnchanged => 'Images loaded from outside (maps, portraits) are not changed.';

  @override
  String get accessibilityHighContrast => 'High contrast';

  @override
  String get accessibilityHighContrastSubtitle => 'Stronger text and borders';

  @override
  String get accessibilityVisionNone => 'None (standard colors)';

  @override
  String get accessibilityVisionProtanopia => 'Protanopia (red hard to see)';

  @override
  String get accessibilityVisionDeuteranopia => 'Deuteranopia (green hard to see)';

  @override
  String get accessibilityVisionTritanopia => 'Tritanopia (blue and yellow hard to see)';

  @override
  String get accessibilityVisionAchromatopsia => 'Achromatopsia (no colors)';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get diceLocked => 'Locked die';

  @override
  String get settingsSearchHint => 'Search settings';

  @override
  String get settingsSearchClear => 'Clear search';

  @override
  String get settingsSearchEmpty => 'No matching settings.';

  @override
  String get settingsReset => 'Restore default settings';

  @override
  String get settingsResetBody => 'Appearance, accessibility and gameplay go back to how they were at the start. Language, account and profile stay as they are.';

  @override
  String get settingsResetConfirm => 'Restore';

  @override
  String get settingsResetDone => 'Settings restored.';

  @override
  String get accountEmail => 'Email';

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
  String get accountPassword => 'Password';

  @override
  String get accountPasswordSubtitle => 'Change your secret word';

  @override
  String get accountLinkedAccounts => 'Sign-in methods';

  @override
  String get accountLinkedAccountsSubtitle => 'Email and password, Google, Discord';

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
  String accountDates(String created, String last) {
    return 'Account created on $created · Last sign-in $last';
  }

  @override
  String get accountEmailNew => 'New email';

  @override
  String get accountEmailChange => 'Change email';

  @override
  String accountEmailChangeSent(String email) {
    return 'We wrote to $email: open the link to confirm. Until then your current email stays valid.';
  }

  @override
  String get accountEmailNeedsPassword => 'To change your email, first add a password under \"Sign-in methods\".';

  @override
  String get accountLinkedDiscord => 'Discord';

  @override
  String get accountMethodAdd => 'Add';

  @override
  String get accountMethodRemove => 'Remove';

  @override
  String get accountMethodAddPassword => 'Add the password';

  @override
  String get accountMethodLast => 'It is your only sign-in method: add another one before removing it.';

  @override
  String accountMethodRemoveTitle(String method) {
    return 'Remove $method?';
  }

  @override
  String accountMethodRemoveBody(String method) {
    return 'You will no longer be able to sign in with $method. The other methods stay active.';
  }

  @override
  String accountMethodAdded(String method) {
    return 'Done: you can now also sign in with $method.';
  }

  @override
  String accountMethodRemoved(String method) {
    return 'Done: $method is no longer linked.';
  }

  @override
  String get accountDiscordComingSoon => 'Discord sign-in is coming soon: it first needs a service on the Atlas server.';

  @override
  String get accountErrOtherProfile => 'It already belongs to another Atlas profile: sign in with that one.';

  @override
  String get accountErrInvalidEmail => 'Invalid email: check it and try again.';

  @override
  String get accountErrSameEmail => 'That is already your current email.';

  @override
  String get accountErrRecentLogin => 'For your safety, sign out, sign back in and try again.';

  @override
  String get accountErrPopupBlocked => 'The browser blocked the window: allow pop-ups and try again.';

  @override
  String get accountErrGeneric => 'That did not work. Try again shortly.';

  @override
  String get discordErrCancelled => 'Discord sign-in cancelled.';

  @override
  String get discordErrInvalidReturn => 'The return from Discord is not valid: try again from the button.';

  @override
  String get discordErrEmailTaken => 'This email already belongs to an Atlas profile: sign in the usual way and link Discord in Settings > Account.';

  @override
  String get accountSignOutAllTitle => 'Sign out of all devices?';

  @override
  String get accountSignOutAllBody => 'Your session ends on phones, tablets and computers (within one hour at most). You will need to sign in again here too.';

  @override
  String get accountSignOutAllConfirm => 'Sign out everywhere';

  @override
  String get accountSignOutAll => 'Sign out of all devices';

  @override
  String get accountSignOutAllSubtitle => 'Ends your session on phones, tablets and computers';

  @override
  String get accountSignOutAllComingSoon => 'It will arrive together with the service on the Atlas server.';

  @override
  String get commonComingSoonShort => 'Coming soon';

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
  String get profilePhotoLimits => 'Square crop · saved as 512 px JPEG · under 1 MB';

  @override
  String get profilePhotoTooBig => 'This picture is too heavy even after resizing: choose a smaller one.';

  @override
  String get profilePhotoError => 'Could not save the portrait. Try again.';

  @override
  String get appearanceTheme => 'Theme';

  @override
  String get appearanceThemeSubtitle => 'Dark, light or like the device';

  @override
  String get appearanceThemeDark => 'Dark';

  @override
  String get appearanceThemeLight => 'Light';

  @override
  String get appearanceThemeSystem => 'Same as the device';

  @override
  String get appearanceNavigation => 'Navigation';

  @override
  String get appearanceNavigationSide => 'Side bar';

  @override
  String get appearanceNavigationBottom => 'Bottom bar';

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
  String get appearanceTexture => 'Style';

  @override
  String get appearanceTextureParchment => 'Parchment';

  @override
  String get appearanceTextureStone => 'Stone';

  @override
  String get appearanceTextureNone => 'None';

  @override
  String get previewLabel => 'Preview of the current choices';

  @override
  String get previewPending => 'Preview: changes apply only after Confirm.';

  @override
  String get previewTitle => 'Preview';

  @override
  String get previewCardTitle => 'The Lazy Dragon Tavern';

  @override
  String get previewCardBody => 'Perception check';

  @override
  String get gameplaySounds => 'Sounds';

  @override
  String get gameplaySoundsSubtitle => 'Dice and table sounds';

  @override
  String get feedbackVibrationSubtitle => 'A different pattern for each moment of play';

  @override
  String get feedbackSoundsSubtitle => 'Off by default: choose which ones to hear';

  @override
  String get feedbackAllVibrations => 'All vibrations';

  @override
  String get feedbackAllSounds => 'All sounds';

  @override
  String get feedbackOn => 'On';

  @override
  String get feedbackOff => 'Off';

  @override
  String get feedbackCritical => 'Critical hit';

  @override
  String get feedbackCriticalPattern => 'Two strong pulses';

  @override
  String get feedbackFumble => 'Critical failure';

  @override
  String get feedbackFumblePattern => 'One long buzz';

  @override
  String get feedbackDamage => 'Damage taken';

  @override
  String get feedbackDamagePattern => 'Three medium pulses';

  @override
  String get feedbackTap => 'Confirmations and buttons';

  @override
  String get feedbackTapPattern => 'One light tap';

  @override
  String get feedbackSoundPattern => 'Dedicated sound';

  @override
  String feedbackTry(String name) {
    return 'Try: $name';
  }

  @override
  String get feedbackFutureTurn => 'Your turn';

  @override
  String get feedbackFutureLevelUp => 'Level up';

  @override
  String get feedbackFutureSubtitle => 'Coming with campaigns and characters';

  @override
  String get feedbackVibrationUnavailable => 'This device can\'t vibrate (computer, Windows app, iPhone from the website). Your choices stay saved for when you use your phone.';

  @override
  String get feedbackSoundsLater => 'Sounds will arrive once the files are chosen: meanwhile you can already decide which ones you want.';

  @override
  String get gameplayVibration => 'Vibration';

  @override
  String get gameplayBeginnerMode => 'Beginner mode';

  @override
  String get gameplayBeginnerModeSubtitle => 'Extra guidance for new adventurers';

  @override
  String get gameplayAnimation => 'Dice animation';

  @override
  String get gameplayAnimation3d => '3D';

  @override
  String get gameplayAnimation3dSubtitle => 'The 3D die spins before the result';

  @override
  String get gameplayAnimationFast2d => 'Fast 2D';

  @override
  String get gameplayAnimationFast2dSubtitle => 'Quick numbers, light on every device';

  @override
  String get applyConfirmTitle => 'Apply?';

  @override
  String get applyConfirmButton => 'Apply';

  @override
  String get rollModifier => 'Modifier';

  @override
  String get rollModifierDown => 'Lower the modifier by 1';

  @override
  String get rollModifierUp => 'Raise the modifier by 1';

  @override
  String get rollPhysical => 'Physical die';

  @override
  String get rollCritical => 'Critical!';

  @override
  String get rollFumble => 'Critical failure';

  @override
  String get rollModeAdvantage => 'With advantage';

  @override
  String get rollModeDisadvantage => 'With disadvantage';

  @override
  String get rollSuccess => 'Success';

  @override
  String get rollFailure => 'Failure';

  @override
  String rollOutcomeVsDc(int dc, String outcome) {
    return 'Against DC $dc: $outcome';
  }

  @override
  String get rollDevTitle => 'Engine test (developer)';

  @override
  String get rollModeNormal => 'Normal';

  @override
  String get rollModeAdvantageShort => 'Advantage';

  @override
  String get rollModeDisadvantageShort => 'Disadvantage';

  @override
  String get rollDc => 'DC';

  @override
  String get rollDcNone => 'none';

  @override
  String get rollDcDown => 'Lower the DC';

  @override
  String get rollDcUp => 'Raise the DC';

  @override
  String get rollDcHidden => 'Hidden DC (as the DM may choose)';

  @override
  String get rollDcHiddenSubtitle => 'The result shows only Success or Failure';

  @override
  String get rollDevConditions => 'Conditions of the roller (ability check)';

  @override
  String rollSemantic(String dice, String detail, String tag) {
    return '$dice roll: $detail. $tag';
  }

  @override
  String get rollHistory => 'Roll history';

  @override
  String rollHistoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rolls, on this device only',
      one: '1 roll, on this device only',
      zero: 'No saved rolls',
    );
    return '$_temp0';
  }

  @override
  String get rollHistoryEmpty => 'No rolls yet. Try a roll above.';

  @override
  String get rollHistoryClear => 'Clear history';

  @override
  String get rollHistoryClearBody => 'The rolls saved on this device will be deleted.';

  @override
  String get dataPrivacyPolicy => 'Privacy notice';

  @override
  String get dataPrivacyPolicySubtitle => 'How we keep your data';

  @override
  String get dataBackup => 'Backup and export';

  @override
  String get dataBackupSubtitle => 'A copy of your characters (coming with characters)';

  @override
  String get dataImport => 'Import';

  @override
  String get dataImportSubtitle => 'Bring back a saved copy';

  @override
  String get dataWhatWeStore => 'What we store and where';

  @override
  String get dataWhatWeStoreSubtitle => 'In plain words';

  @override
  String get dataWhatWeStoreBody => 'On the server (Google Firebase, in the European Union):\n• email and how you sign in (password, Google or Discord);\n• username, profile creation date and portrait, if you upload one;\n• your characters, with the text you write and their portraits, if you upload them (only you can see them);\n• your preferences: language, appearance, accessibility, gameplay, alerts and dice mode (so you find them on every device).\n\nOnly on this device:\n• the draft of the character you are creating;\n• navigation, vibration and sounds;\n• roll history, cached images and \"Stay signed in\".\n\nNo ads, no selling of data, no artificial intelligence.';

  @override
  String get dataExport => 'Export my data';

  @override
  String get dataExportSubtitle => 'A file with your account, profile and the choices on this device';

  @override
  String get dataExportBusy => 'Preparing the file…';

  @override
  String dataExportSaved(String file) {
    return 'File saved: $file';
  }

  @override
  String get dataExportCopied => 'On phones the file can\'t be saved yet: your data was copied to the clipboard, paste it into a note or an email.';

  @override
  String get dataExportFailed => 'I can\'t prepare the file. Check your connection and try again.';

  @override
  String get dataDevice => 'On this device';

  @override
  String dataDeviceSpace(String kb) {
    return 'Space used: $kb KB';
  }

  @override
  String get dataDevicePrefs => 'Preferences (appearance, language, gameplay, notifications)';

  @override
  String get dataDeviceHistory => 'Roll history';

  @override
  String get dataDeviceImages => 'Images in memory (portraits)';

  @override
  String dataSizeKb(String kb) {
    return '$kb KB';
  }

  @override
  String get dataDeviceBody => 'Preferences and roll history take little space; your preferences also have a copy on your account. \"Clear cache\" frees images already loaded (like portraits): your choices and data stay.';

  @override
  String get dataOnline => 'Online: your data is up to date';

  @override
  String get dataOffline => 'Offline: some features wait for a connection';

  @override
  String get dataClearCache => 'Clear cache';

  @override
  String get dataCacheCleared => 'Cache cleared.';

  @override
  String get dataTerms => 'Terms of use';

  @override
  String get dataTermsSubtitle => 'The rules for using AtlasLantern';

  @override
  String get dataOfflineCompendium => 'Offline compendium';

  @override
  String get dataOfflineCompendiumSubtitle => 'Download the compendium to use it without a connection';

  @override
  String get dataTrash => 'Trash';

  @override
  String get dataTrashSubtitle => 'What you delete stays here for 30 days';

  @override
  String get termsBody => 'AtlasLantern terms of use (draft, 3 December 2026)\n\nWhat it is\nAtlasLantern is a free app that helps groups play tabletop role-playing games in person. It does not replace the table: decisions stay with the players and the DM.\n\nYour account\nYou are responsible for your account and what you write. Choose a respectful username. You can delete your account at any time from Settings > Account.\n\nFair use\nDo not use the app to harass others, for illegal content or to try to break its security.\n\nGame content\nThe base rules come from the System Reference Document 5.2 (CC-BY-4.0). AtlasLantern is not affiliated with Wizards of the Coast.\n\nAs is\nThe app is offered for free and as is: we do our best, but there may be errors or interruptions.\n\nChanges\nIf these terms change, we will say so in What\'s new.\n\nContact\natlaslanternproject@gmail.com';

  @override
  String get dataPermissions => 'Permissions';

  @override
  String get dataPermissionsSubtitle => 'Gallery, camera and what the app uses';

  @override
  String get permissionsIntro => 'AtlasLantern asks for a permission only when needed and only after explaining what it is for. You can change your mind at any time.';

  @override
  String get permissionsPhotos => 'Photos and gallery';

  @override
  String get permissionsPhotosSubtitle => 'Used to choose your portrait';

  @override
  String get permissionsPhotosBody => 'When you choose a picture, your phone\'s gallery opens (on the website, the browser\'s file window). The app only sees the picture you pick, not the others. You can crop it before saving; it is saved as a small JPEG (under 1 MB).';

  @override
  String get permissionsCamera => 'Camera';

  @override
  String get permissionsCameraSubtitle => 'Used to take your portrait';

  @override
  String get permissionsCameraBody => 'If you choose \"Camera\", the camera app opens for a single photo. The app does not record video and never uses the camera at any other time. On a computer the browser opens the file chooser instead.';

  @override
  String get permissionsNotifications => 'Notifications';

  @override
  String get permissionsNotificationsSubtitle => 'Not used for now';

  @override
  String get permissionsNotificationsBody => 'AtlasLantern does not send notifications at the moment. If they are needed in the future (for example for sessions), we will ask you first.';

  @override
  String get permissionsLocation => 'Location';

  @override
  String get permissionsLocationSubtitle => 'Not used';

  @override
  String get permissionsLocationBody => 'AtlasLantern does not use your location.';

  @override
  String get permissionsReenable => 'If you denied a permission';

  @override
  String get permissionsReenableBody => 'Android: phone Settings → Apps → AtlasLantern → Permissions.\niPhone: Settings → AtlasLantern → Photos / Camera.\nWebsite: padlock icon next to the address → Site permissions.';

  @override
  String get permissionsVibration => 'Vibration';

  @override
  String get permissionsVibrationSubtitle => 'Used when you roll dice';

  @override
  String get permissionsVibrationBody => 'A short vibration on each roll, stronger on crits and fumbles. Turn it off in Settings > Gameplay > Vibration.';

  @override
  String get permissionsOpenDevice => 'Open device settings';

  @override
  String get permissionsOpenDeviceSubtitle => 'To grant or remove AtlasLantern\'s permissions';

  @override
  String get permissionsBrowserLock => 'On the website: lock icon next to the address → Site permissions';

  @override
  String get permStateGranted => 'Allowed by the browser';

  @override
  String get permStateDenied => 'Blocked by the browser';

  @override
  String get permStatePrompt => 'The browser will ask only if needed';

  @override
  String get permStateUnknown => 'The browser doesn\'t show the status';

  @override
  String get permStatePicker => 'No permission: you pick the image from the system window';

  @override
  String get permStateFileWindow => 'No permission: you pick the file from the browser window';

  @override
  String get permStateAskedWhenUsed => 'Asked only when you take a photo';

  @override
  String get permStateNotUsed => 'Not used';

  @override
  String get permStateNoneNeeded => 'No permission needed';

  @override
  String get permStateBrowserDepends => 'Depends on the browser: most computers don\'t vibrate';

  @override
  String get imageSourceTitle => 'Choose a picture';

  @override
  String get imageSourceBodyPhone => 'You can take it from the gallery or shoot it with the camera. Your phone may ask for permission: it is only for this picture. You can crop it afterwards.';

  @override
  String get imageSourceBodyWeb => 'The browser will open a window to choose a file (on a phone you can also take a photo). You can crop it afterwards.';

  @override
  String get imageSourceGallery => 'Gallery';

  @override
  String get imageSourceCamera => 'Camera';

  @override
  String get imagePermissionDeniedTitle => 'Permission denied';

  @override
  String get imagePermissionDeniedBody => 'Without the permission we cannot open the gallery or the camera. You can turn it back on in your phone settings: Settings → Apps → AtlasLantern → Permissions (on iPhone: Settings → AtlasLantern). The steps are also in Data and privacy → Permissions.';

  @override
  String get imagePickError => 'Could not open the picture. Try again.';

  @override
  String get imageCropTitle => 'Crop the picture';

  @override
  String get imageCropHint => 'Move and zoom the picture, then choose the area';

  @override
  String get imageCropError => 'Could not crop the picture. Try another one.';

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
  String get infoCreditsBody => 'AtlasLantern is forged by a small company of players for their own table.\n\nIdea, design, logo and icons: Team AtlasLantern.\n\nRules (CC-BY-4.0):\nQuest\'opera include materiale tratto dal System Reference Document 5.2.1 (\"SRD 5.2.1\") di Wizards of the Coast LLC, disponibile all\'indirizzo https://www.dndbeyond.com/srd. Il SRD 5.2.1 è concesso in licenza ai sensi della licenza di attribuzione 4.0 Internazionale di Creative Commons, disponibile all\'indirizzo https://creativecommons.org/licenses/by/4.0/legalcode.\nThis work includes material from the System Reference Document 5.2.1 (“SRD 5.2.1”) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. The SRD 5.2.1 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.\nUnofficial translation: the Italian SRD 5.2.1 does not contain the example uses of the Stealth and Survival skills. Their Italian texts are a translation by Team AtlasLantern from the English SRD 5.2.1.\n\nAtlasLantern is not affiliated with or endorsed by Wizards of the Coast.\n\n3D dice: \"Dungeons and Dragons Dice Set\" by JayDesigns3D (https://sketchfab.com/JayDesigns), https://sketchfab.com/3d-models/dungeons-and-dragons-dice-set-163950cff9694fe1a686d22fe7737236, CC Attribution 4.0 license (https://creativecommons.org/licenses/by/4.0/). Modified for AtlasLantern (colours and numbers).\n\nFonts: Alegreya, Cinzel and Lexend, SIL Open Font License 1.1.\n\nMade with Flutter and Firebase; the libraries used are listed in Licenses.';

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
  String infoVersionDated(String version, String build, String date) {
    return '$version (build $build) · $date · tap for what\'s new';
  }

  @override
  String get infoFaq => 'Frequently asked questions';

  @override
  String get infoFaqSubtitle => 'Answers to the most common questions';

  @override
  String get faqTapToRead => 'Tap to read the answer';

  @override
  String get infoContact => 'Contact';

  @override
  String get supportSecurity => 'Report a security issue';

  @override
  String get supportSecuritySubtitle => 'Found a weak spot? Tell us privately';

  @override
  String get supportSecuritySubject => '[AtlasLantern] Security';

  @override
  String get supportSecurityBody => 'What you found:\n\nHow to repeat it:\n\nWhat could happen:';

  @override
  String get supportSecurityWarning => 'Never write passwords or codes: they are not needed.';

  @override
  String get supportPrepareEmail => 'Prepare the email';

  @override
  String get devMode => 'Developer mode';

  @override
  String get devModeSubtitle => 'Check tools for the app developer';

  @override
  String get devModeOff => 'Developer mode is off.';

  @override
  String get devModeComingSoon => 'Developer mode will come once the server check is active.';

  @override
  String get devModeDenied => 'Developer mode is reserved for the team.';

  @override
  String get devTechInfo => 'Technical information';

  @override
  String get devTechInfoSubtitle => 'Version, platform, screen and switches';

  @override
  String get devGrid => 'Layout grid';

  @override
  String get devGridSubtitle => 'Lines every 8 px, stronger every 48 px (touch targets)';

  @override
  String get devTestWhatsNew => 'Test: What\'s new';

  @override
  String get devTestCritical => 'Test: critical roll';

  @override
  String get devTestFumble => 'Test: critical failure';

  @override
  String get devTestSubtitle => 'Shows the element without changing data';

  @override
  String get devDice3d => 'Prototype: drawn 3D dice';

  @override
  String get devDice3dSubtitle => 'Roll across the whole screen, with the result on the face. The normal roll does not change.';

  @override
  String devDice3dResult(String dice, int value) {
    return '$dice: $value';
  }

  @override
  String get devDice3dClose => 'Tap to close';

  @override
  String get devCompendiumReview => 'Compendium review';

  @override
  String get devCompendiumReviewSubtitle => 'Check drafts one by one: everyone sees only what you approve';

  @override
  String get reviewFilterToReview => 'To review';

  @override
  String get reviewFilterApproved => 'Approved';

  @override
  String get reviewFilterToFix => 'To fix';

  @override
  String get reviewFilterAll => 'all';

  @override
  String get reviewFilterSource => 'Source';

  @override
  String reviewSourceName(String source) {
    String _temp0 = intl.Intl.selectLogic(
      source,
      {
        'srd52': 'SRD 5.2',
        'privato': 'Private',
        'homebrew': 'Homebrew',
        'other': '$source',
      },
    );
    return '$_temp0';
  }

  @override
  String get reviewFilterClass => 'Class';

  @override
  String get reviewFilterMissingIt => 'Italian text missing';

  @override
  String get reviewFilterType => 'Type';

  @override
  String reviewApproveAll(int count) {
    return 'Approve all filtered ($count)';
  }

  @override
  String get reviewApproveAllSubtitle => 'Only on this device, then \"Copy reviews\"';

  @override
  String reviewApproveAllTitle(int count) {
    return 'Approve $count entries?';
  }

  @override
  String reviewApproveAllMessage(int count) {
    return 'The $count entries in the filtered list become approved. You can undo right after with \"Undo last multiple approval\".';
  }

  @override
  String reviewUndoBatch(int count) {
    return 'Undo last multiple approval ($count)';
  }

  @override
  String get reviewUndoBatchSubtitle => 'The entries go back to how they were';

  @override
  String get reviewSearchHint => 'Search in Italian or English, also by code';

  @override
  String get reviewEmpty => 'No entries in this list.';

  @override
  String reviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get reviewApprove => 'Approve';

  @override
  String get reviewToFix => 'To fix';

  @override
  String get reviewUndo => 'Remove my review';

  @override
  String get reviewNoteTitle => 'What needs fixing?';

  @override
  String get reviewNoteHint => 'Write a note for the fix';

  @override
  String reviewNoteLabel(String note) {
    return 'Note: $note';
  }

  @override
  String get reviewExport => 'Copy the reviews';

  @override
  String reviewExportSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count decisions to report',
      one: '1 decision to report',
      zero: 'Nothing to report: everything is already in the pack',
    );
    return '$_temp0';
  }

  @override
  String get reviewExportDone => 'Reviews copied. Paste them to Claude: they are published with the compendium script.';

  @override
  String get reviewStatusDraft => 'Draft';

  @override
  String get reviewStatusApproved => 'Approved';

  @override
  String reviewStatusPending(String status) {
    return '$status (to report)';
  }

  @override
  String get reviewLoadError => 'The compendium did not load: a pack is damaged. The rest of the app works; run the compendium script again and republish.';

  @override
  String get devGroupList => 'Group list';

  @override
  String get devGroupListSubtitle => 'Who can download the private compendium content (non-SRD)';

  @override
  String get devGroupListComingSoon => 'Available once we publish together the Firestore and Storage rules and the server function (DA-CONFERMARE no. 10).';

  @override
  String get devContrast => 'Icon and contrast check';

  @override
  String get devContrastSubtitle => 'Cards, meaning colours and icons with the current style and theme';

  @override
  String get devContrastCards => 'Cards';

  @override
  String get devContrastCardTitle => 'Normal card';

  @override
  String get devContrastCardSelected => 'Selected card';

  @override
  String get devContrastCardBody => 'Description: it must stay readable over the animated background too.';

  @override
  String get devContrastMeanings => 'Meaning colours';

  @override
  String get devContrastSuccess => 'Success';

  @override
  String get devContrastError => 'Error';

  @override
  String get devContrastWarning => 'Warning';

  @override
  String get devContrastGold => 'Gold';

  @override
  String get devContrastSpells => 'Spell icons';

  @override
  String get devContrastItems => 'Game element icons';

  @override
  String get devContrastConditions => 'Condition icons';

  @override
  String get devContrastUi => 'Interface icons';

  @override
  String get groupAddHint => 'Username to add';

  @override
  String get groupAdd => 'Add';

  @override
  String groupRemove(String name) {
    return 'Remove $name from the list';
  }

  @override
  String get groupEmpty => 'Nobody on the list: add your group\'s usernames.';

  @override
  String get groupErrNotFound => 'This username does not exist: check the spelling (without @) and try again.';

  @override
  String get groupErrBadUsername => 'Invalid username: 3 to 20 characters, only letters, numbers and _.';

  @override
  String get groupErrNotOwner => 'Only the owner can change the list: turn developer mode on again with your account.';

  @override
  String get groupErrGeneric => 'The list was not updated, maybe because of the connection: check the internet and try again.';

  @override
  String get compItalianComing => 'Italian text coming soon. Meanwhile, here is the SRD 5.2.1 English text:';

  @override
  String get compUnofficialText => 'Unofficial translation, not from the Italian SRD (which lacks this entry).';

  @override
  String get compTextComing => 'Text coming soon.';

  @override
  String get compItalianNameMissing => 'Italian name missing';

  @override
  String get compLevel => 'Level';

  @override
  String get compCantrip => 'Cantrip';

  @override
  String get compSchool => 'School';

  @override
  String get compClasses => 'Classes';

  @override
  String get compCastingTime => 'Casting time';

  @override
  String get compRange => 'Range';

  @override
  String get compComponents => 'Components';

  @override
  String get compDuration => 'Duration';

  @override
  String get compConcentration => 'Concentration';

  @override
  String get compRitual => 'Ritual';

  @override
  String get compHigherLevels => 'At higher levels';

  @override
  String get compEffects => 'Rule effects';

  @override
  String compTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(
      type,
      {
        'spell': 'Spell',
        'condition': 'Condition',
        'ability': 'Ability',
        'skill': 'Skill',
        'damage_type': 'Damage type',
        'coin': 'Coin',
        'rule': 'Rule',
        'item': 'Item',
        'tool': 'Tool',
        'weapon': 'Weapon',
        'weapon_property': 'Weapon property',
        'weapon_mastery': 'Weapon mastery',
        'armor': 'Armor',
        'language': 'Language',
        'feat': 'Feat',
        'background': 'Background',
        'spell_action': 'Roll data',
        'species': 'Species',
        'class': 'Class',
        'subclass': 'Subclass',
        'glossary': 'Glossary term',
        'equipment_table': 'Equipment table',
        'monster': 'Monster',
        'plane': 'Plane',
        'other': '$type',
      },
    );
    return '$_temp0';
  }

  @override
  String ruleAbilityName(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'AST001': 'Strength',
        'AST002': 'Dexterity',
        'AST003': 'Constitution',
        'AST004': 'Intelligence',
        'AST005': 'Wisdom',
        'AST006': 'Charisma',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String ruleAbilityAbbr(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'AST001': 'STR',
        'AST002': 'DEX',
        'AST003': 'CON',
        'AST004': 'INT',
        'AST005': 'WIS',
        'AST006': 'CHA',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String ruleCoinAbbr(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'MON001': 'cp',
        'MON002': 'sp',
        'MON003': 'ep',
        'MON004': 'gp',
        'MON005': 'pp',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String get compAbbr => 'Abbreviation';

  @override
  String get compCoinValue => 'Value';

  @override
  String compItemCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(
      category,
      {
        'container': 'Container',
        'light': 'Light and fire',
        'consumable': 'Consumable',
        'focus': 'Spellcasting focus',
        'utility': 'Gear',
        'camp': 'Clothes and camp',
        'pack': 'Equipment pack',
        'mount': 'Mount',
        'vehicle': 'Tack and vehicles',
        'ship': 'Ship',
        'tool': 'Tool',
        'weapon': 'Weapon',
        'armor': 'Armor',
        'other': 'Item',
      },
    );
    return '$_temp0';
  }

  @override
  String compItemRarity(String rarity) {
    String _temp0 = intl.Intl.selectLogic(
      rarity,
      {
        'common': 'Common',
        'uncommon': 'Uncommon',
        'rare': 'Rare',
        'veryRare': 'Very rare',
        'legendary': 'Legendary',
        'artifact': 'Artifact',
        'other': '$rarity',
      },
    );
    return '$_temp0';
  }

  @override
  String get compItemCategoryLabel => 'Category';

  @override
  String get compItemRarityLabel => 'Rarity';

  @override
  String get compItemPrice => 'Price';

  @override
  String get compItemExchange => 'Exchange';

  @override
  String get compItemWeight => 'Weight';

  @override
  String compItemWeightFull(String weight) {
    return '$weight (full)';
  }

  @override
  String get compItemQuantity => 'Quantity';

  @override
  String get compItemCapacity => 'Capacity';

  @override
  String get compItemLight => 'Light';

  @override
  String compItemLightRadius(String bright, String dim) {
    return 'bright light in a $bright radius, dim light for $dim more';
  }

  @override
  String compItemLightCone(String bright, String dim) {
    return 'bright light in a $bright cone, dim light for $dim more';
  }

  @override
  String compItemHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String compItemMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get compItemUses => 'Uses';

  @override
  String get compItemConsumable => 'Consumable';

  @override
  String get compItemAttunement => 'Requires attunement';

  @override
  String get compItemFocusFor => 'Focus for';

  @override
  String compUpTo(String value) {
    return 'Up to $value';
  }

  @override
  String compOver(String value) {
    return 'Over $value';
  }

  @override
  String get compNoWeight => 'Weightless';

  @override
  String get compItemUseLight => 'Light it';

  @override
  String get compItemUseConsume => 'Use';

  @override
  String get compItemUseCharge => 'Use a charge';

  @override
  String get compItemUseSoon => 'To use it (charges or consuming it), add it to a character\'s inventory and tap it in their sheet: there the use stays saved.';

  @override
  String get compItemAddInventory => 'Add to inventory';

  @override
  String get compItemInventorySoon => 'The inventory will come with the character sheet: the scribes are working on it.';

  @override
  String compLightTitle(String name) {
    return '$name: lit';
  }

  @override
  String compLightLeft(String time) {
    return 'Time left: $time';
  }

  @override
  String get compLightReminder => 'Almost out.';

  @override
  String get compLightOut => 'It has gone out.';

  @override
  String get compLightPass => '10 minutes pass';

  @override
  String get compLightManual => 'Time is counted by hand: the DM decides how much passes. The counter is not saved.';

  @override
  String get compClose => 'Close';

  @override
  String get compRuleSource => 'Source';

  @override
  String compRuleSourcePage(int page) {
    return 'SRD 5.2.1, p. $page';
  }

  @override
  String get compRuleFolder => 'Engine folder';

  @override
  String get compRuleTest => 'Linked test';

  @override
  String get compYes => 'Yes';

  @override
  String get compNo => 'No';

  @override
  String get compRangeSelf => 'Self';

  @override
  String get compRangeTouch => 'Touch';

  @override
  String get compRangeSpecial => 'Special';

  @override
  String get compActionAction => 'Action';

  @override
  String get compActionBonus => 'Bonus action';

  @override
  String get compActionReaction => 'Reaction';

  @override
  String compVersion(String id, int version) {
    return '$id · version $version';
  }

  @override
  String compFactLabel(String label) {
    return '$label: ';
  }

  @override
  String compSchoolName(String school) {
    String _temp0 = intl.Intl.selectLogic(
      school,
      {
        'abjuration': 'Abjuration',
        'conjuration': 'Conjuration',
        'divination': 'Divination',
        'enchantment': 'Enchantment',
        'evocation': 'Evocation',
        'illusion': 'Illusion',
        'necromancy': 'Necromancy',
        'transmutation': 'Transmutation',
        'other': '$school',
      },
    );
    return '$_temp0';
  }

  @override
  String compClassName(String cls) {
    String _temp0 = intl.Intl.selectLogic(
      cls,
      {
        'barbarian': 'Barbarian',
        'bard': 'Bard',
        'cleric': 'Cleric',
        'druid': 'Druid',
        'fighter': 'Fighter',
        'monk': 'Monk',
        'paladin': 'Paladin',
        'ranger': 'Ranger',
        'rogue': 'Rogue',
        'sorcerer': 'Sorcerer',
        'warlock': 'Warlock',
        'wizard': 'Wizard',
        'other': '$cls',
      },
    );
    return '$_temp0';
  }

  @override
  String get compSearchHint => 'Search the whole compendium (IT / EN)';

  @override
  String get compSearchEmpty => 'No entry found. Try the English name or fewer letters.';

  @override
  String get compLoadError => 'The compendium didn\'t load: a pack is damaged or missing. Close and reopen the app; if it stays like this, report it from Information.';

  @override
  String get compRecent => 'Recently opened';

  @override
  String compCategoryName(String category) {
    String _temp0 = intl.Intl.selectLogic(
      category,
      {
        'spells': 'Spells',
        'items': 'Items',
        'conditions': 'Conditions',
        'classes': 'Classes',
        'species': 'Species',
        'backgrounds': 'Backgrounds',
        'feats': 'Feats',
        'monsters': 'Monsters and creatures',
        'rules': 'Rules',
        'glossary': 'Glossary',
        'multiverse': 'Multiverse',
        'other': '$category',
      },
    );
    return '$_temp0';
  }

  @override
  String compEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String compCategoryCount(int count, String sort) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0 · sorted by $sort';
  }

  @override
  String compLevelShort(int level) {
    return 'Lv. $level';
  }

  @override
  String get compNew => 'NEW';

  @override
  String get compFavorite => 'Favourite';

  @override
  String get compFavoriteOn => 'My pick';

  @override
  String get compMoreFilters => 'More filters';

  @override
  String compMoreFiltersCount(int count) {
    return 'More filters ($count)';
  }

  @override
  String get compClearFilters => 'Clear filters';

  @override
  String get compDone => 'Done';

  @override
  String compSortName(String sort) {
    String _temp0 = intl.Intl.selectLogic(
      sort,
      {
        'name': 'name',
        'level': 'level',
        'school': 'school',
        'recent': 'recently opened',
        'favoritesFirst': 'favourites first',
        'other': '$sort',
      },
    );
    return '$_temp0';
  }

  @override
  String compSortBy(String sort) {
    return 'Sort: $sort';
  }

  @override
  String get compViewList => 'Switch to list';

  @override
  String get compViewGrid => 'Switch to cards';

  @override
  String compSearchIn(String category) {
    return 'Search in $category';
  }

  @override
  String get compSearchClose => 'Close search';

  @override
  String get compFilters => 'Filters';

  @override
  String compFiltersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filters, $count active',
      one: 'Filters, 1 active',
      zero: 'Filters',
    );
    return '$_temp0';
  }

  @override
  String get compSortTitle => 'Sort';

  @override
  String get compMoreActions => 'More actions: sort and view';

  @override
  String get compTabRecommended => 'Recommended';

  @override
  String compTabRecommendedFor(String cls) {
    return 'Recommended for $cls';
  }

  @override
  String get compTabMine => 'My picks';

  @override
  String get compTabAll => 'All';

  @override
  String get compEmptyChooseClass => 'Choose a class with the Class filter: the spells recommended for it appear here.';

  @override
  String get compEmptyFavorites => 'No favourites yet: open a card and tap Favourite.';

  @override
  String get compEmptyFilters => 'No entry matches these filters.';

  @override
  String get compAddToCharacter => 'Add to character';

  @override
  String get compPrevious => 'Previous entry';

  @override
  String get compNext => 'Next entry';

  @override
  String compCloseSwipe(int current, int total) {
    return 'Close · $current of $total';
  }

  @override
  String get compChanged2014 => 'Changed from 2014';

  @override
  String homePlaceName(String place) {
    String _temp0 = intl.Intl.selectLogic(
      place,
      {
        'tower': 'Tower',
        'library': 'Library',
        'tavern': 'Tavern',
        'table': 'Table',
        'other': '$place',
      },
    );
    return '$_temp0';
  }

  @override
  String homePlacePage(String place) {
    String _temp0 = intl.Intl.selectLogic(
      place,
      {
        'tower': 'Settings',
        'library': 'Compendium',
        'tavern': 'Characters',
        'table': 'Campaigns',
        'other': '$place',
      },
    );
    return '$_temp0';
  }

  @override
  String homePlaceSpoken(String name, String page) {
    return '$name: open $page';
  }

  @override
  String homeAvatarSpoken(String name) {
    return '$name: open characters';
  }

  @override
  String get homeNoCharacter => 'No active character';

  @override
  String get homeDmNotices => 'DM notices';

  @override
  String get homeDmNoticesSoon => 'DM notices will arrive together with campaigns.';

  @override
  String get homeNextSession => 'Next session';

  @override
  String get homeComingSoon => 'Coming soon';

  @override
  String get homeNextSessionSoon => 'Comes with campaigns';

  @override
  String get homeContinue => 'Continue';

  @override
  String get homeContinueNone => 'Nothing yet';

  @override
  String get devModeTurnOff => 'Turn off developer mode';

  @override
  String get devModeTurnOffSubtitle => 'It also turns off when the app restarts';

  @override
  String get faqQ1 => 'What is AtlasLantern?';

  @override
  String get faqA1 => 'An app to create and manage D&D 2024 characters and campaigns. It helps the table with rules and math, but the game and the decisions stay with you and the DM.';

  @override
  String get faqQ2 => 'Is it free?';

  @override
  String get faqA2 => 'Yes. No ads and no subscriptions.';

  @override
  String get faqQ3 => 'Does it use artificial intelligence?';

  @override
  String get faqA3 => 'No. No generated texts, images or stories: everything is written by hand or computed with the rules.';

  @override
  String get faqQ4 => 'Is it an official D&D product?';

  @override
  String get faqA4 => 'No. AtlasLantern uses the System Reference Document 5.2 (CC-BY-4.0 license) and is not affiliated with Wizards of the Coast.';

  @override
  String get faqQ5 => 'Can I use my real dice?';

  @override
  String get faqA5 => 'Yes. In Gameplay choose \"Manual\": when you tap \"Roll\" a box opens where you type the number you rolled.';

  @override
  String get faqQ6 => 'Where is my data stored?';

  @override
  String get faqA6 => 'Account, profile and preferences on Google Firebase, in the European Union; navigation, vibration, sounds and roll history only on this device. You\'ll find a summary in Data and privacy, where you can also export them.';

  @override
  String get faqQ7 => 'Does it work offline?';

  @override
  String get faqA7 => 'Partly: choices and dice yes; sign-in and profile need a connection. The offline compendium will come later.';

  @override
  String get faqQ8 => 'How do I change language, theme or font?';

  @override
  String get faqA8 => 'In Settings: Language for language and units, Appearance for theme and texture, Accessibility for the Lexend font, colors and contrast.';

  @override
  String get faqQ9 => 'How do I delete my account?';

  @override
  String get faqA9 => 'Tower (Settings) > Account > Delete account. Profile, username, portrait and characters, with their portraits, are deleted.';

  @override
  String get faqQ10 => 'How do I report a problem?';

  @override
  String get faqA10 => 'Tower (Settings) > Information > Report a problem: write what happened and an email for us is prepared.';

  @override
  String get faqQ11 => 'I changed the theme but the app stayed the same: why?';

  @override
  String get faqA11 => 'In Appearance and Accessibility your choices first change only the preview: press «Confirm» to apply them, «Cancel» to go back.';

  @override
  String get faqQ12 => 'The verification email doesn\'t arrive: what should I do?';

  @override
  String get faqA12 => 'Check the address shown on the verification page and look in your spam folder. If the address is wrong press «Change it»; otherwise «Resend email». If an error appears, the code in the box helps us understand.';

  @override
  String get faqQ13 => 'How do I turn off vibration, or only some vibrations?';

  @override
  String get faqA13 => 'Tower (Settings) > Notifications > Vibration: one switch for all and one for each type (critical, failure, damage, buttons), with «Try» to feel them. The same for Sounds, off by default.';

  @override
  String get faqQ14 => 'Why do I find my theme on another device?';

  @override
  String get faqA14 => 'Language, appearance, accessibility, gameplay, alerts and dice mode are saved to your account: when you sign in on another device you find them there. Navigation, vibration, sounds and roll history stay on each device instead, because they depend on the screen or the phone.';

  @override
  String get faqQ15 => 'What changes with colour blindness or high contrast?';

  @override
  String get faqA15 => 'Colour blindness changes the colours that carry a meaning (success, error, warning) and those of buttons, switches and fields; achromatopsia removes all colours. High contrast makes secondary texts and borders stronger. Symbols always stay next to the colours. Images uploaded from outside (maps, portraits) are not changed.';

  @override
  String get faqQ16 => 'Why does the website use reCAPTCHA?';

  @override
  String get faqA16 => 'It is used by Firebase App Check: it invisibly checks that requests really come from Atlas and not from copied programs. It never asks you to solve an \"I\'m not a robot\" test and has nothing to do with your game data.';

  @override
  String get privacyWebOpenApp => 'Open AtlasLantern';

  @override
  String get legalOpenPublic => 'Open the public version';

  @override
  String get faqQ17 => 'Can I read the privacy notice without an account?';

  @override
  String get faqA17 => 'Yes: it is public at atlaslantern.web.app/privacy, in Italian and English. It is the same one you find in Tower (Settings) > Data and privacy.';

  @override
  String get faqQ18 => 'Where do I find spells and conditions?';

  @override
  String get faqA18 => 'The compendium holds the 339 spells and 15 conditions of the SRD 5.2.1, with the official Italian and English text, even offline. Search by our name, the SRD name or the English name.';

  @override
  String get faqQ19 => 'Can I give the app the style of my class?';

  @override
  String get faqA19 => 'Yes: Tower (Settings) > Appearance > Style. Besides Stone and Parchment there are styles for the 12 classes, each with its own animated background and colour, in dark and light theme. The style applies to the whole app and follows your account; it never changes by itself with your character. With \"Reduce motion\" the background stays still, and colour-vision and high-contrast settings always come first.';

  @override
  String get faqQ20 => 'Why are spell icons dark blue in the light theme?';

  @override
  String get faqA20 => 'The icons are drawn light for the dark theme: on a light background they would be hard to see. In the light theme the app uses a second version of the same icon, with the white parts in night blue and slightly darker colours. The drawing and its meaning stay the same.';

  @override
  String get faqQ21 => 'Does the animated background slow down my phone?';

  @override
  String get faqA21 => 'No: the scenes are light and redraw at most 30 times per second. If the phone struggles, the scene simplifies itself and moves less often, but the app stays smooth. With \"Reduce motion\" the background stays still.';

  @override
  String get faqQ22 => 'Why do cards now have a solid background?';

  @override
  String get faqA22 => 'For easier reading: main texts reach at least the highest recommended contrast (AAA, 7:1) in every style, in dark and light theme. The animated background stays visible between cards.';

  @override
  String get faqQ23 => 'Who is Lucien?';

  @override
  String get faqA23 => 'Lucien is Atlas\'s mascot: he welcomes you with a short guide the first time you open the app and now and then leaves a tip, only once. He doesn\'t play for you and doesn\'t write anything of his own: his texts are fixed. You can turn tips off in Tower (Settings) > Gameplay and see the guide again in Tower > Information.';

  @override
  String get faqQ24 => 'How does the compendium work?';

  @override
  String get faqA24 => 'From the Library you search the whole compendium (in English too) or open a category. Cards have the colour of their school and its name written on them; you can filter, sort and switch to a list. Tap a card to open it and swipe for the next one. With Favourite you\'ll find it in \"My picks\"; your choices follow you on your other devices. NEW marks new or changed entries you haven\'t opened yet. Entries appear once they\'ve been checked: the others are \"coming soon\".';

  @override
  String get faqQ25 => 'How do I use the Map?';

  @override
  String get faqA25 => 'The Map is the main page. Each place opens a part of the app: the Tavern your characters, the Table your campaigns, the Library the compendium and the Tower the settings. The same places are in the navigation bar. Tap the place or its name. At the top you find the active character (the last one opened): tap it to see Hit Points and AC, open the sheet or choose another. Next to it are the next session and \"Continue\", which reopens the last page. If you prefer a list, turn on Tower (Settings) > Appearance > \"Map as a list\".';

  @override
  String get faqQ26 => 'Why can some spells be found under another name too?';

  @override
  String get faqA26 => 'We use our own Italian name, but the official SRD 5.2.1 text sometimes uses a different one (for example Piccolo rifugio, called \"Capanna\" in the Italian SRD). You can search with either name, and with the English one too: you always find the same entry.';

  @override
  String get faqQ27 => 'Why are the sections named after places (Tavern, Table, Library, Tower)?';

  @override
  String get faqA27 => 'They are the places on the Map of Atlas: the Tavern is your characters, the Table your campaigns, the Library the compendium and the Tower the settings. The bar and the title of each page use the same name, with the function next to it (for example \"Tower · Settings\"). The screen reader always reads both names.';

  @override
  String get faqQ28 => 'Does Lucien also explain single pages?';

  @override
  String get faqA28 => 'Yes. The first time you open a page with a guide (for now the Library), Lucien explains it in a few steps and lights up the part he is talking about. \"Skip\" and \"Don\'t show again\" close it for good. To see it again tap the \"?\" at the top. Guides don\'t appear if you turn tips off in Tower (Settings) > Gameplay, and they come back with \"Restore tips\".';

  @override
  String get faqQ29 => 'What changes when I pick a class style?';

  @override
  String get faqA29 => 'You pick it in Tower (Settings) > Appearance > Style. Each class has its own background (for example velvet for the Warlock, metal for the Fighter), decorated borders on the sides of the page, its big symbol at the top of the main pages and a glow in its colour when you tap the main buttons. Texts always stay on solid, easy-to-read cards. With \"Reduce animations\" the symbol stays still and the glow does not appear. The Bard stays as it was.';

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get achievementsSubtitle => 'Just for memories: no rewards, no deadlines.';

  @override
  String get achievementsProfileSubtitle => 'Your memories at the table';

  @override
  String get achievementsOffNote => 'Achievement notices are off: turn them back on in Tower > Gameplay. Achievements are still recorded.';

  @override
  String get achievementsSwitch => 'Achievement notices';

  @override
  String get achievementsSwitchSubtitle => 'Lucien tells you when you earn one';

  @override
  String get achievementNoticeLabel => 'Achievement';

  @override
  String achievementGotOn(String date) {
    return 'Earned on $date';
  }

  @override
  String get achievementGot => 'Earned';

  @override
  String get achievementNotYet => 'Not yet';

  @override
  String achievementProgress(int done, int goal) {
    return '$done of $goal';
  }

  @override
  String get achFirstNat20 => 'First natural 20';

  @override
  String get achFirstNat20Desc => 'Roll a 20 on the d20, before modifiers';

  @override
  String get achBookworm => 'Bookworm';

  @override
  String get achBookwormDesc => 'Open 50 compendium entries';

  @override
  String get achGuideDone => 'Guide completed';

  @override
  String get achGuideDoneDesc => 'Reach the end of Lucien\'s guide';

  @override
  String get achFirstSession => 'First session';

  @override
  String get achFirstSessionDesc => 'Play the first session of a campaign';

  @override
  String get achHeroBorn => 'A hero is born';

  @override
  String get achHeroBornDesc => 'Create your first character';

  @override
  String get achCloseCall => 'Close call';

  @override
  String get achCloseCallDesc => 'Succeed on 3 death saving throws';

  @override
  String get achVeteran => 'Table veteran';

  @override
  String get achVeteranDesc => 'Play 10 sessions';

  @override
  String get faqQ30 => 'What are achievements?';

  @override
  String get faqA30 => 'Small memories of your games, with no rewards or deadlines: for example your first natural 20 or 50 compendium entries opened. You find them in Tower (Settings) > Profile > Achievements; when you earn one, Lucien announces it from the top. Notices can be turned off in Tower > Gameplay. They stay only on this device. The ones marked \"coming soon\" will be available when characters and campaigns arrive.';

  @override
  String get faqLucienOpen1 => 'Ah, a sensible question.';

  @override
  String get faqLucienOpen2 => 'Let me keep it short.';

  @override
  String get faqLucienOpen3 => 'Good question, adventurer.';

  @override
  String get faqLucienOpen4 => 'I know, I know. Listen.';

  @override
  String faqLucienPart(int n, int total) {
    return '$n of $total';
  }

  @override
  String get faqQ31 => 'Why does Lucien give the answers?';

  @override
  String get faqA31 => 'To make them easier to read: the text appears a little at a time, as if he were speaking. Tap once to see it all and again to close; long answers are split into parts with \"Next\". The answers are always the ones we wrote. With \"Reduce animations\" the whole text appears at once.';

  @override
  String get faqQ32 => 'What\'s in Rules, in the Library?';

  @override
  String get faqA32 => 'The basics of the game from the SRD 5.2.1: the six abilities (with their abbreviation, e.g. STR · Strength), the 18 skills with their ability, the 13 damage types and the 5 coins with their value. Each damage type has its own colour and symbol, so you can tell them apart even without telling colours apart. They appear once the owner has approved them in the review.';

  @override
  String get faqQ33 => 'How does Atlas do the rules maths?';

  @override
  String get faqA33 => 'Every game rule has its own code (e.g. REG002 = ability modifier), its own file in the program and an automatic test that checks the SRD 5.2.1 example. In the Library, Rules section, every rule shows its formula, an example and the SRD page. Atlas warns but doesn\'t decide: the GM always has the final say.';

  @override
  String get faqQ34 => 'Why are some Library entries not visible yet?';

  @override
  String get faqA34 => 'Every new entry (rules, items…) starts as a draft: the owner checks it in the Review and approves it. Only after approval does it appear for everyone, with the next site update. Approvals already published are never lost, not even when changing device.';

  @override
  String get faqQ35 => 'What do the frame colours of items mean?';

  @override
  String get faqA35 => 'Mundane items use the colour of their category (containers, light and fire, consumables, foci, gear, clothes and camp); magic items use the colour of their rarity, from common to artifact. The category or rarity name is always written on the card, so you never need the colour to tell them apart. Price and weight come from the rules: weight follows the unit chosen in Settings > Language.';

  @override
  String get faqQ36 => 'What stays on the device when I sign out?';

  @override
  String get faqA36 => 'Nothing: when you sign out or delete your account, the app erases everything it had saved on that device (preferences, favourites, recently opened, achievements, roll history, cached images) and starts fresh. Whoever signs in next with another account sees nothing of yours. The choices saved on your account come back the next time you sign in.';

  @override
  String get faqQ37 => 'Why does Lucien sometimes become see-through during the guide?';

  @override
  String get faqA37 => 'During the guide Lucien always stays at the bottom left and the bubble goes where it does not cover what is highlighted. If in a step Lucien would cover a highlighted part (for example an item of the bottom bar on a phone), he becomes see-through for that step, so you can see what he is talking about. Long News arrive in parts with \"Next\" and the bubble never leaves the screen.';

  @override
  String get motionAskText => 'Your device asks for less motion. Shall I reduce animations here too? You can change your mind any time in Tower > Appearance > Reduce motion.';

  @override
  String get motionAskYes => 'Yes, reduce them';

  @override
  String get motionAskNo => 'No, keep them';

  @override
  String get faqQ38 => 'Why did Lucien ask me about animations?';

  @override
  String get faqA38 => 'Your device or browser asks for reduced motion (sometimes it is on without you knowing, for example with power saving). Lucien asks only once: \"Yes\" turns on Reduce motion in the app, \"No\" leaves everything as it is. From then on only the switch in Tower > Appearance decides.';

  @override
  String get faqQ39 => 'Why do Stealth and Survival say \"unofficial translation\"?';

  @override
  String get faqA39 => 'The Italian System Reference Document 5.2.1 does not contain the example uses of these two skills: they are missing from its table. So that they are not left in English, we translated them ourselves from the English SRD, and we say so on the card and in the Credits. All other entries use the official text.';

  @override
  String get faqQ40 => 'How do I search for an entry inside a Library section?';

  @override
  String get faqA40 => 'In each section (Spells, Items, Rules…) tap the magnifying glass at the top: the field takes the place of the title. Type the Italian or English name, even without capitals or accents: the list updates as you type, together with the chosen filters and sorting, even offline. The x closes the search. The small number on the Filters icon tells you how many filters are active; below the header you see them and can remove them with \"Clear filters\". On phones, if there is not enough room, Sort and cards/list are in the three-dot menu.';

  @override
  String get mascotName => 'Lucien';

  @override
  String get mascotLabel => 'Lucien, Atlas\'s mascot';

  @override
  String get guideStep1 => 'Welcome to Atlas. I\'m Lucien Vael, warlock by trade and, from today, your guide.';

  @override
  String get guideStep2 => 'This is the map of Atlas. The Tavern takes you to your characters, the Table to your campaigns. You\'ll find the same places in the bar. No rush, they won\'t run away.';

  @override
  String get guideStep3 => 'In the Library you\'ll find the 2024 rules. In the Tower you choose the look, the language and how to roll dice. At the top, \"Continue\" reopens the last page.';

  @override
  String get guideStep4 => 'I\'ll come back when needed. To see this guide again: Settings > Information.';

  @override
  String get pageGuideSkip => 'Skip';

  @override
  String get pageGuideNever => 'Don\'t show again';

  @override
  String get pageGuideReplay => 'See this page\'s guide again';

  @override
  String get pageGuideDone => 'Got it';

  @override
  String get libraryGuide1 => 'From here you search the whole Library: Italian, English or SRD name, even with a typo or two.';

  @override
  String get libraryGuide2 => 'Each tile is a section, with its number of entries. Where it says \"Coming soon\" the shelves are still empty.';

  @override
  String guideStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get guideSkip => 'Skip the guide';

  @override
  String get guideNext => 'Next';

  @override
  String get guideStart => 'Let\'s start';

  @override
  String get tipGotIt => 'Got it';

  @override
  String get tipSettings => 'Here you set everything up: look, language, dice and account. Search for an item with the field at the top.';

  @override
  String get tipDice => 'Try a roll below: you can roll your real dice and type the result, or let the app roll.';

  @override
  String get lucienTips => 'Lucien\'s tips';

  @override
  String get lucienTipsSubtitle => 'Small help bubbles, each shown only once';

  @override
  String get lucienTipsReset => 'Restore tips';

  @override
  String get lucienTipsResetSubtitle => 'Brings back all the tips you already closed';

  @override
  String get lucienTipsResetDone => 'Done: Lucien\'s tips will come back, once each.';

  @override
  String get infoLucienGuide => 'Lucien\'s guide';

  @override
  String get infoLucienGuideSubtitle => 'See the short first-launch guide again';

  @override
  String get devMascot => 'Lucien test';

  @override
  String get devMascotSubtitle => 'The 15 expressions, the speech bubble and the effects';

  @override
  String get devMascotLive => 'Eyelids and mouth (experimental)';

  @override
  String get devMascotLiveSubtitle => 'Drawn over the image; only on some expressions';

  @override
  String get devMascotTalk => 'Talk';

  @override
  String get devMascotTalkSubtitle => 'Moves the experimental mouth';

  @override
  String whatsNewTitle(String version) {
    return 'What\'s new in $version';
  }

  @override
  String get whatsNewClose => 'Onward!';

  @override
  String get newsIntro => 'I\'ve just leafed through the workshop ledger. Here\'s what changed:';

  @override
  String get newsSkip => 'Skip';

  @override
  String get privacyPolicyBody => 'AtlasLantern privacy notice (updated 30 December 2026)\n\nWho we are\nAtlasLantern is a free app for tabletop groups, run by Tommaso Dal Santo (AtlasLantern), the data controller. Contact: atlaslanternproject@gmail.com.\n\nWhat we collect\n• Your email address and how you sign in (email and password, Google or Discord). If you use Discord we only keep the link between your Discord ID and your account.\n• Your username and the date your profile was created.\n• The portrait you choose to upload, if any (resized by the app, at most 1 MB).\n• If you create a character, also the text you write (name, appearance, personality and story). You can export it, and it is deleted with the character or with your account.\n• Your characters\' portraits, if you upload them: one image per character, visible only to you. They are deleted when you remove the portrait, delete the character or delete your account.\n• Your app preferences (language, appearance, accessibility, gameplay, alerts, dice mode), so you find them on every device.\nOn your device only: navigation, vibration, sounds, roll history, \"Stay signed in\" and the last version whose news you have seen.\n\nWhat we never do\nNo advertising, no profiling, no selling of data, no artificial intelligence.\n\nWhere the data lives\nOn Google Firebase services (Authentication, Firestore, Storage, Hosting and server functions in europe-west1, Belgium). On the website we use Google reCAPTCHA Enterprise (Firebase App Check) to block automated requests: Google receives technical data about the browser and device, with no \"I\'m not a robot\" test. Google may keep technical logs (for example the IP address) to run the service. Data location: European Union — profile and username in Firestore region eur3 (Europe), portraits in Cloud Storage region europe-west1 (Belgium).\n\nWhy we use it\nTo let you sign in, to protect the service from abuse and to show your username to other players. Legal basis: providing the service you ask for.\n\nWho can see it\nOther players can see your username. Only you can see your email and profile (and the owner, when you ask for help).\n\nHow long we keep it\nAs long as you have an account. You can delete it from Settings > Account: your profile, username, preferences, portrait, characters with their portraits and Discord link are deleted.\n\nYour rights\nYou can ask to access, correct, delete or receive a copy of your data, and object to its use, by writing to the contact address. You can also complain to your data protection authority.\n\nEmails to support\nIf you write to us, we receive your email address and what you write; the app only adds the version, language and platform.';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonLoading => 'Loading';

  @override
  String get appearanceHomeList => 'Map as a list';

  @override
  String get appearanceHomeListSubtitle => 'The Map places as cards, without the drawing';

  @override
  String get commonExit => 'Leave';

  @override
  String get commonTooManyAttempts => 'Too many attempts in a short time: wait a few minutes and try again.';

  @override
  String commonErrorCode(String code) {
    return 'Code: $code';
  }

  @override
  String get navHome => 'Map';

  @override
  String get navCharacters => 'Tavern';

  @override
  String get navCampaigns => 'Table';

  @override
  String get navCompendium => 'Library';

  @override
  String get navSettings => 'Tower';

  @override
  String get navHomePage => 'main page';

  @override
  String get navCharactersPage => 'Characters';

  @override
  String get navCampaignsPage => 'Campaigns';

  @override
  String get navCompendiumPage => '2024 rules compendium';

  @override
  String get navSettingsPage => 'Settings';

  @override
  String navSpoken(String place, String page) {
    return '$place, $page';
  }

  @override
  String navPageTitle(String place, String page) {
    return '$place · $page';
  }

  @override
  String get appMotto => 'Light the lantern: adventure awaits.';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authUsername => 'Username';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authForgotPassword => 'Forgot your password?';

  @override
  String get authStaySignedIn => 'Stay signed in';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSigningIn => 'Signing in...';

  @override
  String get authNoAccount => 'No account yet? Join the party';

  @override
  String get authHaveAccount => 'Already have an account? Sign in';

  @override
  String get authCreateAccount => 'Create your account';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authOr => 'or';

  @override
  String get authWithGoogle => 'Sign in with Google';

  @override
  String get authWithDiscord => 'Sign in with Discord';

  @override
  String get authErrorNotFound => 'Wrong email or password: check them and try again. If you forgot the password, use “Forgot your password?”.';

  @override
  String get authErrorWrongPassword => 'Wrong password: check it and try again, or use “Forgot your password?”.';

  @override
  String get authErrorInvalidEmail => 'Invalid email: write it in full, for example name@example.com.';

  @override
  String get authErrorDenied => 'Sign-in failed, maybe because of the connection: check your internet and try again.';

  @override
  String get authErrorFillAll => 'Some fields are empty: fill in username, email and both passwords.';

  @override
  String get authErrorFieldEmpty => 'Fill in this field.';

  @override
  String get authErrorPasswordsMismatch => 'The two passwords are different: type the same one twice.';

  @override
  String get authErrorEmailInUse => 'This email already has an account: sign in, or use “Forgot your password?” if you do not remember it.';

  @override
  String get authErrorWeakPassword => 'Password too weak: make it longer and add numbers or symbols.';

  @override
  String get authErrorRavenLost => 'Invalid email: write it in full, for example name@example.com.';

  @override
  String get authErrorRegisterFailed => 'Sign-up failed, maybe because of the connection: check your internet and try again.';

  @override
  String get authResetTitle => 'Recover password';

  @override
  String get authResetHint => 'Enter your email';

  @override
  String get authResetSent => '📜 If the email is registered, we have sent you a scroll to recover your password. Check the spam folder too.';

  @override
  String get authResetFailed => 'Could not send it. Try again.';

  @override
  String get createUsernameHeading => 'Choose your adventurer name';

  @override
  String get createUsernameSaveError => 'Username not saved, maybe because of the connection: check your internet and try again.';

  @override
  String usernameTooShort(int min) {
    return 'The username needs at least $min characters.';
  }

  @override
  String usernameTooLong(int max) {
    return 'The username can have at most $max characters.';
  }

  @override
  String get usernameInvalidChars => 'Use only letters without accents, numbers and underscore (_).';

  @override
  String get usernameTaken => 'This username is already taken. Choose another one.';

  @override
  String get usernameAlreadyHas => 'You already have a username.';

  @override
  String get usernameNotSignedIn => 'Sign-in not found. Leave and come back in.';

  @override
  String get googleAuthInProgress => 'Signing in with Google...';

  @override
  String get googleAuthBlocked => 'The browser blocked the Google window. Press Try again.';

  @override
  String get googleAuthFailed => 'Google sign-in failed: try again; if it happens again, report the code below.';

  @override
  String get loadingProfileError => 'Could not load your profile. Check the connection.';

  @override
  String get verifyTitle => 'Verify your email address';

  @override
  String verifySentTo(String email) {
    return 'We sent an email to $email.';
  }

  @override
  String get verifyWrongAddress => 'Wrong address? Change it';

  @override
  String get verifyChangeTitle => 'Change email address';

  @override
  String get verifySignInAgain => 'Your address has changed: sign in again with the new email.';

  @override
  String get verifyBody => 'Open it and confirm your account before entering the Tavern. If you can\'t find it, check your spam folder too.';

  @override
  String get verifyDone => 'I have verified it';

  @override
  String get verifyResend => 'Send the email again';

  @override
  String get verifyNotYet => 'Your email is not verified yet: open the link we sent you (check the spam folder too), then press “I have verified it”.';

  @override
  String get verifyResent => 'Email sent again: check your inbox, and the spam folder too.';

  @override
  String get verifyTooMany => 'Too many attempts in a short time: wait a few minutes and try again.';

  @override
  String get verifyFailed => 'That did not work, maybe because of the connection: check your internet and try again.';

  @override
  String get logoutButton => 'Logout';

  @override
  String get logoutTitle => 'Leave AtlasLantern?';

  @override
  String get logoutBody => 'The session will be closed on this device.';

  @override
  String get logoutStay => 'Stay';

  @override
  String get diceChooseTitle => 'Choose your die';

  @override
  String diceChooseButton(String dice) {
    return 'Choose die ($dice)';
  }

  @override
  String get diceModelAlt => '3D die';

  @override
  String get diceModeTitle => 'Dice rolling mode';

  @override
  String get diceModeManual => 'Manual';

  @override
  String get diceModeManualDescription => 'Enter the natural result of your physical die.';

  @override
  String get diceModeAutomatic => 'Automatic';

  @override
  String get diceModeAutomaticDescription => 'AtlasLantern rolls the die for you and shows the natural result.';

  @override
  String diceTestEnterRoll(String dice) {
    return 'Enter $dice roll';
  }

  @override
  String diceTestRange(int max) {
    return '1 - $max';
  }

  @override
  String diceTestOutOfRange(String dice, int max) {
    return 'The $dice goes from 1 to $max';
  }

  @override
  String diceTestRoll(String dice) {
    return 'Roll $dice';
  }

  @override
  String get languageIntro => 'Choose the language of AtlasLantern: it applies to the whole app and to the emails we send you.';

  @override
  String get languageSearchHint => 'Search a language';

  @override
  String get languageNoResults => 'No language found.';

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

  @override
  String get accountDeleteOffline => 'You need a connection to delete the account: nothing was deleted. Try again when you are online.';

  @override
  String get logoutUnsyncedTitle => 'Changes not saved online yet';

  @override
  String get logoutUnsyncedBody => 'This device has changes that have not reached the server yet, or that the server refused. If you sign out now they are lost. Reconnect and try again, or sign out anyway.';

  @override
  String get logoutUnsyncedRetry => 'Reconnect and try again';

  @override
  String get logoutUnsyncedExit => 'Sign out anyway';

  @override
  String get characterSaveIssueTitle => 'Change not saved';

  @override
  String characterSaveIssueBody(String name, String reason) {
    return 'The change to $name was not saved online: $reason It is still on this device: you can try again or let it go.';
  }

  @override
  String get characterSaveReasonInvalid => 'the data goes beyond the app\'s limits (for example more than 300 items).';

  @override
  String get characterSaveReasonDenied => 'the server refused it (your sign-in may have expired: sign out and back in).';

  @override
  String get characterSaveReasonOther => 'the server or the network returned an error.';

  @override
  String get characterUndoPartial => 'Partly undone: some data had already been changed on another device and stays as that device left it.';

  @override
  String get characterSaveDiscard => 'Let it go';

  @override
  String get characterNewShort => 'New';

  @override
  String get characterNew => 'New character';

  @override
  String characterCount(int count, int max) {
    return '$count of $max characters';
  }

  @override
  String characterLimitReached(int max) {
    return 'You already have $max characters, the maximum. Delete one to create a new one.';
  }

  @override
  String get characterEmptyTitle => 'The Tavern is still empty';

  @override
  String get characterEmptyBody => 'The fire is lit: only your first hero is missing.';

  @override
  String characterSummary(int strength, String size) {
    return 'Strength $strength · $size';
  }

  @override
  String characterSize(String size) {
    String _temp0 = intl.Intl.selectLogic(
      size,
      {
        'tiny': 'Tiny',
        'small': 'Small',
        'medium': 'Medium',
        'large': 'Large',
        'huge': 'Huge',
        'gargantuan': 'Gargantuan',
        'other': 'Medium',
      },
    );
    return '$_temp0';
  }

  @override
  String get characterFormEditTitle => 'Edit character';

  @override
  String get characterFormName => 'Character name';

  @override
  String get characterFormNameEmpty => 'Write a name.';

  @override
  String get characterFormStrength => 'Strength';

  @override
  String get characterFormStrengthHelp => 'From 1 to 30: used to work out how much you can carry.';

  @override
  String get characterFormStrengthDown => 'Lower Strength';

  @override
  String get characterFormStrengthUp => 'Raise Strength';

  @override
  String get characterFormSize => 'Size';

  @override
  String get characterFormCreate => 'Create';

  @override
  String get characterFormSave => 'Save';

  @override
  String get characterEdit => 'Edit';

  @override
  String get characterDelete => 'Delete';

  @override
  String characterDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get characterDeleteBody => 'The character and their whole inventory will disappear from all your devices. This can\'t be undone.';

  @override
  String get characterNotFound => 'This character is gone: maybe it was deleted on another device.';

  @override
  String get characterNewerVersion => 'This character was saved by a newer version of AtlasLantern: you can look at it, but update the app to change it.';

  @override
  String get characterLoadError => 'I can\'t read your characters. Check your connection and reopen the page.';

  @override
  String get characterMoreActions => 'More actions';

  @override
  String characterUnsavedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes not saved online: tap to decide',
      one: '1 change not saved online: tap to decide',
    );
    return '$_temp0';
  }

  @override
  String get characterSectionBase => 'Character details';

  @override
  String get charactersGuide1 => 'This is the Tavern, where your characters live. Tap \"New character\": a name, Strength and size are enough to start.';

  @override
  String get charactersGuide2 => 'Tap a character to open their sheet, with purse and inventory. You can have up to 20, even without a connection.';

  @override
  String commonNumberRange(int min, int max) {
    return 'Write a whole number from $min to $max.';
  }

  @override
  String get characterSheetGuide1 => 'This is the character sheet. The tabs split sheet, magic, bag, features and story. At the top, the arrow levels your character up; the gear opens the menu: \"Edit character\" (the portrait is there too), this guide and \"Delete\", which always asks first.';

  @override
  String get faqQ41 => 'How do I create a character?';

  @override
  String get faqA41 => 'Open the Tavern (Characters) and tap \"New character\": write the name, choose Strength (1 to 30, with − and + or by tapping the number) and size, then \"Create\". Their sheet opens. You can have up to 20 characters; from the sheet you change them with \"Edit\" or delete them with the bin. It also works offline: changes are saved online as soon as the network is back. If the server refuses one, \"Change not saved\" appears: you can retry or let it go.';

  @override
  String get characterPurse => 'Purse';

  @override
  String characterCoinName(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'MON001': 'Copper',
        'MON002': 'Silver',
        'MON003': 'Electrum',
        'MON004': 'Gold',
        'MON005': 'Platinum',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String characterCoinLess(String coin) {
    return 'Remove one coin: $coin';
  }

  @override
  String characterCoinMore(String coin) {
    return 'Add one coin: $coin';
  }

  @override
  String characterCoinHowMany(String coin) {
    return 'How many coins: $coin?';
  }

  @override
  String characterCoinCount(String coin, int count) {
    return '$coin: $count';
  }

  @override
  String characterPurseTotal(String value) {
    return 'Total: $value gp';
  }

  @override
  String get characterExchange => 'Change to GP';

  @override
  String get characterExchangeTitle => 'Change everything to gold?';

  @override
  String characterExchangeBody(String value) {
    return 'All coins become gold pieces; whatever is left stays in silver and copper. The total value doesn\'t change: $value gp.';
  }

  @override
  String get characterExchangeDone => 'Already all in gold';

  @override
  String get characterCoinWeight => 'Count the weight of coins';

  @override
  String characterCoinWeightHelp(String weight, int coins, String total) {
    return '50 coins weigh $weight: now $coins coins = $total. Off at the start: the DM decides.';
  }

  @override
  String get characterLoad => 'Load';

  @override
  String characterLoadValue(String load, String capacity) {
    return '$load of $capacity';
  }

  @override
  String characterLoadHelp(String capacity, int strength, String size, String drag) {
    return 'You can carry up to $capacity (Strength $strength, size $size). Drag, lift or push: up to $drag.';
  }

  @override
  String characterLoadOver(String drag, String speed) {
    return 'Over your load: you can only drag, lift or push up to $drag, with Speed at most $speed. It\'s only a warning: the DM decides.';
  }

  @override
  String get characterLoadNoCoins => 'Coins don\'t count (switch off).';

  @override
  String get characterSheetGuide2 => 'In the Bag tap Coins to add, remove or change them to gold, and Weight to see your load. If you carry too much you get a warning, but it never blocks anything: the DM decides.';

  @override
  String get faqQ42 => 'How do the Purse and the Load work?';

  @override
  String get faqA42 => 'In the character sheet, the Purse holds the manual\'s 5 coins: tap − and + or the number to type the amount. The total is always in gold pieces. \"Change to GP\" turns everything into gold and leaves the rest in silver and copper, without changing the value. The Load compares what you carry with the maximum (Strength × 15 lb for Small and Medium sizes): over the limit you see a warning, but the app never blocks anything, the DM decides. Coin weight (50 coins = 1 lb) counts only if you turn on the switch in the Purse.';

  @override
  String get inventoryTitle => 'Inventory';

  @override
  String get inventoryEmpty => 'The inventory is empty. Add items from the Library: open an item and tap \"Add to inventory\".';

  @override
  String get inventoryAddFromLibrary => 'Add from the Library';

  @override
  String inventoryRowQuantity(int count) {
    return '× $count';
  }

  @override
  String inventoryRowWeight(String weight) {
    return '$weight';
  }

  @override
  String inventoryContents(String contents, String capacity) {
    return 'Contents: $contents of $capacity';
  }

  @override
  String get inventoryContainerFull => 'Too full: the contents go over the capacity. It\'s only a warning: the DM decides.';

  @override
  String inventoryMissing(String code) {
    return 'Item no longer in the Library ($code)';
  }

  @override
  String get inventoryMissingHelp => 'This item is no longer in the Library (or it\'s in the private pack, not available): it stays in the inventory but without weight.';

  @override
  String get inventoryOnPerson => 'On you';

  @override
  String inventoryInside(String name) {
    return 'Inside: $name';
  }

  @override
  String get inventoryAddTitle => 'Add to inventory';

  @override
  String get inventoryAddCharacter => 'Character';

  @override
  String get inventoryAddWhere => 'Where';

  @override
  String get inventoryAddQuantity => 'Quantity';

  @override
  String get inventoryAddConfirm => 'Add';

  @override
  String inventoryAdded(int count, String item, String name) {
    return 'Added: $count × $item to $name\'s inventory.';
  }

  @override
  String get inventoryNoCharacters => 'To add items you need a character: create one in the Tavern (Characters).';

  @override
  String inventoryFull(String name) {
    return '$name\'s inventory is full (300 rows at most) or the quantity goes over 9999.';
  }

  @override
  String get inventoryLess => 'Remove one';

  @override
  String get inventoryMore => 'Add one';

  @override
  String get inventoryHowMany => 'How many?';

  @override
  String get inventoryMove => 'Move';

  @override
  String get inventoryMoveTitle => 'Where do you move it?';

  @override
  String get inventoryRemove => 'Remove from inventory';

  @override
  String inventoryRemoveTitle(String item) {
    return 'Remove $item?';
  }

  @override
  String get inventoryRemoveBody => 'The row disappears from the inventory. If it\'s a container, what\'s inside stays and goes where the container was.';

  @override
  String get inventoryOpenLibrary => 'Open in the Library';

  @override
  String get inventoryReadOnly => 'View only';

  @override
  String get characterSheetGuide3 => 'Also in the Bag, tap an item to use it (a charge, a potion, a torch), change its quantity, move it or remove it; if you make a mistake there\'s \"Undo\". \"Add an item\" takes it from the Library or lets you write it yourself as a \"Personal item\". Rests, for now, recharge only items.';

  @override
  String get faqQ43 => 'How do I add and arrange a character\'s items?';

  @override
  String get faqA43 => 'Open an item in the Library and tap \"Add to inventory\": choose the character, where to put it (on you or inside a backpack, a pouch…) and how many. It starts with one pack from the manual, for example 20 arrows. If the same item is already in the same place, the quantity adds up. In the sheet, tap an item to change the quantity, move it (never inside itself) or remove it: if you remove a container, what\'s inside stays. If a container is too full you see a warning, but nothing is blocked: the DM decides.';

  @override
  String get personalItemLabel => 'Personal item';

  @override
  String get personalItemAdd => 'Add personal item';

  @override
  String get personalItemEdit => 'Edit personal item';

  @override
  String get personalItemHelp => 'An item that isn\'t in the Library (a keepsake, a letter…). It stays only in this character\'s inventory.';

  @override
  String get personalItemName => 'Item name';

  @override
  String personalItemWeight(String unit) {
    return 'Weight of one piece ($unit)';
  }

  @override
  String personalItemWeightWrong(String max) {
    return 'Write a weight from 0 to $max, for example 0.5.';
  }

  @override
  String get faqQ44 => 'What is a \"Personal item\"?';

  @override
  String get faqA44 => 'It\'s an item you write yourself because it isn\'t in the Library: a letter, a keepsake, a trophy. In the sheet tap \"Add personal item\", write the name, the weight of one piece (in kg or lb as in Settings, even 0.5) and the quantity. It counts towards your load and can go inside a container, but it isn\'t a container and has no uses. It stays only in that character\'s inventory: it never appears in the Library.';

  @override
  String itemChargesLeft(int left, int max) {
    return 'Uses left: $left of $max';
  }

  @override
  String get itemChargesNone => 'No uses left.';

  @override
  String itemUsedTitle(String item) {
    return 'You used: $item';
  }

  @override
  String itemUsedCharge(int left, int max) {
    return 'One charge less: $left of $max left.';
  }

  @override
  String itemUsedConsume(int left) {
    return 'One piece less: $left left.';
  }

  @override
  String get itemUsedLast => 'It was the last one: the row was removed from the inventory.';

  @override
  String itemHealing(String dice) {
    return 'You regain $dice hit points: roll the dice and add them up. For now you track hit points yourself: they\'ll come with the full sheet.';
  }

  @override
  String get itemUndo => 'Undo';

  @override
  String get itemUndone => 'Undone.';

  @override
  String get itemLightOff => 'Put out';

  @override
  String get itemLightSaved => 'Time is counted by hand (the DM decides) and stays saved in the character.';

  @override
  String get itemLightBurntOut => 'Throw away the burnt one';

  @override
  String get restTitle => 'Rests';

  @override
  String get restShort => 'Short rest';

  @override
  String get restLong => 'Long rest';

  @override
  String get restDawn => 'It\'s dawn';

  @override
  String get restOnlyItems => 'For now these buttons recharge ONLY items with uses. Hit points, Hit Dice and abilities will come with the full sheet: track them yourself, as always the DM decides.';

  @override
  String restDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items recharged.',
      one: '1 item recharged.',
      zero: 'No items to recharge.',
    );
    return '$_temp0';
  }

  @override
  String get faqQ45 => 'How do I use an item and what do the Rest buttons do?';

  @override
  String get faqA45 => 'In the sheet tap the item: if it has uses you see how many are left and \"Use a charge\"; if it\'s a consumable \"Use\" removes one piece (the last one disappears). The Potion of Healing reminds you that you regain 2d4+2 hit points: you roll the dice. Lights can be lit, \"10 minutes pass\" counts time by hand and stays saved. After a use there\'s always \"Undo\", which undoes only that action. \"Short rest\", \"Long rest\" and \"It\'s dawn\" for now recharge ONLY the items that recharge that way: hit points and Hit Dice will come with the full sheet.';

  @override
  String get faqQ46 => 'With very large text some sheet commands wrap to a new line: is that normal?';

  @override
  String get faqA46 => 'Yes. When the screen is narrow and the text is very large (for example 200%), commands such as \"Edit\" and the coin − and + buttons move below the name, so nothing goes off screen and everything stays easy to tap.';

  @override
  String get deletionInterruptedTitle => 'Deletion to finish';

  @override
  String get deletionInterruptedBody => 'Deleting your account stopped halfway (for example with no connection or with the app closed): profile, username and characters are already deleted, but the account still exists. To finish, confirm below.';

  @override
  String get deletionInterruptedKeep => 'Keep the account: choose a new username';

  @override
  String get faqQ47 => 'Deleting my account was interrupted: what happens?';

  @override
  String get faqA47 => 'Nothing serious: the account is deleted last, so you can still sign in. If it stopped after the profile, signing back in on this device shows \"Deletion to finish\": confirm to finish, or keep the account with a new username. On another device the app asks for a username: you can repeat the deletion from Settings > Account.';

  @override
  String get guestBrowseLibrary => 'Browse the Library without signing in';

  @override
  String get guestBarBody => 'You\'re a guest: you only see SRD 5.2.1 content (CC-BY-4.0). For characters, dice and favorites:';

  @override
  String get guestSignIn => 'Sign in';

  @override
  String get guestRegister => 'Sign up';

  @override
  String get guestEntrySource => 'Source: System Reference Document 5.2.1 by Wizards of the Coast LLC, CC-BY-4.0 license.';

  @override
  String get signInNeededTitle => 'Sign-in needed';

  @override
  String signInNeededBody(String reason) {
    return 'To $reason, sign in with your account or sign up: it\'s free. Meanwhile you can keep browsing the Library.';
  }

  @override
  String get signInNeededLater => 'Not now';

  @override
  String get signInReasonFavorite => 'save favorites';

  @override
  String get signInReasonInventory => 'add items to your characters\' inventory';

  @override
  String get signInReasonCharacter => 'add entries to your characters';

  @override
  String get guestJoin => 'Sign in or sign up';

  @override
  String get signInReasonGuest => 'use characters, dice and favorites';

  @override
  String get faqQ48 => 'Can I use AtlasLantern without an account?';

  @override
  String get faqA48 => 'Yes, to browse the Library: on the sign-in page tap \"Browse the Library without signing in\". As a guest you only see approved SRD 5.2.1 content, with its source credited, and nothing is saved (no favorites, no recently opened). For characters, dice, favorites and anything that is saved, tap \"Sign in\" or \"Sign up\": it\'s free.';

  @override
  String get faqQ49 => 'Does the site work without a connection?';

  @override
  String get faqA49 => 'Yes, after opening it at least once online: the browser keeps a copy of the site (about 30 MB) with the SRD Library, icons and fonts. If you were signed in you\'ll also find your characters; changes are sent when the connection comes back. Online, the latest version always opens. 3D dice work offline only if you already used them online. On iPhone the browser may delete the copy after a few weeks without visits.';

  @override
  String get faqQ50 => 'Can I roll dice without a connection?';

  @override
  String get faqA50 => 'Yes. Rolling and the result always work. Without a connection the 3D die may not appear (it shows only if you have already used it online since the last update): in that case you only see the result.';

  @override
  String get faqQ51 => 'Why does the high-readability font appear a moment later?';

  @override
  String get faqA51 => 'To open the site faster, the font is downloaded only when you turn it on (Settings > Accessibility). The first time you see the normal font for a moment; then it stays on the device and works without a connection too.';

  @override
  String compToolKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'artisan': 'Artisan’s tool',
        'other': 'Other tool',
      },
    );
    return '$_temp0';
  }

  @override
  String get compToolKindLabel => 'Tool type';

  @override
  String get compToolUtilizeDc => 'Utilize DC';

  @override
  String get compToolCrafts => 'Craft';

  @override
  String get compToolVariantOf => 'Variant of';

  @override
  String compToolGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(
      group,
      {
        'gaming_set': 'Gaming Set',
        'musical_instrument': 'Musical Instrument',
        'other': '$group',
      },
    );
    return '$_temp0';
  }

  @override
  String compWeaponGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(
      group,
      {
        'simple_melee': 'Simple Melee Weapon',
        'simple_ranged': 'Simple Ranged Weapon',
        'martial_melee': 'Martial Melee Weapon',
        'martial_ranged': 'Martial Ranged Weapon',
        'other': '$group',
      },
    );
    return '$_temp0';
  }

  @override
  String get compWeaponGroupLabel => 'Weapon type';

  @override
  String get compWeaponDamage => 'Damage';

  @override
  String compWeaponDamageValue(String dice, String type) {
    return '$dice ($type)';
  }

  @override
  String get compWeaponVersatile => 'Two-handed damage';

  @override
  String get compWeaponProperties => 'Properties';

  @override
  String get compWeaponRange => 'Range';

  @override
  String compWeaponRangeValue(String normal, String long) {
    return '$normal (long $long)';
  }

  @override
  String get compWeaponAmmo => 'Ammunition';

  @override
  String get compWeaponMastery => 'Mastery';

  @override
  String get compWeaponUsedBy => 'Weapons';

  @override
  String compArmorGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(
      group,
      {
        'light': 'Light Armor',
        'medium': 'Medium Armor',
        'heavy': 'Heavy Armor',
        'shield': 'Shield',
        'other': '$group',
      },
    );
    return '$_temp0';
  }

  @override
  String get compArmorGroupLabel => 'Armor type';

  @override
  String get compArmorClass => 'Armor Class (AC)';

  @override
  String compArmorAcDex(int base) {
    return '$base + Dex modifier';
  }

  @override
  String compArmorAcDexMax(int base, int max) {
    return '$base + Dex modifier (max $max)';
  }

  @override
  String get compArmorStrength => 'Strength';

  @override
  String get compArmorStealth => 'Stealth';

  @override
  String get compArmorDisadvantage => 'Disadvantage';

  @override
  String get compArmorDon => 'Don';

  @override
  String get compArmorDoff => 'Doff';

  @override
  String get compArmorUtilizeAction => 'Utilize action';

  @override
  String get faqQ52 => 'Where do I find weapons, armor and tools?';

  @override
  String get faqA52 => 'In the Library, under Items, with the Category filter (Tool, Weapon, Armor); weapon properties and masteries are under Rules. They are approved SRD 5.2.1 content: visible even without signing in and offline.';

  @override
  String get faqQ53 => 'How does the sheet work out Armor Class and rolls?';

  @override
  String get faqA53 => 'Tap a number on the sheet: \"Why this number?\" shows the sum step by step. Armor Class counts the armor and shield you carry on you; magic items and spells are not counted. Weapon attack rolls are not there yet: add them up yourself. The DM always has the last word.';

  @override
  String get faqQ54 => 'Why is the blowgun\'s range 7.5 m and not 7 m?';

  @override
  String get faqA54 => 'The app converts the English book\'s feet into metres (25 feet = 7.5 m), like every distance. The Italian SRD table says 7 m: the official text stays, the calculation follows the original. You can switch to feet in Settings > Gameplay.';

  @override
  String get compPackContents => 'Contents';

  @override
  String compPackItem(int count, String name) {
    return '$count × $name';
  }

  @override
  String get compLanguageRarityLabel => 'Type';

  @override
  String compLanguageRarity(String rarity) {
    String _temp0 = intl.Intl.selectLogic(
      rarity,
      {
        'standard': 'Standard language',
        'rare': 'Rare language',
        'other': '$rarity',
      },
    );
    return '$_temp0';
  }

  @override
  String get compLanguageRoll => '1d12 roll';

  @override
  String inventoryPackNote(String container) {
    return 'You get $container with all the pack\'s contents inside.';
  }

  @override
  String get faqQ55 => 'What happens when I add an equipment pack to the inventory?';

  @override
  String get faqA55 => 'You get its container (the backpack, or the chest for the diplomat\'s pack) with all the items inside, each with its quantity. The pack is not a separate item, so the weight is not counted twice. If not everything fits in the backpack (30 pounds), the heaviest items stay on the character, and the app tells you: the total weight does not change and you can move them as usual.';

  @override
  String inventoryPackOutside(String container, String items) {
    return 'Not everything fit in $container: $items carried on the person.';
  }

  @override
  String get faqQ56 => 'Why are some items on my character instead of in the backpack after adding a pack?';

  @override
  String get faqA56 => 'A backpack holds at most 30 pounds. If the pack\'s contents weigh more, the app leaves out the heaviest items (usually the rations) until the rest fits, and tells you. The total weight is the same and you can move them wherever you like, like any item.';

  @override
  String compFeatCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(
      category,
      {
        'origin': 'Origin Feat',
        'general': 'General Feat',
        'fightingStyle': 'Fighting Style Feat',
        'epicBoon': 'Epic Boon Feat',
        'other': '$category',
      },
    );
    return '$_temp0';
  }

  @override
  String get compFeatPrerequisite => 'Prerequisite';

  @override
  String get compFeatNoPrerequisite => 'None';

  @override
  String compFeatLevel(int level) {
    return 'Level $level+';
  }

  @override
  String compFeatAbilityMin(String abilities, int min) {
    return '$abilities $min+';
  }

  @override
  String compFeatFeature(String feature) {
    String _temp0 = intl.Intl.selectLogic(
      feature,
      {
        'fightingStyle': 'Fighting Style Feature',
        'spellcasting': 'Spellcasting Feature',
        'other': '$feature',
      },
    );
    return '$_temp0';
  }

  @override
  String get compFeatRepeatable => 'Repeatable';

  @override
  String get compFeatIncreaseLabel => 'Ability Score Increase';

  @override
  String get compFeatIncreaseAny => 'one of your choice';

  @override
  String compFeatIncreaseOne(String abilities, int amount, int max) {
    return '$abilities: +$amount, up to $max';
  }

  @override
  String compFeatIncreaseSplit(int max) {
    return '+2 to one or +1 to two, up to $max';
  }

  @override
  String get compBgAbilities => 'Ability Scores';

  @override
  String get compBgFeat => 'Feat';

  @override
  String get compBgSkills => 'Skill Proficiencies';

  @override
  String get compBgTool => 'Tool Proficiency';

  @override
  String compBgEquipment(String option) {
    return 'Equipment $option';
  }

  @override
  String compBgChoice(String items) {
    return 'one of $items';
  }

  @override
  String get compBgSameTool => 'same as above';

  @override
  String compBgFeatList(String feat, String list) {
    return '$feat ($list)';
  }

  @override
  String get faqQ57 => 'How do I choose feats and a background for my character?';

  @override
  String get faqA57 => 'You choose the background when you create the character, with its ability score increases and its feat. Other feats come when you level up: the app shows the ones whose prerequisites you meet.';

  @override
  String get faqQ58 => 'When does Lucien\'s guide appear?';

  @override
  String get faqA58 => 'Only the first time you sign in with your account. \"Skip\", \"Don\'t show again\" and the end of the guide mark it as seen for good, even if you sign out and back in or update the app. On another phone or computer it may appear once. To see it again: Tower (Settings) > Information > Lucien\'s guide, or the \"?\" at the top of pages that have a guide.';

  @override
  String get spellRollTitle => 'Roll from the card';

  @override
  String get spellRollDraft => 'Data awaiting approval: visible only in developer mode.';

  @override
  String get spellRollSlot => 'Spell slot';

  @override
  String spellRollSlotValue(int level) {
    return 'Level $level';
  }

  @override
  String get spellRollCharLevel => 'Character level';

  @override
  String get spellRollMod => 'Spellcasting ability modifier';

  @override
  String get spellRollModHint => 'Type it yourself, e.g. 3';

  @override
  String get spellRollModMissing => 'This spell adds your spellcasting ability modifier: type it in the field above. The app never makes it up.';

  @override
  String get spellRollCritical => 'Critical Hit: damage dice rolled twice';

  @override
  String get spellRollDamage => 'Roll damage';

  @override
  String get spellRollHeal => 'Roll healing';

  @override
  String get spellRollTempHp => 'Roll Temporary HP';

  @override
  String get spellRollResult => 'Roll result';

  @override
  String spellRollInstance(int n) {
    return 'Dart or ray $n';
  }

  @override
  String spellRollLine(String what, String formula, int total) {
    return '$what: $formula = $total';
  }

  @override
  String spellRollTotal(int total) {
    return 'Total: $total';
  }

  @override
  String spellRollHalf(int total) {
    return 'If the target succeeds on the saving throw: $total (half, rounded down).';
  }

  @override
  String get spellRollPerTurn => 'This roll can be made again on later turns: read the text.';

  @override
  String get spellRollNotApplied => 'The result isn\'t applied to anyone: read it out at the table, the GM decides.';

  @override
  String get spellRollModifierWord => 'mod.';

  @override
  String get spellKindHeal => 'Healing';

  @override
  String get spellKindTempHp => 'Temporary HP';

  @override
  String get spellFactsTitle => 'Roll data (approved separately)';

  @override
  String spellFactBatch(int n) {
    return 'Batch $n';
  }

  @override
  String spellFactAttack(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'melee': 'Melee spell attack',
        'ranged': 'Ranged spell attack',
        'other': 'Spell attack',
      },
    );
    return '$_temp0';
  }

  @override
  String spellFactSave(String ability) {
    return '$ability saving throw';
  }

  @override
  String get spellFactSaveHalf => 'on a success: half damage';

  @override
  String spellFactRoll(int n) {
    return 'Roll $n';
  }

  @override
  String get spellFactAddMod => '+ spellcasting ability modifier';

  @override
  String get spellFactPerTurn => 'repeats on later turns (see text)';

  @override
  String get spellFactCount => 'Darts or rays';

  @override
  String spellFactUpcast(int from, int every) {
    return 'Higher slot (from $from, every $every)';
  }

  @override
  String spellFactUpcastAdd(int n, String what) {
    return 'roll $n: +$what';
  }

  @override
  String spellFactUpcastCount(int n) {
    return '+$n darts or rays';
  }

  @override
  String spellFactCantrip(String how) {
    String _temp0 = intl.Intl.selectLogic(
      how,
      {
        'count': 'Cantrip: more beams at levels 5, 11 and 17',
        'other': 'Cantrip: more dice at levels 5, 11 and 17',
      },
    );
    return '$_temp0';
  }

  @override
  String get spellFactSpellText => 'Spell text (approved, unchanged)';

  @override
  String get reviewBatchFilter => 'Batch';

  @override
  String get faqQ59 => 'Can I roll a spell\'s damage from its card?';

  @override
  String get faqA59 => 'Yes, for spells with numbers (damage, healing, Temporary Hit Points), once their roll data is approved. Choose the slot (or the character level for cantrips), type your spellcasting ability modifier if needed and tap \"Roll damage\" or \"Roll healing\". The app explains the result but doesn\'t apply it to anyone: you read it at the table and the GM decides. It also works offline.';

  @override
  String get faqQ60 => 'Why do some spells have no roll buttons?';

  @override
  String get faqA60 => 'Buttons are only there for spells with damage, healing or Temporary Hit Points to roll, and only after their data has been checked and approved. Spells whose effects change case by case stay text only: the GM decides by reading the description.';

  @override
  String get spellRollCritRays => 'Critical hit, ray by ray: tap the ones that scored a critical';

  @override
  String get spellRollCritOnHit => 'A critical doubles only the dice of the hit\'s damage, not those of later turns.';

  @override
  String get spellFactOnHit => 'damage added to a hit: critical allowed';

  @override
  String spellTrigger(String when) {
    String _temp0 = intl.Intl.selectLogic(
      when,
      {
        'hp_over_100': 'Roll only if the target has more than 100 Hit Points.',
        'teleport_blocked': 'Roll only if the arrival space is occupied: the teleport fails.',
        'stone_broken': 'Roll only if the stone is partly destroyed or changes shape; if it is destroyed completely the damage is 50, with no roll.',
        'against_command': 'Roll only if the target acts against the command, no more than once a day.',
        'wakes_after_failed_save': 'Roll only when the target wakes up, if it failed the saving throw.',
        'other': 'Roll only in a specific case: read the text.',
      },
    );
    return '$_temp0';
  }

  @override
  String get spellRollCriticalShort => 'critical';

  @override
  String get compSpeciesCreatureTypeLabel => 'Creature Type';

  @override
  String compSpeciesCreatureType(String type) {
    String _temp0 = intl.Intl.selectLogic(
      type,
      {
        'humanoid': 'Humanoid',
        'other': '$type',
      },
    );
    return '$_temp0';
  }

  @override
  String compSpeciesSizeChoice(String sizes) {
    return '$sizes, chosen when you select this species';
  }

  @override
  String get compSpeciesOr => ' or ';

  @override
  String get compSpeciesSpeedLabel => 'Speed';

  @override
  String get compSpeciesDarkvisionLabel => 'Darkvision';

  @override
  String compSpeciesFromLevel(int level) {
    return 'from level $level';
  }

  @override
  String get compSpeciesUsesPb => 'uses equal to your Proficiency Bonus';

  @override
  String compSpeciesUses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n uses',
      one: '1 use',
    );
    return '$_temp0';
  }

  @override
  String compSpeciesRecharge(String when) {
    String _temp0 = intl.Intl.selectLogic(
      when,
      {
        'shortRest': 'regained on a Short or Long Rest',
        'longRest': 'regained on a Long Rest',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String compSpeciesResist(String types) {
    return 'Resistance: $types';
  }

  @override
  String get compSpeciesResistChoice => 'Resistance to the chosen type';

  @override
  String get compSpeciesDamageChoice => 'damage of the chosen type';

  @override
  String compSpeciesConditions(String names) {
    return 'conditions: $names';
  }

  @override
  String compSpeciesSaves(String names) {
    return 'saving throws: $names';
  }

  @override
  String compSpeciesSpellsAt(int level, String names) {
    return 'level $level: $names';
  }

  @override
  String compSpeciesSkillChoice(String names) {
    return 'one skill among $names';
  }

  @override
  String get compSpeciesAnySkill => 'one skill of your choice';

  @override
  String compSpeciesFeat(String category, String name) {
    return '$category of your choice (recommended: $name)';
  }

  @override
  String get compSpeciesSpellAbility => 'Spellcasting ability';

  @override
  String compSpeciesAnyOf(String names) {
    return '$names, your choice';
  }

  @override
  String compSpeciesSpeedValue(String speed) {
    return 'Speed $speed';
  }

  @override
  String compSpeciesDarkvisionValue(String range) {
    return 'Darkvision $range';
  }

  @override
  String compSpeciesRule(String name) {
    return 'rule $name';
  }

  @override
  String speciesTraitName(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'draconicAncestry': 'Draconic Ancestry',
        'breathWeapon': 'Breath Weapon',
        'damageResistance': 'Damage Resistance',
        'darkvision': 'Darkvision',
        'draconicFlight': 'Draconic Flight',
        'elvenLineage': 'Elven Lineage',
        'feyAncestry': 'Fey Ancestry',
        'keenSenses': 'Keen Senses',
        'trance': 'Trance',
        'gnomishCunning': 'Gnomish Cunning',
        'gnomishLineage': 'Gnomish Lineage',
        'giantAncestry': 'Giant Ancestry',
        'largeForm': 'Large Form',
        'powerfulBuild': 'Powerful Build',
        'brave': 'Brave',
        'halflingNimbleness': 'Halfling Nimbleness',
        'luck': 'Luck',
        'naturallyStealthy': 'Naturally Stealthy',
        'dwarvenResilience': 'Dwarven Resilience',
        'dwarvenToughness': 'Dwarven Toughness',
        'stonecunning': 'Stonecunning',
        'adrenalineRush': 'Adrenaline Rush',
        'relentlessEndurance': 'Relentless Endurance',
        'fiendishLegacy': 'Fiendish Legacy',
        'otherworldlyPresence': 'Otherworldly Presence',
        'resourceful': 'Resourceful',
        'skillful': 'Skillful',
        'versatile': 'Versatile',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String speciesOptionName(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'black': 'Black',
        'blue': 'Blue',
        'brass': 'Brass',
        'bronze': 'Bronze',
        'copper': 'Copper',
        'gold': 'Gold',
        'green': 'Green',
        'red': 'Red',
        'silver': 'Silver',
        'white': 'White',
        'drow': 'Drow',
        'highElf': 'High Elf',
        'woodElf': 'Wood Elf',
        'forestGnome': 'Forest Gnome',
        'rockGnome': 'Rock Gnome',
        'cloud': 'Cloud’s Jaunt (Cloud Giant)',
        'fire': 'Fire’s Burn (Fire Giant)',
        'frost': 'Frost’s Chill (Frost Giant)',
        'hill': 'Hill’s Tumble (Hill Giant)',
        'stone': 'Stone’s Endurance (Stone Giant)',
        'storm': 'Storm’s Thunder (Storm Giant)',
        'abyssal': 'Abyssal',
        'chthonic': 'Chthonic',
        'infernal': 'Infernal',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String get compSpeciesSeeText => 'see the text';

  @override
  String compSpeciesHpPerLevel(int n) {
    return '+$n Hit Point maximum per level';
  }

  @override
  String compSpeciesTremorsense(String range) {
    return 'Tremorsense $range';
  }

  @override
  String compSpeciesSizeTo(String size) {
    return 'size $size';
  }

  @override
  String compSpeciesSpeedBonus(String speed) {
    return 'Speed +$speed';
  }

  @override
  String get compSpeciesCarryUp => 'carrying capacity of one size larger';

  @override
  String compSpeciesAction(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'bonus': 'Bonus Action',
        'reaction': 'Reaction',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String compSpeciesPlusMod(String ability) {
    return '+ $ability modifier';
  }

  @override
  String compSpeciesSaveDc(String save, String ability) {
    return '$save saving throw, DC 8 + $ability + Proficiency Bonus';
  }

  @override
  String compSpeciesFreeCast(String uses) {
    return 'spells from level 3 without a slot: $uses';
  }

  @override
  String get compSpeciesDiceGrow => 'grows at levels 5, 11 and 17';

  @override
  String get faqQ61 => 'Where do I choose my character\'s species?';

  @override
  String get faqA61 => 'When you create the character, from Tavern > New character. Species are also in the Library, to read at your own pace. Their traits appear on the sheet, in the \"Features\" tab.';

  @override
  String get faqQ62 => 'A table doesn\'t fit on my phone screen: how do I read it?';

  @override
  String get faqA62 => 'If the columns don\'t fit, the table scrolls sideways inside itself: drag it with your finger, the first column stays fixed. If it\'s still not readable (narrow screen or very large text), each row becomes a box with \"header: value\". Screen readers read every cell with its header.';

  @override
  String get compClassHitDie => 'Hit Point Die';

  @override
  String get compClassHpFirst => 'Hit Points at Level 1';

  @override
  String compClassHpFirstValue(int max) {
    return '$max + Constitution modifier';
  }

  @override
  String get compClassHpNext => 'Hit Points per Level after 1';

  @override
  String compClassHpNextValue(int die, int fixed) {
    return '1d$die (or $fixed) + Constitution modifier';
  }

  @override
  String get compClassPrimary => 'Primary Ability';

  @override
  String get compClassSaves => 'Saving Throw Proficiencies';

  @override
  String get compClassAnd => ' and ';

  @override
  String get compClassOr => ' or ';

  @override
  String compClassSkillChoice(int count, String list) {
    return 'Choose $count: $list';
  }

  @override
  String compClassSkillAny(int count) {
    return 'Choose any $count skills';
  }

  @override
  String get compClassWeapons => 'Weapon Proficiencies';

  @override
  String compClassWeapon(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'simple': 'simple weapons',
        'martial': 'martial weapons',
        'martialFinesseOrLight': 'martial weapons that have the Finesse or Light property',
        'martialLight': 'martial weapons that have the Light property',
        'other': '$kind',
      },
    );
    return '$_temp0';
  }

  @override
  String get compClassArmorLabel => 'Armor Training';

  @override
  String compClassArmor(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'light': 'light armor',
        'medium': 'medium armor',
        'heavy': 'heavy armor',
        'shields': 'shields',
        'other': '$kind',
      },
    );
    return '$_temp0';
  }

  @override
  String get compClassNone => 'None';

  @override
  String compClassToolKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'instrument': 'Musical Instruments',
        'artisan': 'Artisan\'s Tools',
        'other': '$kind',
      },
    );
    return '$_temp0';
  }

  @override
  String compClassToolChoice(int count, String kinds) {
    return 'Choose $count: $kinds';
  }

  @override
  String compClassFocus(String item, String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'druidic': 'Druidic Focus',
        'arcane': 'Arcane Focus',
        'other': '$kind',
      },
    );
    return '$item ($_temp0)';
  }

  @override
  String get compClassSubclass => 'Subclass';

  @override
  String compClassSubclassAt(int level) {
    return 'at level $level';
  }

  @override
  String get compClassSpellAbility => 'Spellcasting Ability';

  @override
  String get compClassCaster => 'Spellcaster';

  @override
  String compClassCasterKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'full': 'spells up to level 9',
        'half': 'spells up to level 5',
        'pact': 'Pact Magic',
        'other': '$kind',
      },
    );
    return '$_temp0';
  }

  @override
  String get compClassTable => 'Class Table';

  @override
  String get compClassLevel => 'Level';

  @override
  String get compClassPb => 'Proficiency Bonus';

  @override
  String get compClassFeatures => 'Class Features';

  @override
  String get compClassCantrips => 'Cantrips';

  @override
  String get compClassPrepared => 'Prepared Spells';

  @override
  String compClassSlot(int level) {
    return 'Level $level Slots';
  }

  @override
  String get compClassPactSlots => 'Spell Slots';

  @override
  String get compClassSlotLevel => 'Slot Level';

  @override
  String get reviewClassFilter => 'Class';

  @override
  String compClassChoice(String feature, int level) {
    return '$feature (level $level)';
  }

  @override
  String get faqQ63 => 'Where do I find classes and subclasses?';

  @override
  String get faqA63 => 'Library > Classes holds the 12 classes of SRD 5.2.1, visible to everyone, guests and offline included. Subclasses open from their class, in the Subclasses tab; Search everywhere still finds them and says which class they belong to. A class card has tabs: the level Table from 1 to 20, Features (closed rows that open with a tap), Invocations or Metamagic if the class has them, Subclasses and Spells.';

  @override
  String compClassFeatChoice(String category) {
    return 'a $category of your choice';
  }

  @override
  String compClassOptionLevel(String name, int level) {
    return '$name (level $level+)';
  }

  @override
  String compClassChoiceColumn(String column, String list) {
    return 'as many as the $column column shows, chosen from: $list';
  }

  @override
  String compClassCountAt(int count, String level) {
    return '$count from level $level';
  }

  @override
  String compClassChoiceCounts(String counts, String list) {
    return '$counts, chosen from: $list';
  }

  @override
  String compSubclassFeaturesAt(int level) {
    return 'Level $level features';
  }

  @override
  String get compSubclassSpells => 'Always-prepared spells';

  @override
  String compSubclassSpellLevel(int level, String spells) {
    return 'level $level: $spells';
  }

  @override
  String compChoiceChange(String change) {
    String _temp0 = intl.Intl.selectLogic(
      change,
      {
        'never': 'permanent',
        'levelUp': 'can be changed when you gain a level',
        'longRest': 'can be changed after a Long Rest',
        'shortRest': 'can be changed after a Short or Long Rest',
        'other': '$change',
      },
    );
    return '$_temp0';
  }

  @override
  String compChoiceWhen(String what, String when) {
    return '$what; $when';
  }

  @override
  String compChoicePerUse(String list, String counts) {
    return 'Chosen at each use from: $list. Effects at once: $counts';
  }

  @override
  String compChoicePerUsePool(String list, String feature) {
    return 'Chosen at each use from: $list, together with the $feature effects';
  }

  @override
  String compChoicePick(String pick) {
    String _temp0 = intl.Intl.selectLogic(
      pick,
      {
        'expertise': 'Expertise in skills you are proficient in',
        'skill': 'skill proficiencies',
        'language': 'languages',
        'weaponMastery': 'weapon mastery properties of kinds of weapons',
        'spell': 'spells',
        'beastForm': 'known Beast forms',
        'damageType': 'damage type',
        'other': '$pick',
      },
    );
    return '$_temp0';
  }

  @override
  String compChoicePickCount(String count, String what) {
    return '$count: $what';
  }

  @override
  String compChoiceAmong(String what, String list) {
    return '$what from: $list';
  }

  @override
  String compChoiceSpellLevel(String what, int level) {
    return 'level $level $what';
  }

  @override
  String compChoiceColumnCount(String column) {
    return 'as many as the $column column shows';
  }

  @override
  String get faqQ64 => 'In classes, what do \"permanent\" and \"chosen at each use\" mean?';

  @override
  String get faqA64 => 'Every class choice says when it can be changed, as written in the SRD: \"permanent\" never changes; others change when you gain a level or after a rest. Choices made \"at each use\" (e.g. Brutal Strike) are not fixed: you pick them at the table each time, and the card says how many effects you can use at once. The DM has the final say.';

  @override
  String characterSizeLine(String size) {
    return 'Size: $size';
  }

  @override
  String get faqQ65 => 'Why are all my character\'s abilities except Strength 10?';

  @override
  String get faqA65 => 'Until now a character only saved Strength. The other 5 abilities start at 10 and will be chosen with guided creation (standard array, point buy or dice rolled at the table). Strength, size, purse and inventory stay as they were.';

  @override
  String get homeSearch => 'Search everywhere';

  @override
  String get searchTitle => 'Search everywhere';

  @override
  String get searchSubtitle => 'In English and Italian, even with typos';

  @override
  String searchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get searchHint => 'Search an entry, a rule, a word';

  @override
  String get searchModeNames => 'Names only';

  @override
  String get searchModeText => 'Also in the text';

  @override
  String get searchAll => 'Everything';

  @override
  String searchOnly(String name) {
    return 'Only $name';
  }

  @override
  String get searchMoreFilters => 'More filters';

  @override
  String get searchScopeTitle => 'Search only in';

  @override
  String get searchScopeClass => 'Class';

  @override
  String get searchScopeType => 'Type';

  @override
  String get searchAllClasses => 'All';

  @override
  String searchGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(
      group,
      {
        'library': 'Library',
        'rules': 'Rules',
        'inName': 'In the name',
        'inText': 'In the text',
        'other': '$group',
      },
    );
    return '$_temp0';
  }

  @override
  String get searchAlsoInText => 'Also in the text:';

  @override
  String searchSectionLevel(String name, int level) {
    return '$name (level $level)';
  }

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchRecentClear => 'Clear';

  @override
  String get searchRecentNote => 'Saved only on this device.';

  @override
  String searchTextMin(int count) {
    return 'To search inside the texts, type at least $count letters.';
  }

  @override
  String get faqQ66 => 'How do I search for a word inside the descriptions?';

  @override
  String get faqA66 => 'Tap the magnifying glass at the top of the Map and choose \"Also in the text\". Entries with that name come first, then the sentences found in the texts, with the word highlighted. With \"More filters\" you search only one class or one type of entry. You need at least 3 letters; it works offline too.';

  @override
  String get classTabTable => 'Table';

  @override
  String get classTabFeatures => 'Features';

  @override
  String get classTabSubclasses => 'Subclasses';

  @override
  String get classTabSpells => 'Spells';

  @override
  String get classIntroTitle => 'Level 1 and multiclassing';

  @override
  String classSubclassChosenAt(int level) {
    return 'Chosen at level $level.';
  }

  @override
  String get classNoSubclasses => 'No subclasses to show.';

  @override
  String get classCantrips => 'Cantrips';

  @override
  String classSpellLevel(int level) {
    return 'Level $level';
  }

  @override
  String classSpellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spells',
      one: '1 spell',
    );
    return '$_temp0';
  }

  @override
  String diceTestEnterTotal(String dice) {
    return 'Enter the total of $dice';
  }

  @override
  String diceTestRangeTotal(int min, int max) {
    return '$min - $max';
  }

  @override
  String diceTestOutOfRangeTotal(String dice, int min, int max) {
    return 'The total of $dice goes from $min to $max';
  }

  @override
  String spellRollRealDice(int total, String dice) {
    return '$total ($dice, real dice)';
  }

  @override
  String get faqQ67 => 'I chose Manual: how do I roll a spell\'s damage?';

  @override
  String get faqA67 => 'Roll your real dice at the table. Atlas asks for the total of each group of dice (e.g. \"Enter the total of 8d6\", from 8 to 48) and adds fixed numbers and the modifier by itself. It works for every \"Roll\" button in the app; to let Atlas roll, choose Automatic in Tower > Gameplay.';

  @override
  String get classDataTitle => 'Class data';

  @override
  String classDataPreview(int die) {
    return 'Hit Die d$die, proficiencies, equipment';
  }

  @override
  String classChoiceSeeTab(String count, String tab) {
    return '$count; see $tab';
  }

  @override
  String searchOptionKind(String cls) {
    String _temp0 = intl.Intl.selectLogic(
      cls,
      {
        'warlock': 'Invocation',
        'sorcerer': 'Metamagic',
        'other': 'Option',
      },
    );
    return '$_temp0';
  }

  @override
  String get creationTitle => 'Create character';

  @override
  String get creationTryTitle => 'Guided creation (preview)';

  @override
  String get creationTryHint => 'Being tested, developer mode only';

  @override
  String get creationMethodLucien => 'First time? Choose \"Guide me\": ten steps, and I\'ll explain every odd word.';

  @override
  String get creationMethodGuided => 'Guide me';

  @override
  String get creationMethodGuidedHint => 'Ten steps with explanations and choices from the compendium';

  @override
  String get creationMethodQuick => 'Quick sheet';

  @override
  String get creationMethodQuickHint => 'Everything on one page, for those who know the rules';

  @override
  String get creationMethodRandom => 'Random character';

  @override
  String get creationMethodRandomHint => 'Follows the rules, but fate decides';

  @override
  String get creationMethodReady => 'Ready-made characters';

  @override
  String get creationMethodReadyHint => 'Pick a ready-made hero and play right away';

  @override
  String creationStepName(String step) {
    String _temp0 = intl.Intl.selectLogic(
      step,
      {
        'classe': 'Class',
        'background': 'Background',
        'specie': 'Species',
        'lingue': 'Languages',
        'caratteristiche': 'Ability Scores',
        'equipaggiamento': 'Equipment',
        'incantesimi': 'Spells',
        'aspetto': 'Appearance',
        'dettagli': 'Details',
        'riepilogo': 'Summary',
        'other': 'Step',
      },
    );
    return '$_temp0';
  }

  @override
  String creationStepHint(String step) {
    String _temp0 = intl.Intl.selectLogic(
      step,
      {
        'classe': 'Choose your character\'s class.',
        'background': 'Choose what they did before adventuring.',
        'specie': 'Choose your species.',
        'lingue': 'You know Common and two more languages of your choice.',
        'caratteristiche': 'Assign the numbers to the six abilities.',
        'equipaggiamento': 'Choose your starting equipment.',
        'incantesimi': 'Choose your cantrips and spells.',
        'aspetto': 'As on the second page of the 2014 sheet.',
        'dettagli': 'Name, personality and story.',
        'riepilogo': 'Check everything before confirming.',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String creationStepLabel(int n, String name) {
    return 'Step $n: $name';
  }

  @override
  String get creationDraftNote => 'Draft saved automatically';

  @override
  String get creationBack => 'Back';

  @override
  String get creationNext => 'Next';

  @override
  String get creationMore => 'Learn more';

  @override
  String get creationTextComing => 'Text coming soon';

  @override
  String get creationMissingData => 'Some data needed for the calculations is missing: it can be chosen once the entry is complete.';

  @override
  String creationCount(int n, int of) {
    return '$n of $of';
  }

  @override
  String creationHitDie(int die) {
    return 'Hit Die d$die';
  }

  @override
  String creationSubclasses(int level) {
    return 'Subclasses (chosen at level $level)';
  }

  @override
  String get creationClassSkills => 'Class skills';

  @override
  String creationFeat(String name) {
    return 'Feat: $name';
  }

  @override
  String get creationTool => 'Tool of your choice';

  @override
  String creationIncreases(String list) {
    return 'Increases $list';
  }

  @override
  String get creationIncreaseTitle => 'How you increase your scores';

  @override
  String get creationIncreaseTwo => '+2 and +1';

  @override
  String get creationIncreaseThree => '+1, +1, +1';

  @override
  String creationSpeed(String value) {
    return 'Speed $value';
  }

  @override
  String get creationSpeciesOption => 'Ancestry, lineage or legacy';

  @override
  String get creationSpeciesSkill => 'Species skill';

  @override
  String get creationLanguagesStandard => 'Standard languages';

  @override
  String creationLanguageAlways(String name) {
    return '$name (always)';
  }

  @override
  String get creationLanguagesDm => 'If you play in a campaign, ask the DM which languages may be useful. Rare languages only come from features or from the DM.';

  @override
  String creationStandardHint(String values) {
    return 'Standard array: $values. Tap a card to pick its number, or press and drag. In a campaign the GM chooses the method for ability scores.';
  }

  @override
  String get creationStarHint => 'The star marks the most important ability for your class.';

  @override
  String creationModifier(String value) {
    return 'mod. $value';
  }

  @override
  String get creationTapToAssign => 'Tap to assign';

  @override
  String creationScoreFrom(int base, int bonus) {
    return '$base + $bonus from background';
  }

  @override
  String get creationEquipmentClass => 'Class equipment';

  @override
  String get creationEquipmentBackground => 'Background equipment';

  @override
  String creationEquipmentGp(int gp) {
    return '$gp GP';
  }

  @override
  String get creationEquipmentPickOne => 'one of your choice';

  @override
  String get creationEquipmentSameTool => 'the tool chosen before';

  @override
  String get creationEquipmentChoose => 'To choose';

  @override
  String get creationEquipmentNote => 'Coins can be spent right away on other equipment, together with the DM. Items go into the inventory when you save the character in the Summary.';

  @override
  String creationNeedsStep(String step) {
    return 'First choose: $step.';
  }

  @override
  String get creationCantrips => 'Cantrips';

  @override
  String get creationPreparedSpells => 'Prepared spells';

  @override
  String get creationSpellbook => 'Spellbook';

  @override
  String get creationPreparedFromBook => 'Prepared spells are chosen from those in the spellbook.';

  @override
  String get creationNoSpells => 'Your class doesn\'t cast spells at level 1: you can go on.';

  @override
  String creationSpellsShort(int count, int needed) {
    return 'The Library has $count entries for this choice, $needed are needed: ask the DM how to complete it.';
  }

  @override
  String get creationSpellHint => 'Tap a spell to choose or remove it: you see its short card right away.';

  @override
  String get faqQ68 => 'What is \"Guide me\" and where is the character I\'m creating?';

  @override
  String get faqA68 => 'It\'s the guided creation: find it in the Tavern, under \"New character\". It takes you through ten steps, from class to Summary, using only the entries you see in the Library. The draft stays only on this device: clearing the browser data loses it. With \"Confirm\" the character is saved to your account and you\'ll find it in the Tavern.';

  @override
  String get compRuleTextOnly => 'No calculation';

  @override
  String get faqQ69 => 'What does \"No calculation\" mean on a rule?';

  @override
  String get faqA69 => 'Some rules only explain what happens at the table (for example Alignment or Teleportation): there\'s no number to compute, so the app shows the text and the reason. Rules with a number (DCs, damage, distances) have a tested calculation the app will use on the sheet and in rolls. The GM always has the final word.';

  @override
  String glossaryHelpLabel(String name) {
    return 'What is: $name?';
  }

  @override
  String glossaryOpenEntry(String name) {
    return 'Open the entry: $name';
  }

  @override
  String get faqQ70 => 'What is the \"?\" next to some words for?';

  @override
  String get faqA70 => 'It explains the rules term with the glossary definition (for example Saving Throw or Concentration). If the term has a full entry in the Library, you can open it from there. It works offline too. All terms are also in Library > Glossary.';

  @override
  String get compItemCarry => 'Carrying capacity';

  @override
  String get compShipSpeed => 'Speed';

  @override
  String get compShipCrew => 'Crew';

  @override
  String get compShipPassengers => 'Passengers';

  @override
  String get compShipCargo => 'Cargo (tons)';

  @override
  String get compShipAc => 'Armor Class';

  @override
  String get compShipHp => 'Hit Points';

  @override
  String get compShipThreshold => 'Damage threshold';

  @override
  String compRollTable(String dice) {
    return 'Roll on the table ($dice)';
  }

  @override
  String compRollTableResult(int n) {
    return 'Result: $n';
  }

  @override
  String compRollTableMissing(int n) {
    return 'The table has no row $n: please report it, it\'s a data error.';
  }

  @override
  String get faqQ71 => 'How do I find out what living in town or crafting an item costs?';

  @override
  String get faqA71 => 'Open Library > Items and look for the table you need: Lifestyle Expenses, Food, Drink, and Lodging, Hirelings, Spellcasting Services, Crafting Nonmagical Items, Brewing Potions of Healing or Scribing Spell Scrolls. Prices come from SRD 5.2.1; the DM always has the last word on what is available and at what price.';

  @override
  String get monsterAc => 'Armor Class';

  @override
  String get monsterHp => 'Hit Points';

  @override
  String get monsterSpeed => 'Speed';

  @override
  String get monsterInitiative => 'Initiative';

  @override
  String get monsterAbilities => 'Abilities';

  @override
  String get monsterScore => 'Score';

  @override
  String get monsterSave => 'Saving throw';

  @override
  String get monsterSkills => 'Skills';

  @override
  String get monsterResistances => 'Resistances';

  @override
  String get monsterImmunities => 'Immunities';

  @override
  String get monsterVulnerabilities => 'Vulnerabilities';

  @override
  String get monsterGear => 'Gear';

  @override
  String get monsterSenses => 'Senses';

  @override
  String get monsterLanguages => 'Languages';

  @override
  String get monsterCr => 'Challenge rating';

  @override
  String monsterCrValue(String cr, String xp, String pb) {
    return '$cr (XP $xp; PB $pb)';
  }

  @override
  String get monsterTraits => 'Traits';

  @override
  String get monsterActions => 'Actions';

  @override
  String get monsterBonusActions => 'Bonus actions';

  @override
  String get monsterReactions => 'Reactions';

  @override
  String get monsterUses => 'Uses in play';

  @override
  String monsterWildShape(int level) {
    return 'Wild Shape from druid level $level';
  }

  @override
  String get monsterFamiliar => 'Find Familiar form';

  @override
  String get monsterPolymorph => 'Polymorph form';

  @override
  String get monsterChain => 'Pact of the Chain familiar';

  @override
  String get monsterAnimate => 'Created with Animate Dead';

  @override
  String get monsterRoll => 'Roll';

  @override
  String monsterRollLabel(String name) {
    return 'Roll: $name';
  }

  @override
  String monsterRollHit(String formula, int total) {
    return 'To hit: $formula = $total';
  }

  @override
  String get monsterRollCritical => 'Critical hit: damage dice are rolled twice.';

  @override
  String get monsterRollAlternative => 'The text also has another damage: check when it applies and decide with the DM.';

  @override
  String get monsterRollFixed => 'Fixed damage: read it in the action text.';

  @override
  String monsterSizeName(String size) {
    String _temp0 = intl.Intl.selectLogic(
      size,
      {
        'tiny': 'Tiny',
        'small': 'Small',
        'medium': 'Medium',
        'large': 'Large',
        'huge': 'Huge',
        'gargantuan': 'Gargantuan',
        'other': '$size',
      },
    );
    return '$_temp0';
  }

  @override
  String monsterKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'aberration': 'Aberration',
        'beast': 'Beast',
        'celestial': 'Celestial',
        'construct': 'Construct',
        'dragon': 'Dragon',
        'elemental': 'Elemental',
        'fey': 'Fey',
        'fiend': 'Fiend',
        'giant': 'Giant',
        'humanoid': 'Humanoid',
        'monstrosity': 'Monstrosity',
        'ooze': 'Ooze',
        'plant': 'Plant',
        'undead': 'Undead',
        'other': '$kind',
      },
    );
    return '$_temp0';
  }

  @override
  String monsterMoveName(String move) {
    String _temp0 = intl.Intl.selectLogic(
      move,
      {
        'fly': 'Fly',
        'swim': 'Swim',
        'climb': 'Climb',
        'burrow': 'Burrow',
        'other': '$move',
      },
    );
    return '$_temp0';
  }

  @override
  String get monsterFilterSize => 'Size';

  @override
  String get monsterFilterKind => 'Type';

  @override
  String get monsterFilterMove => 'Movement';

  @override
  String get monsterFilterWildShape => 'Wild Shape';

  @override
  String monsterWildShapeAt(int level) {
    return 'Level $level druid';
  }

  @override
  String get monsterFilterFamiliar => 'Familiar';

  @override
  String get monsterCrShort => 'CR';

  @override
  String get faqQ72 => 'How do I find Wild Shape or Find Familiar forms?';

  @override
  String get faqA72 => 'Open Library > Monsters and creatures and use the \"Wild Shape\" filter (pick your druid\'s level) or \"Familiar\". Each stat block also says at the bottom how it is used in play, with a link to the class or spell. The DM always has the last word.';

  @override
  String get monsterLinked => 'Linked creatures';

  @override
  String get monsterCalledBy => 'Used with';

  @override
  String get planeViewInner => 'Inner Planes';

  @override
  String get planeViewOuter => 'Outer Planes';

  @override
  String get planeViewGates => 'Gate towns';

  @override
  String get planeMapLabel => 'Map of the Multiverse: tap a symbol to see what it is';

  @override
  String planeAlignment(String value) {
    return 'Alignment: $value';
  }

  @override
  String planeGateTown(String name) {
    return 'Gate town: $name';
  }

  @override
  String planeLeadsTo(String name) {
    return 'Leads to: $name';
  }

  @override
  String get planeOpenEntry => 'Open the entry';

  @override
  String get planeGroupLabel => 'Group';

  @override
  String planeGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(
      group,
      {
        'overview': 'Overview',
        'material': 'Material Plane and echoes',
        'transitive': 'Transitive Planes',
        'inner': 'Inner Planes',
        'paraElemental': 'Para-elemental Planes',
        'outer': 'Outer Planes',
        'other': '$group',
      },
    );
    return '$_temp0';
  }

  @override
  String get planeAlignmentsLabel => 'Alignment';

  @override
  String get planeGateTownLabel => 'Gate town';

  @override
  String get planeBetweenLabel => 'Between';

  @override
  String compFeatArmorTraining(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'light': 'Light Armor training',
        'medium': 'Medium Armor training',
        'heavy': 'Heavy Armor training',
        'shields': 'Shield training',
        'other': 'training: $kind',
      },
    );
    return '$_temp0';
  }

  @override
  String get compFeatIncreaseNoSave => '(only an ability without saving throw proficiency)';

  @override
  String compSpeciesForms(int count) {
    return 'one form of your choice among $count';
  }

  @override
  String get compSubclassCasting => 'Spellcasting';

  @override
  String compSubclassCastingKind(String kind, String ability) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'third': 'one-third caster, using $ability',
        'other': 'using $ability',
      },
    );
    return '$_temp0';
  }

  @override
  String get faqQ73 => 'Why can\'t I see the Multiverse category?';

  @override
  String get faqA73 => 'This category uses only content from the group\'s private pack, so it appears only to people who are signed in and on the group list, once the pack has been downloaded (you need a connection the first time). Guests and other accounts don\'t see the category.';

  @override
  String spellKindDamageChoice(String types) {
    return 'of the chosen type ($types)';
  }

  @override
  String get spellKindDamageChoiceShort => 'Damage of the chosen type';

  @override
  String get spellKindBonus => 'to add to the roll';

  @override
  String get spellKindPenalty => 'to subtract from the roll';

  @override
  String get spellRollBonus => 'Roll the die';

  @override
  String get spellRollNoDice => 'No dice to roll: the target makes its roll, the GM decides.';

  @override
  String get faqQ74 => 'Why does a spell say \"No dice to roll\"?';

  @override
  String get faqA74 => 'That spell only calls for a saving throw or an attack roll, with no damage or healing: the card says which roll is needed, the target makes it and the GM decides the effect by reading the description. Buttons appear only when there is really something to roll.';

  @override
  String get unitFoot => 'foot';

  @override
  String get unitFeet => 'feet';

  @override
  String get unitMile => 'mile';

  @override
  String get unitMiles => 'miles';

  @override
  String get unitInch => 'inch';

  @override
  String get unitInches => 'inches';

  @override
  String get unitPound => 'pound';

  @override
  String get unitPounds => 'pounds';

  @override
  String unitSquareFeet(String n) {
    return '$n square feet';
  }

  @override
  String unitSquareSide(String n) {
    return 'a $n-foot square';
  }

  @override
  String unitRange(String a, String b) {
    return '$a to $b';
  }

  @override
  String compLinkHint(String name) {
    return 'Open $name';
  }

  @override
  String get faqQ75 => 'Why are some words in the texts underlined?';

  @override
  String get faqA75 => 'They are names of other compendium entries (spells, conditions, rules, items, feats, creatures): tap them to open their card. Common words, like \"light\" or \"shield\" in their everyday sense, are not linked.';

  @override
  String get compFilterDamage => 'Damage type';

  @override
  String get compFilterSave => 'Saving throw';

  @override
  String get compFavoritesTitle => 'Favourites';

  @override
  String get compFavoritesSubtitle => 'Starred entries from every category';

  @override
  String get compFavoritesOpen => 'Favourites';

  @override
  String get compCompare => 'Compare';

  @override
  String get compCompareIcon => 'Icon';

  @override
  String compCompareWith(String name) {
    return 'Compare $name with…';
  }

  @override
  String get compCompareSearch => 'Search an entry of the same type';

  @override
  String get compCompareMissing => 'One of the two entries is missing (or not the same type). Go back and pick another one.';

  @override
  String get faqQ76 => 'How do I compare two spells, weapons or other entries?';

  @override
  String get faqA76 => 'Open an entry and tap \"Compare\" below the card: pick another entry of the same type from the list (you can search it by name). A table opens with the data of both entries side by side; where an entry has no value you see \"—\". The app doesn\'t say which is better: you decide at the table.';

  @override
  String get devMissing => 'What\'s missing';

  @override
  String get devMissingSubtitle => 'The six 100% conditions, chapter by chapter';

  @override
  String devMissingTotal(int done, int total) {
    return '$done complete entries out of $total';
  }

  @override
  String devMissingChapter(int done, int total) {
    return '$done of $total';
  }

  @override
  String get devMissingNone => 'Nothing: chapter complete.';

  @override
  String devMissingLacks(String list) {
    return 'missing: $list';
  }

  @override
  String get devNeedText => 'Italian text';

  @override
  String get devNeedData => 'Data in fields';

  @override
  String get devNeedIcon => 'Icon';

  @override
  String get devNeedLinks => 'Links';

  @override
  String get devNeedSearch => 'Search and filters';

  @override
  String get devNeedApproved => 'Approval';

  @override
  String get devChapterSubclasses => 'Subclasses';

  @override
  String get devChapterSpellRolls => 'Roll from the card';

  @override
  String get devChapterOther => 'Other';

  @override
  String get devRulesUnused => 'Rules no screen uses yet';

  @override
  String devRulesUnusedHint(int n, int total) {
    return '$n of $total. They get connected with the character sheet, not now.';
  }

  @override
  String get devRulesNoEnglish => 'Rules without English text';

  @override
  String devRulesNoEnglishHint(int n) {
    return '$n: counted apart, they don\'t block 100% (for now the app is in Italian).';
  }

  @override
  String get faqQ77 => 'How do I know whether the compendium is complete?';

  @override
  String get faqA77 => 'With Developer mode on, open Settings > Developer > What\'s missing. For every chapter you see how many entries are complete and, opening the row, which entries lack text, data, icon, links, search or approval. The page counts by itself and changes nothing.';

  @override
  String spellRollLabel(String label) {
    String _temp0 = intl.Intl.selectLogic(
      label,
      {
        'damage_taken': 'to subtract from the damage taken',
        'max_hp': 'extra maximum and current Hit Points',
        'other': 'roll',
      },
    );
    return '$_temp0';
  }

  @override
  String spellRollNote(String note) {
    String _temp0 = intl.Intl.selectLogic(
      note,
      {
        'explosion': 'Explosion, hit or miss: the target and nearby creatures.',
        'next_turn_failed_save': 'At the end of its next turn, only if the saving throw failed.',
        'start_of_turn': 'At the start of the turn, no saving throw.',
        'end_of_turn': 'At the end of the turn.',
        'half_on_miss': 'Half if the attack misses.',
        'nearby_creatures': 'The creatures near the target.',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get spellRollApart => 'Separately, not in the total';

  @override
  String get spellRollSaveNone => 'If the target succeeds on the saving throw: no damage.';

  @override
  String get spellFactNoCrit => 'not doubled on a critical hit';

  @override
  String get spellFactNoSave => 'not affected by the saving throw';

  @override
  String get spellFactApart => 'separate, not in the total';

  @override
  String get compRangeUnlimited => 'Unlimited';

  @override
  String get compRangeSight => 'Sight';

  @override
  String get faqQ78 => 'Why do some rolls appear \"separately, not in the total\"?';

  @override
  String get faqA78 => 'Because in the rule they are separate damage: for example Ice Knife\'s explosion also hits nearby creatures and has its own saving throw, or some damage only comes on the next turn. The app rolls them and shows them under the total, each with its own sentence, so they aren\'t added by mistake. The GM decides, as always.';

  @override
  String get privateStatusTitle => 'Private content on this device';

  @override
  String privateOutcome(String outcome, int n) {
    String _temp0 = intl.Intl.selectLogic(
      outcome,
      {
        'success': 'Last check succeeded: $n private entries on this device.',
        'notMember': 'This account isn\'t on the Group list: no private content. It is checked again every time the app opens.',
        'permissionDenied': 'The server denied permission: check that you are signed in and on the Group list.',
        'network': 'No network or connection lost: what was there stays, it retries next time the app opens.',
        'badHash': 'A file arrived damaged (wrong fingerprint): what was there stays, it retries next time the app opens.',
        'invalid': 'A pack failed the checks: what was there stays.',
        'storageFull': 'Device storage is full: the new packs weren\'t saved, what was there stays.',
        'other': 'No check yet on this device.',
      },
    );
    return '$_temp0';
  }

  @override
  String privateStatusWhen(String when) {
    return 'Last check: $when';
  }

  @override
  String privateStatusPack(String type, int n) {
    return '$type: $n entries';
  }

  @override
  String get privateStatusNoPacks => 'No private entries loaded.';

  @override
  String get privateStatusCheckNow => 'Check now';

  @override
  String get privateStatusChecking => 'Checking…';

  @override
  String get devMissingReal => 'What is really missing';

  @override
  String get devMissingLater => 'To do later (they don\'t block 100%)';

  @override
  String get compOutsideSrd => 'Not in the SRD';

  @override
  String get faqQ79 => 'The group\'s entries don\'t appear: what do I do?';

  @override
  String get faqA79 => 'Open Settings > Developer > Group list (or ask whoever manages it) and tap \"Check now\": the card tells how the last check went and why, for example no connection or account not on the list. Entries outside the SRD have the \"Not in the SRD\" label.';

  @override
  String get creationStepDone => 'complete';

  @override
  String get creationStepProblem => 'something to fix';

  @override
  String get creationGo => 'Go';

  @override
  String get creationAnd => ' and ';

  @override
  String creationMoreAbout(String name) {
    return 'Learn more: $name';
  }

  @override
  String creationFrom(String source) {
    String _temp0 = intl.Intl.selectLogic(
      source,
      {
        'classe': 'from your class',
        'background': 'from your background',
        'specie': 'from your species',
        'talento': 'from a feat',
        'privilegio': 'from a class feature',
        'lingue': 'from the Languages step',
        'tutti': 'everyone knows it',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String creationChoiceWhat(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'skill': 'skills',
        'tool': 'tool',
        'skillOrTool': 'skills or tools',
        'language': 'language',
        'expertise': 'skills with Expertise',
        'spellList': 'spell list',
        'ability': 'spellcasting ability',
        'cantrip': 'cantrips',
        'spell': 'level 1 spells',
        'other': 'choice',
      },
    );
    return '$_temp0';
  }

  @override
  String creationChoiceTitle(String name, String what) {
    return '$name: $what';
  }

  @override
  String get creationClassTools => 'Class tools';

  @override
  String get creationSpeciesFeat => 'Species Origin feat';

  @override
  String creationProblemTwice(String name, String from) {
    return 'You already have $name $from';
  }

  @override
  String creationProblemGone(String name) {
    return '$name is no longer allowed';
  }

  @override
  String creationProblemFix(String choice, String step) {
    return 'Pick something else in \"$choice\" ($step step).';
  }

  @override
  String creationFixedTwice(String name, String a, String b) {
    return 'You get $name twice: $a and $b';
  }

  @override
  String get creationFixedTwiceHint => 'The public 2024 rules don\'t say how to replace it. You can go on: if you swap it at the table, the GM decides.';

  @override
  String creationSuits(String cls, String list) {
    return 'Good for a $cls: it raises $list';
  }

  @override
  String creationTheAbility(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'AST001': 'Strength',
        'AST002': 'Dexterity',
        'AST003': 'Constitution',
        'AST004': 'Intelligence',
        'AST005': 'Wisdom',
        'AST006': 'Charisma',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String get creationIncreaseTap => 'Tap the +2 one first, then the +1 one.';

  @override
  String get creationLanguagesRoll => 'Want to leave it to fate? You can roll a d12 on the Standard Languages table.';

  @override
  String get creationLanguagesRollButton => 'Roll a d12';

  @override
  String creationRolledLanguage(int n, String name) {
    return 'You rolled $n: $name.';
  }

  @override
  String creationRolledAgain(int n, String name) {
    return 'You rolled $n: $name, which you already have. Roll again.';
  }

  @override
  String get creationStarLabel => 'important for your class';

  @override
  String get creationEquipmentPack => 'Pack';

  @override
  String creationEquipmentPackN(String letter) {
    return 'Pack $letter';
  }

  @override
  String get creationEquipmentGold => 'Gold coins';

  @override
  String creationEquipmentItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get creationEquipmentContent => 'Pack contents';

  @override
  String creationRecommended(String list) {
    return 'Recommended to start: $list';
  }

  @override
  String get creationSearchSpell => 'Search by name';

  @override
  String get creationSearchClear => 'Clear the search';

  @override
  String get creationSearchNone => 'No spell with this name or in this school.';

  @override
  String get creationAllSchools => 'All schools';

  @override
  String creationRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get creationOtherSources => 'From other sources, always ready';

  @override
  String get creationOtherSourcesHint => 'They don\'t count toward your class\'s numbers.';

  @override
  String get creationSpellHelpTitle => 'Book, prepared or known?';

  @override
  String get creationSpellHelpButton => 'What does it mean?';

  @override
  String creationCharsLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n characters left',
      one: '1 character left',
      zero: 'You reached the limit',
    );
    return '$_temp0';
  }

  @override
  String get creationPortrait => 'Upload a portrait';

  @override
  String get creationSprite => 'Build the sprite from pieces';

  @override
  String get creationSpriteHint => 'They are ready-made pieces you choose: no AI-generated images.';

  @override
  String creationSoonLabel(String name) {
    return '$name (coming soon)';
  }

  @override
  String get creationNoName => 'No name yet';

  @override
  String get creationAllOptional => 'All optional: fill it in whenever you like.';

  @override
  String get creationOptional => 'Optional';

  @override
  String get creationNameLabel => 'Character name';

  @override
  String get creationDetailsNote => 'Optional: they add personality and don\'t change the numbers. You see them and, in a campaign, so does the DM.';

  @override
  String creationStoryLabel(String field) {
    String _temp0 = intl.Intl.selectLogic(
      field,
      {
        'age': 'Age',
        'height': 'Height',
        'weight': 'Weight',
        'eyes': 'Eyes',
        'skin': 'Skin',
        'hair': 'Hair',
        'appearance': 'Character appearance',
        'personality': 'Personality traits',
        'ideals': 'Ideals',
        'bonds': 'Bonds',
        'flaws': 'Flaws',
        'backstory': 'Character backstory',
        'allies': 'Allies and organizations',
        'alignment': 'Alignment',
        'other': '$field',
      },
    );
    return '$_temp0';
  }

  @override
  String creationClassLevel(String name, int level) {
    return '$name $level';
  }

  @override
  String get creationAllSet => 'All set';

  @override
  String get creationToFinish => 'To be completed';

  @override
  String get creationNoSpellsShort => 'None at level 1';

  @override
  String get creationSummaryTitle => 'Character summary';

  @override
  String get creationLooksAndDetails => 'Appearance and details';

  @override
  String get creationConfirm => 'Confirm';

  @override
  String creationMissingWhat(String what) {
    String _temp0 = intl.Intl.selectLogic(
      what,
      {
        'classe': 'The class is missing',
        'background': 'The background is missing',
        'specie': 'The species is missing',
        'increase': 'The background score increases are missing',
        'scores': 'Some ability scores are missing',
        'equipment': 'An equipment choice is missing',
        'name': 'The character name is missing',
        'other': 'A choice is missing',
      },
    );
    return '$_temp0';
  }

  @override
  String creationMissingChoice(String id, int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n spells are missing from the spellbook',
      one: 'One spell is missing from the spellbook',
    );
    String _temp1 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n prepared spells are missing',
      one: 'One prepared spell is missing',
    );
    String _temp2 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cantrips are missing',
      one: 'One cantrip is missing',
    );
    String _temp3 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n languages are missing',
      one: 'One language is missing',
    );
    String _temp4 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n class skills are missing',
      one: 'One class skill is missing',
    );
    String _temp5 = intl.Intl.selectLogic(
      id,
      {
        'book': '$_temp0',
        'prepared': '$_temp1',
        'cantrips': '$_temp2',
        'languages': '$_temp3',
        'classSkills': '$_temp4',
        'other': 'To complete: $name',
      },
    );
    return '$_temp5';
  }

  @override
  String creationMissingHave(String id, int have, int need) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'other': 'You chose $have of $need',
      },
    );
    return '$_temp0';
  }

  @override
  String creationNumber(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'hp': 'HP',
        'ac': 'AC',
        'initiative': 'Init.',
        'speed': 'Speed',
        'other': '$id',
      },
    );
    return '$_temp0';
  }

  @override
  String creationNumberName(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'hp': 'Hit Points',
        'ac': 'Armor Class',
        'initiative': 'Initiative',
        'speed': 'Speed',
        'other': '$id',
      },
    );
    return '$_temp0';
  }

  @override
  String get creationWhyTitle => 'Why this number?';

  @override
  String creationWhyCase(String name, String value) {
    return '$name, in your case: $value';
  }

  @override
  String get creationWhyFrom => 'Where it comes from';

  @override
  String get creationWhyValue => 'Value';

  @override
  String creationWhyAbility(String name, int score) {
    return '$name $score';
  }

  @override
  String creationWhyProficiency(String name) {
    return 'Proficiency Bonus ($name)';
  }

  @override
  String creationWhyHeavyArmor(String name) {
    return '$name: needs more Strength';
  }

  @override
  String creationWhyStep(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'hitDie': 'Highest Hit Die roll',
        'base': 'Base without armor',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String creationWhyNote(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'hp': 'Your Hit Point maximum at level 1.',
        'ac': 'With the armor and shield in your packs, if you wear them. It can change with spells, items or cover.',
        'initiative': 'Added to the d20 when combat starts.',
        'speed': 'How far you move on a turn. It can change with spells and conditions.',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String creationSaveProblem(String reason) {
    String _temp0 = intl.Intl.selectLogic(
      reason,
      {
        'account': 'You need an account to save the character: sign in or register, the draft stays here.',
        'loading': 'I can\'t read your characters yet. Check your connection and try again soon: the draft stays here.',
        'invalid': 'The character has something that can\'t be saved. Check the steps and try again: the draft stays here.',
        'denied': 'The server didn\'t accept the character. Update the app or reload the page, then try again: the draft stays here.',
        'other': 'I couldn\'t save the character. Try again soon: the draft stays here.',
      },
    );
    return '$_temp0';
  }

  @override
  String get characterFormBuilt => 'This character was made with the guided creation: scores and size come from your choices. For now you can change the name here.';

  @override
  String creationHeroName(String species, String cls) {
    return '$species $cls';
  }

  @override
  String get creationReplaceTitle => 'Replace the draft?';

  @override
  String get creationReplaceBody => 'You already have a draft in progress, and only one can be kept. If you continue, the old one is lost.';

  @override
  String get creationReplaceConfirm => 'Replace';

  @override
  String get creationMethodResume => 'Resume the draft you started';

  @override
  String get creationRestart => 'Discard the draft and start over';

  @override
  String get creationNameAsk => 'What is their name?';

  @override
  String get creationReadySubtitle => 'Twelve level 1 heroes, one for each class';

  @override
  String creationReadyFilter(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'all': 'All',
        'easy': 'Easy',
        'fight': 'Fighters',
        'magic': 'Spellcasters',
        'other': '$id',
      },
    );
    return '$_temp0';
  }

  @override
  String creationReadyDifficulty(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'easy': 'Easy',
        'medium': 'Medium',
        'hard': 'Hard',
        'other': '$id',
      },
    );
    return '$_temp0';
  }

  @override
  String creationReadyDifficultyLabel(String level) {
    return 'difficulty: $level';
  }

  @override
  String creationReadyLine(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'CLS001': 'Hits hard, takes hits even better',
        'CLS002': 'Helps everyone and knows how to talk',
        'CLS003': 'Heals and endures',
        'CLS004': 'Speaks with nature',
        'CLS005': 'The easiest to play',
        'CLS006': 'Silent and precise',
        'CLS007': 'Many spells, few HP',
        'CLS008': 'Fast, fights bare-handed',
        'CLS009': 'Protects and punishes',
        'CLS010': 'Bow and exploration',
        'CLS011': 'Magic that comes from within',
        'CLS012': 'Few slots, plenty of character',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String creationReadyMove(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'CLS001_1': 'Rage before you strike',
        'CLS001_2': 'Move in and strike with the greataxe',
        'CLS001_3': 'Stay in front: you can take more hits than your companions',
        'CLS002_1': 'Give Bardic Inspiration to a companion',
        'CLS002_2': 'Use Dissonant Whispers against the most dangerous enemy',
        'CLS002_3': 'If a companion falls, use Healing Word',
        'CLS003_1': 'Open with Bless on those who attack the most',
        'CLS003_2': 'Use Sacred Flame from afar, the mace up close',
        'CLS003_3': 'Keep a slot for Cure Wounds',
        'CLS004_1': 'Light up enemies with Faerie Fire: your companions hit them more easily',
        'CLS004_2': 'Attack from afar with Produce Flame',
        'CLS004_3': 'If they surround you, use Thunderwave',
        'CLS005_1': 'Move in and strike with the greatsword',
        'CLS005_2': 'When you are hurt, use Second Wind',
        'CLS005_3': 'Stay close to those with few Hit Points',
        'CLS006_1': 'Hide, then attack with the shortbow',
        'CLS006_2': 'Hit an enemy already fighting a companion: you deal Sneak Attack',
        'CLS006_3': 'If they reach you, move away and hide again',
        'CLS007_1': 'At the start of the day cast Mage Armor on yourself',
        'CLS007_2': 'Stay back and use Fire Bolt',
        'CLS007_3': 'Use Sleep on a group of enemies, Shield if they hit you',
        'CLS008_1': 'Attack with the spear, then with an Unarmed Strike',
        'CLS008_2': 'Act early: Alert helps your Initiative',
        'CLS008_3': 'Wear no armor: your defense comes from Dexterity and Wisdom',
        'CLS009_1': 'Hold the front line with sword and shield',
        'CLS009_2': 'Use Lay On Hands on those about to fall',
        'CLS009_3': 'Against several close enemies use your Breath Weapon',
        'CLS010_1': 'Mark an enemy with Hunter\'s Mark',
        'CLS010_2': 'Shoot the longbow from afar',
        'CLS010_3': 'Up close use the shortsword and scimitar',
        'CLS011_1': 'Activate Innate Sorcery before your important spells',
        'CLS011_2': 'Attack from afar with Sorcerous Burst',
        'CLS011_3': 'If enemies are close and grouped, use Burning Hands',
        'CLS012_1': 'Cast Mage Armor on yourself with your invocation',
        'CLS012_2': 'Put Hex on the strongest enemy',
        'CLS012_3': 'Blast it from afar with Eldritch Blast',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get creationReadyError => 'I can\'t read the ready characters. Reload the page or restart the app; meanwhile you can use \"Guide me\".';

  @override
  String get creationReadyCopyTitle => 'You get a copy';

  @override
  String get creationReadyCopyBody => 'We prepare them by hand with the 2024 rules and check them one by one. You can change your copy as you like.';

  @override
  String creationReadyLevel(String background) {
    return 'Level 1, $background background';
  }

  @override
  String get creationMovesTitle => 'How to play it, in three moves';

  @override
  String get creationGearTitle => 'What they carry';

  @override
  String creationMoveLine(String name, String numbers) {
    return '$name: $numbers';
  }

  @override
  String creationMoveHit(String bonus) {
    return '$bonus to hit';
  }

  @override
  String creationMoveDc(int dc, String ability) {
    return 'DC $dc $ability';
  }

  @override
  String creationMoveDamage(String dice) {
    return '$dice damage';
  }

  @override
  String creationMoveDamageType(String dice, String type) {
    return '$dice $type damage';
  }

  @override
  String creationMoveHeal(String dice) {
    return 'heals $dice';
  }

  @override
  String get creationReadyPlay => 'Play right away';

  @override
  String get creationReadyLooks => 'Change name and appearance';

  @override
  String get creationReadyAll => 'Change everything else';

  @override
  String get creationReadyNote => 'This copy is yours: the original stays the same for everyone.';

  @override
  String get creationRandomRules => 'First choose the rules of the game';

  @override
  String get creationRandomResult => 'Lock what you like, reroll the rest';

  @override
  String creationRandomMode(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'balanced': 'Balanced',
        'wild': 'Completely random',
        'choose': 'I choose a part',
        'other': '$id',
      },
    );
    return '$_temp0';
  }

  @override
  String creationRandomModeHint(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'balanced': 'Recommended. Fate picks the class, then a fitting background, scores and equipment',
        'wild': 'Any combination the rules allow, even the strangest',
        'choose': 'You set class, species or background. Fate decides the rest',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String creationRandomFix(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'class': 'Class',
        'species': 'Species',
        'background': 'Background',
        'other': '$id',
      },
    );
    return '$_temp0';
  }

  @override
  String get creationRandomFate => 'Fate decides';

  @override
  String get creationRandomHow => 'How it works';

  @override
  String creationRandomHowTitle(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'rules': 'Always follows the 2024 rules',
        'scores': 'Scores from the Standard Array',
        'gear': 'Equipment already chosen',
        'story': 'It doesn\'t decide the story',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String creationRandomHowBody(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'rules': 'If two choices don\'t fit together, it rolls another',
        'scores': '15, 14, 13, 12, 10, 8. In Balanced the highest goes to the class ability',
        'gear': 'The class and background packs',
        'story': 'You write name, appearance, personality and bonds',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get creationRandomRoll => 'Roll the dice';

  @override
  String creationRandomRow(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'classe': 'Class',
        'specie': 'Species',
        'background': 'Background',
        'punteggi': 'Scores',
        'abilita': 'Skills',
        'other': '$id',
      },
    );
    return '$_temp0';
  }

  @override
  String creationRandomLock(String state) {
    String _temp0 = intl.Intl.selectLogic(
      state,
      {
        'on': 'Locked',
        'other': 'Lock',
      },
    );
    return '$_temp0';
  }

  @override
  String creationRandomMore(String names, int n) {
    return '$names and $n more';
  }

  @override
  String get creationRandomLockNote => 'Scores depend on the background and skills on class, species and background: locking them locks those too.';

  @override
  String get creationRandomLucien => 'Chance has good taste, now and then.';

  @override
  String get creationRandomKeep => 'Keep this character';

  @override
  String get creationRandomAgain => 'Reroll the rest';

  @override
  String get creationRandomNote => 'Before saving you go through the Summary: there you write the name and can still change anything.';

  @override
  String get creationGuide1 => '\"Guide me\" is ten steps. Every choice is explained, and I tell you what is missing before you save.';

  @override
  String get creationGuide2 => 'Already know the rules? Quick sheet. Want to try your luck? Random. In a hurry? Take a ready character.';

  @override
  String get creationGuide3 => 'There is only one draft and it stays on this device. You can stop whenever you want and pick it up from here.';

  @override
  String get faqQ80 => 'How do I create a character?';

  @override
  String get faqA80 => 'Four ways, all with the same 2024 rules at level 1: \"Guide me\" in ten steps, \"Quick sheet\" on one page, \"Random character\" and \"Ready characters\". They all end with \"Confirm\", which saves the character and opens its sheet. Open it from the Tavern with \"New character\"; you need an account.';

  @override
  String get faqQ81 => 'Where is the character draft kept?';

  @override
  String get faqA81 => 'Only on the device you are using, saved by itself at every choice. It doesn\'t move to your other devices and is lost if you clear the browser or app data. There is only one: the app asks before replacing it. After \"Confirm\" the character is saved to your account and the draft disappears.';

  @override
  String get faqQ82 => 'Why is only the Standard Array available for scores?';

  @override
  String get faqA82 => 'For now the app only uses the Standard Array of the 2024 rules (15, 14, 13, 12, 10, 8): it\'s the same for everyone and there are no rolls or purchases to check. The background then adds +2 and +1, or +1 to three abilities. Rolling dice and Point Buy are in the rules, but not in the app yet.';

  @override
  String get portraitChange => 'Change';

  @override
  String get portraitRemove => 'Remove';

  @override
  String get portraitLocalNote => 'The image stays on this device until you press Confirm.';

  @override
  String get portraitDeviceFull => 'There isn\'t enough space on this device to keep the image. Free up some space, or add the portrait after creating the character: on the sheet, gear > Edit.';

  @override
  String get portraitNotSent => 'Your character is safe, but the portrait change didn\'t get online. For now it stays on this device: check your connection and try again.';

  @override
  String get portraitWaiting => 'Portrait on its way online: for now you only see it on this device.';

  @override
  String get faqQ83 => 'How do I add a portrait to my character?';

  @override
  String get faqA83 => 'While creating it, in the Appearance step, or later from its sheet: tap the gear, then \"Edit\" and \"Upload a portrait\", pick the image and crop it to the frame. Use \"Change\" and \"Remove\", in the same place, whenever you like. During creation the image stays on your device and goes online only after \"Confirm\". Only you can see it, and it is deleted with the character. The app doesn\'t create images: it uses the ones you already have.';

  @override
  String creationSpellShowAll(int count) {
    return 'Show all and search ($count)';
  }

  @override
  String creationGearMore(int count) {
    return 'And $count more things';
  }

  @override
  String creationReadyMoveNote(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'CLS001_1': 'Bonus Action: more damage and Resistance to physical damage',
        'CLS001_3': 'Your Hit Point Die is the d12, the highest of all',
        'CLS002_1': 'Bonus Action: if they fail a D20 Test, they add 1d6',
        'CLS003_1': 'Up to three creatures: +1d4 to attack rolls and saving throws',
        'CLS005_2': 'Bonus Action: regain 1d10 + 1 HP',
        'CLS005_3': 'Enemies will have to get past you',
        'CLS006_2': 'Once per turn: 1d6 extra damage',
        'CLS006_3': 'Hiding takes your action: look for good cover',
        'CLS007_1': 'Without armor your AC becomes 13 + Dexterity',
        'CLS008_2': 'Add your Proficiency Bonus to Initiative',
        'CLS008_3': 'With no armor or shield your AC is 10 + Dexterity + Wisdom',
        'CLS009_2': 'Bonus Action: 5 HP to share out, back after a Long Rest',
        'CLS009_3': 'Instead of one attack: 1d10 damage in a cone or a line',
        'CLS010_1': 'Bonus Action: 1d6 extra damage each time you hit it',
        'CLS011_1': 'Bonus Action, 1 minute: DC +1 and Advantage on spell attacks',
        'CLS012_1': 'Without a spell slot: your AC becomes 13 + Dexterity',
        'CLS012_2': 'Bonus Action: 1d6 extra damage each time you hit it',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String sheetTabName(String tab) {
    String _temp0 = intl.Intl.selectLogic(
      tab,
      {
        'scheda': 'Sheet',
        'magia': 'Magic',
        'borsa': 'Bag',
        'privilegi': 'Features',
        'storia': 'Story',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get sheetMenu => 'Sheet menu';

  @override
  String get sheetDelete => 'Delete character';

  @override
  String sheetSpellOrigin(String origin) {
    String _temp0 = intl.Intl.selectLogic(
      origin,
      {
        'classe': 'Class',
        'sottoclasse': 'Subclass',
        'specie': 'Species',
        'supplica': 'Invocation',
        'privilegio': 'Feature',
        'talento': 'Feat',
        'aggiunto': 'Added by hand',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String sheetSpellLevel(int level) {
    return 'Level $level';
  }

  @override
  String sheetSpellLevelShort(int level) {
    return '$level';
  }

  @override
  String get sheetSpellGone => 'Spell not available';

  @override
  String sheetSpellGoneBody(String id) {
    return '$id: it isn\'t in your Library right now. It stays saved in the character.';
  }

  @override
  String sheetSpellState(String state) {
    String _temp0 = intl.Intl.selectLogic(
      state,
      {
        'book': 'In the book',
        'prepared': 'Prepared',
        'always': 'Always prepared',
        'cantrip': 'Known cantrip',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String sheetSpellGroup(String state) {
    String _temp0 = intl.Intl.selectLogic(
      state,
      {
        'book': 'In the book, not prepared today',
        'prepared': 'Prepared',
        'always': 'Always prepared',
        'cantrip': 'Known cantrips',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String sheetSpellView(String view) {
    String _temp0 = intl.Intl.selectLogic(
      view,
      {
        'prepared': 'Prepared',
        'book': 'In the book',
        'all': 'All',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get sheetSpellOriginTitle => 'Where from';

  @override
  String get sheetSpellOriginHint => 'The coloured label tells where each spell comes from.';

  @override
  String get sheetSpellFilterHint => 'Tap a label to see only those.';

  @override
  String get sheetSpellFilterEmpty => 'No spell with this label here.';

  @override
  String get sheetSpellsNone => 'This character doesn\'t cast spells. If it learns one from a feat or its species, you will find it here.';

  @override
  String get sheetSpellsEmpty => 'This character can cast spells, but none is saved yet.';

  @override
  String get sheetSpellsNoClass => 'This character has no class: it was made with the short form, before guided creation. To get spells and slots, create a new one from the Tavern.';

  @override
  String get sheetClassGone => 'This character\'s class isn\'t in your Library right now: slots and other numbers can\'t be worked out. Your choices stay saved.';

  @override
  String get sheetSlots => 'Spell slots';

  @override
  String get sheetSlotsPact => 'Spell slots, Pact Magic';

  @override
  String sheetSlotsSpoken(int count, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slots',
      one: '1 slot',
    );
    return '$_temp0 of level $level';
  }

  @override
  String sheetSlotsHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'pact': 'In total. They return after a Short or Long Rest.',
        'other': 'In total. They return after a Long Rest.',
      },
    );
    return '$_temp0';
  }

  @override
  String sheetSpellDc(int dc) {
    return 'DC $dc';
  }

  @override
  String sheetSpellAttack(String bonus) {
    return 'Attack $bonus';
  }

  @override
  String sheetSpellAbility(String ability, String who) {
    return '$ability: $who';
  }

  @override
  String get sheetSpellDcName => 'Your spell save DC';

  @override
  String get sheetSpellDcNote => 'The number enemies must reach on their saving throw to resist your spell.';

  @override
  String get sheetSpellAttackName => 'Spell attack';

  @override
  String get sheetSpellAttackNote => 'Added to the d20 when a spell calls for an attack roll.';

  @override
  String sheetWhyStep(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'spellBase': 'Base of every DC',
        'proficiencyBonus': 'Proficiency Bonus',
        'base': 'Base without armor',
        'hitDie': 'Hit Die at maximum',
        'laterDice': 'Hit Dice of the levels after the first',
        'laterFixed': 'Fixed value of levels without a saved roll',
        'expertise': 'Expertise: double proficiency',
        'thaumaturge': 'Thaumaturge: Wisdom, at least +1',
        'magician': 'Magician: Wisdom, at least +1',
        'passiveBase': 'Base of every passive check',
        'scoreStart': 'Starting score',
        'scoreMax': 'Maximum 20',
        'scoreFixed': 'Manual correction',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String get sheetMeaningTitle => 'What does it mean?';

  @override
  String get sheetMeaningState => 'The state';

  @override
  String get sheetMeaningOrigin => 'Where it comes from';

  @override
  String sheetMeaningStateBody(String state) {
    String _temp0 = intl.Intl.selectLogic(
      state,
      {
        'book': 'It is written in the spellbook. To cast it you must prepare it first.',
        'prepared': 'Ready to cast. You have a maximum number.',
        'always': 'Ready, and it doesn\'t count towards the maximum.',
        'cantrip': 'Cast it whenever you like, without a slot.',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String sheetMeaningOriginName(String origin) {
    String _temp0 = intl.Intl.selectLogic(
      origin,
      {
        'classe': 'From the class',
        'sottoclasse': 'From the subclass',
        'specie': 'From the species',
        'supplica': 'From an invocation',
        'privilegio': 'From a class feature',
        'talento': 'From a feat',
        'aggiunto': 'Added by hand',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String sheetMeaningOriginBody(String origin) {
    String _temp0 = intl.Intl.selectLogic(
      origin,
      {
        'classe': 'Chosen from your class list. They count towards the maximum.',
        'sottoclasse': 'Granted by the subclass. Always prepared.',
        'specie': 'Granted by species traits: the trait text tells how many times you can cast them without a slot.',
        'supplica': 'They follow the rule written in the invocation.',
        'privilegio': 'They follow the rule written in the feature.',
        'talento': 'For example Magic Initiate: once without a slot per Long Rest, or using slots.',
        'aggiunto': 'You added it from the Library: it isn\'t on your class list. It counts towards the maximum.',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get sheetMeaningNote => 'In the 2024 rules \"known\" applies only to cantrips: other spells are prepared. In 2014 the Warlock had known spells instead.';

  @override
  String get faqQ84 => 'Where do I find my character\'s spells?';

  @override
  String get faqA84 => 'On its sheet, in the \"Magic\" tab: cantrips, prepared, always prepared and, for those with a spellbook, the ones not prepared. The coloured label tells where each comes from (class, species, feat…); \"What does it mean?\" explains the words. Tap a spell to open its card. The slots shown are the totals: for now, keep track of used ones at the table.';

  @override
  String get sheetHpMax => 'Max HP';

  @override
  String get sheetProficiency => 'Proficiency Bonus';

  @override
  String get sheetProficiencyShort => 'Prof.';

  @override
  String sheetNumberNote(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'hp': 'These are your maximum Hit Points. For now, keep track of the remaining ones yourself.',
        'ac': 'The inventory does not say yet what you are wearing: the armor and shield you carry on you that give the highest AC are counted. Magic items and spells are not.',
        'initiative': 'Added to the d20 when combat starts.',
        'speed': 'How far you move in a turn. Spells and conditions can change it.',
        'pb': 'Added to checks, attacks and saving throws you are proficient in. It depends on the character\'s level.',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String sheetAbilityNote(int score, String mod) {
    return 'A score of $score gives a modifier of $mod: subtract 10, divide by 2 and round down.';
  }

  @override
  String get sheetSkills => 'Skills';

  @override
  String get sheetSaves => 'Saving Throws';

  @override
  String sheetSaveName(String name) {
    return 'Saving Throw: $name';
  }

  @override
  String get sheetAllChecks => 'All and saving throws';

  @override
  String get sheetAllChecksWide => 'All skills and saving throws';

  @override
  String get sheetChecksBack => 'Back to the sheet';

  @override
  String get sheetChecksHint => 'A check mark means proficiency, two mean Expertise. Tap a row to see where the number comes from.';

  @override
  String get sheetSkillNote => 'Added to the d20 when you make a check with this skill.';

  @override
  String get sheetSaveNote => 'Added to the d20 when you make this saving throw. Magic items are not counted.';

  @override
  String get sheetPassivePerception => 'Passive Perception';

  @override
  String get sheetPassiveNote => 'The DM uses it to know whether you notice something without rolling.';

  @override
  String sheetSense(String id) {
    String _temp0 = intl.Intl.selectLogic(
      id,
      {
        'darkvision': 'Darkvision',
        'tremorsense': 'Tremorsense',
        'truesight': 'Truesight',
        'other': '$id',
      },
    );
    return '$_temp0';
  }

  @override
  String get sheetSenses => 'Senses';

  @override
  String get sheetSensesFold => 'Senses, languages and resistances';

  @override
  String get sheetLanguagesResistances => 'Languages and resistances';

  @override
  String get sheetNoLanguages => 'No saved languages';

  @override
  String sheetResistances(String list) {
    return 'Resistance: $list';
  }

  @override
  String get sheetIncomplete => 'This character has no class or species: it was made with the short form. You see what is there; a dash marks what is missing.';

  @override
  String get sheetNumbersGone => 'This character\'s class or species is not in your Library right now: some numbers cannot be calculated. Your data stays saved.';

  @override
  String sheetWhyAbilityLevels(String name, int score, int level) {
    return '$name $score, for $level levels';
  }

  @override
  String sheetWhyLevel(String level) {
    return 'Level $level';
  }

  @override
  String get sheetFeaturesIncomplete => 'This character has no class or species saved yet: only the features that can be worked out appear here.';

  @override
  String sheetFeaturesGone(String codes) {
    return 'Not found in the Library: $codes. Their features can\'t be shown.';
  }

  @override
  String get sheetNoSubclass => 'Subclass not chosen yet: its features will appear here.';

  @override
  String sheetChosen(String names) {
    return 'Chosen: $names';
  }

  @override
  String sheetTraitOf(String species) {
    return 'Trait: $species';
  }

  @override
  String sheetFeatFrom(String source) {
    String _temp0 = intl.Intl.selectLogic(
      source,
      {
        'species': 'From species',
        'background': 'From background',
        'classFeature': 'From class',
        'other': 'Feat',
      },
    );
    return '$_temp0';
  }

  @override
  String get sheetStoryEmpty => 'Not written yet';

  @override
  String get sheetStoryNote => 'All optional: the words are yours. What you write is saved automatically.';

  @override
  String inventoryFilter(String filter) {
    String _temp0 = intl.Intl.selectLogic(
      filter,
      {
        'all': 'All',
        'person': 'On you',
        'consumables': 'Consumables',
        'containers': 'Containers',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get inventoryFilterEmpty => 'No items here.';

  @override
  String get inventoryAddItem => 'Add an item';

  @override
  String get inventoryOpen => 'Show contents';

  @override
  String get inventoryClose => 'Hide contents';

  @override
  String get bagCoins => 'Coins';

  @override
  String get bagCoinsHint => 'Tap to change them';

  @override
  String get bagWeight => 'Weight';

  @override
  String bagWeightValue(String load, String capacity) {
    return '$load / $capacity';
  }

  @override
  String get bagWeightHint => 'Only a warning: the DM decides';

  @override
  String get bagValue => 'Value';

  @override
  String get bagValueHint => 'Items and coins';

  @override
  String bagValueDetail(String coins, String items) {
    return 'Coins: $coins. Items: $items, at the rulebook price. Personal items have no price and don\'t count. What they sell for is up to the DM.';
  }

  @override
  String get faqQ85 => 'How do I change my character\'s story?';

  @override
  String get faqA85 => 'Open its sheet, \"Story\" tab, and write in the frames: appearance, traits, ideals, bonds, flaws, backstory, allies and alignment. It saves by itself when you pause. The app never writes for you.';

  @override
  String get sheetSpeciesAndFeats => 'Species and feats';

  @override
  String levelUpTitle(String name, int level) {
    return '$name reaches level $level';
  }

  @override
  String get levelUpOpen => 'Level up';

  @override
  String levelStepName(String step) {
    String _temp0 = intl.Intl.selectLogic(
      step,
      {
        'classe': 'Class',
        'hp': 'Hit Points',
        'news': 'New',
        'other': 'Confirm',
      },
    );
    return '$_temp0';
  }

  @override
  String levelStepNumbered(int n, String name) {
    return '$n. $name';
  }

  @override
  String levelStepSpoken(int n, String name) {
    return 'Step $n of 4: $name';
  }

  @override
  String get levelWhichClass => 'Which class?';

  @override
  String levelMoreSpells(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more spells',
      one: '1 more spell',
    );
    return '$_temp0';
  }

  @override
  String levelMoreCantrips(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more cantrips',
      one: '1 more cantrip',
    );
    return '$_temp0';
  }

  @override
  String levelMoreBook(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new spells in the book',
      one: '1 new spell in the book',
    );
    return '$_temp0';
  }

  @override
  String get levelMoreHp => 'Hit Points';

  @override
  String levelSpellsFromTo(String what, int from, int to) {
    String _temp0 = intl.Intl.selectLogic(
      what,
      {
        'cantrips': 'From $from to $to cantrips.',
        'book': 'From $from to $to in the book.',
        'other': 'From $from to $to prepared.',
      },
    );
    return '$_temp0';
  }

  @override
  String levelSpellMax(int level) {
    return 'Up to level $level.';
  }

  @override
  String levelHpAverage(int n) {
    return 'Average: $n';
  }

  @override
  String levelHpRoll(int sides) {
    return 'Roll 1d$sides';
  }

  @override
  String levelHpGain(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n Hit Points',
      one: '+1 Hit Point',
    );
    return '$_temp0';
  }

  @override
  String levelHpFromAverage(int n) {
    return '$n average';
  }

  @override
  String levelHpFromDie(int n) {
    return '$n from the die';
  }

  @override
  String levelHpFromCon(String n) {
    return '$n Constitution';
  }

  @override
  String levelHpFromOther(String n) {
    return '$n from species, class and feats';
  }

  @override
  String get levelHpMinimum => 'You always gain at least 1 Hit Point.';

  @override
  String levelHpFromTo(int from, int to) {
    return 'From $from to $to';
  }

  @override
  String get levelHpRollHint => 'Roll the Hit Die: the result becomes part of your Hit Points.';

  @override
  String levelHpRollReal(int sides) {
    return 'Enter your d$sides result';
  }

  @override
  String get levelHpChoose => 'Average or die: decide together at the table.';

  @override
  String get levelNewFeatures => 'New features';

  @override
  String get levelNothingNew => 'No new features at this level.';

  @override
  String get levelChoices => 'To choose';

  @override
  String get levelSubclass => 'Subclass';

  @override
  String levelIncreaseTitle(String name) {
    return '$name: scores';
  }

  @override
  String get levelIncreaseTwo => '+2 to one';

  @override
  String get levelIncreaseOneOne => '+1 to two';

  @override
  String levelScoreFromTo(int from, int to) {
    return 'from $from to $to';
  }

  @override
  String get levelScoreMax => 'already at the maximum';

  @override
  String levelSpellsTitle(String name) {
    return '$name: spells';
  }

  @override
  String get levelSwapTitle => 'Want to change something?';

  @override
  String levelSwap(String what) {
    String _temp0 = intl.Intl.selectLogic(
      what,
      {
        'cantrips': 'Replace a cantrip',
        'other': 'Replace a spell',
      },
    );
    return '$_temp0';
  }

  @override
  String levelSwapFeature(String name) {
    return 'Replace: $name';
  }

  @override
  String get levelOptional => 'Optional';

  @override
  String get levelSwapOut => 'Which one do you give up?';

  @override
  String get levelSwapIn => 'Which one do you take instead?';

  @override
  String levelSwapDone(String from, String to) {
    return '$from → $to';
  }

  @override
  String levelSwapHalf(String from) {
    return 'You give up $from: choose what to take instead.';
  }

  @override
  String levelMissing(String what) {
    return 'To complete: $what.';
  }

  @override
  String get levelTableWhat => 'What changes';

  @override
  String get levelTableBefore => 'Before';

  @override
  String get levelTableAfter => 'After';

  @override
  String levelRow(String row) {
    String _temp0 = intl.Intl.selectLogic(
      row,
      {
        'level': 'Level',
        'hp': 'Hit Points',
        'hitDice': 'Hit Dice',
        'cantrips': 'Cantrips',
        'prepared': 'Prepared spells',
        'book': 'Spells in the book',
        'pact': 'Pact slots',
        'slots': 'Spell slots',
        'proficiency': 'Proficiency',
        'dc': 'Spell save DC',
        'ac': 'Armor Class',
        'initiative': 'Initiative',
        'speed': 'Speed',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String levelSlotsOf(int count, int level) {
    return '$count of level $level';
  }

  @override
  String get levelYourChoices => 'Your choices';

  @override
  String get levelUndoHint => 'After confirming you can still undo: right away from the next page, or later from the sheet, with the gear > Edit, on this device.';

  @override
  String levelDoneTitle(int level) {
    return 'Level $level';
  }

  @override
  String levelDoneLine(String name) {
    return '$name\'s lantern shines brighter.';
  }

  @override
  String levelDoneHp(String n) {
    return '$n HP';
  }

  @override
  String get levelBackToSheet => 'Back to the sheet';

  @override
  String get levelUndo => 'Undo the level up';

  @override
  String get levelUndone => 'Level up undone: the character is back to the previous level.';

  @override
  String levelBlocked(String why) {
    String _temp0 = intl.Intl.selectLogic(
      why,
      {
        'max': 'This character is already at level 20, the maximum.',
        'none': 'Leveling up needs a class: this character has none saved.',
        'many': 'For now you can only level up with a single class.',
        'readonly': 'This character was saved by a newer version: update the app to level up.',
        'invalid': 'The leveled-up character exceeds an app limit: check your choices.',
        'other': 'This character\'s class is not in your Library: without its data I cannot work out the new level.',
      },
    );
    return '$_temp0';
  }

  @override
  String get faqQ86 => 'How do I level up my character?';

  @override
  String get faqA86 => 'Open the sheet and tap the arrow at the top. In four steps the app lets you choose Hit Points (average or die), features, feats and new spells, then shows what changes before you confirm. If you made a mistake, tap \"Undo the level up\" on the final page, or later gear > Edit > \"Undo the last level up\". For now it works with a single class.';

  @override
  String get portraitRemoveTitle => 'Remove the portrait?';

  @override
  String portraitRemoveBody(String name) {
    return 'The portrait of $name will be deleted and the class symbol will take its place. This can\'t be undone, but you can upload another one whenever you like.';
  }

  @override
  String get portraitNow => 'The portrait changes right away, even without tapping \"Save\".';

  @override
  String imageOpenLarge(String name) {
    return '$name: open full size';
  }

  @override
  String get imageClose => 'Close the image';

  @override
  String get faqQ87 => 'Can I see a portrait larger?';

  @override
  String get faqA87 => 'Yes: tap the portrait on the character sheet or in Edit, or your photo in Tower (Settings) > Profile. Zoom with two fingers, the mouse wheel or a double tap. To close, tap the X or outside the image.';

  @override
  String get libraryAddNoCharacters => 'To add an entry you need a character: create one in the Tavern (Characters).';

  @override
  String libraryPlace(String place) {
    String _temp0 = intl.Intl.selectLogic(
      place,
      {
        'cantrips': 'Cantrips',
        'prepared': 'Prepared',
        'book': 'Spellbook',
        'feat': 'Feats',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String libraryAdded(String entry, String name, String place) {
    String _temp0 = intl.Intl.selectLogic(
      place,
      {
        'cantrips': 'among the cantrips',
        'prepared': 'among the prepared spells',
        'book': 'in the spellbook',
        'feat': 'among the feats',
        'other': '',
      },
    );
    return '$entry: added to $name, $_temp0.';
  }

  @override
  String libraryAlready(String name, String place) {
    String _temp0 = intl.Intl.selectLogic(
      place,
      {
        'cantrips': 'among the cantrips',
        'prepared': 'among the prepared spells',
        'book': 'in the spellbook',
        'feat': 'among the feats',
        'other': '',
      },
    );
    return '$name already has it $_temp0.';
  }

  @override
  String libraryWarning(String code, String cls, int n, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'level $max',
      zero: 'cantrips only',
    );
    String _temp1 = intl.Intl.selectLogic(
      code,
      {
        'noClass': 'This character has no saved class: the app can\'t check list, number and level.',
        'noMagic': 'By the rules the $cls class doesn\'t cast spells.',
        'offList': 'It isn\'t on the $cls spell list.',
        'tooHigh': 'It\'s a level $n spell: the $cls class for now reaches $_temp0.',
        'over': 'You would have $n: the $cls maximum at this level is $max.',
        'notInBook': 'It isn\'t in the spellbook: usually you only prepare those written there.',
        'prerequisite': 'The character doesn\'t meet the prerequisites written in the feat.',
        'other': '',
      },
    );
    return '$_temp1';
  }

  @override
  String get libraryWarnFree => 'You can add it anyway: it\'s up to you and the DM.';

  @override
  String get libraryAddAnyway => 'Add anyway';

  @override
  String libraryFull(String name) {
    return 'No room left: $name already has the highest number of entries the app can save. Remove one from the sheet and try again.';
  }

  @override
  String libraryRemoveFrom(String place) {
    String _temp0 = intl.Intl.selectLogic(
      place,
      {
        'cantrips': 'Remove from cantrips',
        'prepared': 'Remove from prepared',
        'book': 'Remove from the spellbook',
        'feat': 'Remove the feat',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String libraryRemoved(String entry, String name) {
    return '$entry: removed from $name\'s sheet.';
  }

  @override
  String get levelUndoLast => 'Undo the last level up';

  @override
  String levelUndoAsk(String name, int level) {
    return '$name goes back to level $level. Here is what changes:';
  }

  @override
  String get levelTableNow => 'Now';

  @override
  String get levelUndoOut => 'Going away:';

  @override
  String get levelUndoBack => 'Coming back:';

  @override
  String get levelUndoKeeps => 'Bag, coins, story, portrait and what you added after levelling up stay as they are.';

  @override
  String get levelUndoNotHere => 'The last level up can only be undone on the device where you did it and until you sign out: there is no copy here of how it was before.';

  @override
  String get homeProfileTitle => 'Your hero';

  @override
  String get homeOpenSheet => 'Open the sheet';

  @override
  String get homeChooseActive => 'Choose the active character';

  @override
  String get homeCreateFirst => 'You have no character yet: create one in the Tavern and you\'ll find it here, with hit points and level.';

  @override
  String get homeGoTavern => 'Go to the Tavern';

  @override
  String homeLevel(int n) {
    return 'Level $n';
  }

  @override
  String homeHp(int n) {
    return 'HP $n';
  }

  @override
  String levelUndoStay(int level) {
    return 'Stay at level $level';
  }

  @override
  String get faqQ88 => 'How do I add a spell or a feat to a character?';

  @override
  String get faqA88 => 'Open the entry in the Library and tap \"Add to character\": choose the character and, if needed, where to put it. The app warns you if it isn\'t on the class list, is too high level or goes over the number, but it\'s up to you and the DM. Feats with choices are taken when levelling up, so the button isn\'t there. To remove a spell, tap it in the sheet\'s Magic tab; an added feat is removed from the Features tab.';

  @override
  String get faqQ89 => 'Why can\'t I undo the last level up?';

  @override
  String get faqA89 => 'How the character was before levelling up is kept only on the device where you did it, until you sign out. On another phone or computer, or after another change to the class, the app can\'t go back without risking mistakes, so it doesn\'t offer it. Only the last level up can be undone, once.';

  @override
  String sheetMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(
      mode,
      {
        'battle': 'Battle',
        'other': 'Explore',
      },
    );
    return '$_temp0';
  }

  @override
  String get attackTitle => 'Attacks';

  @override
  String get attackUnarmed => 'Unarmed Strike';

  @override
  String attackTimes(int n) {
    return '$n beams';
  }

  @override
  String attackEach(String damage) {
    return '$damage per beam';
  }

  @override
  String attackTwoHands(String dice) {
    return 'two-handed $dice';
  }

  @override
  String attackRange(String range) {
    return 'range $range';
  }

  @override
  String attackDc(int dc, String ability) {
    return 'DC $dc, $ability saving throw';
  }

  @override
  String attackTrouble(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'heavyWeapon': 'Disadvantage: heavy weapon and a score below 13',
        'untrainedArmor': 'Disadvantage: armor without training',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get attackNoSpells => 'You can\'t cast spells while wearing armor without training.';

  @override
  String attackExtra(String code, String push, int n) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'agonizingBlast': '+$n to each damage roll, already counted',
        'eldritchSpear': 'longer range, already counted',
        'repellingBlast': 'if you hit a Large or smaller creature you can push it $push',
        'pactOfTheBlade': 'you can deal Necrotic, Psychic or Radiant damage instead of the weapon\'s type',
        'eldritchSmite': 'once per turn when you hit, you can expend a pact slot to deal ${n}d8 Force damage and knock a Huge or smaller target Prone',
        'lifedrinker': 'once per turn when you hit, an extra 1d6 Necrotic, Psychic or Radiant damage, and you can expend a Hit Die to heal',
        'damageDieMinimum': 'with two hands, a 1 or 2 on a damage die counts as 3. With real dice count it yourself',
        'lightExtraAttackModifier': 'the extra attack with a Light weapon keeps the +$n to damage',
        'lightNoModifier': 'On the extra attack with a Light weapon don\'t add the +$n to damage',
        'rollWeaponDamageTwice': 'once per turn when you hit, roll the weapon\'s damage dice twice and use either result',
        'punchAndGrab': 'once per turn when you hit with the Attack action, you can deal damage and grapple',
        'overwhelmingStrike': 'you ignore Resistance to Bludgeoning, Piercing and Slashing damage. On a natural 20 you can deal $n extra damage',
        'peerlessAim': 'when you miss you can hit instead, once until the start of your next turn',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String attackPerAction(int n) {
    return '$n attacks per action';
  }

  @override
  String attackBinding(String name, String target) {
    return '$name: $target';
  }

  @override
  String get attackBindMissing => 'choose';

  @override
  String get attackBindNone => 'None of these';

  @override
  String attackBindAsk(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'weapon': 'Which weapon is bound to the pact? It uses Charisma when higher.',
        'other': 'Which cantrip is it bound to?',
      },
    );
    return '$_temp0';
  }

  @override
  String attackDcShort(int dc, String ability) {
    return 'DC $dc $ability';
  }

  @override
  String attackDiceChip(String mode) {
    String _temp0 = intl.Intl.selectLogic(
      mode,
      {
        'manual': 'Real dice',
        'other': 'In-app dice',
      },
    );
    return '$_temp0';
  }

  @override
  String get sheetProficiencyWide => 'Proficiency';

  @override
  String get prepareChange => 'Change';

  @override
  String get checkAutoFail => 'With the active conditions this saving throw fails automatically.';

  @override
  String get checkDmDecides => 'The DM decides whether it is enough.';

  @override
  String inventoryHealing(String dice) {
    return 'Restores $dice HP';
  }

  @override
  String get attackNote => 'Level, abilities, proficiencies, and the Library\'s invocations and feats are counted. Masteries and magic items aren\'t yet: add them yourself.';

  @override
  String get attackNone => 'Attacks need a class that is in the Library.';

  @override
  String get attackHands => 'How do you hold it?';

  @override
  String get attackOneHand => 'One hand';

  @override
  String get attackBothHands => 'Two hands';

  @override
  String attackDiceMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(
      mode,
      {
        'manual': 'Real dice: you enter the results. Change it in Tower, Gameplay.',
        'other': 'The app rolls. Change it in Tower, Gameplay.',
      },
    );
    return '$_temp0';
  }

  @override
  String itemWear(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'weapon': 'Wield',
        'other': 'Wear',
      },
    );
    return '$_temp0';
  }

  @override
  String itemUnwear(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'weapon': 'Put away',
        'other': 'Take off',
      },
    );
    return '$_temp0';
  }

  @override
  String itemWorn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'weapon': 'In hand',
        'other': 'Worn',
      },
    );
    return '$_temp0';
  }

  @override
  String itemWearTime(int min) {
    String _temp0 = intl.Intl.pluralLogic(
      min,
      locale: localeName,
      other: 'It takes $min minutes.',
      one: 'It takes 1 minute.',
      zero: 'It takes the Utilize action.',
    );
    return '$_temp0';
  }

  @override
  String itemUntrained(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'shield': 'You lack shield training: your AC doesn\'t increase.',
        'other': 'You lack training with this armor: disadvantage on Strength and Dexterity checks, saves and attacks, and no spellcasting.',
      },
    );
    return '$_temp0';
  }

  @override
  String get sheetAcChosen => 'The armor and shield you marked as worn in the Bag are counted. Magic items and spells aren\'t.';

  @override
  String get prepareOpen => 'Change prepared spells';

  @override
  String get prepareTitle => 'What do you prepare?';

  @override
  String prepareCount(int n, int max) {
    return '$n of $max';
  }

  @override
  String prepareFrom(String book) {
    String _temp0 = intl.Intl.selectLogic(
      book,
      {
        'yes': 'Choose from your spellbook.',
        'other': 'Choose from your class list.',
      },
    );
    return '$_temp0 Always-prepared spells aren\'t listed and don\'t count.';
  }

  @override
  String prepareWhen(String when) {
    String _temp0 = intl.Intl.selectLogic(
      when,
      {
        'levelUp': 'Normally you replace one when you gain a level.',
        'restOne': 'Normally you replace one after a Long Rest.',
        'other': 'Normally you change them when you finish a Long Rest.',
      },
    );
    return '$_temp0';
  }

  @override
  String get prepareOver => 'That\'s more than the maximum. You can still save: the DM decides.';

  @override
  String get prepareEmpty => 'The spellbook is empty: add spells from the Library.';

  @override
  String get prepareDone => 'Prepared spells updated.';

  @override
  String get prepareLimit => 'Too many to save: the app limit is 40.';

  @override
  String get faqQ90 => 'How do I tell the app which armor I\'m wearing?';

  @override
  String get faqA90 => 'In the Bag tap the armor or shield, then \"Wear\": from then on Armor Class counts only what you marked, even if it\'s lower. Weapons are wielded the same way and go to the top of the attacks. Until you mark anything, the app picks the armor on you with the highest AC.';

  @override
  String get faqQ91 => 'What is in Battle?';

  @override
  String get faqA91 => 'In the Sheet tab tap \"Battle\": you\'ll find the weapons on you, damaging cantrips and the Unarmed Strike, with the bonus or DC already worked out. \"Roll\" uses the dice chosen in Tower > Gameplay, real or in-app, and doesn\'t remove anyone\'s Hit Points: you read the result at the table. Invocations and Library feats that change your attacks are counted; masteries and magic items aren\'t yet.';

  @override
  String get faqQ93 => 'How do I roll a skill or a saving throw?';

  @override
  String get faqA93 => 'In the Sheet tab tap its name: you see where the number comes from and, below, \"Roll\". It also works for abilities and Initiative. The app uses the dice chosen in Tower > Gameplay and shows the total: the DM decides whether it is enough.';

  @override
  String get faqQ92 => 'When can I change my prepared spells?';

  @override
  String get faqA92 => 'Whenever you like, from Magic > \"Change\", next to \"Prepared\". The app reminds you of your class rule (after a Long Rest or when you level up) and how many you can have, but never blocks you: the DM decides. After saving you can undo.';

  @override
  String playUndo(String label) {
    return 'Undo: $label';
  }

  @override
  String get playHp => 'Hit Points';

  @override
  String get playTemp => 'Temporary HP';

  @override
  String get playTempShort => 'temp';

  @override
  String playHpOf(int max) {
    return '$max HP';
  }

  @override
  String playHpSpoken(int now, int max) {
    return '$now Hit Points of $max';
  }

  @override
  String get playHpUnknown => 'Hit Points: can\'t be calculated';

  @override
  String playTempSpoken(int n) {
    return '$n Temporary Hit Points';
  }

  @override
  String playAmountTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'damage': 'How much damage?',
        'heal': 'How many HP regained?',
        'temp': 'How many Temporary HP?',
        'other': 'How many Temporary HP to remove?',
      },
    );
    return '$_temp0';
  }

  @override
  String playAmountConfirm(String kind, int n) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'damage': 'Lose $n HP',
        'heal': 'Regain $n HP',
        'temp': 'Set $n',
        'other': 'Remove $n',
      },
    );
    return '$_temp0';
  }

  @override
  String playDid(String kind, int n) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'damage': '$n damage',
        'heal': '$n HP regained',
        'temp': '$n Temporary HP',
        'other': '$n Temporary HP removed',
      },
    );
    return '$_temp0';
  }

  @override
  String get playPadBack => 'Delete the last digit';

  @override
  String get playTypesAll => 'Other types';

  @override
  String playResisted(String type, int n, int half) {
    return 'You have Resistance to $type: $n damage becomes $half. If the DM rules otherwise, clear the type.';
  }

  @override
  String get playCritical => 'It was a Critical Hit (counts as two failures)';

  @override
  String playTempKeeps(int n) {
    return 'You already have $n Temporary HP: they don\'t add up, the higher value stays.';
  }

  @override
  String playConcentrationWarning(String spell, int dc) {
    return 'You are Concentrating on $spell: after the damage roll Constitution, DC $dc.';
  }

  @override
  String get playConcentrationTitle => 'Concentration';

  @override
  String playConcentrationAsk(String spell, int dc, String bonus, String adv) {
    String _temp0 = intl.Intl.selectLogic(
      adv,
      {
        'yes': 'Roll Constitution with Advantage (Eldritch Mind) against DC $dc: d20 $bonus. If you fail, $spell ends.',
        'other': 'Roll Constitution against DC $dc: d20 $bonus. If you fail, $spell ends.',
      },
    );
    return '$_temp0';
  }

  @override
  String get playLater => 'Not now';

  @override
  String get playConcentrationKept => 'Concentration kept';

  @override
  String get playConcentrationLost => 'Concentration lost';

  @override
  String playConcentrationResult(String roll, int dc, String spell, String kept) {
    String _temp0 = intl.Intl.selectLogic(
      kept,
      {
        'kept': '$roll against DC $dc. $spell stays active.',
        'other': '$roll against DC $dc. $spell ends.',
      },
    );
    return '$_temp0';
  }

  @override
  String get playConcentrationLostLabel => 'Concentration lost';

  @override
  String get playConcentrationEndLabel => 'Concentration ended';

  @override
  String playConcentrationOn(String spell) {
    return 'Concentrating on $spell';
  }

  @override
  String get playEnd => 'End';

  @override
  String get playClose => 'Close';

  @override
  String get playDeathTitle => 'Death Saving Throws';

  @override
  String get playDeathOk => 'Successes';

  @override
  String get playDeathFail => 'Failures';

  @override
  String get playDeathMarksLabel => 'Death Saving Throws';

  @override
  String get playDeathLabel => 'Death Saving Throw';

  @override
  String get playDeathOnlyDown => 'They light up only at 0 HP.';

  @override
  String get playDeathHint => 'Death Saving Throws appear here only when you are at 0 HP.';

  @override
  String get playDeathRoll => 'Roll the d20';

  @override
  String get playHealed => 'I was healed';

  @override
  String playDownTitle(String name) {
    return '$name is down';
  }

  @override
  String playDeadTitle(String name) {
    return '$name is dead';
  }

  @override
  String playDownBody(String state) {
    String _temp0 = intl.Intl.selectLogic(
      state,
      {
        'stable': 'Three successes: you are Stable. You stay at 0 Hit Points and Unconscious until healed.',
        'dead': 'Three failures. What happens now is up to the DM.',
        'other': '0 Hit Points. At the start of each of your turns roll a d20.',
      },
    );
    return '$_temp0';
  }

  @override
  String get playInstantDeath => 'The damage left after 0 equals or exceeds your Hit Point maximum: by the rules it is instant death. The DM decides.';

  @override
  String get playRevived => 'Natural 20! You regain 1 Hit Point.';

  @override
  String get playEndurance => 'Relentless Endurance: stay at 1 HP';

  @override
  String get playDownOpen => 'Roll a Death Save';

  @override
  String playLeftOf(int n, int max) {
    return '$n of $max left';
  }

  @override
  String playOf(int max) {
    return 'of $max';
  }

  @override
  String get playCountLess => 'One less';

  @override
  String get playCountMore => 'One more';

  @override
  String playSlotGroup(String kind, int level) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'pact': 'Pact, level $level',
        'other': 'Slots, level $level',
      },
    );
    return '$_temp0';
  }

  @override
  String get playSlotsAsk => 'How many slots are left?';

  @override
  String get playSlotsLabel => 'spell slots';

  @override
  String playSlotsHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'pact': 'They return on a Short or Long Rest.',
        'both': 'Pact slots return on a Short or Long Rest, the others on a Long Rest.',
        'other': 'They return on a Long Rest.',
      },
    );
    return '$_temp0 Tap to adjust.';
  }

  @override
  String get playConditionsTitle => 'Active conditions';

  @override
  String get playConditionsPopup => 'Conditions';

  @override
  String get playConditionsNone => 'No conditions.';

  @override
  String get playConditionAdd => 'Add condition';

  @override
  String playExhaustion(int level) {
    return 'Exhaustion $level';
  }

  @override
  String playExhaustionEffect(int n) {
    return '−$n to every d20, Speed reduced';
  }

  @override
  String get playExhaustionAsk => 'What level are you at? At 6 you die.';

  @override
  String get playChangeLevel => 'Change';

  @override
  String get playDuration => 'Duration';

  @override
  String get playDurationHint => 'Optional, e.g. 1 minute';

  @override
  String get playApply => 'Apply';

  @override
  String get playCast => 'Cast';

  @override
  String get playCastHow => 'With which slot?';

  @override
  String get playCastNote => 'Atlas suggests, you confirm.';

  @override
  String playWaySlot(String slot, int n) {
    return '$slot ($n left)';
  }

  @override
  String playWayUse(String name, int n) {
    return '$name, no slot ($n left)';
  }

  @override
  String get playWayFree => 'No slot';

  @override
  String get playWayRitual => 'As a Ritual (10 more minutes)';

  @override
  String playCastNone(String why) {
    String _temp0 = intl.Intl.selectLogic(
      why,
      {
        'book': 'It is in the book but not prepared today: change it from the prepared spells button.',
        'other': 'You have no slots left for this spell. They return with a rest.',
      },
    );
    return '$_temp0';
  }

  @override
  String playCastMoves(String spell) {
    return 'You are already maintaining $spell: casting this moves your Concentration here.';
  }

  @override
  String playCastDone(String name, String how) {
    String _temp0 = intl.Intl.selectLogic(
      how,
      {
        'slot': '$name: one slot spent.',
        'use': '$name: one use spent.',
        'ritual': '$name cast as a Ritual: no slot spent.',
        'other': '$name cast: no slot spent.',
      },
    );
    return '$_temp0';
  }

  @override
  String playUseDetail(int max, String short) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max uses',
      one: '1 use',
    );
    String _temp1 = intl.Intl.selectLogic(
      short,
      {
        'all': 'back with a Short or Long Rest',
        'one': 'one back with a Short Rest, all with a Long Rest',
        'other': 'back with a Long Rest',
      },
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get playUsesAsk => 'How many uses are left?';

  @override
  String get playPoolAsk => 'How many points do you spend?';

  @override
  String playUseHealed(String name, int n) {
    return '$name, $n HP';
  }

  @override
  String get playUses => 'Feature uses';

  @override
  String get playOtherUses => 'Other uses';

  @override
  String playRecoveryAsk(int budget, int left) {
    return 'Choose the slots to regain: $budget levels in total, $left left. Used at the end of a Short Rest.';
  }

  @override
  String get playRecoveryNone => 'You have no spent slots to regain.';

  @override
  String get playInspiration => 'Heroic Inspiration';

  @override
  String get playInspirationShort => 'Inspiration';

  @override
  String playInspirationSpoken(String on) {
    String _temp0 = intl.Intl.selectLogic(
      on,
      {
        'yes': 'Heroic Inspiration: you have it',
        'other': 'Heroic Inspiration: you don\'t have it',
      },
    );
    return '$_temp0';
  }

  @override
  String get playRestTitle => 'Rest';

  @override
  String get playRestRestores => 'Restores';

  @override
  String playRestAll(String what) {
    return 'All: $what';
  }

  @override
  String get playRestNothing => 'You are already at full: nothing to restore.';

  @override
  String get playHitDice => 'Hit Dice';

  @override
  String get playRestItems => 'Items';

  @override
  String get playRestExhaustion => 'Goes down 1 level';

  @override
  String get playRestInspiration => 'You gain it by finishing the rest';

  @override
  String get playRestEnds => 'These end';

  @override
  String get playRestDown => 'You are at 0 Hit Points: you need at least 1 to start a rest.';

  @override
  String playRestStart(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'long': 'Start Long Rest',
        'other': 'Start Short Rest',
      },
    );
    return '$_temp0';
  }

  @override
  String playRestNote(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'long': 'At least 8 hours, 6 of them asleep. Conditions stay: the table decides when they end. You can undo.',
        'other': 'At least 1 hour. You can undo.',
      },
    );
    return '$_temp0';
  }

  @override
  String get playRation => 'Use 1 ration';

  @override
  String get playOptional => 'Optional';

  @override
  String get playDiceTitle => 'Spend Hit Dice for HP';

  @override
  String playDiceNote(String con) {
    return 'Each die: result $con from Constitution, at least 1. It takes an hour of rest.';
  }

  @override
  String playDieLabel(int die, int n) {
    return '1d$die, $n HP';
  }

  @override
  String get playRestDawnNote => '\"It\'s dawn\" recharges only the items that return at dawn.';

  @override
  String playPotion(String name, int n) {
    return '$name regains $n Hit Points.';
  }

  @override
  String playAttackState(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'disadvantage': 'Disadvantage from conditions',
        'advantage': 'Advantage from conditions',
        'noActions': 'A condition keeps you from acting',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String playAttackExhaustion(int n) {
    return 'Exhaustion: $n to the d20, already counted';
  }

  @override
  String playSpeedNow(String now, String base) {
    return 'Now $now because of conditions or Exhaustion, instead of $base.';
  }

  @override
  String get playHpNote => 'These are your maximum Hit Points. Track the current ones with − and +.';

  @override
  String get pdfTitle => 'Sheet as PDF';

  @override
  String pdfSubtitle(Object name) {
    return '$name, paper style with the 2024 rules';
  }

  @override
  String get pdfFooter => 'AtlasLantern, 2024 rules';

  @override
  String pdfPage(Object n) {
    return 'Page $n';
  }

  @override
  String get pdfName => 'Character name';

  @override
  String get pdfClass => 'Class and level';

  @override
  String get pdfBackground => 'Background';

  @override
  String get pdfPlayer => 'Player';

  @override
  String get pdfSpecies => 'Species';

  @override
  String get pdfXp => 'Experience points';

  @override
  String get pdfScore => 'Score';

  @override
  String get pdfSave => 'Saving throw';

  @override
  String get pdfProficiency => 'Proficiency Bonus';

  @override
  String get pdfHp => 'Current Hit Points';

  @override
  String pdfHpMax(Object n) {
    return 'Maximum: $n';
  }

  @override
  String get pdfHpTemp => 'Temporary Hit Points';

  @override
  String get pdfDeath => 'Death saves';

  @override
  String get pdfWeapons => 'Weapons';

  @override
  String get pdfWeaponName => 'Name';

  @override
  String get pdfWeaponBonus => 'Bonus';

  @override
  String get pdfEquipment => 'Equipment';

  @override
  String get pdfFeatures => 'Features and traits';

  @override
  String get pdfFeats => 'Feats';

  @override
  String get pdfProficiencies => 'Languages and proficiencies';

  @override
  String pdfResistances(Object list) {
    return 'resistance: $list';
  }

  @override
  String get pdfMoreFeatures => 'More features and traits';

  @override
  String get pdfTreasure => 'Treasure';

  @override
  String get pdfLoad => 'Total weight';

  @override
  String get pdfQuantity => 'Quantity';

  @override
  String get pdfPlace => 'Where';

  @override
  String get pdfWeight => 'Weight';

  @override
  String get pdfConcentration => 'Concentrating on';

  @override
  String get pdfReadySpells => 'Ready spells';

  @override
  String get pdfFamiliar => 'Familiar';

  @override
  String get pdfRituals => 'Rituals';

  @override
  String get pdfModifier => 'Modifier';

  @override
  String get pdfDc => 'DC';

  @override
  String get pdfAttack => 'Attack';

  @override
  String get pdfPactSlots => 'Pact slots';

  @override
  String get pdfTotal => 'Total';

  @override
  String get pdfSlots => 'Spell slots: write the total, mark the ones used';

  @override
  String get pdfColLevel => 'Lvl';

  @override
  String get pdfColTime => 'Time';

  @override
  String get pdfColRoll => 'Roll';

  @override
  String get pdfColEffect => 'Damage and effect';

  @override
  String get pdfColComponents => 'Comp.';

  @override
  String get pdfColSource => 'Source';

  @override
  String get pdfCantrip => 'C';

  @override
  String get pdfTempShort => 'temporary HP';

  @override
  String get pdfRangeSelf => 'Self';

  @override
  String get pdfSpellTable => 'Cantrips and ready spells';

  @override
  String get pdfBookOnly => 'In the book, not ready';

  @override
  String get pdfLegend => 'Key';

  @override
  String get pdfLegendText => 'C (level) cantrip. C (column) concentration. R ritual. Components: V verbal, S somatic, M material. Roll: +7 is the attack bonus, WIS 15 is the saving throw with its DC. Damage at the spell\'s base level.';

  @override
  String get pdfInclude => 'What to include';

  @override
  String pdfPart(String part) {
    String _temp0 = intl.Intl.selectLogic(
      part,
      {
        'sheet': 'Main sheet',
        'story': 'Appearance and story',
        'spells': 'Spells',
        'bag': 'Full bag',
        'blank': 'Blank rows for new spells',
        'other': '$part',
      },
    );
    return '$_temp0';
  }

  @override
  String pdfSheetName(String part) {
    String _temp0 = intl.Intl.selectLogic(
      part,
      {
        'sheet': 'Sheet',
        'story': 'Story',
        'spells': 'Spells',
        'bag': 'Bag',
        'other': '$part',
      },
    );
    return '$_temp0';
  }

  @override
  String get pdfColor => 'In color';

  @override
  String get pdfMono => 'Black and white';

  @override
  String get pdfBlankNote => 'Blank rows are left free to write by hand.';

  @override
  String get pdfNothing => 'Choose at least one page.';

  @override
  String get pdfTapNote => 'Tap a page to see it large.';

  @override
  String get pdfDownload => 'Download the PDF';

  @override
  String get pdfBusy => 'Preparing the PDF…';

  @override
  String get pdfPrint => 'Print';

  @override
  String get pdfReady => 'The PDF is ready';

  @override
  String get pdfPrintNote => 'It opens in another browser tab: choose Print there.';

  @override
  String get pdfOpen => 'Open';

  @override
  String pdfSaved(Object file) {
    return 'Saved: $file';
  }

  @override
  String get pdfOnlySite => 'The file can\'t be saved on this device. Open AtlasLantern in the browser and download the PDF there.';

  @override
  String get pdfFailed => 'The PDF couldn\'t be prepared. Try again, perhaps with fewer pages: the character hasn\'t changed.';

  @override
  String get faqQ94 => 'Can I print the sheet?';

  @override
  String get faqA94 => 'Yes: the sheet\'s gear > Sheet as PDF. Choose the pages, in color or black and white, then download or print. Current Hit Points and used slots are left blank to mark in pencil. A text too long for its box ends with \"…\". The text in the PDF can\'t be selected.';
}
