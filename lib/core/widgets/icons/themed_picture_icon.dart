// Icona-immagine con due versioni (08/12/2026 sera): quella disegnata per il tema scuro
// (bianco + colori pastello) e quella per il tema chiaro (blu notte + colori scuriti,
// creata da tool/make_light_icons.dart, stesso nome di file). Sceglie da sola in base
// al tema. Ordine (26/12/2026, approvato): icona chiara (solo tema chiaro) → icona scura →
// icona di riserva (fallback.png, chiara nel tema chiaro). UNICO posto della riserva: mai
// uno spazio vuoto, mai l'icona di un'altra voce. Le immagini sono negli asset dell'app,
// quindi vale anche offline. Solo se mancasse persino la riserva: spazio vuoto della stessa misura.
// Usata da SpellIcon e ItemIcon. Le immagini hanno già i loro colori: NON si colorano
// dal tema (a differenza di AtlasIcon).
// 29/12/2026 (Parte 5): prima degli asset guarda le immagini del pacchetto PRIVATO
// (private_pictures.dart, stesso ordine chiara → scura); senza, tutto come prima.
import 'package:flutter/material.dart';
import 'private_pictures.dart';

/// Icona di riserva delle voci senza icona propria (scura e chiara).
const String fallbackIconAsset = 'assets/models/items/fallback.png';
const String fallbackIconLightAsset = 'assets/models/items_light/fallback.png';

class ThemedPictureIcon extends StatelessWidget {
  const ThemedPictureIcon({
    super.key,
    required this.darkAsset,
    required this.lightAsset,
    required this.size,
    this.semanticLabel,
  });

  final String darkAsset;
  final String lightAsset;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget empty(BuildContext c, Object e, StackTrace? s) => SizedBox.square(dimension: size);
    Image image(String asset, ImageErrorWidgetBuilder onError) => Image.asset(asset,
        width: size, height: size, semanticLabel: semanticLabel, errorBuilder: onError);
    final light = Theme.of(context).brightness == Brightness.light;
    return ValueListenableBuilder(
      valueListenable: PrivatePictures.files,
      builder: (context, files, _) {
        final private = (light ? PrivatePictures.of(PrivatePictures.nameForAsset(lightAsset)) : null) ??
            PrivatePictures.of(PrivatePictures.nameForAsset(darkAsset));
        if (private != null) {
          return Image.memory(private, width: size, height: size, semanticLabel: semanticLabel, errorBuilder: empty);
        }
        return _assets(context, light, image, empty);
      },
    );
  }

  Widget _assets(BuildContext context, bool light, Image Function(String, ImageErrorWidgetBuilder) image,
      Widget Function(BuildContext, Object, StackTrace?) empty) {
    // Se l'ordine non va, è qui: chiara → scura → riserva (chiara → scura) → vuoto.
    Widget fallback(BuildContext c, Object e, StackTrace? s) =>
        light ? image(fallbackIconLightAsset, (c, e, s) => image(fallbackIconAsset, empty)) : image(fallbackIconAsset, empty);
    return light ? image(lightAsset, (c, e, s) => image(darkAsset, fallback)) : image(darkAsset, fallback);
  }
}
