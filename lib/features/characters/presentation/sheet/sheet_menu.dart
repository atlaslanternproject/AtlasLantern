// SCHEDA — il menu dell'ingranaggio (disegno "scheda-menu", 30/12/2026): il nome in alto e una riga
// per ogni comando. Solo comandi che esistono: Modifica, Scheda in PDF, guida della pagina, Elimina. Per
// aggiungerne uno: una voce in SheetCommand e una riga qui sotto.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../mascot/presentation/guide/guide_steps.dart';

enum SheetCommand { edit, pdf, guide, delete }

/// Apre il menu; torna il comando scelto (null = chiuso).
Future<SheetCommand?> showSheetMenu(BuildContext context, {required String name, required bool editable}) => showAtlasPopup<SheetCommand>(
      context,
      (popup) {
        final l10n = popup.l10n;
        final p = popup.atlas;
        Widget row(SheetCommand c, String key, String icon, String label, {Color? color}) => Padding(
              padding: const EdgeInsets.only(top: AtlasSpacing.sm),
              child: Material(
                color: p.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: p.border)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: Key(key),
                  onTap: () => Navigator.pop(popup, c),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.md, vertical: AtlasSpacing.sm),
                      child: Row(children: [
                        AtlasIcon(icon, color: color ?? p.primary),
                        const SizedBox(width: AtlasSpacing.sm2),
                        Expanded(child: Text(label, style: AtlasText.body.copyWith(color: color ?? p.textPrimary, fontWeight: FontWeight.w600, height: 1.2))),
                        Icon(Icons.chevron_right, color: p.textMuted),
                      ]),
                    ),
                  ),
                ),
              ),
            );
        return AtlasPopup(
          title: name,
          content: Column(children: [
            if (editable) row(SheetCommand.edit, 'character-edit', AtlasIcons.setEdit, l10n.characterFormEditTitle),
            row(SheetCommand.pdf, 'character-pdf', AtlasIcons.setExport, l10n.pdfTitle),
            row(SheetCommand.guide, 'page-guide-replay-${PageGuides.characterSheet}', AtlasIcons.setGuide, l10n.pageGuideReplay),
            row(SheetCommand.delete, 'character-delete', AtlasIcons.setTrash, l10n.sheetDelete, color: p.error),
          ]),
          actions: [TextButton(onPressed: () => Navigator.pop(popup), child: Text(l10n.compClose))],
        );
      },
    );
