// Immagine d'ingresso in cima ad accesso, registrazione e verifica email
// (immagini del proprietario, 1600×900, in assets/images/hero/).
// Misure da atlas_layout.dart: sul telefono a tutta larghezza; su tablet e computer
// alta al massimo il 40% dello schermo. Se lo schermo è molto largo l'immagine non
// si allarga oltre 2,4 volte la sua altezza e sfuma ai lati: così il soggetto al
// centro (porta, viandante con la lanterna) resta sempre intero.
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_spacing.dart';

class AtlasHero extends StatelessWidget {
  const AtlasHero({super.key, this.asset = login});

  /// Immagine della pagina di accesso (anche verifica email).
  static const String login = 'assets/images/hero/hero_accesso.png';

  /// Immagine della pagina di registrazione.
  static const String register = 'assets/images/hero/hero_registrazione.png';

  final String asset;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final height = AtlasLayout.heroHeight(size.width, size.height);
    final maxImageWidth = height * AtlasLayout.heroMaxWidthPerHeight;
    final narrower = maxImageWidth < size.width;
    Widget image = Image.asset(
      asset,
      width: narrower ? maxImageWidth : size.width,
      height: height,
      fit: BoxFit.cover,
      excludeFromSemantics: true, // decorativa (08/12/2026, controllo accessibilità)
      // Un po' verso il basso: il viandante è nella parte bassa dell'immagine.
      alignment: const Alignment(0, .3),
    );
    if (narrower) {
      // Bordi laterali sfumati nello sfondo della pagina (conta solo la trasparenza).
      final solid = context.atlas.background;
      final clear = solid.withValues(alpha: 0);
      image = ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => LinearGradient(
          colors: [clear, solid, solid, clear],
          stops: const [0, .12, .88, 1],
        ).createShader(rect),
        child: image,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AtlasSpacing.lg),
      child: Center(child: image),
    );
  }
}
