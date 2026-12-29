// MAPPA CON ZONE DA TOCCARE (29/12/2026, Parte 5): componente GENERICO, senza nomi né dati di
// gioco. Disegna un'immagine (byte) alla larghezza disponibile, sopra le scritte (centro x, linea
// di base y, misura, righe, colore e alone presi dai dati) e le zone rotonde da toccare.
// - scritte alla misura del disegno (il testo al 200% non le accavalla), zoom con due dita;
// - zona toccata = centro più vicino (se due zone si sovrappongono); area minima 48×48;
// - ogni zona ha un'etichetta per i lettori di schermo e si raggiunge da tastiera;
// - zona scelta: anello attorno al simbolo (colore primario del tema).
// Coordinate nella scala del disegno ([width]×[height]): si moltiplicano per la scala.
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_palette.dart';

class MapZone {
  const MapZone({required this.key, required this.x, required this.y, required this.radius, required this.label});
  final String key;
  final double x, y, radius;
  final String label;
}

class MapLabel {
  const MapLabel({required this.text, required this.x, required this.y, required this.size, required this.lines,
      required this.title, required this.weight, required this.color, required this.halo});
  final String text;
  final double x, y, size;
  final int lines;
  final bool title;
  final int weight;
  final Color color, halo;
}

/// Divide [text] in [lines] righe tra le parole, più uguali possibile.
List<String> splitLabel(String text, int lines) {
  final words = text.split(' ');
  if (lines <= 1 || words.length <= 1) return [text];
  final target = text.length / lines;
  final out = <String>[];
  var cur = '';
  for (final w in words) {
    if (cur.isNotEmpty && cur.length + w.length / 2 > target && out.length < lines - 1) {
      out.add(cur);
      cur = w;
    } else {
      cur = cur.isEmpty ? w : '$cur $w';
    }
  }
  return [...out, cur];
}

class ZoneMap extends StatelessWidget {
  const ZoneMap({super.key, required this.image, required this.width, required this.height, required this.zones,
      required this.labels, required this.selected, required this.onSelect});

  final MemoryImage image;
  final double width, height;
  final List<MapZone> zones;
  final List<MapLabel> labels;
  final String? selected;
  final ValueChanged<MapZone> onSelect;

  MapZone? _nearest(Offset p, double scale) {
    MapZone? best;
    var bestD = double.infinity;
    for (final z in zones) {
      final d = (Offset(z.x * scale, z.y * scale) - p).distance;
      final reach = (z.radius * scale).clamp(AtlasLayout.minTouchTarget / 2, double.infinity);
      if (d <= reach && d < bestD) (best, bestD) = (z, d);
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return LayoutBuilder(builder: (context, c) {
      final scale = c.maxWidth / width;
      final h = height * scale;
      Widget label(MapLabel l) {
        final rows = splitLabel(l.text, l.lines);
        final style = TextStyle(
          fontFamily: (l.title ? theme.titleLarge : theme.bodyMedium)?.fontFamily,
          fontSize: l.size * scale,
          fontWeight: l.weight >= 700 ? FontWeight.bold : FontWeight.w600,
          height: 1.02,
        );
        final w = c.maxWidth;
        return Positioned(
          left: l.x * scale - w / 2,
          top: l.y * scale - l.size * scale * 0.8,
          width: w,
          child: ExcludeSemantics(
            child: Stack(children: [
              Text(rows.join('\n'), textAlign: TextAlign.center, textScaler: TextScaler.noScaling,
                  style: style.copyWith(foreground: Paint()..style = PaintingStyle.stroke..strokeWidth = 4 * scale..color = l.halo)),
              Text(rows.join('\n'), textAlign: TextAlign.center, textScaler: TextScaler.noScaling, style: style.copyWith(color: l.color)),
            ]),
          ),
        );
      }

      Widget zone(MapZone z) {
        final r = (z.radius * scale).clamp(AtlasLayout.minTouchTarget / 2, double.infinity);
        final on = z.key == selected;
        return Positioned(
          left: z.x * scale - r,
          top: z.y * scale - r,
          width: r * 2,
          height: r * 2,
          child: Semantics(
            button: true,
            selected: on,
            label: z.label,
            onTap: () => onSelect(z),
            // Il tocco col dito lo gestisce la mappa (centro più vicino); qui solo tastiera e lettori.
            child: IgnorePointer(
              child: InkWell(
              key: Key('map-zone-${z.key}'),
              customBorder: const CircleBorder(),
              onTap: () => onSelect(z),
              child: on
                  ? DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: context.atlas.primary, width: 3)))
                  : const SizedBox.expand(),
              ),
            ),
          ),
        );
      }

      return SizedBox(
        height: h,
        child: InteractiveViewer(
          maxScale: 4,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapUp: (d) {
              final z = _nearest(d.localPosition, scale);
              if (z != null) onSelect(z);
            },
            child: Stack(clipBehavior: Clip.hardEdge, children: [
              Positioned.fill(child: Image(image: image, fit: BoxFit.fill, excludeFromSemantics: true)),
              for (final l in labels) label(l),
              for (final z in zones) zone(z),
            ]),
          ),
        ),
      );
    });
  }
}
