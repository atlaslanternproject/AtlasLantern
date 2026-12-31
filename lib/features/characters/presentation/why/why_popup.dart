// "PERCHÉ QUESTO NUMERO?" — il pop-up UNICO che spiega un calcolo (disegno "perche", 30/12/2026):
// il numero, la formula in oro, la tabella "Da dove viene / Valore" e una nota. Lo usano la
// creazione (creation_why.dart) e la scheda (sheet/sheet_why.dart); i nomi delle righe li mette
// chi lo apre. Se cambia l'aspetto: cambiarlo qui.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/tables/atlas_table.dart';

/// [name] = "Classe Armatura", [shown] = "14"; [formula] null = non si mostra.
/// Vero = premuto "Tira" ([canRoll], solo per i numeri che si sommano a un d20).
Future<bool> showWhyPopup(
  BuildContext context, {
  Key? key,
  required String name,
  required String shown,
  String? formula,
  required List<(String, String)> rows,
  required String note,
  bool canRoll = false,
}) async {
  final l10n = context.l10n;
  final p = context.atlas;
  return await showAtlasPopup<bool>(
    context,
    (c) => AtlasPopup(
      key: key,
      title: l10n.creationWhyTitle,
      content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l10n.creationWhyCase(name, shown), textAlign: TextAlign.center, style: AtlasText.body.copyWith(color: p.textPrimary)),
        if (formula != null) Text(formula, textAlign: TextAlign.center, style: AtlasText.optionTitle.copyWith(color: p.gold)),
        const SizedBox(height: AtlasSpacing.sm),
        AtlasTable(header: [l10n.creationWhyFrom, l10n.creationWhyValue], rows: [for (final (from, value) in rows) [from, value]]),
        const SizedBox(height: AtlasSpacing.sm),
        Text(note, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
      ]),
      actions: [
        if (canRoll) TextButton(key: const Key('why-close'), onPressed: () => Navigator.pop(c), child: Text(l10n.commonUnderstood)),
        if (canRoll)
          AtlasPopupButton(key: const Key('why-roll'), text: l10n.monsterRoll, onPressed: () => Navigator.pop(c, true))
        else
          AtlasPopupButton(text: l10n.commonUnderstood, onPressed: () => Navigator.pop(c)),
      ],
    ),
  ) ?? false;
}
