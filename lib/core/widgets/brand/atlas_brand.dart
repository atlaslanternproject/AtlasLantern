// Marchio di Atlas (logo approvato il 03/12/2026):
// - AtlasEmblem: solo il simbolo (bussola + lanterna), colori dal tema;
// - AtlasBrand: simbolo + scritta "ATLAS" in Cinzel (NON quella disegnata nel file)
//   e, se richiesto, il motto (file di traduzione, appMotto).
// Usati in: barra laterale, Home, Informazioni, schermata di avvio.
// [horizontal] = simbolo e scritta sulla stessa riga (barra laterale del computer).
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';
import 'atlas_emblem_painter.dart';

/// Nome breve dell'app visibile all'utente (decisione del 03/12/2026).
const String atlasShortName = 'Atlas';

class AtlasEmblem extends StatelessWidget {
  const AtlasEmblem({super.key, required this.size, this.look = AtlasEmblemLook.logo});

  final double size;
  final AtlasEmblemLook look;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: AtlasEmblemPainter(
          look: look,
          line: context.atlas.emblemLine,
          lantern: context.atlas.textPrimary,
          flameColor: context.atlas.emblemFlame,
        ),
      ),
    );
  }
}

class AtlasBrand extends StatelessWidget {
  const AtlasBrand({
    super.key,
    this.emblemSize = 96,
    this.nameSize = 28,
    this.showMotto = false,
    this.horizontal = false,
  });

  final double emblemSize;
  final double nameSize;
  final bool showMotto;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    // Grandezza della scritta: [nameSize] è l'altezza delle lettere (FittedBox).
    final name = SizedBox(
      height: nameSize,
      child: FittedBox(
        child: Text(
          atlasShortName.toUpperCase(),
          style: AtlasText.brandName
              .withTitleFont(context)
              .copyWith(color: context.atlas.textPrimary),
        ),
      ),
    );
    final emblem = AtlasEmblem(size: emblemSize);
    return Semantics(
      label: atlasShortName,
      container: true,
      child: horizontal
          ? Row(mainAxisSize: MainAxisSize.min, children: [
              emblem,
              const SizedBox(width: AtlasSpacing.sm),
              Flexible(child: ExcludeSemantics(child: name)),
            ])
          : Column(mainAxisSize: MainAxisSize.min, children: [
              emblem,
              const SizedBox(height: AtlasSpacing.sm),
              ExcludeSemantics(child: name),
              if (showMotto) ...[
                const SizedBox(height: AtlasSpacing.sm),
                Text(
                  context.l10n.appMotto,
                  textAlign: TextAlign.center,
                  style: AtlasText.body.copyWith(
                    color: context.atlas.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ]),
    );
  }
}
