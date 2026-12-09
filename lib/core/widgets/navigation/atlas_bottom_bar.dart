// Barra di navigazione in basso (solo telefono, la sceglie atlas_navigation.dart).
// Voci in atlas_nav_destinations.dart; aspetto della singola voce in atlas_nav_item.dart.
import 'package:flutter/material.dart';
import 'atlas_navigation.dart' show NavItemWrapper;
import '../../theme/atlas_palette.dart';
import 'atlas_nav_destinations.dart';
import 'atlas_nav_item.dart';

class AtlasBottomBar extends StatelessWidget {
  const AtlasBottomBar({super.key, required this.currentIndex, required this.onTap, this.wrapItem});

  final int currentIndex;
  final ValueChanged<int> onTap;
  final NavItemWrapper? wrapItem;

  @override
  Widget build(BuildContext context) {
    final destinations = atlasNavDestinations(context);
    return Container(
      height: 78, // altezza della barra (le voci restano sopra i 48 px)
      decoration: BoxDecoration(
        color: context.atlas.raisedSurface,
        border: Border(top: BorderSide(color: context.atlas.textPrimary.withValues(alpha: 0.08))),
      ),
      child: Row(
        children: [
          for (var i = 0; i < destinations.length; i++)
            Expanded(
              child: (wrapItem ?? (_, w) => w)(
                i,
                AtlasNavItem(
                  icon: destinations[i].icon,
                  label: destinations[i].label,
                  spoken: destinations[i].spoken,
                  selected: currentIndex == i,
                  onTap: () => onTap(i),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
