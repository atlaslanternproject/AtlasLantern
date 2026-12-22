// Preferenze "regionali" di Impostazioni > Lingua (03/12/2026): unità di lunghezza
// (metri predefiniti, oppure piedi), di peso (kg predefiniti, oppure libbre) e
// formato della data (gg/mm/aaaa predefinito, mm/dd/yyyy, aaaa-mm-gg).
// Solo dati: i calcoli sono in core/format/atlas_formats.dart.
// Valori non validi in un salvataggio → quelli predefiniti.
import '../../../core/format/atlas_formats.dart';

class RegionalSettings {
  const RegionalSettings({
    this.lengthUnit = lengthMeters,
    this.weightUnit = weightKilograms,
    this.dateFormat = dateFormatDmy,
  });

  final String lengthUnit;
  final String weightUnit;
  final String dateFormat;

  static const List<String> lengthUnits = [lengthMeters, lengthFeet];
  static const List<String> weightUnits = [weightKilograms, weightPounds];
  static const List<String> dateFormats = [dateFormatDmy, dateFormatMdy, dateFormatIso];

  RegionalSettings copyWith({String? lengthUnit, String? weightUnit, String? dateFormat}) =>
      RegionalSettings(
        lengthUnit: lengthUnit ?? this.lengthUnit,
        weightUnit: weightUnit ?? this.weightUnit,
        dateFormat: dateFormat ?? this.dateFormat,
      );

  Map<String, Object> toMap() =>
      {'lengthUnit': lengthUnit, 'weightUnit': weightUnit, 'dateFormat': dateFormat};

  factory RegionalSettings.fromMap(Map<String, dynamic>? map) {
    const d = RegionalSettings();
    if (map == null) return d;
    String pick(String key, List<String> allowed, String fallback) =>
        allowed.contains(map[key]) ? map[key] as String : fallback;
    return RegionalSettings(
      lengthUnit: pick('lengthUnit', lengthUnits, d.lengthUnit),
      weightUnit: pick('weightUnit', weightUnits, d.weightUnit),
      dateFormat: pick('dateFormat', dateFormats, d.dateFormat),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RegionalSettings &&
      other.lengthUnit == lengthUnit &&
      other.weightUnit == weightUnit &&
      other.dateFormat == dateFormat;

  @override
  int get hashCode => Object.hash(lengthUnit, weightUnit, dateFormat);
}
