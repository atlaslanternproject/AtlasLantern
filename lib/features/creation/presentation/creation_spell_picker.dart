// CREAZIONE — selettore di trucchetti e incantesimi (mockup "crea-incantesimi"), UNICO per il
// passo 7, i talenti e i privilegi (30/12/2026): gli scelti sempre in alto (si tolgono da lì),
// ricerca per nome con gli errori di battitura (search_index.dart), filtro per scuola (solo le
// scuole presenti), tre colonne sul telefono, scheda breve subito sotto la riga toccata e
// "Consigliati per iniziare" dai dati della classe. Ricerca e filtro solo se le voci sono tante.
import 'package:flutter/material.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/domain/search_index.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../domain/creation_choice.dart';
import '../domain/creation_spells.dart';
import '../domain/creation_view.dart';
import 'creation_choice_section.dart';
import 'creation_names.dart';
import 'creation_spell_card.dart';
import 'creation_widgets.dart';

/// Da quante voci in su compaiono ricerca e filtro.
const int _searchFrom = 10;

class CreationSpellPicker extends StatefulWidget {
  const CreationSpellPicker({super.key, required this.view, required this.choice, required this.onChange});

  final CreationView view;
  final CreationChoice choice;
  final DraftChange onChange;

  @override
  State<CreationSpellPicker> createState() => _CreationSpellPickerState();
}

class _CreationSpellPickerState extends State<CreationSpellPicker> {
  final _query = TextEditingController();
  String? _school;
  String? _last;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _toggle(String id) {
    setState(() => _last = id);
    final max = widget.choice.count, slot = widget.choice.id;
    widget.onChange((d) => d.withPicks(slot, toggleSpell(d.picks(slot), id, max)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final view = widget.view, choice = widget.choice;
    final names = CreationNames.of(context, view.catalog);
    final prefix = creationKeyPrefix(choice.id);
    final all = [for (final id in choice.from) view.catalog.byId[id]!]
      ..sort((a, b) => a.displayName(names.lang).compareTo(b.displayName(names.lang)));
    final schools = {for (final e in all) if (e.data['school'] is String) e.data['school'] as String}.toList()
      ..sort((a, b) => l10n.compSchoolName(a).compareTo(l10n.compSchoolName(b)));
    final q = _query.text.trim();
    final found = q.isEmpty ? all : SearchIndex(all).search(q, limit: all.length);
    final shown = <CompendiumEntry>[for (final e in found) if (_school == null || e.data['school'] == _school) e];
    final picks = view.draft.picks(choice.id);
    final recommended = recommendedSpells(view.classData, choice.id, choice.from);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      CreationShortNotice(view: view, choice: choice),
      if (picks.isNotEmpty) ...[
        Wrap(key: Key('$prefix-chosen'), spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
          for (final id in picks)
            InputChip(
              key: Key('$prefix-chosen-$id'),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              label: Text(names.entry(id), softWrap: true, maxLines: 3),
              deleteButtonTooltipMessage: l10n.creationRemove(names.entry(id)),
              onDeleted: () => _toggle(id),
            ),
        ]),
        const SizedBox(height: AtlasSpacing.sm),
      ],
      if (recommended.isNotEmpty) ...[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.star, color: p.gold, size: 20),
          const SizedBox(width: AtlasSpacing.sm),
          Expanded(
            child: Text(l10n.creationRecommended(recommended.map(names.entry).join(', ')),
                key: Key('$prefix-recommended'), style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
          ),
        ]),
        const SizedBox(height: AtlasSpacing.sm),
      ],
      if (all.length >= _searchFrom) ...[
        LayoutBuilder(builder: (context, c) {
          final search = TextField(
            key: Key('$prefix-search'),
            controller: _query,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.creationSearchSpell,
              suffixIcon: q.isEmpty ? null : IconButton(tooltip: l10n.creationSearchClear, icon: const Icon(Icons.close), onPressed: () => setState(_query.clear)),
            ),
          );
          final filter = DropdownButtonFormField<String?>(
            key: Key('$prefix-school'),
            initialValue: _school,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.compSchool),
            items: [
              DropdownMenuItem(value: null, child: Text(l10n.creationAllSchools, overflow: TextOverflow.ellipsis)),
              for (final s in schools) DropdownMenuItem(value: s, child: Text(l10n.compSchoolName(s), overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (s) => setState(() => _school = s),
          );
          if (AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1))) {
            return Column(children: [search, const SizedBox(height: AtlasSpacing.sm), filter]);
          }
          return Row(children: [Expanded(child: search), const SizedBox(width: AtlasSpacing.sm), Expanded(child: filter)]);
        }),
        const SizedBox(height: AtlasSpacing.sm),
      ],
      if (shown.isEmpty && all.isNotEmpty) Text(l10n.creationSearchNone, style: AtlasText.body.copyWith(color: p.textSecondary)),
      CreationPickGrid(
        keyPrefix: prefix,
        entries: shown,
        selected: picks.toSet(),
        notes: {for (final e in shown) if (view.takenBy(choice, e.id) case final g?) e.id: names.from(g)},
        onPick: (e) => _toggle(e.id),
        detailId: _last,
        detail: view.catalog.byId[_last] == null ? null : CreationSpellCard(entry: view.catalog.byId[_last]!),
      ),
    ]);
  }
}
