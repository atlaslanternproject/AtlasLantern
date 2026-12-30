// PERSONAGGI — testi brevi ricavati dai dati (F5.3, 22/12/2026): nome della taglia nella
// lingua scelta (nomi dell'SRD 5.2 italiano: Minuscola … Mastodontica) e riassunto della
// carta ("Forza 10 · Media"). Testi nei file di traduzione (characterSize, characterSummary).
// characterWho (30/12/2026): "Tiefling (Retaggio abissale), Warlock 1", sotto il nome nella scheda.
import 'package:flutter/widgets.dart' show BuildContext;
import '../../../l10n/app_localizations.dart';
import '../../../rules/rules.dart';
import '../../creation/domain/creation_catalog.dart';
import '../../creation/presentation/creation_names.dart';
import '../domain/character.dart';
import '../domain/character_scores.dart';

String sizeLabel(AppLocalizations l10n, CreatureSize size) => l10n.characterSize(size.name);

String characterSummaryText(AppLocalizations l10n, CharacterBase base) =>
    l10n.characterSummary(finalStrength(base), sizeLabel(l10n, base.size));

/// "Tiefling abissale, Warlock 5": specie (con discendenza, lignaggio o retaggio) e classi con il
/// livello, solo ciò che è salvato e visibile. '' per un personaggio nato con il modulo breve.
String characterWho(BuildContext context, CreationCatalog catalog, CharacterBase base) {
  final names = CreationNames.of(context, catalog);
  final b = base.build;
  final species = catalog.entry(b.species?.id, 'species');
  final option = catalog.speciesData(b.species?.id ?? '')?.option(b.species?.option);
  return [
    if (species != null) option == null ? species.displayName(names.lang) : '${species.displayName(names.lang)} (${names.speciesOption(option)})',
    for (final c in b.classes)
      if (catalog.entry(c.id, 'class') case final e?) names.l10n.creationClassLevel(e.displayName(names.lang), c.level),
  ].join(', ');
}
