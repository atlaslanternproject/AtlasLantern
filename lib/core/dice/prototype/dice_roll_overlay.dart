// PROTOTIPO dadi 3D disegnati nel codice (opzione "b", modalità sviluppatore,
// 07/12/2026): il dado rotola su TUTTO lo schermo, rimbalza sui bordi e si ferma con
// la faccia del risultato verso chi guarda. Il lancio normale dell'app NON cambia.
// - Il risultato arriva da fuori (DiceService): qui solo l'animazione.
// - "Riduci animazioni" (Aspetto o dispositivo): niente movimento, dado già fermo.
// - Per i lettori di schermo: annuncia "d20: 17".
// Tocca ovunque per chiudere quando il dado è fermo.
// 08/12/2026 (prove del proprietario): risultato nel riquadro UNICO del tiro
// (DiceRollResultView, "14 + 5 = 19") sotto il dado, mai sopra; "Tocca per chiudere"
// piccolo e nello stile del tema (prima mancava il Material: testo enorme sottolineato);
// il dado rotola solo nell'area sopra il riquadro e si ferma al centro.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_spacing.dart';
import '../dice_roll_result.dart';
import '../dice_type.dart';
import '../widgets/dice_roll_result_view.dart';
import 'dice_mesh.dart';
import 'dice_painter.dart';
import 'dice_physics.dart';

/// Forme disponibili nel prototipo.
DiceMesh? prototypeMeshFor(DiceType type) => switch (type) {
  DiceType.d6 => DiceMesh.d6,
  DiceType.d20 => DiceMesh.d20,
  _ => null,
};

Future<void> showDicePrototypeRoll(
  BuildContext context,
  DiceRollResult result,
) => showGeneralDialog<void>(
  context: context,
  barrierDismissible: false,
  barrierColor: context.atlas.scrim,
  pageBuilder: (_, _, _) => DiceRollOverlay(result: result),
);

class DiceRollOverlay extends StatefulWidget {
  const DiceRollOverlay({super.key, required this.result});
  final DiceRollResult result;

  @override
  State<DiceRollOverlay> createState() => _DiceRollOverlayState();
}

class _DiceRollOverlayState extends State<DiceRollOverlay>
    with SingleTickerProviderStateMixin {
  // Creato subito (non alla prima richiesta): con "Riduci animazioni" non parte mai,
  // ma deve esistere per essere chiuso in dispose().
  late final Ticker _ticker;
  final _frame = ValueNotifier<int>(0);
  DicePhysics? _physics;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  void _tick(Duration now) {
    final p = _physics;
    if (p == null) return;
    // Passi piccoli e fissi: movimento uguale su schermi lenti e veloci.
    var dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    while (dt > 0 && !p.done) {
      p.step(dt.clamp(0, 1 / 120));
      dt -= 1 / 120;
    }
    _frame.value++;
    if (p.done) {
      _ticker.stop();
      setState(() {});
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = widget.result.diceType;
    final mesh = prototypeMeshFor(type)!;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final label = context.l10n.devDice3dResult(
      type.name,
      widget.result.naturalRoll,
    );
    final done = _physics?.done ?? false;
    final dice = LayoutBuilder(
      builder: (context, box) {
        if (_physics == null) {
          _physics = DicePhysics(
            mesh: mesh,
            result: widget.result.naturalRoll,
            area: box.biggest,
            radius: (box.biggest.shortestSide * 0.16).clamp(48, 110),
          );
          if (reduce) {
            _physics!.finishNow();
            // Già fermo: ridisegna per mostrare il riquadro del risultato.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() {});
            });
          } else {
            _ticker.start();
          }
        }
        return Semantics(
          container: true,
          label: label,
          child: CustomPaint(
            size: box.biggest,
            painter: DicePainter(
              physics: _physics!,
              palette: context.atlas,
              repaint: _frame,
            ),
          ),
        );
      },
    );
    // Material: stili di testo del tema (senza, Flutter li mostra grandi e sottolineati).
    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: done ? () => Navigator.of(context).pop() : null,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AtlasSpacing.md),
            child: Column(
              children: [
                Expanded(child: dice),
                // Spazio del riquadro tenuto fin dall'inizio: il dado non ci finisce sopra.
                Visibility(
                  visible: done,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AtlasLayout.popupMaxWidth,
                    ),
                    child: Column(
                      children: [
                        // Il dado ha già fatto l'animazione: il riquadro compare fermo.
                        MediaQuery(
                          data: MediaQuery.of(
                            context,
                          ).copyWith(disableAnimations: true),
                          child: DiceRollResultView(result: widget.result),
                        ),
                        const SizedBox(height: AtlasSpacing.sm),
                        Text(
                          context.l10n.devDice3dClose,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: context.atlas.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
