// COMPENDIO — misura dei riquadri della Biblioteca quando il testo NON ci sta
// (DA-CONFERMARE n. 40, 23/12/2026: telefono stretto, testo grande).
// - Se nome (al massimo 2 righe) e numero di voci stanno nel riquadro di sempre: si
//   restituisce la misura di sempre (aspetto identico).
// - Se non ci stanno (misurati con il carattere e la dimensione veri, come li disegna
//   category_tile.dart): meno colonne, finché le parole dei nomi stanno intere, e
//   riquadri alti quanto serve, con l'icona intera.
// Solo calcoli, nessun widget. Se i riquadri cambiano: tenere uguali _pad, _gap e gli
// stili a quelli di category_tile.dart.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';

/// Margine interno del riquadro e spazio tra icona e nome (come category_tile.dart).
const double _pad = AtlasSpacing.sm;
const double _gap = AtlasSpacing.sm;

/// Icona intera quando i riquadri crescono (come _iconSmall in category_tile.dart).
const double _icon = 52;

/// Colonne e altezza dei riquadri. [grid] = misure di sempre (AtlasLayout.libraryGrid);
/// [normalHeight] = altezza di sempre; [labels] = (nome, numero o "in arrivo") per riquadro.
({int columns, double height}) libraryTileLayout(
  BuildContext context, {
  required ({int columns, double tile, double width}) grid,
  required double normalHeight,
  required double gap,
  required List<(String, String)> labels,
}) {
  final base = DefaultTextStyle.of(context).style;
  final nameStyle = base.merge(AtlasText.body.copyWith(fontWeight: FontWeight.bold));
  final countStyle = base.merge(AtlasText.subtitle);
  // Il riquadro limita il testo al 130 % (category_tile.dart).
  final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: AtlasLayout.cardMaxTextScale);
  TextPainter paint(String s, TextStyle st, {int? lines}) => TextPainter(
        text: TextSpan(text: s, style: st),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: lines,
        ellipsis: lines == null ? null : '…',
      );
  double textHeight(double tile) {
    final inner = tile - 2 * _pad;
    var most = 0.0;
    for (final (name, count) in labels) {
      final h = (paint(name, nameStyle, lines: 2)..layout(maxWidth: inner)).height +
          (paint(count, countStyle)..layout(maxWidth: inner)).height;
      most = math.max(most, h);
    }
    return 2 * _pad + _gap + most;
  }

  // Ci sta già (anche con l'icona rimpicciolita, come sempre): niente cambia.
  if (textHeight(grid.tile) <= normalHeight) return (columns: grid.columns, height: normalHeight);
  final longestWord = [
    for (final (name, _) in labels)
      for (final w in name.split(' ')) (paint(w, nameStyle)..layout()).width,
  ].fold(0.0, math.max);
  var columns = grid.columns;
  var tile = grid.tile;
  while (columns > 1 && longestWord > tile - 2 * _pad) {
    columns--;
    tile = (grid.width - gap * (columns - 1)) / columns;
  }
  return (columns: columns, height: math.max(normalHeight, textHeight(tile) + _icon));
}
