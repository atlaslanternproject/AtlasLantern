// SCHEDA, STATO DI GIOCO — il pop-up "quanti ne restano" (31/12/2026), comune a slot, usi e Dadi Vita:
// − e + da 0 al massimo. Serve per spendere, ridare e correggere a mano.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/inputs/atlas_number_stepper.dart';

/// Il numero scelto fra [min] e [max]; null = annullato.
Future<int?> showCountPopup(BuildContext context, {required String title, required int value, required int max, int min = 0, String? message, String? confirm}) =>
    showAtlasPopup<int>(context, (_) => _Count(title: title, value: value, min: min, max: max, message: message, confirm: confirm));

class _Count extends StatefulWidget {
  const _Count({required this.title, required this.value, required this.min, required this.max, this.message, this.confirm});

  final String title;
  final int value;
  final int min;
  final int max;
  final String? message;
  final String? confirm;

  @override
  State<_Count> createState() => _CountState();
}

class _CountState extends State<_Count> {
  late int _n = widget.value;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtlasPopup(
      title: widget.title,
      message: widget.message,
      content: Padding(
        padding: const EdgeInsets.only(top: AtlasSpacing.md),
        child: Column(children: [
          AtlasNumberStepper(
            key: const Key('count-stepper'),
            value: _n,
            min: widget.min,
            max: widget.max,
            valueLabel: l10n.playLeftOf(_n, widget.max),
            decreaseLabel: l10n.playCountLess,
            increaseLabel: l10n.playCountMore,
            onChanged: (v) => setState(() => _n = v),
          ),
          Text(l10n.playOf(widget.max), style: AtlasText.subtitle.copyWith(color: context.atlas.textSecondary)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        AtlasPopupButton(key: const Key('count-confirm'), text: widget.confirm ?? l10n.commonConfirm, onPressed: () => Navigator.pop(context, _n)),
      ],
    );
  }
}
