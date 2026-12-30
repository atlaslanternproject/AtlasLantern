// PERSONAGGI — sezione "Dati del personaggio" della scheda (F5.3, 22/12/2026): taglia e
// (dal 26/12/2026, schema 2) le 6 caratteristiche con il modificatore (abilities_table.dart), pulsante "Modifica" (pop-up comune con nome, Forza, taglia) e la nota che il
// resto della scheda (classi, PF, livello) arriverà con le prossime tappe.
// 29/12/2026: "?" del glossario accanto a taglia e caratteristiche (glossary_help.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../compendium/domain/glossary.dart';
import '../../../../compendium/presentation/glossary/glossary_help.dart';
import '../../domain/character.dart';
import '../../domain/character_scores.dart';
import '../character_form_popup.dart';
import '../character_labels.dart';
import 'abilities_table.dart';
import 'sheet_edit.dart';
import 'sheet_section.dart';

class BaseSection extends ConsumerWidget {
  const BaseSection({super.key, required this.character, required this.editable});

  final Character character;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    Future<void> edit() async {
      final base = await showCharacterForm(context, initial: character.base);
      if (base != null) applyCharacterChange(ref, character, (c) => c.copyWith(base: base));
    }

    return SheetSection(
      icon: AtlasIcon(AtlasIcons.navCharacters, color: p.primary),
      title: l10n.characterSectionBase,
      action: editable
          ? TextButton.icon(
              key: const Key('character-edit'),
              onPressed: edit,
              icon: const AtlasIcon(AtlasIcons.setEdit),
              label: Text(l10n.characterEdit),
            )
          : null,
      children: [
        // Glossario (29/12/2026): "?" su taglia e caratteristiche.
        Row(children: [
          Expanded(child: Text(l10n.characterSizeLine(sizeLabel(l10n, character.base.size)), style: AtlasText.body.copyWith(color: p.textPrimary))),
          const GlossaryHelpButton(termId: GlossaryTerm.size),
        ]),
        const SizedBox(height: AtlasSpacing.sm),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: AbilitiesTable(scores: finalAbilities(character.base))),
          const GlossaryHelpButton(termId: GlossaryTerm.abilityScore),
        ]),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.characterSheetSoon, style: AtlasText.subtitle.copyWith(color: p.textMuted)),
      ],
    );
  }
}
