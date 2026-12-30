// SCHEDA — una riga con abilità o tiro salvezza (disegni "scheda" e "scheda-abilita", 30/12/2026):
// spunta e bordo verde se c'è la competenza, due spunte con la Maestria, bonus a destra; il tocco
// apre "Perché questo numero?". [checkGrid] le mette in due colonne, o in una se manca il posto.
import 'package:flutter/material.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../rules/rules.dart';
import '../../../domain/sheet/sheet_skills.dart';

/// Larghezza minima di una colonna con il testo normale.
const double _columnMin = 130;

class CheckTile extends StatelessWidget {
  const CheckTile({super.key, required this.name, required this.check, required this.onTap});

  final String name;
  final SheetCheck<Object> check;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final style = AtlasText.body.copyWith(color: p.textPrimary, height: 1.2);
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: check.proficient ? p.success : p.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm2, vertical: AtlasSpacing.xs),
            child: Row(children: [
              if (check.proficient) ...[Icon(check.expertise ? Icons.done_all : Icons.check, size: 18, color: p.success), const SizedBox(width: AtlasSpacing.xs)],
              Expanded(child: Text(name, style: style)),
              const SizedBox(width: AtlasSpacing.xs),
              Text(signed(check.bonus.value), style: style.copyWith(fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
      ),
    );
  }
}

Widget checkGrid(List<Widget> tiles) => LayoutBuilder(builder: (context, c) {
      const gap = AtlasSpacing.sm;
      final two = (c.maxWidth - gap) / 2 >= _columnMin * MediaQuery.textScalerOf(context).scale(1);
      if (!two) return Column(children: [for (final (i, w) in tiles.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : gap), child: w)]);
      return Column(children: [
        for (var i = 0; i < tiles.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: tiles[i]),
                const SizedBox(width: gap),
                Expanded(child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox()),
              ]),
            ),
          ),
      ]);
    });
