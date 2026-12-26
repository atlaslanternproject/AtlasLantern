// REVISIONE COMPENDIO — riga di filtri a scelta multipla con etichetta (24/12/2026),
// UNICA per i filtri in più della revisione: Lotto (dati di tiro) e Classe (classe e sue
// sottoclassi). Vuoto = nessun filtro. Aree toccabili di almeno 48 px (padded).
// Colori e spazi dai token del tema.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';

class ReviewChipFilter<T> extends StatelessWidget {
  const ReviewChipFilter({
    super.key,
    required this.label,
    required this.keyPrefix,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final String label;

  /// Inizio delle chiavi dei chip (prove: "review-batch-1", "review-class-CLS001").
  final String keyPrefix;
  final List<(T, String)> options;
  final Set<T> selected;
  final ValueChanged<Set<T>> onChanged;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
      Text(context.l10n.compFactLabel(label), style: TextStyle(color: context.atlas.textMuted)),
      for (final (value, text) in options)
        FilterChip(
          key: Key('$keyPrefix-$value'),
          materialTapTargetSize: MaterialTapTargetSize.padded,
          label: Text(text),
          selected: selected.contains(value),
          onSelected: (on) => onChanged(on ? {...selected, value} : ({...selected}..remove(value))),
        ),
    ]);
  }
}
