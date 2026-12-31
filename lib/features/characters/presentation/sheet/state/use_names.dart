// SCHEDA, STATO DI GIOCO — il nome di un uso limitato (31/12/2026), nella lingua scelta, dagli stessi dati
// della Biblioteca: privilegio, supplica, tratto o opzione della specie, incantesimo, talento.
import 'package:flutter/widgets.dart';
import '../../../../../compendium/presentation/species_facts.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../rules/rules.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../../creation/presentation/creation_names.dart';
import '../../../domain/state/sheet_uses.dart';
import '../features/sheet_feature_row.dart' show localName;

String useName(BuildContext context, CreationCatalog catalog, SheetUse u) {
  final lang = Localizations.localeOf(context).languageCode;
  String of(Map<String, String>? name) => name == null || localName(name, lang).isEmpty ? u.key : localName(name, lang);
  final cls = catalog.classData(u.entryId), species = catalog.speciesData(u.entryId);
  switch (u.source) {
    case UseSource.feature:
      final features = cls?.features ?? SubclassData.fromData(catalog.byId[u.entryId]?.data ?? const {})?.features ?? const [];
      return of(features.where((f) => f.code == u.key).firstOrNull?.name);
    case UseSource.option:
      return of([for (final ch in cls?.choices ?? const <ClassChoice>[]) ...ch.options].where((o) => o.code == u.key).firstOrNull?.name);
    case UseSource.trait:
      final t = species?.traits.where((t) => t.code == u.key).firstOrNull;
      return t == null ? u.key : speciesTraitLabel(context.l10n, t);
    case UseSource.speciesOption:
      final o = species?.option(u.key);
      return o == null ? u.key : CreationNames.of(context, catalog).speciesOption(o);
    case UseSource.spell || UseSource.feat:
      return catalog.byId[u.key]?.displayName(lang) ?? u.key;
  }
}

/// "3 usi, uno torna con un riposo breve…": quanti ne restano lo dicono i comandi accanto.
String useDetail(BuildContext context, SheetUse u) => context.l10n.playUseDetail(u.max, u.short.name);
