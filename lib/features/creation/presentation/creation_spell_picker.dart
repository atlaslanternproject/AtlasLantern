// CREAZIONE — selettore di trucchetti e incantesimi (mockup "crea-incantesimi"), UNICO per il
// passo 7, i talenti e i privilegi (30/12/2026): gli scelti sempre in alto (si tolgono da lì),
// ricerca per nome con gli errori di battitura (search_index.dart), filtro per scuola (solo le
// scuole presenti), tre colonne sul telefono, scheda breve subito sotto la riga toccata e
// "Consigliati per iniziare" dai dati della classe. Ricerca e filtro solo se le voci sono tante.
// Sul telefono si parte da poche voci (prima i consigliati); "Mostra tutti" apre elenco intero,
// ricerca e filtro. Sul computer la scheda breve sta a destra ([onShown]).
import 'package:flutter/material.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/domain/search_index.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../domain/creation_catalog.dart';
import '../domain/creation_choice.dart';
import '../domain/creation_spells.dart';
import '../domain/creation_view.dart';
import 'creation_choice_section.dart';
import 'creation_names.dart';
import 'creation_spell_card.dart';
import 'creation_widgets.dart';

/// Da quante voci in su compaiono ricerca e filtro.
const int _searchFrom = 10;

/// Quante voci si vedono all'inizio sul telefono (due righe da tre, come nel disegno).
const int _shortCount = 6;

class CreationSpellPicker extends StatefulWidget {
  const CreationSpellPicker({super.key, required this.view, required this.choice, required this.onChange, this.onShown});

  /// Chi mostra la scheda dell'incantesimo toccato (null = qui, sotto la riga).
  final ValueChanged<String>? onShown;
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
  bool _all = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _toggle(String id) {
    setState(() => _last = id);
    widget.onShown?.call(id);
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
    // Incantesimi di più livelli (Sali di livello): prima i più alti, e ogni casella dice il suo.
    final mixed = {for (final e in all) CreationCatalog.spellLevel(e)}.length > 1;
    if (mixed) all.sort((a, b) => switch (CreationCatalog.spellLevel(b).compareTo(CreationCatalog.spellLevel(a))) { 0 => a.displayName(names.lang).compareTo(b.displayName(names.lang)), final n => n });
    final schools = {for (final e in all) if (e.data['school'] is String) e.data['school'] as String}.toList()
      ..sort((a, b) => l10n.compSchoolName(a).compareTo(l10n.compSchoolName(b)));
    final q = _query.text.trim();
    final found = q.isEmpty ? all : SearchIndex(all).search(q, limit: all.length);
    final picks = view.draft.picks(choice.id);
    // "Per iniziare" vale solo per i primi incantesimi.
    final recommended = mixed ? const <String>[] : recommendedSpells(view.classData, choice.id, choice.from);
    final short = !_all && all.length >= _searchFrom && AtlasLayout.isPhone(context);
    final first = [
      for (final e in all) if (recommended.contains(e.id)) e,
      for (final e in all) if (!recommended.contains(e.id)) e,
    ].take(_shortCount).toList();
    // Le voci già scelte si vedono sempre, anche se non sono fra le prime.
    final shown = short
        ? [...first, for (final e in all) if (view.draft.picks(choice.id).contains(e.id) && !first.contains(e)) e]
        : <CompendiumEntry>[for (final e in found) if (_school == null || e.data['school'] == _school) e];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      CreationShortNotice(view: view, choice: choice),
      if (all.isEmpty && choice.id == 'prepared') Text(l10n.creationPreparedFromBook, style: AtlasText.body.copyWith(color: p.textSecondary, height: 1.2)),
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
      if (all.length >= _searchFrom && !short) ...[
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
        tags: {if (mixed) for (final e in shown) e.id: l10n.sheetSpellLevel(CreationCatalog.spellLevel(e))},
        onPick: (e) => _toggle(e.id),
        detailId: widget.onShown == null ? _last : null,
        detail: view.catalog.byId[_last] == null ? null : CreationSpellCard(entry: view.catalog.byId[_last]!),
      ),
      if (short) ...[
        const SizedBox(height: AtlasSpacing.sm),
        OutlinedButton.icon(
          key: Key('$prefix-all'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
          onPressed: () => setState(() => _all = true),
          icon: const Icon(Icons.search),
          label: Text(l10n.creationSpellShowAll(all.length), textAlign: TextAlign.center),
        ),
      ],
    ]);
  }
}
