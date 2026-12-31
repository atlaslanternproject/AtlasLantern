// SCHEDA, STATO DI GIOCO — gli slot rimasti (disegni "scheda-battaglia" e "scheda-magia", 31/12/2026): un
// esagono per slot, pieno = rimasto; quelli del patto sono viola e lo dicono anche a parole. Il tocco
// sul telefono stanno in una riga stretta senza titolo, come nel disegno. Il tocco
// apre "quanti ne restano" per spenderli o correggerli a mano; "Lancia" li spende da solo.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_slot_colors.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../domain/state/sheet_state.dart';
import '../../../domain/state/state_actions.dart';
import '../../../providers/sheet_providers.dart';
import '../sheet_card.dart';
import '../sheet_frame.dart';
import 'count_popup.dart';
import 'play_change.dart';

/// "Patto, 3º" oppure "Slot, 1º".
String slotLabel(BuildContext context, SlotGroup g) => context.l10n.playSlotGroup(g.pact ? 'pact' : 'other', g.level);

class PlaySlotsCard extends ConsumerWidget {
  const PlaySlotsCard({super.key, required this.characterId, required this.slots, required this.editable});

  final String characterId;
  final List<SlotGroup> slots;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n, p = context.atlas, lang = Localizations.localeOf(context).languageCode;
    final light = Theme.of(context).brightness == Brightness.light, catalog = ref.watch(sheetCatalogProvider);
    final muted = AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2);

    Future<void> edit(SlotGroup g) async {
      final n = await showCountPopup(context, title: slotLabel(context, g), value: g.left, max: g.max, message: l10n.playSlotsAsk);
      if (n != null && n != g.left) playChange(ref, characterId, l10n.playSlotsLabel, (c, _) => setSlotsLeft(c, g, n));
    }

    Widget gems(SlotGroup g) => Row(mainAxisSize: MainAxisSize.min, children: [
          for (var k = 0; k < g.max; k++)
            Icon(k < g.left ? Icons.hexagon : Icons.hexagon_outlined, size: 26, color: k >= g.left ? p.textMuted : (g.pact ? pactSlotColor(light: light) : p.primary)),
        ]);
    Widget tap(SlotGroup g, Widget child) => Semantics(
          button: editable,
          label: '${slotLabel(context, g)}: ${l10n.playLeftOf(g.left, g.max)}',
          excludeSemantics: true,
          child: InkWell(
            key: Key('play-slot-${g.key}'),
            onTap: editable ? () => edit(g) : null,
            child: ConstrainedBox(constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget), child: child),
          ),
        );
    if (!SheetFrame.isWide(context)) {
      return SheetCard(
        key: const Key('play-slots'),
        dense: true,
        child: Wrap(spacing: AtlasSpacing.md, children: [
          for (final g in slots)
            tap(
              g,
              Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(child: Text(slotLabel(context, g), style: AtlasText.body.copyWith(color: p.textPrimary, height: 1.2))),
                const SizedBox(width: AtlasSpacing.sm),
                gems(g),
              ]),
            ),
        ]),
      );
    }
    return SheetCard(
      key: const Key('play-slots'),
      title: l10n.sheetSlots,
      icon: const Icon(Icons.bolt),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (i, g) in slots.indexed) ...[
          if (i > 0) Divider(height: 1, color: p.border),
          tap(
            g,
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(slotLabel(context, g), style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.w600, height: 1.2)),
                  if (g.classId != null) Text(catalog.byId[g.classId]?.displayName(lang) ?? '', style: muted),
                ]),
              ),
              gems(g),
            ]),
          ),
        ],
        const SizedBox(height: AtlasSpacing.xs),
        Text(l10n.playSlotsHint(slots.every((g) => g.pact) ? 'pact' : (slots.any((g) => g.pact) ? 'both' : 'other')), style: muted),
      ]),
    );
  }
}
