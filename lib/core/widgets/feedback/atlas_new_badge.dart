// Etichetta "NEW" UNICA dell'app (09/12/2026, richiesta del proprietario): rossa come
// sulla mappa della Home, ovunque (mappa, riquadri e carte della Biblioteca, elenco).
// Prima la Biblioteca la aveva blu e si confondeva con il resto.
// Testo: p.readableOn(p.errorStrong), contrasto ≥ 4,5 garantito da test/palette_test.dart.
// Se va cambiato l'aspetto: solo qui.
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';

class AtlasNewBadge extends StatelessWidget {
  const AtlasNewBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.xs),
      decoration: BoxDecoration(color: p.errorStrong, borderRadius: BorderRadius.circular(AtlasRadius.sm)),
      child: Text(
        context.l10n.compNew,
        style: AtlasText.subtitle.copyWith(color: p.readableOn(p.errorStrong), fontWeight: FontWeight.bold),
      ),
    );
  }
}
