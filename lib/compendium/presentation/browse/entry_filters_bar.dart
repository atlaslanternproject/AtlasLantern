// COMPENDIO — barra dei FILTRI A ICONE (Q11-3, mockup Incantesimi), UNICA per il
// compendio e per la Revisione: Scuola, Livello, Classe, Fonte e "Altri filtri"
// (concentrazione, rituale, tempo di lancio, componente). Ogni pulsante apre il
// pop-up comune con le scelte; se il filtro è attivo il pulsante è evidenziato e
// mostra il valore (es. "Warlock"). [review] = in più "Testo italiano mancante".
// Oggetti (F4): pulsanti in più da item_filter_buttons.dart.
// I valori vengono dai dati (valuesOf), nessun elenco scritto a mano.
// Aree da 48 px; colori e testi dal tema e dalle traduzioni.
// [onlyActive] (22/12/2026): solo i filtri attivi + "Togli i filtri" = la riga sottile sotto
// l'intestazione delle sottopagine; un tocco su un filtro lo cambia, come nel pop-up Filtri.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../features/settings/provider/regional_provider.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/entry_filters.dart';
import 'entry_filter_popup.dart';
import 'item_filter_buttons.dart';
import 'monster_filter_buttons.dart';
import 'spell_roll_filter_buttons.dart';

class EntryFiltersBar extends ConsumerWidget {
  const EntryFiltersBar({
    super.key,
    required this.all,
    required this.filters,
    required this.onChanged,
    this.review = false,
    this.onlyActive = false,
  });

  /// Voci della categoria (per i valori dei menu).
  final List<CompendiumEntry> all;
  final EntryFilters filters;
  final ValueChanged<EntryFilters> onChanged;
  final bool review;

  /// true = mostra solo i filtri attivi (riga sotto l'intestazione).
  final bool onlyActive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    Widget button(Key key, IconData icon, String label, bool on, VoidCallback tap) => onlyActive && !on
        ? const _Hidden()
        : OutlinedButton.icon(
            key: key,
            onPressed: tap,
            icon: Icon(icon, size: 20),
            label: Text(label),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(AtlasLayout.minTouchTarget, AtlasLayout.minTouchTarget),
              foregroundColor: on ? p.onPrimary : p.textPrimary,
              backgroundColor: on ? p.primary : p.surface,
              side: BorderSide(color: on ? p.primary : p.border),
            ),
          );
    final levels = valuesOf<num>(all, (e) => [if (e.data['level'] case final num n) n]).map((n) => n.toInt()).toList();
    final schools = valuesOf<String>(all, (e) => [if (e.data['school'] case final String s) s]);
    final classes = valuesOf<String>(all, (e) => [...((e.data['classes'] as List?) ?? const []).whereType<String>()]);
    final f = filters;
    String levelName(int n) => n == 0 ? l10n.compCantrip : '${l10n.compLevel} $n';
    final children = [
      if (schools.isNotEmpty)
        button(
          const Key('filter-school'),
          Icons.auto_awesome_outlined,
          f.school == null ? l10n.compSchool : l10n.compSchoolName(f.school!),
          f.school != null,
          () => pickFilter<String>(
            context,
            l10n.compSchool,
            schools,
            f.school,
            l10n.compSchoolName,
            (v) => onChanged(f.copyWith(school: () => v)),
          ),
        ),
      if (levels.isNotEmpty)
        button(
          const Key('filter-level'),
          Icons.signal_cellular_alt,
          f.level == null ? l10n.compLevel : levelName(f.level!),
          f.level != null,
          () => pickFilter<int>(
            context,
            l10n.compLevel,
            levels,
            f.level,
            levelName,
            (v) => onChanged(f.copyWith(level: () => v)),
          ),
        ),
      if (classes.isNotEmpty)
        button(
          const Key('filter-class'),
          Icons.person_outline,
          f.cls == null ? l10n.reviewFilterClass : l10n.compClassName(f.cls!),
          f.cls != null,
          () => pickFilter<String>(
            context,
            l10n.reviewFilterClass,
            classes,
            f.cls,
            l10n.compClassName,
            (v) => onChanged(f.copyWith(cls: () => v)),
          ),
        ),
      ...itemFilterButtons(context, l10n, ref.watch(atlasFormatsProvider), all, f, onChanged, button),
      // Mostri (29/12/2026): grado di sfida, taglia, tipo, movimento, Forma selvatica, famiglio.
      ...monsterFilterButtons(context, l10n, all, f, onChanged, button),
      ...spellRollFilterButtons(context, ref, l10n, all, f, onChanged, button),
      button(
        const Key('filter-source'),
        Icons.menu_book_outlined,
        f.source == null ? l10n.reviewFilterSource : l10n.reviewSourceName(f.source!.name),
        f.source != null,
        () => pickFilter<EntrySource>(
          context,
          l10n.reviewFilterSource,
          EntrySource.values,
          f.source,
          (s) => l10n.reviewSourceName(s.name),
          (v) => onChanged(f.copyWith(source: () => v)),
        ),
      ),
      if (schools.isNotEmpty)
        button(
          const Key('filter-more'),
          Icons.tune,
          f.activeMore == 0 ? l10n.compMoreFilters : l10n.compMoreFiltersCount(f.activeMore),
          f.activeMore > 0,
          () => showMoreFilters(context, all, f, onChanged),
        ),
      if (review && (!onlyActive || f.missingItalian))
        FilterChip(
          materialTapTargetSize: MaterialTapTargetSize.padded,
          label: Text(l10n.reviewFilterMissingIt),
          selected: f.missingItalian,
          onSelected: (on) => onChanged(f.copyWith(missingItalian: on)),
        ),
      if (f.active > 0)
        TextButton(
          key: const Key('filter-clear'),
          onPressed: () => onChanged(const EntryFilters()),
          child: Text(l10n.compClearFilters),
        ),
    ];
    return Wrap(
      spacing: AtlasSpacing.sm,
      runSpacing: AtlasSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final w in children)
          if (w is! _Hidden) w,
      ],
    );
  }
}

/// Segnaposto di un filtro non attivo (con [EntryFiltersBar.onlyActive]): si toglie dalla riga.
class _Hidden extends StatelessWidget {
  const _Hidden();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
