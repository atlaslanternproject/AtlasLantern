// Icone degli incantesimi (391 PNG del proprietario, v2 a colori, 03/12/2026).
// Il nome del file è l'ID stabile dell'incantesimo: CAN001–CAN034 trucchetti,
// SPL001–SPL357 incantesimi (es. assets/icons/spells/CAN001.png).
// Le icone hanno già i loro colori: NON si colorano dal tema (a differenza di AtlasIcon).
// Per ora nessuna pagina le usa: arriveranno con il compendio.
// Se un'icona non si vede: controllare che l'ID sia scritto in MAIUSCOLO.
import 'package:flutter/material.dart';

/// Cartella delle icone degli incantesimi (registrata in pubspec.yaml).
const String spellIconsFolder = 'assets/icons/spells/';

/// Percorso dell'icona di un incantesimo dal suo ID (es. 'SPL001').
String spellIconAsset(String spellId) => '$spellIconsFolder${spellId.toUpperCase()}.png';

class SpellIcon extends StatelessWidget {
  const SpellIcon({super.key, required this.spellId, this.size = 48, this.semanticLabel});

  final String spellId;
  final double size;

  /// Nome dell'incantesimo per i lettori di schermo (dal compendio, nella lingua scelta).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      spellIconAsset(spellId),
      width: size,
      height: size,
      semanticLabel: semanticLabel,
      // ID senza icona: spazio vuoto della stessa misura (la pagina non si rompe).
      errorBuilder: (context, error, stack) => SizedBox.square(dimension: size),
    );
  }
}
