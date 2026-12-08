// Crea la versione "tema chiaro" delle icone disegnate per il tema scuro (bianco +
// colori pastello), dal prototipo della chat del 08/12/2026 (icone_tema_chiaro.py):
// - parti bianche/grigie → inchiostro blu notte #16263A;
// - parti colorate → stessa tinta, scurita a passi del 2 % finché il contrasto arriva a
//   3,2 sulla tinta chiara più scura di TUTTI gli stili (minimo per la grafica = 3).
// Le tinte chiare si leggono da lib/core/theme/atlas_style.dart (righe "light: [...]")
// e dalla palette chiara di Atlas (atlas_palette.dart): se cambia uno stile, rilanciare.
// Uso (dalla cartella app):
//   dart run tool/make_light_icons.dart assets/icons/spells assets/icons/spells_light
//   dart run tool/make_light_icons.dart assets/models/items assets/models/items_light
// Nome del file invariato (= ID stabile). Controllo: test/light_icons_test.dart.
// Se un'icona chiara viene troppo scura o troppo chiara: cambiare _target o _greySat.
import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;

/// Blu notte delle parti bianche/grigie.
const int _navy = 0x16263A;

/// Contrasto cercato per le parti colorate (il minimo per la grafica è 3).
const double _target = 3.2;

/// Sotto questa saturazione un colore conta come bianco/grigio.
const double _greySat = 0.18;

double _channel(double c) {
  final s = c / 255;
  return s <= 0.03928 ? s / 12.92 : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
}

double _lum(double r, double g, double b) => 0.2126 * _channel(r) + 0.7152 * _channel(g) + 0.0722 * _channel(b);

/// Tinte chiare: tutte le "light: [...]" di atlas_style.dart + fondo, fondo secondario
/// e card della palette chiara (atlas_palette.dart).
List<int> readLightTints() {
  final hex = RegExp(r'0xFF([0-9A-Fa-f]{6})');
  final style = File('lib/core/theme/atlas_style.dart').readAsStringSync();
  final tints = <int>[
    for (final m in RegExp(r'light: \[([^\]]*)\]').allMatches(style))
      for (final h in hex.allMatches(m.group(1)!)) int.parse(h.group(1)!, radix: 16),
  ];
  final palette = File('lib/core/theme/atlas_palette.dart').readAsStringSync();
  final light = palette.substring(palette.indexOf('static const light'));
  for (final field in ['background', 'backgroundSecondary', 'surface']) {
    final m = RegExp('    $field: Color\\(0xFF([0-9A-Fa-f]{6})\\)').firstMatch(light)!;
    tints.add(int.parse(m.group(1)!, radix: 16));
  }
  return tints;
}

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('Uso: dart run tool/make_light_icons.dart <origine> <destinazione>');
    exit(64);
  }
  final tints = readLightTints();
  final worst = tints
      .map((t) => _lum(((t >> 16) & 255).toDouble(), ((t >> 8) & 255).toDouble(), (t & 255).toDouble()))
      .reduce(math.min);
  final cache = <int, int>{};
  int recolor(int r, int g, int b) => cache.putIfAbsent((r << 16) | (g << 8) | b, () {
        final mx = math.max(r, math.max(g, b)), mn = math.min(r, math.min(g, b));
        final sat = mx > 0 ? (mx - mn) / mx : 0.0;
        if (sat < _greySat) return _navy;
        var t = 0.0;
        for (var i = 0; i < 60; i++) {
          final k = 1 - t;
          if ((worst + 0.05) / (_lum(r * k, g * k, b * k) + 0.05) >= _target) break;
          t = math.min(t + 0.02, 0.95);
        }
        final k = 1 - t;
        return ((r * k).round() << 16) | ((g * k).round() << 8) | (b * k).round();
      });

  final out = Directory(args[1])..createSync(recursive: true);
  var n = 0;
  for (final f in Directory(args[0]).listSync().whereType<File>().where((f) => f.path.endsWith('.png'))) {
    final src = img.decodePng(f.readAsBytesSync())!.convert(numChannels: 4);
    for (final p in src) {
      if (p.a == 0) continue;
      final c = recolor(p.r.toInt(), p.g.toInt(), p.b.toInt());
      p
        ..r = (c >> 16) & 255
        ..g = (c >> 8) & 255
        ..b = c & 255;
    }
    File('${out.path}/${f.uri.pathSegments.last}').writeAsBytesSync(img.encodePng(src, level: 9));
    n++;
  }
  stdout.writeln('$n icone create in ${out.path} (tinte lette: ${tints.length})');
}
