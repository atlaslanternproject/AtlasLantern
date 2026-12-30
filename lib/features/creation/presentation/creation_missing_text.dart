// CREAZIONE — le mancanze (creation_missing.dart) dette in parole, con "Vai" (disegno
// "crea-riepilogo"): "Manca un incantesimo nel libro. Ne hai scelti 5 su 6." (30/12/2026).
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../domain/creation_missing.dart';
import '../domain/creation_steps.dart';
import '../domain/creation_view.dart';
import 'creation_names.dart';
import 'creation_notice.dart';

class CreationMissingList extends StatelessWidget {
  const CreationMissingList({super.key, required this.view, required this.onOpen, this.only});

  final CreationView view;
  final ValueChanged<CreationStep> onOpen;

  /// Solo le mancanze di un passo (null = tutte).
  final CreationStep? only;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = CreationNames.of(context, view.catalog);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, m) in creationMissing(view).indexed)
        if (only == null || m.step == only) ...[
          CreationNotice(
            key: Key('creation-missing-$i-${m.choice?.id ?? m.what}'),
            title: m.choice == null
                ? l10n.creationMissingWhat(m.what == 'entry' ? m.step.name : m.what)
                : l10n.creationMissingChoice(m.choice!.id, m.need - m.have, names.title(m.choice!)),
            body: m.choice == null || m.need < 2 ? null : l10n.creationMissingHave(m.choice!.id, m.have, m.need),
            onGo: () => onOpen(m.step),
          ),
          const SizedBox(height: AtlasSpacing.sm),
        ],
    ]);
  }
}
