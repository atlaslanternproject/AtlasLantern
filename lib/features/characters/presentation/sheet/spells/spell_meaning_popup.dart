// SCHEDA, MAGIA — "Cosa vuol dire?" (disegno "provenienza", 30/12/2026): cosa significano lo stato
// di un incantesimo e l'etichetta della provenienza, con le parole delle regole 2024. Testi in
// sheetMeaning… (traduzioni). "Oggetto" manca: gli oggetti non danno ancora incantesimi alla scheda.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../domain/sheet/sheet_spells.dart';
import '../sheet_colors.dart';
import 'spell_labels.dart';
import 'spell_origin_chip.dart';

const Map<SpellState, IconData> spellStateIcons = {
  SpellState.book: Icons.menu_book_outlined,
  SpellState.prepared: Icons.check,
  SpellState.always: Icons.star_outline,
  SpellState.cantrip: Icons.bolt_outlined,
};

Future<void> showSpellMeaning(BuildContext context, SpellLabels labels) => showAtlasPopup<void>(context, (popup) {
      final l10n = popup.l10n;
      final p = popup.atlas;
      Widget title(String t) => Padding(
            padding: const EdgeInsets.only(top: AtlasSpacing.sm),
            child: Text(t, style: AtlasText.body.copyWith(color: sheetReadable(p, p.gold, on: p.raisedSurface), fontWeight: FontWeight.bold)),
          );
      Widget body(String name, String text) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
            Text(text, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
          ]);
      Widget line(Widget child) => Container(
            padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.border))),
            child: child,
          );
      return AtlasPopup(
        key: const Key('spell-meaning'),
        title: l10n.sheetMeaningTitle,
        content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          title(l10n.sheetMeaningState),
          for (final s in SpellState.values)
            line(Row(children: [
              Icon(spellStateIcons[s], color: p.primary),
              const SizedBox(width: AtlasSpacing.sm2),
              Expanded(child: body(l10n.sheetSpellState(s.name), l10n.sheetMeaningStateBody(s.name))),
            ])),
          title(l10n.sheetMeaningOrigin),
          for (final o in SpellOrigin.values)
            line(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SpellOriginChip(label: l10n.sheetSpellOrigin(o.name), color: labels.color(o)),
              const SizedBox(height: AtlasSpacing.xs),
              body(l10n.sheetMeaningOriginName(o.name), l10n.sheetMeaningOriginBody(o.name)),
            ])),
          const SizedBox(height: AtlasSpacing.sm),
          Text(l10n.sheetMeaningNote, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
        ]),
        actions: [AtlasPopupButton(text: l10n.commonUnderstood, onPressed: () => Navigator.pop(popup))],
      );
    });
