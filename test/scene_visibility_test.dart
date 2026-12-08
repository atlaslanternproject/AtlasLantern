// Scene degli stili visibili (08/12/2026): contrasto dei segni della scena sul fondo,
// misurato con un segno "tipico" (inchiostro dello stile all'opacità di riferimento
// sceneRefAlpha × sceneStrength) sulla tinta dello sfondo in cui si vede meno.
// Minimo comune: sceneMinContrast, temi scuro e chiaro. Il testo resta protetto
// dalle card piene (selection_test.dart). Con SCENE_TABLE=1 stampa la tabella.
// Se fallisce: core/theme/atlas_style_palette.dart (inchiostro della scena nel chiaro).
import 'dart:io';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_selection.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_style.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final table = StringBuffer('| Stile | Scuro | Chiaro |\n|---|---|---|\n');
  test('segni delle scene ≥ $sceneMinContrast su ogni fondo', () {
    final fails = <String>[];
    for (final s in atlasStyles.where((s) => s.id != 'none')) {
      final v = [for (final light in [false, true]) sceneMarkContrast(buildAppTheme(style: s.id, light: light).extension<AtlasPalette>()!)];
      table.writeln('| ${s.id} | ${v[0].toStringAsFixed(2)} | ${v[1].toStringAsFixed(2)} |');
      for (final (i, x) in v.indexed) {
        if (x < sceneMinContrast) fails.add('${s.id} ${i == 0 ? 'scuro' : 'chiaro'} ${x.toStringAsFixed(2)}');
      }
    }
    if (Platform.environment['SCENE_TABLE'] == '1') {
      // ignore: avoid_print
      print(table);
    }
    expect(fails, isEmpty);
  });
}
