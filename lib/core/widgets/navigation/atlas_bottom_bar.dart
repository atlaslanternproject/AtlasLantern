import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import 'atlas_nav_item.dart';
class AtlasBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const AtlasBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      decoration: BoxDecoration(
        color: context.atlas.raisedSurface,
        border: Border(
          top: BorderSide(
            color: context.atlas.textPrimary.withValues(alpha: 0.08),
          ),
        ),
      ),
      child: Row(
        children: [
          AtlasNavItem(
            icon: Icons.home_rounded,
            label: context.l10n.navHome,
            selected: currentIndex == 0,
            onTap: () => onTap(0),
          ),
          AtlasNavItem(
            icon: Icons.groups_rounded,
            label: context.l10n.navCharacters,
            selected: currentIndex == 1,
            onTap: () => onTap(1),
          ),
          AtlasNavItem(
            icon: Icons.shield_rounded,
            label: context.l10n.navCampaigns,
            selected: currentIndex == 2,
            onTap: () => onTap(2),
          ),
          AtlasNavItem(
            icon: Icons.menu_book_rounded,
            label: context.l10n.navCompendium,
            selected: currentIndex == 3,
            onTap: () => onTap(3),
          ),
          AtlasNavItem(
            icon: Icons.settings_rounded,
            label: context.l10n.navSettings,
            selected: currentIndex == 4,
            onTap: () => onTap(4),
          ),
        ],
      ),
    );
  }
}