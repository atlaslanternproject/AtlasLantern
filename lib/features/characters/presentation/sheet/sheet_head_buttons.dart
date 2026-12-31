// SCHEDA — i pulsanti in alto a destra (disegni "scheda", 31/12/2026): icona in un riquadro e, sul
// computer, "Sali di livello" scritto per intero in oro. Sul telefono resta la freccia dorata.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import 'sheet_frame.dart';

class SheetHeadButton extends StatelessWidget {
  const SheetHeadButton({super.key, required this.tooltip, required this.icon, required this.onPressed, this.color});

  final String tooltip;
  final Widget icon;
  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return IconButton(
      tooltip: tooltip,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(AtlasLayout.minTouchTarget),
        backgroundColor: p.surface,
        foregroundColor: color ?? p.textPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: p.border)),
      ),
      icon: icon,
      onPressed: onPressed,
    );
  }
}

class LevelUpHeadButton extends StatelessWidget {
  const LevelUpHeadButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas, l10n = context.l10n;
    const key = Key('character-level-up');
    if (!SheetFrame.isWide(context)) {
      return SheetHeadButton(key: key, tooltip: l10n.levelUpOpen, icon: AtlasIcon(AtlasIcons.setLevelUp, color: p.gold), color: p.gold, onPressed: onPressed);
    }
    return FilledButton.icon(
      key: key,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, AtlasLayout.minTouchTarget),
        backgroundColor: p.gold,
        foregroundColor: p.readableOn(p.gold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md)),
      ),
      onPressed: onPressed,
      icon: const Icon(Icons.arrow_upward),
      label: Text(l10n.levelUpOpen),
    );
  }
}
