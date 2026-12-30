// CREAZIONE — una parte lunga in TENDINA (30/12/2026, regola "telefono compatto"), UNICA per
// scelte, aumenti ed equipaggiamento: chiusa dice cosa si è scelto; sul telefono una scelta ancora
// da fare tiene la tendina aperta, con il bordo oro. Quando si completa resta aperta finché non si
// cambia passo: niente si chiude da solo sotto il dito.
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/widgets/cards/atlas_fold_row.dart';

class CreationFold extends StatelessWidget {
  const CreationFold({super.key, required this.id, required this.title, required this.preview, required this.done, required this.child, this.badge});

  final String id;
  final String title;
  final String preview;
  final bool done;
  final Widget child;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return AtlasFoldRow(
      key: Key('creation-fold-$id'),
      leading: Icon(done ? Icons.check_circle_outline : Icons.radio_button_unchecked, color: done ? p.success : p.gold),
      title: title,
      preview: preview,
      badge: badge,
      flagged: !done,
      initiallyOpen: !done && AtlasLayout.isPhone(context),
      child: child,
    );
  }
}
