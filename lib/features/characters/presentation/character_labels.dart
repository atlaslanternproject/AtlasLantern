// PERSONAGGI — testi brevi ricavati dai dati (F5.3, 22/12/2026): nome della taglia nella
// lingua scelta (nomi dell'SRD 5.2 italiano: Minuscola … Mastodontica) e riassunto della
// carta ("Forza 10 · Media"). Testi nei file di traduzione (characterSize, characterSummary).
import '../../../l10n/app_localizations.dart';
import '../../../rules/rules.dart';
import '../domain/character.dart';
import '../domain/character_scores.dart';

String sizeLabel(AppLocalizations l10n, CreatureSize size) => l10n.characterSize(size.name);

String characterSummaryText(AppLocalizations l10n, CharacterBase base) =>
    l10n.characterSummary(finalStrength(base), sizeLabel(l10n, base.size));
