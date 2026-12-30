// Formati UNICI dell'app per date, lunghezze e pesi (decisione del 03/12/2026).
// Ogni data, distanza o peso mostrato all'utente passa da qui: così le scelte di
// Impostazioni > Lingua valgono ovunque (le pagine usano atlasFormatsProvider).
// Date: gg/mm/aaaa (predefinito), mm/dd/yyyy, aaaa-mm-gg.
// Lunghezze e pesi: i dati di D&D sono in PIEDI e LIBBRE; in metri e kg si usa la
// convenzione dei manuali italiani: 5 piedi = 1,5 m (1 ft = 0,3 m), 1 lb = 0,5 kg.
// Se un valore appare strano: controllare le costanti qui sotto.
import 'package:intl/intl.dart';

/// Codici stabili (salvati nelle preferenze: non cambiarli).
const String dateFormatDmy = 'dmy';
const String dateFormatMdy = 'mdy';
const String dateFormatIso = 'iso';
const String lengthMeters = 'm';
const String lengthFeet = 'ft';
const String weightKilograms = 'kg';
const String weightPounds = 'lb';

const Map<String, String> datePatterns = {
  dateFormatDmy: 'dd/MM/yyyy',
  dateFormatMdy: 'MM/dd/yyyy',
  dateFormatIso: 'yyyy-MM-dd',
};

/// Convenzione dei manuali italiani di D&D.
const double metersPerFoot = 0.3;
const double kilogramsPerPound = 0.5;
const double kilometersPerMile = 1.5;

/// Data nel formato scelto ([format] = uno dei codici qui sopra).
String formatDate(DateTime date, {String format = dateFormatDmy}) =>
    DateFormat(datePatterns[format] ?? datePatterns[dateFormatDmy]!)
        .format(date.toLocal());

/// Data e ora (24 ore), es. 03/12/2026 18:30.
String formatDateTime(DateTime date, {String format = dateFormatDmy}) =>
    '${formatDate(date, format: format)} ${DateFormat.Hm().format(date.toLocal())}';

String _number(double value, String locale) =>
    NumberFormat('#,##0.##', locale).format(value);

/// Numero con i separatori della lingua, es. 2500 → "2.500", 2.5 → "2,5" (prezzi, F4).
String formatNumber(double value, {String locale = 'it'}) => _number(value, locale);

/// Distanza dai piedi del manuale, es. 30 ft → "9 m" oppure "30 ft".
String formatLength(double feet, {String unit = lengthMeters, String locale = 'it'}) =>
    unit == lengthFeet
        ? '${_number(feet, locale)} ft'
        : '${_number(feet * metersPerFoot, locale)} m';

/// Velocità di viaggio dalle miglia orarie del manuale, es. 8 mph → "12 km/h" oppure "8 mph"
/// (convenzione dei manuali italiani: 1 miglio = 1,5 km; 29/12/2026, navi).
String formatTravelSpeed(double mph, {String unit = lengthMeters, String locale = 'it'}) =>
    unit == lengthFeet ? '${_number(mph, locale)} mph' : '${_number(mph * kilometersPerMile, locale)} km/h';

/// Distanza lunga dalle miglia del manuale (30/12/2026, gittate in miglia): "1 mi" oppure
/// "1,5 km" (1 miglio = 1,5 km; [km] = il numero dell'SRD italiano quando lo dà).
String formatMiles(double miles, {String unit = lengthMeters, String locale = 'it', double? km}) =>
    unit == lengthFeet ? '${_number(miles, locale)} mi' : '${_number(km ?? miles * kilometersPerMile, locale)} km';

/// Peso dalle libbre del manuale, es. 3 lb → "1,5 kg" oppure "3 lb".
String formatWeight(double pounds, {String unit = weightKilograms, String locale = 'it'}) =>
    unit == weightPounds
        ? '${_number(pounds, locale)} lb'
        : '${_number(pounds * kilogramsPerPound, locale)} kg';
