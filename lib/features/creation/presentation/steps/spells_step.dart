// CREAZIONE GUIDATA — passo 7 INCANTESIMI (mockup "crea-incantesimi"): trucchetti e incantesimi
// preparati del 1° livello (REG067) fra le voci visibili con la lista della classe; per il Mago
// prima il libro (REG069), poi i preparati fra quelli del libro. L'ultimo incantesimo toccato
// mostra la sua scheda breve con "Scopri di più" (la stessa della Biblioteca). Se le voci non
// bastano lo si dice (es. una classe privata con pochi incantesimi): decide il DM.
import 'package:flutter/material.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../domain/creation_draft.dart';
import '../../domain/creation_spells.dart';
import '../creation_detail_card.dart';
import '../creation_layout.dart';
import '../creation_widgets.dart';

class SpellsStep extends StatefulWidget {
  const SpellsStep({super.key, required this.draft, required this.visible, required this.onChange});

  final CreationDraft draft;
  final List<CompendiumEntry> visible;
  final ValueChanged<CreationDraft Function(CreationDraft)> onChange;

  @override
  State<SpellsStep> createState() => _SpellsStepState();
}

class _SpellsStepState extends State<SpellsStep> {
  /// Ultimo incantesimo toccato (la sua scheda breve nel riquadro).
  CompendiumEntry? _last;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final draft = widget.draft;
    final cls = widget.visible.where((e) => e.id == draft.classId).firstOrNull;
    final muted = AtlasText.body.copyWith(color: p.textSecondary);
    if (cls == null) return Text(l10n.creationNeedsStep(l10n.creationStepName('classe')), style: muted);
    final ch = spellChoices(cls, widget.visible, lang);
    if (ch.cantrips == 0 && ch.prepared == 0) return AtlasCard(child: Text(l10n.creationNoSpells, style: muted));

    // Un gruppo: titolo con il conto, avviso se le voci non bastano, griglia.
    List<Widget> group(String key, String title, List<CompendiumEntry> from, List<String> picks, int max,
            CreationDraft Function(CreationDraft, List<String>) set, {bool warn = true}) =>
        [
          CreationSectionTitle(title, count: picks.length, of: max),
          if (warn && from.length < max)
            Padding(
              padding: const EdgeInsets.only(bottom: AtlasSpacing.xs),
              child: Text(l10n.creationSpellsShort(from.length, max),
                  key: Key('$key-short'), style: AtlasText.body.copyWith(color: p.error)),
            ),
          CreationPickGrid(
            keyPrefix: key,
            entries: from,
            selected: picks.toSet(),
            onPick: (e) {
              setState(() => _last = e);
              widget.onChange((d) => set(d, toggleSpell(picks, e.id, max)));
            },
          ),
          const SizedBox(height: AtlasSpacing.md),
        ];

    final bookEntries = [for (final e in ch.spellList) if (draft.book.contains(e.id)) e];
    return CreationTwoPanes(
      main: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l10n.creationSpellHint, style: muted),
        const SizedBox(height: AtlasSpacing.sm),
        if (ch.cantrips > 0)
          ...group('creation-cantrip', l10n.creationCantrips, ch.cantripList, draft.cantrips, ch.cantrips,
              (d, l) => d.withSpells(cantrips: l)),
        if (ch.book > 0) ...[
          ...group('creation-book', l10n.creationSpellbook, ch.spellList, draft.book, ch.book,
              (d, l) => d.withSpells(book: l, prepared: [for (final x in d.prepared) if (l.contains(x)) x])),
          Text(l10n.creationPreparedFromBook, style: muted),
          const SizedBox(height: AtlasSpacing.xs),
        ],
        if (ch.prepared > 0)
          ...group('creation-prepared', l10n.creationPreparedSpells, ch.book > 0 ? bookEntries : ch.spellList,
              draft.prepared, ch.prepared, (d, l) => d.withSpells(prepared: l), warn: ch.book == 0),
      ]),
      side: _last == null ? null : CreationDetailCard(entry: _last!),
    );
  }
}
