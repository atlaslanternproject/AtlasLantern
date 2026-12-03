// Formati UNICI dell'app per date (e, dal sotto-passo Lingua, misure e pesi).
// Ogni data mostrata all'utente passa da qui: così la scelta del formato in
// Impostazioni > Lingua vale ovunque.
// Formati ammessi (decisione del 03/12/2026): gg/mm/aaaa (predefinito),
// mm/dd/yyyy, aaaa-mm-gg. Se una data appare strana: controllare [datePatterns].
import 'package:intl/intl.dart';

/// Codici stabili dei formati (salvati nelle preferenze: non cambiarli).
const String dateFormatDmy = 'dmy';
const String dateFormatMdy = 'mdy';
const String dateFormatIso = 'iso';

const Map<String, String> datePatterns = {
  dateFormatDmy: 'dd/MM/yyyy',
  dateFormatMdy: 'MM/dd/yyyy',
  dateFormatIso: 'yyyy-MM-dd',
};

/// Data nel formato scelto ([format] = uno dei codici qui sopra).
String formatDate(DateTime date, {String format = dateFormatDmy}) =>
    DateFormat(datePatterns[format] ?? datePatterns[dateFormatDmy]!)
        .format(date.toLocal());

/// Data e ora (24 ore), es. 03/12/2026 18:30.
String formatDateTime(DateTime date, {String format = dateFormatDmy}) =>
    '${formatDate(date, format: format)} ${DateFormat.Hm().format(date.toLocal())}';
