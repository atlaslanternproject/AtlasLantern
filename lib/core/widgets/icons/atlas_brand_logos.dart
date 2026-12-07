// Loghi ufficiali di Google e Discord (richiesta del 07/12/2026), presi dai loro kit
// del marchio e disegnati a 96×96 SENZA modifiche di forma o colore:
// - google.png: "Sign in with Google", icona quadrata neutra (developers.google.com/
//   identity/branding-guidelines): la G va sempre sul suo sfondo chiaro;
// - discord.png: simbolo bianco (sui pulsanti blu di Atlas);
// - discord_blurple.png: simbolo blu ufficiale (sulle schede, temi scuro e chiaro)
//   (discord.com/branding).
// Le loro regole vietano di ricolorarli: per questo NON passano da AtlasIcon.
import 'package:flutter/material.dart';

class AtlasBrandLogos {
  AtlasBrandLogos._();
  static const google = 'assets/icons/google.png';
  static const discordWhite = 'assets/icons/discord.png';
  static const discordBlurple = 'assets/icons/discord_blurple.png';
}

/// Logo di un servizio esterno, a grandezza di icona. [dimmed]: metodo non collegato.
class AtlasBrandLogo extends StatelessWidget {
  const AtlasBrandLogo(this.asset, {super.key, this.size = 22, this.dimmed = false});

  final String asset;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: dimmed ? 0.55 : 1, // cambiare qui se il logo spento si vede poco
        // Decorativo: il nome del servizio è sempre scritto accanto (lettori di schermo).
        child: Image.asset(asset,
            width: size, height: size, fit: BoxFit.contain, excludeFromSemantics: true),
      );
}
