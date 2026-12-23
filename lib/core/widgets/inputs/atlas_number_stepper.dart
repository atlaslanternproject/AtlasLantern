// UNICO componente per un numero con "−" e "+" (F5.3, 22/12/2026): Forza del personaggio,
// monete della borsa, quantità degli oggetti. Pulsanti da 48 px (AtlasLayout.minTouchTarget);
// toccando il numero (se [onTapValue] c'è) si scrive il valore esatto
// (atlas_number_popup.dart). Il lettore di schermo legge [valueLabel] e i due pulsanti.
// Numeri lunghi con il testo grande (9.999.999 al 200 %): il numero si rimpicciolisce per
// stare nella riga (F5.7), i pulsanti restano da 48. Colori solo dal tema. Se i pulsanti
// sono troppo vicini: cambiare _gap.
import 'package:flutter/material.dart';
import '../icons/atlas_icon.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';

const double _gap = AtlasSpacing.xs;

class AtlasNumberStepper extends StatelessWidget {
  const AtlasNumberStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.decreaseLabel,
    required this.increaseLabel,
    this.min = 0,
    this.max = 9999,
    this.valueLabel,
    this.onTapValue,
    this.enabled = true,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final String decreaseLabel;
  final String increaseLabel;

  /// Testo letto dal lettore di schermo per il numero (es. "Forza 10").
  final String? valueLabel;

  /// Tocco sul numero: di solito apre il pop-up per scrivere il valore.
  final VoidCallback? onTapValue;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final number = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: AtlasLayout.minTouchTarget, minHeight: AtlasLayout.minTouchTarget),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('$value', style: AtlasText.optionTitle.copyWith(color: p.textPrimary)),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: decreaseLabel,
          onPressed: enabled && value > min ? () => onChanged(value - 1) : null,
          icon: const AtlasIcon(AtlasIcons.setMinus),
        ),
        const SizedBox(width: _gap),
        Flexible(
          child: Semantics(
            label: valueLabel,
            button: onTapValue != null && enabled,
            excludeSemantics: valueLabel != null,
            child: onTapValue == null || !enabled
                ? number
                : InkWell(borderRadius: BorderRadius.circular(AtlasRadius.sm), onTap: onTapValue, child: number),
          ),
        ),
        const SizedBox(width: _gap),
        IconButton(
          tooltip: increaseLabel,
          onPressed: enabled && value < max ? () => onChanged(value + 1) : null,
          icon: const AtlasIcon(AtlasIcons.setPlus),
        ),
      ],
    );
  }
}
