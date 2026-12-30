// CREAZIONE — il PANORAMA illustrato dei disegni "crea-*" (30/12/2026): cielo con luna e stelle,
// monti, un soggetto (castello, studio o monti con la porta), alberi davanti e l'emblema tondo in
// basso a sinistra. Disegnato a mano con le sagome del disegno approvato (360×200, ritagliato al
// centro): nessuna immagine, nessuna libreria. Colori: atlas_scene_colors.dart. È decorativo: il
// lettore di schermo lo salta. Fermo: nessuna animazione.
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_map_colors.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_scene_colors.dart';
import '../../../core/theme/atlas_spacing.dart';

/// Soggetto: castello (Classe, Incantesimi, Riepilogo), studio (Background, Lingue), monti (Specie).
enum CreationScene { castle, study, mountains }

/// Diametro dell'emblema sul telefono e sugli schermi grandi.
const double creationEmblemSmall = 72;
const double creationEmblemLarge = 84;

class CreationPanorama extends StatelessWidget {
  const CreationPanorama({super.key, required this.scene, required this.emblem});

  final CreationScene scene;

  /// L'emblema, disegnato con la misura che riceve (icona della voce o ritratto).
  final Widget Function(double size) emblem;

  @override
  Widget build(BuildContext context) {
    final phone = AtlasLayout.isPhone(context);
    final light = Theme.of(context).brightness == Brightness.light;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AtlasRadius.md),
        child: SizedBox(
          width: double.infinity,
          height: phone ? AtlasLayout.creationPanoramaPhone : AtlasLayout.creationPanoramaLarge,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: CreationPanoramaPainter(scene, AtlasSceneColors.of(context.atlas, light: light)),
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: phone ? AtlasSpacing.sm : AtlasSpacing.md, vertical: phone ? AtlasSpacing.sm : AtlasSpacing.md),
                  child: emblem(phone ? creationEmblemSmall : creationEmblemLarge),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Misure del disegno e quanto il soggetto sta più a destra (lascia posto all'emblema).
const Size _view = Size(360, 200);
const double _shift = 48;

// Sagome del disegno: coppie x, y.
const _far = <double>[0, 150, 52, 86, 82, 124, 126, 62, 174, 136, 214, 88, 260, 146, 298, 100, 360, 166, 360, 210, 0, 210];
const _near = <double>[0, 172, 60, 130, 112, 164, 174, 134, 244, 166, 298, 132, 360, 172, 360, 200, 0, 200];
const _trees = <double>[
  0, 200, 0, 174, 12, 154, 24, 174, 34, 158, 46, 180, 60, 166, 74, 184, 286, 184, //
  298, 164, 310, 182, 322, 158, 336, 184, 348, 168, 360, 186, 360, 200,
];
const _castle = <double>[
  120, 170, 120, 118, 134, 118, 134, 96, 142, 80, 150, 96, 150, 118, 162, 118, 162, 84, 174, 60, //
  186, 84, 186, 118, 198, 118, 198, 98, 206, 84, 214, 98, 214, 118, 228, 118, 228, 170,
];
const _mountain = <double>[150, 170, 184, 118, 196, 136, 210, 110, 250, 170];
const _castleWindows = <Offset>[Offset(140, 104), Offset(172, 92), Offset(172, 112), Offset(204, 106), Offset(150, 136), Offset(192, 136)];
const _stars = <(double, double, double)>[
  (30, 30, 1.9), (70, 58, 1.2), (120, 22, 1.2), (165, 48, 1.9), (210, 20, 1.2), (250, 60, 1.2), //
  (300, 34, 1.9), (335, 70, 1.2), (95, 90, 1.2), (280, 95, 1.9), (45, 105, 1.2),
];
const _books = <double>[118, 127, 137, 150, 162, 205, 216, 226, 236];

Path _shape(List<double> xy) => Path()..addPolygon([for (var i = 0; i < xy.length; i += 2) Offset(xy[i], xy[i + 1])], true);

class CreationPanoramaPainter extends CustomPainter {
  const CreationPanoramaPainter(this.scene, this.colors);

  final CreationScene scene;
  final AtlasSceneColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    Paint fill(Color c) => Paint()..color = c;
    final k = (size.width / _view.width) > (size.height / _view.height) ? size.width / _view.width : size.height / _view.height;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate((size.width - _view.width * k) / 2, (size.height - _view.height * k) / 2)
      ..scale(k);
    final sky = Offset.zero & _view;
    canvas.drawRect(
        sky, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [colors.skyTop, colors.skyBottom]).createShader(sky));
    for (final (x, y, r) in _stars) {
      canvas.drawCircle(Offset(x, y), r, fill(colors.star));
    }
    canvas
      ..drawCircle(const Offset(66, 42), 15, fill(colors.moon))
      ..drawPath(_shape(_far), fill(colors.far))
      ..drawPath(_shape(_near), fill(colors.near))
      ..save()
      ..translate(_shift, 0);
    _subject(canvas, fill);
    canvas
      ..restore()
      ..drawPath(_shape(_trees), fill(colors.trees))
      ..restore();
  }

  void _subject(Canvas canvas, Paint Function(Color) fill) {
    final line = Paint()
      ..color = colors.outline
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.5;
    void body(Path path) => canvas
      ..drawPath(path, fill(colors.subject))
      ..drawPath(path, line);
    void window(Offset at) => canvas.drawRRect(RRect.fromRectAndRadius(at & const Size(4, 7), const Radius.circular(2)), fill(mapLamp));
    switch (scene) {
      case CreationScene.castle:
        body(_shape(_castle));
        _castleWindows.forEach(window);
      case CreationScene.study:
        body(Path()
          ..moveTo(96, 170)
          ..lineTo(96, 96)
          ..arcToPoint(const Offset(264, 96), radius: const Radius.elliptical(84, 70))
          ..lineTo(264, 170)
          ..close());
        for (final y in const [118.0, 146.0]) {
          canvas.drawLine(Offset(112, y), Offset(248, y), line);
        }
        for (final (i, x) in _books.indexed) {
          final up = 3.0 * (i % 3), down = 3.0 * (i % 2);
          canvas
            ..drawRect(Rect.fromLTWH(x, 98 + up, 7, 20 - up), fill(i.isEven ? colors.bookLight : colors.bookDark))
            ..drawRect(Rect.fromLTWH(x + 2, 127 + down, 7, 19 - down), fill(i.isEven ? AtlasSceneColors.bookLeather : colors.bookLight));
        }
        window(const Offset(180, 104));
      case CreationScene.mountains:
        body(_shape(_mountain));
        canvas.drawRect(const Rect.fromLTRB(176, 148, 192, 170), fill(colors.door));
        window(const Offset(182, 154));
    }
  }

  @override
  bool shouldRepaint(CreationPanoramaPainter old) => old.scene != scene || old.colors != colors;
}
