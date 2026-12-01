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
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLanguageSubtitle => 'Scegli la lingua delle tue pergamene';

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
