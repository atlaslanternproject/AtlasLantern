// REVISIONE COMPENDIO — barra dei filtri in più (08/12/2026): fonte, livello, scuola,
// classe (menu) e "testo italiano mancante" (interruttore). I valori dei menu vengono
// dai dati (review_logic.dart: valuesOf), nessun elenco scritto a mano.
// Aree da 48 px, colori e testi dal tema e dalle traduzioni.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../domain/compendium_entry.dart';
import 'review_logic.dart';

class ReviewFiltersBar extends StatelessWidget {
  const ReviewFiltersBar({super.key, required this.all, required this.filters, required this.onChanged});

  final List<CompendiumEntry> all;
  final ReviewFilters filters;
  final ValueChanged<ReviewFilters> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget menu<T>(String label, T? value, List<T> values, String Function(T) name, ValueChanged<T?> set) =>
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
          child: DropdownButton<T?>(
            value: value,
            hint: Text(label),
            dropdownColor: context.atlas.raisedSurface,
            items: [
              DropdownMenuItem<T?>(value: null, child: Text('$label: ${l10n.reviewFilterAll}')),
              for (final v in values) DropdownMenuItem<T?>(value: v, child: Text(name(v))),
            ],
            onChanged: set,
          ),
        );
    final levels = valuesOf<num>(all, (e) => [if (e.data['level'] case final num n) n]).map((n) => n.toInt()).toList();
    return Wrap(spacing: AtlasSpacing.md, runSpacing: AtlasSpacing.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [
      menu<EntrySource>(l10n.reviewFilterSource, filters.source, EntrySource.values, (s) => l10n.reviewSourceName(s.name),
          (v) => onChanged(filters.copyWith(source: () => v))),
      menu<int>(l10n.compLevel, filters.level, levels, (n) => n == 0 ? l10n.compCantrip : '${l10n.compLevel} $n',
          (v) => onChanged(filters.copyWith(level: () => v))),
      menu<String>(l10n.compSchool, filters.school, valuesOf<String>(all, (e) => [if (e.data['school'] case final String s) s]),
          (s) => l10n.compSchoolName(s), (v) => onChanged(filters.copyWith(school: () => v))),
      menu<String>(l10n.reviewFilterClass, filters.cls,
          valuesOf<String>(all, (e) => [...((e.data['classes'] as List?) ?? const []).whereType<String>()]),
          (c) => l10n.compClassName(c), (v) => onChanged(filters.copyWith(cls: () => v))),
      FilterChip(
        materialTapTargetSize: MaterialTapTargetSize.padded,
        label: Text(l10n.reviewFilterMissingIt),
        selected: filters.missingItalian,
        onSelected: (on) => onChanged(filters.copyWith(missingItalian: on)),
      ),
    ]);
  }
}
