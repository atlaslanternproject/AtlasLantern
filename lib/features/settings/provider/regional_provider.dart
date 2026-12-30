// Stato delle preferenze regionali (unità e formato data), salvate sul dispositivo
// (chiave regional.v1) e lette in main.dart PRIMA di aprire l'app, come la lingua.
// [atlasFormatsProvider]: il formattatore UNICO che le pagine usano per date,
// distanze e pesi (core/format/atlas_formats.dart) con le scelte dell'utente.
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/format/atlas_formats.dart';
import '../data/local_settings_storage.dart';
import '../domain/regional_settings.dart';
import 'language_provider.dart';
import 'settings_provider.dart';

/// Chiave del salvataggio (non cambiarla: si perderebbero le scelte).
const String regionalStorageKey = 'regional.v1';

Future<RegionalSettings> loadSavedRegional(LocalSettingsStorage storage) async {
  final raw = await storage.readString(regionalStorageKey);
  if (raw == null) return const RegionalSettings();
  try {
    return RegionalSettings.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  } on FormatException {
    return const RegionalSettings();
  }
}

final initialRegionalProvider = Provider<RegionalSettings>((ref) => const RegionalSettings());

final regionalProvider = NotifierProvider<RegionalController, RegionalSettings>(
  RegionalController.new,
);

class RegionalController extends Notifier<RegionalSettings> {
  @override
  RegionalSettings build() => ref.read(initialRegionalProvider);

  Future<void> update(RegionalSettings value) async {
    state = value;
    await ref
        .read(localSettingsStorageProvider)
        .writeString(regionalStorageKey, jsonEncode(value.toMap()));
  }
}

/// Formati con le scelte dell'utente e la lingua dell'app.
class AtlasFormats {
  const AtlasFormats(this.settings, this.locale);
  final RegionalSettings settings;
  final String locale;

  String date(DateTime d) => formatDate(d, format: settings.dateFormat);
  String dateTime(DateTime d) => formatDateTime(d, format: settings.dateFormat);
  String length(double feet) =>
      formatLength(feet, unit: settings.lengthUnit, locale: locale);
  String miles(double miles, {double? km}) => formatMiles(miles, unit: settings.lengthUnit, locale: locale, km: km);
  String weight(double pounds) =>
      formatWeight(pounds, unit: settings.weightUnit, locale: locale);
  String number(double value) => formatNumber(value, locale: locale);
  String travelSpeed(double mph) => formatTravelSpeed(mph, unit: settings.lengthUnit, locale: locale);
}

final atlasFormatsProvider = Provider<AtlasFormats>((ref) => AtlasFormats(
      ref.watch(regionalProvider),
      ref.watch(languageProvider).languageCode,
    ));
