// Navigazione principale: UN solo componente che sceglie da solo la forma
// (soglie di atlas_layout.dart, 600 e 1100 px):
// - telefono: barra in basso SEMPRE, in ogni pagina dopo l'accesso, comprese sottopagine,
//   schede aperte, dadi, personaggi e impostazioni (decisione del proprietario del
//   24/12/2026: prima c'era solo sulle pagine principali). La pagina sta SOPRA la barra
//   (Scaffold.bottomNavigationBar): niente resta coperto, nemmeno con la tastiera aperta
//   (la tastiera copre la barra, la pagina si accorcia sopra la tastiera);
// - tablet e computer: barra laterale a sinistra, SEMPRE visibile, anche nelle
//   sottopagine e in "Scegli il dado" (decisione del 03/12/2026): cambia solo il
//   contenuto a destra;
// - tablet e computer con la scelta "Barra in basso" (Impostazioni > Aspetto >
//   Navigazione, [preferSideBar] = false): barra in basso SEMPRE visibile.
// Accesso e registrazione non usano questa cornice; gli ospiti hanno guest_shell.dart.
// La futura modalità campagna avrà una navigazione a parte (docs/PROGRESS.md, 24/12/2026).
// Le voci sono in atlas_nav_destinations.dart.
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import 'atlas_bottom_bar.dart';
import 'atlas_side_bar.dart';

/// Avvolge la voce [index] della navigazione (es. per la guida di Lucien, che la illumina).
typedef NavItemWrapper = Widget Function(int index, Widget item);

class AtlasNavigation extends StatelessWidget {
  const AtlasNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.child,
    this.preferSideBar = true,
    this.wrapItem,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Pagina mostrata a destra (o sopra la barra in basso).
  final Widget child;

  /// Scelta dell'utente su tablet e computer: true = barra laterale (predefinita).
  final bool preferSideBar;

  /// Avvolge ogni voce (main_shell.dart: GuideTarget della guida di Lucien); null = niente.
  final NavItemWrapper? wrapItem;

  @override
  Widget build(BuildContext context) {
    final sideWidth = AtlasLayout.sideNavWidth(MediaQuery.sizeOf(context).width);
    if (sideWidth > 0 && preferSideBar) {
      return Scaffold(
        body: Row(
          children: [
            AtlasSideBar(currentIndex: currentIndex, onTap: onTap, width: sideWidth, wrapItem: wrapItem),
            Expanded(child: child),
          ],
        ),
      );
    }
    return Scaffold(
      body: child,
      bottomNavigationBar: AtlasBottomBar(currentIndex: currentIndex, onTap: onTap, wrapItem: wrapItem),
    );
  }
}
