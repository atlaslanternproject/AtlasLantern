// Etichetta "NEW" UNICA dell'app (09/12/2026, richiesta del proprietario): rossa come
// sulla mappa della Home, ovunque (mappa, riquadri e carte della Biblioteca, elenco).
// Prima la Biblioteca la aveva blu e si confondeva con il resto.
// Testo: p.readableOn(p.errorStrong), contrasto ≥ 4,5 garantito da test/palette_test.dart.
// 30/12/2026: stessa etichetta, versione neutra "Fuori dall'SRD" (AtlasNewBadge.outsideSrd)
// per le voci del pacchetto privato: bordo e testo secondari del tema, mai rossa.
// Se va cambiato l'aspetto: solo qui.
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';

class AtlasNewBadge extends StatelessWidget {
  const AtlasNewBadge({super.key}) : _outsideSrd = false, small = false;

  /// "Fuori dall'SRD": voce con fonte privata (solo testo, niente icone nuove).
  /// [small] = nelle carte strette: testo più piccolo, su due righe se serve, mai tagliato.
  const AtlasNewBadge.outsideSrd({super.key, this.small = false}) : _outsideSrd = true;

  final bool _outsideSrd;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    if (_outsideSrd) {
      return Container(
        key: const Key('outside-srd-badge'),
        padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.xs),
        decoration: BoxDecoration(
          border: Border.all(color: p.textSecondary),
          borderRadius: BorderRadius.circular(AtlasRadius.sm),
        ),
        child: Text(
          context.l10n.compOutsideSrd,
          maxLines: small ? 2 : 1,
          textAlign: TextAlign.center,
          textWidthBasis: TextWidthBasis.longestLine,
          overflow: TextOverflow.ellipsis,
          style: (small ? AtlasText.caption : AtlasText.subtitle).copyWith(color: p.textSecondary, fontWeight: FontWeight.bold),
        ),
      );
    }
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
