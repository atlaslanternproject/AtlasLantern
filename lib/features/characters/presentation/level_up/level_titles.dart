// SALI DI LIVELLO — i nomi delle scelte (30/12/2026): quelli della creazione (creation_names.dart),
// tranne dove un personaggio di livello alto dice altro (incantesimi di ogni livello, aumenti).
import '../../../../l10n/app_localizations.dart';
import '../../../creation/domain/creation_choice.dart';
import '../../../creation/presentation/creation_names.dart';
import '../../domain/level_up/level_up_view.dart';
import '../sheet/features/sheet_feature_row.dart';

/// Il nome di una sostituzione: "Sostituisci un incantesimo", "Sostituisci: Suppliche occulte".
String levelSwapTitle(AppLocalizations l10n, CreationNames names, LevelUpView v, String slot) {
  final s = v.swaps.where((x) => x.slot == slot).firstOrNull;
  if (s?.choice == null) return l10n.levelSwap(slot);
  final feature = [...?v.classData?.features, ...?v.oldSubclassData?.features].where((f) => f.code == s!.choice!.feature).firstOrNull;
  return l10n.levelSwapFeature(localName(feature?.name ?? const {}, names.lang));
}

String levelChoiceTitle(AppLocalizations l10n, CreationNames names, LevelUpView v, CreationChoice c) {
  if (c.id.startsWith('in.') && v.swaps.any((s) => 'in.${s.slot}' == c.id)) return levelSwapTitle(l10n, names, v, c.id.substring(3));
  final name = localName(c.title, names.lang);
  if (name.isEmpty) return names.title(c);
  if (c.id == 'feat.abilities') return l10n.levelIncreaseTitle(name);
  return c.kind == ChoiceKind.spell ? l10n.levelSpellsTitle(name) : names.title(c);
}
