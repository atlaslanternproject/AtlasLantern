// Elenco che scorre dentro una AtlasFixedHeaderPage (impostazioni, sottopagine):
// margini e larghezza massima da atlas_layout.dart (letti con AtlasPageInset),
// stessa distanza tra le voci. UNICO componente per gli elenchi di pagina.
import 'package:flutter/material.dart';
import '../../theme/atlas_spacing.dart';
import 'atlas_page_inset.dart';

class AtlasPageList extends StatelessWidget {
  const AtlasPageList({super.key, required this.children, this.footer = const []});

  /// Voci dell'elenco, separate da AtlasSpacing.sm.
  final List<Widget> children;

  /// Elementi in fondo, dopo uno spazio più ampio (es. pulsante Esci).
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    final inset = AtlasPageInset.of(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(inset, 0, inset, AtlasSpacing.md),
      children: [
        for (final child in children) ...[
          child,
          const SizedBox(height: AtlasSpacing.sm),
        ],
        if (footer.isNotEmpty) ...[
          const SizedBox(height: AtlasSpacing.md),
          ...footer,
        ],
      ],
    );
  }
}
