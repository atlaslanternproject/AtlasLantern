// Effetti sul risultato di un tiro (motore dei dadi, 03/12/2026):
// - critico (20 naturale sul d20): bagliore oro che pulsa due volte;
// - fallimento critico (1 naturale sul d20): dal 28/12/2026 (mockup, regola 5 di Yato) il
//   dado si SPEZZA A METÀ e le due metà si allontanano (dice_break.dart), al posto della scossa;
//   un tocco salta l'animazione.
// Con "Riduci animazioni" (Aspetto o dispositivo) niente movimento: bagliore
// fermo e dado già spezzato, fermo. Il significato non è affidato solo al colore: il risultato
// mostra sempre anche icona e scritta (dice_roll_result_view.dart).
// Se l'effetto è troppo forte: cambiare _glowMax (e _spread/_tilt in dice_break.dart).
import 'dart:math';
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../dice_type.dart';
import 'dice_break.dart';

const double _glowMax = 26; // raggio massimo del bagliore

enum DiceRollEffect { none, critical, fumble }

class DiceRollEffects extends StatefulWidget {
  const DiceRollEffects({super.key, required this.effect, required this.child, this.diceType = DiceType.d20});

  final DiceRollEffect effect;

  /// Dado da spezzare nel fallimento critico (il disegno del dado del tiro).
  final DiceType diceType;
  final Widget child;

  @override
  State<DiceRollEffects> createState() => _DiceRollEffectsState();
}

class _DiceRollEffectsState extends State<DiceRollEffects>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(DiceRollEffects old) {
    super.didUpdateWidget(old);
    if (old.effect != widget.effect || old.child.key != widget.child.key) _start();
  }

  void _start() {
    if (widget.effect == DiceRollEffect.none || MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
      return;
    }
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.effect == DiceRollEffect.none) return widget.child;
    final critical = widget.effect == DiceRollEffect.critical;
    final color = critical ? context.atlas.gold : context.atlas.error;
    if (!critical) return _fumble(color);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        // Critico: due pulsazioni che si fermano su un bagliore medio.
        final glow = (0.5 + 0.5 * sin(t * 2 * pi * 2).abs()) * _glowMax;
        return _glow(color, glow, child!);
      },
      child: widget.child,
    );
  }

  Widget _glow(Color color, double radius, Widget child) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: radius, spreadRadius: 1)],
        ),
        child: child,
      );

  /// Fallimento: il dado spezzato sopra il riquadro del risultato (bagliore rosso fermo).
  /// Un tocco porta subito alla fine.
  Widget _fumble(Color color) => GestureDetector(
        key: const Key('dice-break'),
        behavior: HitTestBehavior.translucent,
        onTap: () => _c.value = 1,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) => DiceBreak(type: widget.diceType, progress: _c.value),
          ),
          const SizedBox(height: AtlasSpacing.sm),
          _glow(color, 10, widget.child),
        ]),
      );
}
