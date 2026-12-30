// CREAZIONE — la SCELTA IN ORO dei disegni 04_taverna ("oro = scelta fatta"), UNICA per caselle e
// riquadri dei passi (30/12/2026): bordo oro di 2 px e un velo d'oro sopra la card. La tinta è la
// minima di atlas_selection.dart, così i testi restano leggibili in ogni stile e tema.
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_selection.dart';

BoxDecoration creationBox(AtlasPalette p, {required bool selected}) => BoxDecoration(
      color: selected ? Color.alphaBlend(p.gold.withValues(alpha: selectionTintMin), p.surface) : p.surface,
      borderRadius: BorderRadius.circular(AtlasRadius.md),
      border: Border.all(color: selected ? p.gold : p.border, width: selected ? 2 : 1),
    );
