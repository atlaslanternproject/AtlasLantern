// Simbolo di un TIPO DI DANNO (F1, 09/12/2026): icona + colore, così chi non distingue
// i colori riconosce il tipo dalla forma (il colore non è mai l'unico segno).
// Colori: core/theme/atlas_damage_colors.dart. Se un simbolo non si capisce: cambiarlo
// nella tabella qui sotto (icone Material già presenti nell'app, niente file nuovi).
import 'package:flutter/material.dart';
import '../../theme/atlas_damage_colors.dart';
import '../../theme/atlas_palette.dart';

/// Forma di ogni tipo (chiave = data.code della voce DMG).
const Map<String, IconData> damageSymbols = {
  'acid': Icons.water_drop,
  'bludgeoning': Icons.gavel,
  'cold': Icons.ac_unit,
  'fire': Icons.local_fire_department,
  'force': Icons.auto_awesome,
  'lightning': Icons.bolt,
  'necrotic': Icons.heart_broken,
  'piercing': Icons.north_east,
  'poison': Icons.science,
  'psychic': Icons.psychology,
  'radiant': Icons.wb_sunny,
  'slashing': Icons.content_cut,
  'thunder': Icons.graphic_eq,
};

class DamageSymbol extends StatelessWidget {
  const DamageSymbol({super.key, required this.code, this.size = 48, this.semanticLabel});

  /// data.code della voce (es. 'fire').
  final String code;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    return SizedBox.square(
      dimension: size,
      child: Icon(
        damageSymbols[code] ?? Icons.help_outline,
        size: size * 0.8,
        color: damageColor(code, light: light) ?? context.atlas.textSecondary,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
