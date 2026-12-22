// Icone degli elementi di gioco (348 PNG del proprietario, line-art): oggetti, armi,
// armature, condizioni, talenti... Il nome del file è l'ID stabile (es. WPN001,
// CND005: prefissi in compendium/domain/pack_validator.dart).
// Due versioni (08/12/2026 sera): items/ per il tema scuro, items_light/ per il chiaro
// (creata da tool/make_light_icons.dart): la sceglie ThemedPictureIcon.
// Se un'icona non si vede: controllare che l'ID sia scritto in MAIUSCOLO.
import 'package:flutter/material.dart';
import 'themed_picture_icon.dart';

/// Cartelle delle icone degli elementi (registrate in pubspec.yaml).
const String itemIconsFolder = 'assets/models/items/';
const String itemIconsLightFolder = 'assets/models/items_light/';

/// Percorso dell'icona di un elemento dal suo ID (es. 'WPN001').
String itemIconAsset(String itemId, {bool light = false}) =>
    '${light ? itemIconsLightFolder : itemIconsFolder}${itemId.toUpperCase()}.png';

class ItemIcon extends StatelessWidget {
  const ItemIcon({super.key, required this.itemId, this.size = 48, this.semanticLabel});

  final String itemId;
  final double size;

  /// Nome dell'elemento per i lettori di schermo (dal compendio, nella lingua scelta).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => ThemedPictureIcon(
        darkAsset: itemIconAsset(itemId),
        lightAsset: itemIconAsset(itemId, light: true),
        size: size,
        semanticLabel: semanticLabel,
      );
}
