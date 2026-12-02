// Navigazione principale: UN solo componente che sceglie da solo la forma
// in base alla larghezza (soglie di atlas_layout.dart, 600 e 1100 px):
// - telefono: barra in basso (come prima);
// - tablet e computer: barra laterale a sinistra, stesse voci.
// Le voci sono in atlas_nav_destinations.dart.
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import 'atlas_bottom_bar.dart';
import 'atlas_side_bar.dart';

class AtlasNavigation extends StatelessWidget {
  const AtlasNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.child,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Pagina della voce scelta.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sideWidth = AtlasLayout.sideNavWidth(MediaQuery.sizeOf(context).width);
    if (sideWidth == 0) {
      return Scaffold(
        body: child,
        bottomNavigationBar: AtlasBottomBar(currentIndex: currentIndex, onTap: onTap),
      );
    }
    return Scaffold(
      body: Row(
        children: [
          AtlasSideBar(currentIndex: currentIndex, onTap: onTap, width: sideWidth),
          Expanded(child: child),
        ],
      ),
    );
  }
}
