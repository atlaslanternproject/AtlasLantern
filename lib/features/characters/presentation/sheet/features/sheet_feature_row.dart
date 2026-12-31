// SCHEDA e SALI DI LIVELLO — la riga di un privilegio di classe o sottoclasse (30/12/2026), UNICA:
// nome, scelte fatte e testo ritagliato dalla Biblioteca (class_text.dart). [showChoices] spento =
// senza le scelte (nel passo Novità si fanno subito sotto). [use] = usi limitati, con lo stato di gioco.
import 'package:flutter/material.dart';
import '../../../../../compendium/domain/class_text.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../creation/presentation/creation_names.dart';
import '../../../domain/sheet/sheet_build.dart';
import '../../../domain/sheet/sheet_features.dart';
import '../../../domain/state/sheet_uses.dart';
import '../state/use_names.dart';
import 'feature_row.dart';

String localName(Map<String, String> n, String lang) => n[lang] ?? n['it'] ?? n['en'] ?? '';

/// null = la voce [entryId] non è nella Biblioteca.
Widget? sheetFeatureRow(BuildContext context, CreationNames names, String entryId, SheetFeature f, {bool showChoices = true, SheetUse? use, Widget? useControls}) {
  final e = names.catalog.byId[entryId];
  if (e == null) return null;
  final l10n = context.l10n, lang = names.lang;
  final parts = splitClassText(e.textIn(lang) ?? e.textIn('en') ?? '');
  final name = localName(f.feature.name, lang);
  final section = featureSection(parts, name, f.feature.level);
  final choices = showChoices ? f.choices : const <SheetChoice>[];
  final options = [for (final c in choices) for (final o in c.choice.options) if (c.picks.contains(o.code)) localName(o.name, lang)];
  final picked = [
    for (final c in choices)
      for (final code in c.picks) c.choice.options.where((o) => o.code == code).map((o) => localName(o.name, lang)).firstOrNull ?? names.entry(code),
  ];
  return FeatureRow(
    key: Key('feature-$entryId-${f.feature.code}-${f.feature.level}'),
    entry: e,
    title: name,
    preview: use != null ? useDetail(context, use) : (picked.isEmpty ? l10n.sheetSpellLevel(f.feature.level) : picked.join(', ')),
    use: useControls,
    chosen: picked.isEmpty ? null : l10n.sheetChosen(picked.join(', ')),
    text: section?.bodyOf(parts.text) ?? '',
    parts: [for (final s in parts.options) if (options.contains(s.title)) (s.title, s.bodyOf(parts.text))],
  );
}
