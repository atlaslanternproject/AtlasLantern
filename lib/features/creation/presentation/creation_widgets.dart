// CREAZIONE GUIDATA — componenti comuni dei passi (mockup "crea-*"), UNICI per tutti i passi:
// - CreationPickGrid: caselle con icona della voce e nome (classi, specie, lingue, incantesimi);
//   la scelta attiva ha il bordo e il fondo di AtlasChoiceCard (atlas_selection.dart);
//   una voce senza i dati per i calcoli si vede più chiara e non si sceglie;
// - CreationChips: scelte brevi (abilità, taglia, aumenti) con il conto "1 di 2";
// - CreationSectionTitle: titolo di un gruppo con il conto a destra.
// Aree toccabili di almeno 48 px; colori, spazi e caratteri dai token del tema.
import 'package:flutter/material.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/presentation/entry_icon.dart';
import '../../../compendium/presentation/glossary/glossary_help.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_selection.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../domain/creation_options.dart';

/// Larghezza minima di una casella (se le caselle sono troppo strette: cambiare qui).
const double _tileMin = 88;

class CreationPickGrid extends StatelessWidget {
  const CreationPickGrid({super.key, required this.entries, required this.selected, required this.onPick, this.maxColumns = 4, this.keyPrefix = 'pick'});

  final List<CompendiumEntry> entries;
  final Set<String> selected;
  final ValueChanged<CompendiumEntry> onPick;
  final int maxColumns;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final lang = Localizations.localeOf(context).languageCode;
    // La casella deve contenere la parola più lunga dei nomi: così nessuna parola si spezza a metà
    // (es. "Prestidigitazione"); se non ci sta, meno colonne.
    final style = DefaultTextStyle.of(context).style.merge(AtlasText.body.copyWith(fontWeight: FontWeight.bold));
    var longest = 0.0;
    for (final e in entries) {
      for (final w in e.displayName(lang).split(RegExp(r"\s+"))) {
        final tp = TextPainter(text: TextSpan(text: w, style: style), textScaler: MediaQuery.textScalerOf(context), textDirection: TextDirection.ltr, maxLines: 1)..layout();
        if (tp.width > longest) longest = tp.width;
        tp.dispose();
      }
    }
    return LayoutBuilder(builder: (context, c) {
      const gap = AtlasSpacing.sm;
      final tile = [_tileMin * scale.clamp(1, 1.6), longest + AtlasSpacing.xs * 2 + 4].reduce((a, b) => a > b ? a : b);
      final columns = ((c.maxWidth + gap) / (tile + gap)).floor().clamp(1, maxColumns);
      final width = (c.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(spacing: gap, runSpacing: gap, children: [
        for (final e in entries)
          SizedBox(
            width: width,
            child: _Tile(key: Key('$keyPrefix-${e.id}'), entry: e, selected: selected.contains(e.id), onTap: () => onPick(e)),
          ),
      ]);
    });
  }
}

class _Tile extends StatelessWidget {
  const _Tile({super.key, required this.entry, required this.selected, required this.onTap});

  final CompendiumEntry entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final sel = p.selection;
    final lang = Localizations.localeOf(context).languageCode;
    final usable = creationUnusable(entry).isEmpty;
    final name = entry.displayName(lang);
    final radius = BorderRadius.circular(AtlasRadius.md);
    return Semantics(
      button: true,
      selected: selected,
      enabled: usable,
      label: usable ? name : '$name. ${context.l10n.creationMissingData}',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: usable ? onTap : null,
          borderRadius: radius,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.xs, vertical: AtlasSpacing.sm),
            decoration: BoxDecoration(
              color: selected ? Color.alphaBlend(sel.fill(p), p.surface) : p.surface,
              borderRadius: radius,
              border: Border.all(color: selected ? p.primary : p.border, width: selected ? 2 : 1),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
              child: Opacity(
                opacity: usable ? 1 : .5,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  EntryIcon(entry: entry, size: 36),
                  const SizedBox(height: AtlasSpacing.xs),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: AtlasText.body.copyWith(color: selected ? sel.title : p.textPrimary, fontWeight: FontWeight.bold),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Scelte brevi: (codice, etichetta). Con [max] > 1 si sceglie più di una (fino a [max]).
class CreationChips extends StatelessWidget {
  const CreationChips({super.key, required this.options, required this.selected, required this.onChanged, this.max = 1, this.keyPrefix = 'chip'});

  final List<(String, String)> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;
  final int max;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
      for (final (code, label) in options)
        FilterChip(
          key: Key('$keyPrefix-$code'),
          materialTapTargetSize: MaterialTapTargetSize.padded,
          label: Text(label),
          selected: selected.contains(code),
          onSelected: (on) {
            if (max == 1) return onChanged(on ? [code] : const []);
            if (!on) return onChanged([...selected]..remove(code));
            if (selected.length < max) onChanged([...selected, code]);
          },
        ),
    ]);
  }
}

/// Titolo di un gruppo di scelte, con "1 di 2" a destra (verde quando è completo) e, se c'è
/// [help] (codice di GlossaryTerm, 29/12/2026), il "?" del glossario.
class CreationSectionTitle extends StatelessWidget {
  const CreationSectionTitle(this.title, {super.key, this.count, this.of, this.help});

  final String title;
  final int? count;
  final int? of;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final done = count != null && count == of;
    return Padding(
      padding: const EdgeInsets.only(top: AtlasSpacing.sm, bottom: AtlasSpacing.xs),
      child: Row(children: [
        Expanded(child: Text(title, style: AtlasText.optionTitle.copyWith(color: p.textPrimary))),
        if (help case final term?) GlossaryHelpButton(termId: term),
        if (count != null && of != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm, vertical: AtlasSpacing.xs),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AtlasRadius.lg),
              border: Border.all(color: done ? p.success : p.border),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (done) Icon(Icons.check, size: 16, color: p.success),
              Text(context.l10n.creationCount(count!, of!), style: AtlasText.subtitle.copyWith(color: done ? p.success : p.textSecondary)),
            ]),
          ),
      ]),
    );
  }
}
