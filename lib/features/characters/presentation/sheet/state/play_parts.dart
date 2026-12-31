// SCHEDA, STATO DI GIOCO — i pezzi della linguetta Scheda quando lo stato di gioco è acceso (31/12/2026):
// punti ferita, ispirazione, riquadri di Battaglia (slot, morte, condizioni) e ciò che in Esplora si
// deve vedere lo stesso (a terra, condizioni attive). Li dispone overview_tab.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../domain/character.dart';
import '../../../domain/state/sheet_state.dart';
import '../../../domain/state/state_actions.dart';
import '../../../domain/state/state_effects.dart';
import '../../../providers/sheet_providers.dart';
import '../overview/checks_section.dart' show sheetButton;
import '../sheet_card.dart';
import '../sheet_colors.dart';
import '../sheet_tile.dart';
import 'conditions.dart';
import 'death_popup.dart';
import 'hp_panel.dart';
import 'play_change.dart';
import 'slots_card.dart';

class PlayParts {
  PlayParts(this.context, this.ref, this.character, {required this.editable, required this.wide})
      : view = sheetState(character, ref.watch(sheetCatalogProvider)),
        effects = StateEffects(character.play.state, ref.watch(sheetCatalogProvider));

  final BuildContext context;
  final WidgetRef ref;
  final Character character;
  final bool editable;
  final bool wide;
  final SheetState view;
  final StateEffects effects;

  bool get _down => view.down || view.dead;

  Widget hitPoints(VoidCallback? onWhy) => HpPanel(characterId: character.id, view: view, editable: editable, wide: wide, onWhy: onWhy);

  Widget get inspiration {
    final l10n = context.l10n, on = view.raw.inspiration;
    return SheetTile(
      key: const Key('play-inspiration'),
      value: '',
      icon: Icon(on ? Icons.star : Icons.star_border, color: on ? sheetGoldText(context.atlas) : context.atlas.textMuted),
      label: wide ? l10n.playInspiration : l10n.playInspirationShort,
      spoken: l10n.playInspirationSpoken(on ? 'yes' : 'no'),
      gold: on,
      inline: wide,
      onTap: editable ? () => playChange(ref, character.id, l10n.playInspiration, (c, _) => setInspiration(c, !c.play.state.inspiration)) : null,
    );
  }

  Widget _death({required bool titled}) {
    final l10n = context.l10n;
    return SheetCard(
      key: const Key('play-death'),
      title: _down && !titled ? l10n.playDownTitle(character.base.name) : l10n.playDeathTitle,
      icon: const Icon(Icons.favorite_border),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DeathMarks(characterId: character.id, view: view, active: editable && view.down),
        if (_down && editable)
          sheetButton(context, key: const Key('play-death-open'), text: l10n.playDownOpen, onPressed: () => showDeathPopup(context, character.id))
        else
          Text(l10n.playDeathOnlyDown, style: AtlasText.subtitle.copyWith(color: context.atlas.textSecondary)),
      ]),
    );
  }

  List<Widget> get battle {
    final slots = view.slots.isEmpty ? null : PlaySlotsCard(characterId: character.id, slots: view.slots, editable: editable);
    final conditions = ConditionsCard(character: character, editable: editable, canAdd: true);
    if (wide) {
      return [
        if (slots == null)
          _death(titled: true)
        else
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: slots), const SizedBox(width: AtlasSpacing.md), Expanded(child: _death(titled: true))]),
        conditions,
      ];
    }
    return [
      if (_down) _death(titled: false),
      ?slots,
      conditions,
      if (!_down) Text(context.l10n.playDeathHint, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: context.atlas.textSecondary)),
    ];
  }

  List<Widget> get explore => [
        if (_down) _death(titled: false),
        if (ConditionsCard.any(character)) ConditionsCard(character: character, editable: editable, canAdd: false),
      ];
}
