// COMPENDIO — pop-up delle scelte dei filtri (Q11-3), con il pop-up comune AtlasPopup:
// - pickFilter: una scelta tra "Tutti" e i valori (si chiude al tocco);
// - showMoreFilters: "Altri filtri" (concentrazione, rituale, tempo di lancio,
//   componente); ogni tocco vale subito, si chiude con "Fatto".
// Testi dalle traduzioni; i tempi di lancio non tradotti nei dati (es. "1 minute")
// restano come sono finché non si scrivono i testi italiani.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/entry_filters.dart';

/// Gruppo di scelte "Tutti" + valori; [current] null = Tutti.
Widget _choices<T>(
  BuildContext context,
  List<T> values,
  T? current,
  String Function(T) name,
  ValueChanged<T?> pick,
) => Wrap(
  spacing: AtlasSpacing.sm,
  runSpacing: AtlasSpacing.xs,
  children: [
    ChoiceChip(
      materialTapTargetSize: MaterialTapTargetSize.padded,
      label: Text(context.l10n.reviewFilterAll),
      selected: current == null,
      onSelected: (_) => pick(null),
    ),
    for (final v in values)
      ChoiceChip(
        materialTapTargetSize: MaterialTapTargetSize.padded,
        label: Text(name(v)),
        selected: v == current,
        onSelected: (_) => pick(v),
      ),
  ],
);

Future<void> pickFilter<T>(
  BuildContext context,
  String title,
  List<T> values,
  T? current,
  String Function(T) name,
  ValueChanged<T?> onPick,
) => showAtlasPopup<void>(
  context,
  (popup) => AtlasPopup(
    title: title,
    content: _choices<T>(popup, values, current, name, (v) {
      onPick(v);
      Navigator.pop(popup);
    }),
    actions: [AtlasPopupButton(text: context.l10n.compDone, onPressed: () => Navigator.pop(popup))],
  ),
);

/// Nome di un tempo di lancio dei dati.
String castingTimeName(BuildContext context, String code) => switch (code) {
  'action' => context.l10n.compActionAction,
  'bonusAction' => context.l10n.compActionBonus,
  'reaction' => context.l10n.compActionReaction,
  _ => code,
};

Future<void> showMoreFilters(
  BuildContext context,
  List<CompendiumEntry> all,
  EntryFilters start,
  ValueChanged<EntryFilters> onChanged,
) {
  final l10n = context.l10n;
  final times = valuesOf<String>(all, (e) => [if (e.data['castingTime'] case final String t) t]);
  var f = start;
  return showAtlasPopup<void>(
    context,
    (popup) => StatefulBuilder(
      builder: (popup, setState) {
        void set(EntryFilters next) {
          setState(() => f = next);
          onChanged(next);
        }

        Widget section(String title, Widget body) => Padding(
          padding: const EdgeInsets.only(top: AtlasSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AtlasText.body.copyWith(color: popup.atlas.textPrimary, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AtlasSpacing.xs),
              body,
            ],
          ),
        );
        String yesNo(bool v) => v ? l10n.compYes : l10n.compNo;
        return AtlasPopup(
          title: l10n.compMoreFilters,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              section(
                l10n.compConcentration,
                _choices<bool>(
                  popup,
                  const [true, false],
                  f.concentration,
                  yesNo,
                  (v) => set(f.copyWith(concentration: () => v)),
                ),
              ),
              section(
                l10n.compRitual,
                _choices<bool>(
                  popup,
                  const [true, false],
                  f.ritual,
                  yesNo,
                  (v) => set(f.copyWith(ritual: () => v)),
                ),
              ),
              section(
                l10n.compCastingTime,
                _choices<String>(
                  popup,
                  times,
                  f.castingTime,
                  (t) => castingTimeName(popup, t),
                  (v) => set(f.copyWith(castingTime: () => v)),
                ),
              ),
              section(
                l10n.compComponents,
                _choices<String>(
                  popup,
                  const ['v', 's', 'm'],
                  f.component,
                  (c) => c.toUpperCase(),
                  (v) => set(f.copyWith(component: () => v)),
                ),
              ),
            ],
          ),
          actions: [AtlasPopupButton(text: l10n.compDone, onPressed: () => Navigator.pop(popup))],
        );
      },
    ),
  );
}
