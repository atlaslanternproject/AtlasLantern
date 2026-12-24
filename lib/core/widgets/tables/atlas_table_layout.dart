// TABELLE — calcolo delle colonne e scelta della vista (24/12/2026), UNICO per AtlasTable.
// Misura il testo con il carattere e la grandezza del testo scelti (anche al 200%):
// - [AtlasTableMode.fit]: le colonne stanno nello spazio, il testo va a capo nelle celle;
// - [AtlasTableMode.scroll]: troppe colonne; la tabella scorre di lato dentro di sé e la
//   prima colonna resta ferma (es. le tabelle delle classi, 20 righe e molte colonne);
// - [AtlasTableMode.cards]: nemmeno così ci sta (es. 2 colonne con parole lunghe a 320 px):
//   ogni riga diventa un riquadro "intestazione: valore".
// Se una vista si sceglie male: cambiare le soglie qui sotto.
import 'package:flutter/widgets.dart';

/// Margine interno di una cella (orizzontale) e altezza minima del testo misurato.
const double atlasTableCellPadding = 8;

/// Larghezza massima di una colonna quando la tabella scorre (poi il testo va a capo).
const double _maxScrollColumn = 220;

/// La prima colonna ferma non occupa più di questa parte dello spazio.
const double _maxStickyShare = 0.45;

/// Servono almeno queste colonne per scorrere di lato (con 2 colonne: riquadri).
const int _minScrollColumns = 3;

enum AtlasTableMode { fit, scroll, cards }

class AtlasTableLayout {
  const AtlasTableLayout(this.mode, this.widths);
  final AtlasTableMode mode;

  /// Larghezza di ogni colonna (vuota con i riquadri).
  final List<double> widths;

  double get total => widths.fold(0, (a, b) => a + b);
}

double _width(String text, TextStyle style, TextScaler scaler) {
  final p = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr, textScaler: scaler)
    ..layout();
  final w = p.width;
  p.dispose();
  return w;
}

/// Sceglie la vista e le larghezze. [header] e [rows] senza "**" (testo semplice).
AtlasTableLayout layoutTable({
  required List<String> header,
  required List<List<String>> rows,
  required double available,
  required TextStyle body,
  required TextStyle bold,
  required TextScaler scaler,
}) {
  final cols = header.length;
  final minW = List<double>.filled(cols, 0);
  final natW = List<double>.filled(cols, 0);
  void measure(int c, String text, TextStyle style) {
    if (c >= cols) return;
    for (final word in text.split(RegExp(r'\s+'))) {
      final w = _width(word, style, scaler);
      if (w > minW[c]) minW[c] = w;
    }
    final full = _width(text, style, scaler);
    if (full > natW[c]) natW[c] = full;
  }

  for (var c = 0; c < cols; c++) {
    measure(c, header[c], bold);
  }
  for (final r in rows) {
    for (var c = 0; c < r.length; c++) {
      measure(c, r[c], body);
    }
  }
  const pad = 2 * atlasTableCellPadding;
  // +1: un pixel di margine contro gli arrotondamenti della misura.
  for (var c = 0; c < cols; c++) {
    minW[c] += pad + 1;
    natW[c] += pad + 1;
  }
  final sumMin = minW.fold<double>(0, (a, b) => a + b);
  final sumNat = natW.fold<double>(0, (a, b) => a + b);
  if (sumMin <= available) {
    if (sumNat <= available) {
      return AtlasTableLayout(AtlasTableMode.fit, [for (final w in natW) w * available / sumNat]);
    }
    // Lo spazio in più va alle colonne con più testo.
    final extra = available - sumMin;
    final want = sumNat - sumMin;
    return AtlasTableLayout(AtlasTableMode.fit, [for (var c = 0; c < cols; c++) minW[c] + extra * (natW[c] - minW[c]) / want]);
  }
  final maxCol = _maxScrollColumn * scaler.scale(1);
  if (cols >= _minScrollColumns && minW[0] <= available * _maxStickyShare) {
    final first = natW[0].clamp(minW[0], available * _maxStickyShare).toDouble();
    return AtlasTableLayout(AtlasTableMode.scroll, [
      first,
      for (var c = 1; c < cols; c++) natW[c].clamp(minW[c], maxCol < minW[c] ? minW[c] : maxCol).toDouble(),
    ]);
  }
  return const AtlasTableLayout(AtlasTableMode.cards, []);
}
