// Effetti sul risultato di un tiro (motore dei dadi, 03/12/2026):
// - critico (20 naturale sul d20): bagliore oro che pulsa due volte;
// - fallimento critico (1 naturale sul d20): scossa e crepa ("il dado si rompe").
// Con "Riduci animazioni" (Aspetto o dispositivo) niente movimento: bagliore
// fermo e crepa ferma. Il significato non è affidato solo al colore: il risultato
// mostra sempre anche icona e scritta (dice_roll_result_view.dart).
// Se l'effetto è troppo forte: cambiare _glowMax e _shake.
import 'dart:math';
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';

const double _glowMax = 26; // raggio massimo del bagliore
const double _shake = 8; // spostamento massimo della scossa (px)

enum DiceRollEffect { none, critical, fumble }

class DiceRollEffects extends StatefulWidget {
  const DiceRollEffects({super.key, required this.effect, required this.child});

  final DiceRollEffect effect;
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
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        // Critico: due pulsazioni che si fermano su un bagliore medio.
        final glow = critical ? (0.5 + 0.5 * sin(t * 2 * pi * 2).abs()) * _glowMax : 10.0;
        // Fallimento: scossa che si smorza.
        final dx = critical ? 0.0 : sin(t * pi * 8) * _shake * (1 - t);
        return Transform.translate(
          offset: Offset(dx, 0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AtlasRadius.md),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: glow, spreadRadius: 1),
              ],
            ),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
