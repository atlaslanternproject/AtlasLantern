// Barra di navigazione laterale (tablet e computer, la sceglie atlas_navigation.dart),
// stesse voci della barra in basso (atlas_nav_destinations.dart), voce attiva evidenziata.
// Larghezza da atlas_layout.dart: tablet stretta (nome sotto l'icona), computer
// larga (icona e nome sulla stessa riga). In alto il marchio di Atlas (atlas_brand.dart):
// sul computer simbolo + scritta, sul tablet solo il simbolo.
import 'package:flutter/material.dart';
import 'atlas_navigation.dart' show NavItemWrapper;
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_spacing.dart';
import '../brand/atlas_brand.dart';
import 'atlas_nav_destinations.dart';
import 'atlas_nav_item.dart';

class AtlasSideBar extends StatelessWidget {
  const AtlasSideBar({super.key, required this.currentIndex, required this.onTap, required this.width, this.wrapItem});

  final int currentIndex;
  final ValueChanged<int> onTap;
  final double width;
  final NavItemWrapper? wrapItem;

  @override
  Widget build(BuildContext context) {
    final destinations = atlasNavDestinations(context);
    // Larghezza del computer → icona e nome sulla stessa riga.
    final horizontal = width >= AtlasLayout.sideNavWidth(AtlasLayout.computerMinWidth);
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: context.atlas.raisedSurface,
        border: Border(right: BorderSide(color: context.atlas.textPrimary.withValues(alpha: 0.08))),
      ),
      child: SafeArea(
        right: false,
        child: ListView(
          padding: const EdgeInsets.all(AtlasSpacing.sm),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.md),
              child: Center(
                child: horizontal
                    ? const AtlasBrand(emblemSize: 44, nameSize: 22, horizontal: true)
                    : const AtlasEmblem(size: 56),
              ),
            ),
            for (var i = 0; i < destinations.length; i++) ...[
              (wrapItem ?? (_, w) => w)(
                i,
                AtlasNavItem(
                  icon: destinations[i].icon,
                  label: destinations[i].label,
                  spoken: destinations[i].spoken,
                  selected: currentIndex == i,
                  onTap: () => onTap(i),
                  horizontal: horizontal,
                  highlight: true,
                ),
              ),
              const SizedBox(height: AtlasSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}
