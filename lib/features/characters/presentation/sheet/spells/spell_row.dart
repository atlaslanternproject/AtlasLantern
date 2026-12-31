// SCHEDA, MAGIA — la riga di un incantesimo (disegno "scheda-magia", 30/12/2026): icona, nome,
// etichette della provenienza e "3º livello, Reazione". Il tocco apre la sua carta della Biblioteca
// (con "Tira"). Se la voce non è nella Biblioteca di chi guarda lo dice: non sparisce mai.
import 'package:flutter/material.dart';
import '../../../../../compendium/presentation/browse/entry_viewer.dart';
import '../../../../../compendium/presentation/entry_icon.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/icons/spell_icon.dart';
import '../../../domain/sheet/sheet_spells.dart';
import '../../add/remove_spell_button.dart';
import '../state/cast_popup.dart';
import 'spell_labels.dart';
import 'spell_origin_chip.dart';

class SpellRow extends StatelessWidget {
  const SpellRow({super.key, required this.spell, required this.group, required this.labels, required this.characterId});

  final SheetSpell spell;

  /// Incantesimi dello stesso gruppo: nella carta si scorre fra questi.
  final List<SheetSpell> group;
  final SpellLabels labels;

  /// Per "Togli" sotto la carta (remove_spell_button.dart).
  final String characterId;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final e = spell.entry;
    final entries = [for (final s in group) ?s.entry];
    final idle = spell.state == SpellState.book;
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: p.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('sheet-spell-${spell.id}'),
        onTap: e == null ? null : () => openEntryViewer(context, entries, entries.indexOf(e), extra: (e) => Column(children: [CastButton(characterId: characterId, entry: e), RemoveSpellButton(characterId: characterId, entry: e)])),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm2, vertical: AtlasSpacing.sm),
            child: Row(children: [
              e == null ? SpellIcon(spellId: spell.id, size: 36) : EntryIcon(entry: e, size: 36),
              const SizedBox(width: AtlasSpacing.sm2),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(labels.name(spell),
                      style: AtlasText.body.copyWith(color: e == null || idle ? p.textSecondary : p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
                  const SizedBox(height: AtlasSpacing.xs),
                  Wrap(
                    spacing: AtlasSpacing.sm,
                    runSpacing: AtlasSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final c in {for (final s in spell.sources) (labels.chip(s), labels.color(s.origin))}) SpellOriginChip(label: c.$1, color: c.$2),
                      Text(e == null ? labels.l10n.sheetSpellGoneBody(spell.id) : labels.detail(spell),
                          style: AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2)),
                    ],
                  ),
                ]),
              ),
              if (e != null) Icon(idle ? Icons.lock_outline : Icons.chevron_right, color: p.textMuted),
            ]),
          ),
        ),
      ),
    );
  }
}
