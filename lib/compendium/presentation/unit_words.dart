// COMPENDIO — parole delle unità per convertire le misure nei testi (30/12/2026): modulo
// condiviso da entry_text.dart (testi) ed entry_facts.dart (materiali, condizioni e durate
// degli incantesimi). Conversione: core/format/text_units.dart.
import '../../core/format/atlas_formats.dart';
import '../../core/format/text_units.dart';
import '../../features/settings/provider/regional_provider.dart';
import '../../l10n/app_localizations.dart';

UnitWords unitWordsOf(AppLocalizations l10n) => UnitWords(
  foot: l10n.unitFoot,
  feet: l10n.unitFeet,
  mile: l10n.unitMile,
  miles: l10n.unitMiles,
  inch: l10n.unitInch,
  inches: l10n.unitInches,
  pound: l10n.unitPound,
  pounds: l10n.unitPounds,
  squareFeet: l10n.unitSquareFeet,
  squareSide: l10n.unitSquareSide,
  range: l10n.unitRange,
);

/// Misure di [text] (in metri e chili) secondo Torre > Lingua; [id] in [noAutoConvert] resta com'è.
String localUnits(String text, AppLocalizations l10n, AtlasFormats formats, {String? id}) {
  final feet = formats.settings.lengthUnit == lengthFeet;
  final pounds = formats.settings.weightUnit == weightPounds;
  if ((!feet && !pounds) || noAutoConvert.contains(id)) return text;
  return convertTextUnits(text, unitWordsOf(l10n), feet: feet, pounds: pounds, locale: formats.locale);
}
