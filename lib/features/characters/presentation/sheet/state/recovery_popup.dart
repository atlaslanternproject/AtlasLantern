// SCHEDA, STATO DI GIOCO — quali slot ridare con Recupero arcano o Recupero naturale (31/12/2026): la
// somma dei livelli degli slot scelti non supera [budget]. Regola: domain/state/state_powers.dart.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/inputs/atlas_number_stepper.dart';
import '../../../domain/state/sheet_state.dart';
import 'slots_card.dart';

/// Chiave del gruppo → quanti slot; null = annullato.
Future<Map<String, int>?> showRecoveryPopup(BuildContext context, {required String title, required int budget, required List<SlotGroup> groups}) =>
    showAtlasPopup<Map<String, int>>(context, (_) => _Recovery(title: title, budget: budget, groups: groups));

class _Recovery extends StatefulWidget {
  const _Recovery({required this.title, required this.budget, required this.groups});

  final String title;
  final int budget;
  final List<SlotGroup> groups;

  @override
  State<_Recovery> createState() => _RecoveryState();
}

class _RecoveryState extends State<_Recovery> {
  final Map<String, int> _n = {};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n, p = context.atlas;
    final used = widget.groups.fold(0, (s, g) => s + g.level * (_n[g.key] ?? 0)), left = widget.budget - used;
    return AtlasPopup(
      title: widget.title,
      message: l10n.playRecoveryAsk(widget.budget, left),
      content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: AtlasSpacing.sm),
        if (widget.groups.isEmpty) AtlasErrorBox(message: l10n.playRecoveryNone, info: true),
        for (final g in widget.groups)
          Row(children: [
            Expanded(child: Text(slotLabel(context, g), style: AtlasText.body.copyWith(color: p.textPrimary, height: 1.2))),
            AtlasNumberStepper(
              key: Key('recovery-${g.key}'),
              value: _n[g.key] ?? 0,
              max: (_n[g.key] ?? 0) + (left ~/ g.level).clamp(0, g.spent - (_n[g.key] ?? 0)),
              valueLabel: '${slotLabel(context, g)}: ${_n[g.key] ?? 0}',
              decreaseLabel: l10n.playCountLess,
              increaseLabel: l10n.playCountMore,
              onChanged: (v) => setState(() => _n[g.key] = v),
            ),
          ]),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        AtlasPopupButton(key: const Key('recovery-confirm'), text: l10n.commonConfirm, onPressed: used == 0 ? null : () => Navigator.pop(context, {for (final e in _n.entries) if (e.value > 0) e.key: e.value})),
      ],
    );
  }
}
