// Spazio a sinistra e a destra del contenuto di una pagina, calcolato UNA volta
// da AtlasFixedHeaderPage con le misure di atlas_layout.dart e letto da chi
// disegna il contenuto (intestazione, elenchi): così titolo ed elenco restano
// allineati su telefono, tablet e computer.
// Uso: AtlasPageInset.of(context) → margine da usare a sinistra e a destra.
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';

class AtlasPageInset extends InheritedWidget {
  const AtlasPageInset({super.key, required this.inset, required super.child});

  final double inset;

  /// Calcola il margine: [available] = larghezza a disposizione della pagina
  /// (senza la barra laterale), [fullWidth] = senza larghezza massima (es. dadi).
  static double compute(BuildContext context, double available, {bool fullWidth = false}) {
    final screen = MediaQuery.sizeOf(context).width;
    final maxWidth = fullWidth ? double.infinity : AtlasLayout.listMaxWidth(screen);
    return AtlasLayout.sideInset(available, maxWidth, screenWidth: screen);
  }

  /// Margine della pagina più vicina; fuori da una pagina: margine del telefono.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AtlasPageInset>()?.inset ??
      AtlasLayout.pageMargin(0);

  @override
  bool updateShouldNotify(AtlasPageInset oldWidget) => inset != oldWidget.inset;
}
