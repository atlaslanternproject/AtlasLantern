// Icone degli incantesimi (391 PNG del proprietario, v2 a colori, 03/12/2026).
// Il nome del file è l'ID stabile dell'incantesimo: CAN001–CAN034 trucchetti,
// SPL001–SPL357 incantesimi (es. assets/icons/spells/CAN001.png).
// Due versioni (08/12/2026 sera): spells/ per il tema scuro, spells_light/ per il
// chiaro (creata da tool/make_light_icons.dart): la sceglie ThemedPictureIcon.
// Se un'icona non si vede: controllare che l'ID sia scritto in MAIUSCOLO.
import 'package:flutter/material.dart';
import 'themed_picture_icon.dart';

/// Cartelle delle icone degli incantesimi (registrate in pubspec.yaml).
const String spellIconsFolder = 'assets/icons/spells/';
const String spellIconsLightFolder = 'assets/icons/spells_light/';

/// Percorso dell'icona di un incantesimo dal suo ID (es. 'SPL001').
String spellIconAsset(String spellId, {bool light = false}) =>
    '${light ? spellIconsLightFolder : spellIconsFolder}${spellId.toUpperCase()}.png';

class SpellIcon extends StatelessWidget {
  const SpellIcon({super.key, required this.spellId, this.size = 48, this.semanticLabel});

  final String spellId;
  final double size;

  /// Nome dell'incantesimo per i lettori di schermo (dal compendio, nella lingua scelta).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => ThemedPictureIcon(
        darkAsset: spellIconAsset(spellId),
        lightAsset: spellIconAsset(spellId, light: true),
        size: size,
        semanticLabel: semanticLabel,
      );
}
