// PROTOTIPO dadi 3D disegnati nel codice (opzione "b", modalità sviluppatore,
// 07/12/2026): il dado rotola su TUTTO lo schermo, rimbalza sui bordi e si ferma con
// la faccia del risultato verso chi guarda. Il lancio normale dell'app NON cambia.
// - Il risultato arriva da fuori (DiceService): qui solo l'animazione.
// - "Riduci animazioni" (Aspetto o dispositivo): niente movimento, dado già fermo.
// - Per i lettori di schermo: annuncia "d20: 17".
// Tocca ovunque per chiudere quando il dado è fermo.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_spacing.dart';
import '../dice_type.dart';
import 'dice_mesh.dart';
import 'dice_painter.dart';
import 'dice_physics.dart';

/// Forme disponibili nel prototipo.
DiceMesh? prototypeMeshFor(DiceType type) => switch (type) {
      DiceType.d6 => DiceMesh.d6,
      DiceType.d20 => DiceMesh.d20,
      _ => null,
    };

Future<void> showDicePrototypeRoll(BuildContext context, DiceType type, int result) =>
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: context.atlas.scrim,
      pageBuilder: (_, _, _) => DiceRollOverlay(type: type, result: result),
    );

class DiceRollOverlay extends StatefulWidget {
  const DiceRollOverlay({super.key, required this.type, required this.result});
  final DiceType type;
  final int result;

  @override
  State<DiceRollOverlay> createState() => _DiceRollOverlayState();
}

class _DiceRollOverlayState extends State<DiceRollOverlay> with SingleTickerProviderStateMixin {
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
    final mesh = prototypeMeshFor(widget.type)!;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final label = context.l10n.devDice3dResult(widget.type.name, widget.result);
    return LayoutBuilder(builder: (context, box) {
      if (_physics == null) {
        _physics = DicePhysics(
          mesh: mesh,
          result: widget.result,
          area: box.biggest,
          radius: (box.biggest.shortestSide * 0.12).clamp(48, 110),
        );
        if (reduce) {
          _physics!.finishNow();
        } else {
          _ticker.start();
        }
      }
      final done = _physics!.done;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: done ? () => Navigator.of(context).pop() : null,
        child: Stack(children: [
          Positioned.fill(
            child: Semantics(
              liveRegion: done,
              label: done ? label : null,
              child: CustomPaint(
                painter: DicePainter(physics: _physics!, palette: context.atlas, repaint: _frame),
              ),
            ),
          ),
          if (done)
            Positioned(
              left: 0,
              right: 0,
              bottom: AtlasSpacing.xxl,
              child: Column(children: [
                Text(label, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: context.atlas.textPrimary)),
                const SizedBox(height: AtlasSpacing.sm),
                Text(context.l10n.devDice3dClose, style: TextStyle(color: context.atlas.textSecondary)),
              ]),
            ),
        ]),
      );
    });
  }
}
