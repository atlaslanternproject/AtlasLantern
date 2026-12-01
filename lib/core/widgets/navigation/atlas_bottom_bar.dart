import 'package:flutter/material.dart';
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
        color: context.atlas.navBar,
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
            label: 'Home',
            selected: currentIndex == 0,
            onTap: () => onTap(0),
          ),
          AtlasNavItem(
            icon: Icons.groups_rounded,
            label: 'Personaggi',
            selected: currentIndex == 1,
            onTap: () => onTap(1),
          ),
          AtlasNavItem(
            icon: Icons.shield_rounded,
            label: 'Campagne',
            selected: currentIndex == 2,
            onTap: () => onTap(2),
          ),
          AtlasNavItem(
            icon: Icons.menu_book_rounded,
            label: 'Compendio',
            selected: currentIndex == 3,
            onTap: () => onTap(3),
          ),
          AtlasNavItem(
            icon: Icons.settings_rounded,
            label: 'Impostazioni',
            selected: currentIndex == 4,
            onTap: () => onTap(4),
          ),
        ],
      ),
    );
  }
}