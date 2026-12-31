// SCHEDA IN PDF — i pezzi del foglio (disegni "pdf-pagina1" e "pdf-incantesimi", 31/12/2026): foglio
// A4, riquadro con il titolo in basso, righe per scrivere a mano, testo che si adatta allo spazio.
// La stessa pagina si vede in anteprima e finisce nel PDF: le misure sono quelle del foglio, non
// dello schermo, e il testo non segue la grandezza scelta nell'app.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_paper_colors.dart';
import '../../../../../core/theme/atlas_typography.dart';

/// A4 a 96 punti per pollice.
const Size paperSize = Size(794, 1123);
const double paperMargin = 30;
const double paperGap = 8;

/// Grandezze del testo sul foglio (12 = 9 punti in stampa).
const double paperText = 12;
const double paperSmall = 10;
const double paperTextMin = 7.5;

/// Il foglio con il piede "AtlasLantern, regole 2024 … Pagina 1".
class PaperSheet extends StatelessWidget {
  const PaperSheet({super.key, required this.colors, required this.number, required this.child});

  final AtlasPaperColors colors;
  final int number;
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: Container(
          width: paperSize.width,
          height: paperSize.height,
          color: colors.sheet,
          padding: const EdgeInsets.fromLTRB(paperMargin, paperMargin, paperMargin, paperMargin / 2),
          child: DefaultTextStyle.merge(
            style: TextStyle(fontSize: paperText, height: 1.25, color: colors.ink, fontWeight: FontWeight.normal, decoration: TextDecoration.none),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: child),
              const SizedBox(height: paperGap),
              DefaultTextStyle.merge(
                style: TextStyle(fontSize: paperSmall, color: colors.muted),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(context.l10n.pdfFooter), Text(context.l10n.pdfPage(number))]),
              ),
            ]),
          ),
        ),
      );
}

/// Titolo piccolo in maiuscoletto, sotto ogni riquadro.
class PaperLabel extends StatelessWidget {
  const PaperLabel(this.text, {super.key, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(),
      textAlign: TextAlign.center, style: AtlasText.caption.withTitleFont(context).copyWith(fontSize: 9, height: 1.2, letterSpacing: .5, fontWeight: FontWeight.bold, color: color));
}

class PaperBox extends StatelessWidget {
  const PaperBox({super.key, required this.colors, required this.child, this.label, this.gold = false, this.fill = false, this.height, this.padding = 8});

  final AtlasPaperColors colors;
  final Widget child;
  final String? label;

  /// Bordo oro: carattere, storia, magia.
  final bool gold;

  /// Il contenuto riempie l'altezza (con [height] o dentro Expanded).
  final bool fill;
  final double? height;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final color = gold ? colors.accent : colors.main;
    return Container(
      height: height,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(color: colors.box, border: Border.all(color: color, width: 1.2), borderRadius: BorderRadius.circular(10)),
      child: Column(mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (fill) Expanded(child: child) else child,
        if (label != null) ...[const SizedBox(height: 4), PaperLabel(label!, color: color)],
      ]),
    );
  }
}

/// Un valore grande con il titolo sotto (CA, Iniziativa, Competenza).
class PaperNumber extends StatelessWidget {
  const PaperNumber({super.key, required this.colors, required this.value, required this.label});
  final AtlasPaperColors colors;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => PaperBox(
        colors: colors,
        label: label,
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: AtlasText.sectionTitle.withTitleFont(context).copyWith(fontSize: 22, height: 1.2, color: colors.ink))),
      );
}

/// "Warlock 5" su una riga e sotto "Classe e livello"; vuoto = riga da riempire a mano.
class PaperField extends StatelessWidget {
  const PaperField({super.key, required this.colors, required this.value, required this.label});
  final AtlasPaperColors colors;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          height: 22,
          width: double.infinity,
          alignment: Alignment.bottomLeft,
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
          child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.bottomLeft, child: Text(value, maxLines: 1, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold))),
        ),
        Text(label, style: TextStyle(fontSize: 9.5, color: colors.muted)),
      ]);
}

/// Righe per scrivere a mano, dal bordo alto a quello basso.
class PaperLines extends StatelessWidget {
  const PaperLines({super.key, required this.colors, this.step = 20});
  final AtlasPaperColors colors;
  final double step;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _Lines(colors.line, step), size: Size.infinite);
}

class _Lines extends CustomPainter {
  const _Lines(this.color, this.step);
  final Color color;
  final double step;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()..color = color..strokeWidth = 1;
    for (var y = step; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
    }
  }

  @override
  bool shouldRepaint(_Lines old) => old.color != color || old.step != step;
}

/// Testo che riempie il riquadro: si rimpicciolisce finché ci sta (non sotto [paperTextMin], poi "…");
/// lo spazio che avanza diventa righe per scrivere.
class PaperFill extends StatelessWidget {
  const PaperFill({super.key, required this.colors, required this.text, this.lines = true});
  final AtlasPaperColors colors;
  final InlineSpan text;
  final bool lines;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final base = DefaultTextStyle.of(context).style;
        TextPainter measured(double size) => TextPainter(text: TextSpan(style: base.copyWith(fontSize: size), children: [text]), textDirection: TextDirection.ltr)..layout(maxWidth: c.maxWidth);
        var size = paperText;
        var painter = measured(size);
        while (painter.height > c.maxHeight && size > paperTextMin) {
          painter.dispose();
          painter = measured(size -= .5);
        }
        final height = painter.height, row = painter.preferredLineHeight, empty = text.toPlainText().isEmpty;
        painter.dispose();
        final style = base.copyWith(fontSize: size);
        if (empty) return lines ? PaperLines(colors: colors) : const SizedBox.shrink();
        if (height > c.maxHeight) {
          return Text.rich(text, style: style, maxLines: (c.maxHeight / row).floor().clamp(1, 1000), overflow: TextOverflow.ellipsis);
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text.rich(text, style: style), if (lines) Expanded(child: PaperLines(colors: colors))]);
      });
}

/// Pallino di competenza (pieno, vuoto; doppio bordo = Maestria) e caselle da segnare a mano.
class PaperDot extends StatelessWidget {
  const PaperDot({super.key, required this.colors, this.on = false, this.twice = false, this.diamond = false, this.size = 9});
  final AtlasPaperColors colors;
  final bool on;
  final bool twice;
  final bool diamond;
  final double size;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: on ? colors.main : colors.box, border: Border.all(color: colors.main), shape: diamond ? BoxShape.rectangle : BoxShape.circle),
      child: twice ? Container(width: size * .4, height: size * .4, decoration: BoxDecoration(color: colors.box, shape: BoxShape.circle)) : null,
    );
    return diamond ? Padding(padding: const EdgeInsets.all(3), child: Transform.rotate(angle: .785398, child: mark)) : mark;
  }
}
