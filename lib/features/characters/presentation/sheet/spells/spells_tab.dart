// SCHEDA — linguetta MAGIA (disegno "scheda-magia", 30/12/2026): tutti gli incantesimi salvati nel
// personaggio, divisi in trucchetti, preparati, sempre preparati e, per chi ha un libro, quelli
// non preparati; ognuno dice da dove viene. Calcoli in domain/sheet/, qui solo la disposizione:
// sul telefono le parti lunghe sono righe chiuse, sul computer i numeri stanno a destra.
// Preparati / Nel libro / Tutti compare solo se c'è un libro.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/brand/atlas_loader.dart';
import '../../../../../core/widgets/cards/atlas_fold_row.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../domain/character.dart';
import '../../../domain/prepare_spells.dart';
import '../../../domain/sheet/sheet_casting.dart';
import '../../../domain/sheet/sheet_spells.dart';
import '../../../domain/state/sheet_state.dart';
import '../../../providers/game_state_provider.dart';
import '../../../providers/sheet_providers.dart';
import '../sheet_card.dart';
import '../sheet_frame.dart';
import '../sheet_segments.dart';
import '../sheet_why.dart';
import '../state/slots_card.dart';
import 'prepare_popup.dart';
import 'spell_labels.dart';
import 'spell_meaning_popup.dart';
import 'spell_numbers.dart';
import 'spell_origin_chip.dart';
import 'spell_row.dart';

enum _View { prepared, book, all }

class SpellsTab extends ConsumerStatefulWidget {
  const SpellsTab({super.key, required this.character, required this.editable});

  final Character character;
  final bool editable;

  @override
  ConsumerState<SpellsTab> createState() => _SpellsTabState();
}

class _SpellsTabState extends ConsumerState<SpellsTab> {
  _View _view = _View.prepared;
  SpellOrigin? _only;

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(sheetReadyProvider)) return const Center(child: AtlasLoader());
    final l10n = context.l10n;
    final catalog = ref.watch(sheetCatalogProvider);
    final base = widget.character.base;
    final spells = sheetSpells(base, catalog);
    final castings = castingNumbers(base, catalog);
    final slots = sheetSlots(base, catalog);
    final labels = SpellLabels.of(context, catalog);
    final unknown = base.build.classes.any((c) => catalog.classData(c.id) == null);
    final notes = [
      if (base.build.classes.isEmpty)
        AtlasErrorBox(key: const Key('spells-no-class'), message: l10n.sheetSpellsNoClass, info: true)
      else if (unknown)
        AtlasErrorBox(key: const Key('spells-class-gone'), message: l10n.sheetClassGone, info: true)
      else if (spells.all.isEmpty)
        AtlasErrorBox(key: const Key('spells-none'), message: slots.isEmpty ? l10n.sheetSpellsNone : l10n.sheetSpellsEmpty, info: true),
    ];
    if (spells.all.isEmpty && slots.isEmpty) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: notes);

    final wide = SheetFrame.isWide(context);
    final only = spells.origins.contains(_only) ? _only : null;
    final meaning = TextButton(key: const Key('spell-meaning-open'), onPressed: () => showSpellMeaning(context, labels), child: Text(l10n.sheetMeaningTitle));
    final filter = SpellOriginFilter(
        spells: spells, labels: labels, selected: only, onChanged: (o) => setState(() => _only = o), trailing: wide ? null : meaning);
    final prepare = widget.editable ? prepareView(base, catalog) : null;
    // "Cambia" sta a destra del titolo Preparati (disegno); senza quella riga resta un pulsante.
    void openPrepare() => showPrepareSpells(context, ref, widget.character, prepare!);
    final titled = prepare != null && spells.of(SpellState.prepared).isNotEmpty && (!spells.hasBook || _view == _View.prepared) && only == null;
    final change = prepare == null || titled
        ? null
        : OutlinedButton.icon(
            key: const Key('prepare-open'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
            onPressed: openPrepare,
            icon: const Icon(Icons.checklist),
            label: Text(l10n.prepareOpen),
          );
    final changeLink = titled
        ? Semantics(
            label: l10n.prepareOpen,
            button: true,
            excludeSemantics: true,
            child: TextButton(key: const Key('prepare-open'), onPressed: openPrepare, child: Text(l10n.prepareChange)),
          )
        : null;
    final numbers = [
      if (ref.watch(gameStateProvider) && slots.isNotEmpty)
        PlaySlotsCard(characterId: widget.character.id, slots: sheetState(widget.character, catalog).slots, editable: widget.editable)
      else
        for (final s in slots) SpellSlotsCard(slots: s, labels: labels),
      if (castings.isNotEmpty) SpellCastingTiles(castings: castings, labels: labels, why: SheetWhy.of(context, widget.character, catalog)),
    ];
    final list = _lists(labels, spells, only, wide, changeLink);
    final segments = !spells.hasBook
        ? null
        : SheetSegments(
            keyPrefix: 'spell-view',
            options: [for (final v in _View.values) (v.name, l10n.sheetSpellView(v.name))],
            selected: _view.name,
            onChanged: (v) => setState(() => _view = _View.values.byName(v)),
          );
    if (!wide) return _column([...notes, ?segments, ...numbers, ?change, filter, ...list]);
    return _column([
      ...notes,
      ?segments,
      SheetCard(
        child: Row(children: [
          Expanded(child: Text(l10n.sheetSpellOriginHint, style: AtlasText.body.copyWith(color: context.atlas.textSecondary, height: 1.2))),
          meaning,
        ]),
      ),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: _column(list)),
        const SizedBox(width: AtlasSpacing.md),
        SizedBox(
          width: AtlasLayout.sheetInnerSideWidth,
          child: _column([
            ...numbers,
            ?change,
            SheetCard(
              title: l10n.sheetSpellOriginTitle,
              child: _column([filter, Text(l10n.sheetSpellFilterHint, style: AtlasText.subtitle.copyWith(color: context.atlas.textSecondary))]),
            ),
          ]),
        ),
      ]),
    ]);
  }

  Widget _column(List<Widget> children) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (i, w) in children.indexed) ...[if (i > 0) const SizedBox(height: AtlasSpacing.sm), w],
      ]);

  List<Widget> _lists(SpellLabels labels, SheetSpells spells, SpellOrigin? only, bool wide, Widget? change) {
    final l10n = labels.l10n;
    List<SheetSpell> pick(Iterable<SheetSpell> l) => labels.sorted(l.where((s) => only == null || s.sources.any((x) => x.origin == only)));
    List<Widget> rows(List<SheetSpell> l) => [for (final s in l) SpellRow(spell: s, group: l, labels: labels, characterId: widget.character.id)];
    Widget title(String text, int n, [Widget? end]) => Padding(
          padding: const EdgeInsets.only(top: AtlasSpacing.sm),
          child: Row(children: [
            Expanded(child: Semantics(header: true, child: Text('$text ($n)', style: AtlasText.optionTitle.copyWith(color: labels.p.textPrimary)))),
            ?end,
          ]),
        );
    // Un gruppo vuoto non si mostra; [fold] = riga chiusa sul telefono.
    List<Widget> group(SpellState s, {required bool fold}) {
      final l = pick(spells.of(s));
      if (l.isEmpty) return const [];
      final name = l10n.sheetSpellGroup(s.name);
      if (wide || !fold) return [title(name, l.length, s == SpellState.prepared ? change : null), ...rows(l)];
      return [
        AtlasFoldRow(
          key: Key('spell-group-${s.name}'),
          leading: Icon(spellStateIcons[s], color: labels.p.primary),
          title: name,
          preview: l.map(labels.name).join(', '),
          badge: Text('${l.length}', style: AtlasText.body.copyWith(color: labels.p.textPrimary, fontWeight: FontWeight.bold)),
          initiallyOpen: only != null,
          child: _column(rows(l)),
        ),
      ];
    }

    final out = switch (spells.hasBook ? _view : _View.prepared) {
      _View.prepared => [
          ...group(SpellState.cantrip, fold: true),
          ...group(SpellState.prepared, fold: false),
          ...group(SpellState.always, fold: true),
          ...group(SpellState.book, fold: true),
        ],
      _View.book => rows(pick(spells.book)),
      _View.all => rows(pick(spells.all)),
    };
    return out.isNotEmpty || spells.all.isEmpty ? out : [AtlasErrorBox(message: l10n.sheetSpellFilterEmpty, info: true)];
  }
}
