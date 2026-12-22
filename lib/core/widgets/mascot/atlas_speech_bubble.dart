// AtlasSpeechBubble (Q11-2): il fumetto di Lucien. UNICO fumetto dell'app: nome di
// chi parla, testo (sempre scritto a mano nei file di traduzione, mai generato),
// riga facoltativa sotto (es. "Passo 1 di 4") e azioni (pulsanti).
// La punta indica la mascotte: a sinistra (tailLeft) o in basso.
// Colori dal tema: fondo raisedSurface, bordo primary, testo textPrimary.
// Compare con un piccolo "pop" (scala da 0,6), fermo con "Riduci animazioni".
// [visibleChars] (domande frequenti, 09/12/2026): mostra solo i primi caratteri, come se
// Lucien parlasse; il resto c'è ma è trasparente, così il fumetto non cambia misura.
// [header] (domande frequenti, 22/12/2026): riga facoltativa tra il nome e il testo (es. la
// domanda che Lucien sta leggendo); resta uguale mentre il testo cambia con "Avanti".
// Se la punta è nel posto sbagliato: cambiare _tail o tailLeft.
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';

const double _tail = 12;

class AtlasSpeechBubble extends StatelessWidget {
  const AtlasSpeechBubble({
    super.key,
    required this.speaker,
    required this.text,
    this.footer,
    this.actions = const [],
    this.tailLeft = true,
    this.visibleChars,
    this.header,
  });

  final String speaker;
  final String text;
  final Widget? footer;
  final List<Widget> actions;

  /// true = punta a sinistra (Lucien accanto); false = punta in basso (Lucien sotto).
  final bool tailLeft;

  /// null = tutto il testo; altrimenti quanti caratteri si vedono (testo "che parla").
  final int? visibleChars;

  /// Riga facoltativa sopra il testo (null = niente, come prima).
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final still = MediaQuery.disableAnimationsOf(context);
    final body = Container(
      padding: const EdgeInsets.all(AtlasSpacing.md),
      decoration: BoxDecoration(
        color: p.raisedSurface,
        borderRadius: BorderRadius.circular(AtlasRadius.lg),
        border: Border.all(color: p.primary, width: 1.5),
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            speaker,
            style: AtlasText.subtitle.copyWith(color: p.primary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AtlasSpacing.xs),
          if (header != null) ...[header!, const SizedBox(height: AtlasSpacing.sm)],
          _text(p),
          if (footer != null) ...[const SizedBox(height: AtlasSpacing.sm), footer!],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: AtlasSpacing.sm),
            Wrap(alignment: WrapAlignment.end, spacing: AtlasSpacing.sm, children: actions),
          ],
        ],
      ),
    );
    final bubble = CustomPaint(
      painter: _TailPainter(fill: p.raisedSurface, line: p.primary, left: tailLeft),
      child: Padding(
        padding: tailLeft ? const EdgeInsets.only(left: _tail) : const EdgeInsets.only(bottom: _tail),
        child: body,
      ),
    );
    if (still) return bubble;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      builder: (context, s, child) => Transform.scale(
        scale: s,
        alignment: tailLeft ? Alignment.centerLeft : Alignment.bottomCenter,
        child: Opacity(opacity: ((s - 0.6) / 0.4).clamp(0.0, 1.0), child: child),
      ),
      child: bubble,
    );
  }
}

extension on AtlasSpeechBubble {
  Widget _text(AtlasPalette p) {
    final style = AtlasText.body.copyWith(color: p.textPrimary);
    final n = visibleChars;
    if (n == null || n >= text.length) return Text(text, style: style);
    // Chi usa la lettura dello schermo sente sempre la frase intera.
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Text.rich(TextSpan(style: style, children: [
        TextSpan(text: text.substring(0, n)),
        TextSpan(text: text.substring(n), style: style.copyWith(color: p.textPrimary.withValues(alpha: 0))),
      ])),
    );
  }
}

/// Punta del fumetto (triangolo con il bordo del fumetto).
class _TailPainter extends CustomPainter {
  _TailPainter({required this.fill, required this.line, required this.left});

  final Color fill;
  final Color line;
  final bool left;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (left) {
      final y = size.height / 2;
      path
        ..moveTo(_tail + 1.5, y - _tail * 0.8)
        ..lineTo(0, y)
        ..lineTo(_tail + 1.5, y + _tail * 0.8);
    } else {
      final x = size.width * 0.25;
      final b = size.height - _tail - 1.5;
      path
        ..moveTo(x - _tail * 0.8, b)
        ..lineTo(x, size.height)
        ..lineTo(x + _tail * 0.8, b);
    }
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.fill != fill || old.line != line || old.left != left;
}
