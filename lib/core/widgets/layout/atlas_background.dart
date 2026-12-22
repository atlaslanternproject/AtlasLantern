// Sfondo a sfumatura comune delle pagine, colori dal tema, con sopra lo STILE
// scelto in Aspetto (segni fissi + scena animata: atlas_style_layer.dart).
// Sfumatura: stili di Atlas (Pergamena, Pietra, Nessuno) dall'alto in basso come
// sempre; stili delle classi in diagonale tra le due tinte dello stile
// (08/12/2026, come nell'anteprima approvata).
// [fillPage] true (predefinito) = riempie tutta la pagina; false = grande quanto
// il contenuto (es. anteprima dentro un elenco che scorre).
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_style.dart';
import 'atlas_style_layer.dart';
import 'atlas_texture.dart';

class AtlasBackground extends StatelessWidget {
  const AtlasBackground({super.key, required this.child, this.fillPage = true});

  final Widget child;
  final bool fillPage;

  @override
  Widget build(BuildContext context) {
    final style = AtlasTextureScope.of(context);
    final p = context.atlas;
    final gradient = atlasStyleOf(style).isClass
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: const Alignment(-0.2, 1),
            colors: [p.backgroundSecondary, p.background],
          )
        : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [p.background, p.backgroundSecondary, p.background],
          );
    return Container(
      width: fillPage ? double.infinity : null,
      height: fillPage ? double.infinity : null,
      decoration: BoxDecoration(gradient: gradient),
      child: Stack(
        fit: fillPage ? StackFit.expand : StackFit.loose,
        children: [
          Positioned.fill(child: AtlasStyleLayer(style: style)),
          child,
        ],
      ),
    );
  }
}
