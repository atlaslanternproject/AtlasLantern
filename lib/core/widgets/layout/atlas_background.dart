// Sfondo a sfumatura comune delle pagine, colori dal tema, con sopra la texture
// scelta in Aspetto (pergamena, pietra o nessuna: atlas_texture.dart).
// [fillPage] true (predefinito) = riempie tutta la pagina; false = grande quanto
// il contenuto (es. anteprima dentro un elenco che scorre).
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import 'atlas_texture.dart';

class AtlasBackground extends StatelessWidget {
  const AtlasBackground({super.key, required this.child, this.fillPage = true});

  final Widget child;
  final bool fillPage;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fillPage ? double.infinity : null,
      height: fillPage ? double.infinity : null,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            context.atlas.background,
            context.atlas.backgroundSecondary,
            context.atlas.background,
          ],
        ),
      ),
      child: Stack(
        fit: fillPage ? StackFit.expand : StackFit.loose,
        children: [
          Positioned.fill(child: AtlasTextureLayer(kind: AtlasTextureScope.of(context))),
          child,
        ],
      ),
    );
  }
}
