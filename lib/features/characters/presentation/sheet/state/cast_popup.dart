// SCHEDA, STATO DI GIOCO — "Lancia" (disegno "lancia", 31/12/2026): sotto la carta di un incantesimo aperta
// dalla linguetta Magia. Il pop-up propone i modi possibili (slot rimasti, uso di un privilegio, a
// volontà, rituale), avvisa se la concentrazione passa da un altro incantesimo e scala tutto alla
// conferma. I danni si tirano come sempre dalla carta. Regole: domain/state/cast_ways.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../compendium/domain/compendium_entry.dart';
import '../../../../../compendium/presentation/entry_icon.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../domain/character.dart';
import '../../../domain/sheet/sheet_spells.dart';
import '../../../domain/state/cast_ways.dart';
import '../../../domain/state/sheet_state.dart';
import '../../../providers/character_providers.dart';
import '../../../providers/game_state_provider.dart';
import '../../../providers/sheet_providers.dart';
import '../spells/spell_labels.dart';
import '../spells/spell_origin_chip.dart';
import 'concentration.dart';
import 'play_change.dart';
import 'slots_card.dart';
import 'use_names.dart';

class CastButton extends ConsumerWidget {
  const CastButton({super.key, required this.characterId, required this.entry});

  final String characterId;
  final CompendiumEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listing = ref.watch(characterListProvider).value, c = listing?.byId(characterId), catalog = ref.watch(sheetCatalogProvider);
    final spell = c == null ? null : sheetSpells(c.base, catalog).all.where((s) => s.id == entry.id).firstOrNull;
    if (!ref.watch(gameStateProvider) || c == null || spell == null || !listing!.canEdit(characterId)) return const SizedBox.shrink();
    final p = context.atlas;
    return Padding(
      padding: const EdgeInsets.only(top: AtlasSpacing.sm),
      child: FilledButton.icon(
        key: const Key('cast-open'),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget), backgroundColor: p.gold, foregroundColor: p.readableOn(p.gold)),
        icon: const Icon(Icons.auto_awesome),
        label: Text(context.l10n.playCast),
        onPressed: () async {
          final way = await showAtlasPopup<CastWay>(context, (_) => _CastPopup(character: c, spell: spell));
          if (way == null || !context.mounted) return;
          final name = entry.displayName(Localizations.localeOf(context).languageCode);
          if (playChange(ref, characterId, name, (c, _) => castSpell(c, spell, way)) == null) return;
          await showAtlasMessage(context, context.l10n.playCastDone(name, way.cost.name), icon: Icons.check_circle_outline);
        },
      ),
    );
  }
}

class _CastPopup extends ConsumerStatefulWidget {
  const _CastPopup({required this.character, required this.spell});

  final Character character;
  final SheetSpell spell;

  @override
  ConsumerState<_CastPopup> createState() => _CastPopupState();
}

class _CastPopupState extends ConsumerState<_CastPopup> {
  int _picked = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n, p = context.atlas, c = widget.character, s = widget.spell, e = s.entry!;
    final catalog = ref.watch(sheetCatalogProvider), labels = SpellLabels.of(context, catalog);
    final ways = castWays(c, catalog, sheetState(c, catalog), s), now = c.play.state.concentration;
    final moves = e.data['concentration'] == true && now.isNotEmpty && now != s.id;
    String text(CastWay w) => switch (w.cost) {
          CastCost.slot => l10n.playWaySlot(slotLabel(context, w.slot!), w.slot!.left),
          CastCost.use => l10n.playWayUse(useName(context, catalog, w.use!), w.use!.left),
          CastCost.free => l10n.playWayFree,
          CastCost.ritual => l10n.playWayRitual,
        };
    return AtlasPopup(
      title: labels.name(s),
      content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: EntryIcon(entry: e, size: 56)),
        const SizedBox(height: AtlasSpacing.sm),
        Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
          for (final x in {for (final x in s.sources) (labels.chip(x), labels.color(x.origin))}) SpellOriginChip(label: x.$1, color: x.$2),
          Text(labels.detail(s), textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2)),
        ]),
        const SizedBox(height: AtlasSpacing.md),
        if (ways.isEmpty)
          AtlasErrorBox(key: const Key('cast-none'), message: l10n.playCastNone(s.state == SpellState.book ? 'book' : 'slots'), info: true)
        else ...[
          Text(l10n.playCastHow, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold)),
          const SizedBox(height: AtlasSpacing.xs),
          Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
            for (final (i, w) in ways.indexed)
              ChoiceChip(
                key: Key('cast-way-${w.id}'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                label: Text(text(w)),
                selected: i == _picked,
                onSelected: (_) => setState(() => _picked = i),
              ),
          ]),
        ],
        if (moves) ...[
          const SizedBox(height: AtlasSpacing.md),
          AtlasErrorBox(key: const Key('cast-moves'), message: l10n.playCastMoves(spellName(catalog, now, l10n, labels.lang)), info: true),
        ],
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.playCastNote, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        AtlasPopupButton(key: const Key('cast-confirm'), text: l10n.playCast, onPressed: ways.isEmpty ? null : () => Navigator.pop(context, ways[_picked])),
      ],
    );
  }
}
