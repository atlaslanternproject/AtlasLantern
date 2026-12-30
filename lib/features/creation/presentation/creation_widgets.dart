// CREAZIONE GUIDATA — componenti comuni dei passi (mockup "crea-*"), UNICI per tutti i passi:
// - CreationPickGrid: caselle con icona della voce e nome (classi, specie, incantesimi); la
//   scelta fatta è in oro (creation_gold.dart); una voce senza i dati per i calcoli o già
//   ottenuta da un'altra fonte ([notes]) si vede ma non si sceglie; [detail] compare subito
//   sotto la riga della casella [detailId] (vicino al punto toccato);
// - CreationSectionTitle: titolo di un gruppo con il conto a destra.
// Le scelte brevi sono in creation_chips.dart. Aree toccabili di almeno 48 px.
import 'package:flutter/material.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/presentation/entry_icon.dart';
import '../../../compendium/presentation/glossary/glossary_help.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../domain/creation_options.dart';
import 'creation_gold.dart';

export 'creation_chips.dart';

/// Larghezza minima di una casella (se le caselle sono troppo strette: cambiare qui).
const double _tileMin = 76;

/// Colonne che si vogliono almeno sul telefono: se la parola più lunga non ci sta, il nome si
/// scrive più piccolo, ma mai sotto AtlasText.tileNameMin; oltre, meno colonne.
const int _wantedColumns = 3;

class CreationPickGrid extends StatelessWidget {
  const CreationPickGrid({
    super.key,
    required this.entries,
    required this.selected,
    required this.onPick,
    this.maxColumns = 4,
    this.keyPrefix = 'pick',
    this.notes = const {},
    this.tags = const {},
    this.detailId,
    this.detail,
  });

  final List<CompendiumEntry> entries;
  final Set<String> selected;
  final ValueChanged<CompendiumEntry> onPick;
  final int maxColumns;
  final String keyPrefix;

  /// Voci già ottenute: codice → da dove ("dal background").
  final Map<String, String> notes;
  /// Scritta piccola sopra l'icona: codice → testo (il livello dell'incantesimo).
  final Map<String, String> tags;
  final String? detailId;
  final Widget? detail;

  /// La casella deve contenere la parola più lunga dei nomi: così nessuna parola si spezza a metà
  /// (es. "Prestidigitazione"); se non ci sta, meno colonne.
  double _longestWord(BuildContext context, String lang) {
    final style = DefaultTextStyle.of(context).style.merge(AtlasText.body.copyWith(fontWeight: FontWeight.bold));
    var longest = 0.0;
    for (final e in entries) {
      for (final w in e.displayName(lang).split(RegExp(r'\s+'))) {
        final tp = TextPainter(text: TextSpan(text: w, style: style), textScaler: MediaQuery.textScalerOf(context), textDirection: TextDirection.ltr, maxLines: 1)..layout();
        if (tp.width > longest) longest = tp.width;
        tp.dispose();
      }
    }
    return longest;
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6);
    final longest = _longestWord(context, Localizations.localeOf(context).languageCode);
    return LayoutBuilder(builder: (context, c) {
      const gap = AtlasSpacing.sm;
      final word = longest + AtlasSpacing.xs * 2 + 4;
      final tile = word > _tileMin * scale ? word : _tileMin * scale;
      var columns = ((c.maxWidth + gap) / (tile + gap)).floor().clamp(1, maxColumns);
      var size = AtlasText.body.fontSize!;
      if (columns < _wantedColumns && maxColumns >= _wantedColumns) {
        final room = (c.maxWidth - gap * (_wantedColumns - 1)) / _wantedColumns - AtlasSpacing.xs * 2 - 5;
        final smaller = size * room / longest;
        if (smaller >= AtlasText.tileNameMin && _tileMin * scale <= room) {
          columns = _wantedColumns;
          size = smaller;
        }
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < entries.length; i += columns) ...[
          if (i > 0) const SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var k = i; k < i + columns; k++) ...[
                if (k > i) const SizedBox(width: gap),
                Expanded(child: k < entries.length ? _tile(entries[k], size) : const SizedBox()),
              ],
            ]),
          ),
          if (detail != null && entries.skip(i).take(columns).any((e) => e.id == detailId))
            Padding(padding: const EdgeInsets.only(top: gap), child: detail),
        ],
      ]);
    });
  }

  Widget _tile(CompendiumEntry e, double nameSize) => _Tile(
        key: Key('$keyPrefix-${e.id}'),
        entry: e,
        selected: selected.contains(e.id),
        note: notes[e.id],
        tag: tags[e.id],
        nameSize: nameSize,
        onTap: () => onPick(e),
      );
}

class _Tile extends StatelessWidget {
  const _Tile({super.key, required this.entry, required this.selected, required this.onTap, required this.nameSize, this.note, this.tag});

  final CompendiumEntry entry;
  final double nameSize;
  final bool selected;
  final VoidCallback onTap;
  final String? note;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final complete = creationUnusable(entry).isEmpty;
    final usable = complete && (note == null || selected);
    final name = entry.displayName(lang);
    return Semantics(
      button: true,
      selected: selected,
      enabled: usable,
      label: [name, ?tag, if (!complete) context.l10n.creationMissingData, ?note].join('. '),
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: usable ? onTap : null,
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.xs, vertical: AtlasSpacing.sm),
            decoration: creationBox(p, selected: selected),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
              child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                if (tag != null) Text(tag!, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
                Opacity(opacity: usable ? 1 : .5, child: EntryIcon(entry: entry, size: 36)),
                const SizedBox(height: AtlasSpacing.xs),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: AtlasText.tileName(nameSize).copyWith(color: usable ? p.textPrimary : p.textMuted, fontWeight: FontWeight.bold),
                ),
                if (note != null) Text(note!, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// "2 di 3" in un bordo tondo: oro finché manca qualcosa, verde con la spunta quando è completo.
class CreationCount extends StatelessWidget {
  const CreationCount({super.key, required this.count, required this.of});

  final int count;
  final int of;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final done = count == of;
    final color = done ? p.success : p.gold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm, vertical: AtlasSpacing.xs),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(AtlasRadius.lg), border: Border.all(color: color)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (done) ...[Icon(Icons.check, size: 16, color: color), const SizedBox(width: AtlasSpacing.xs)],
        Text(context.l10n.creationCount(count, of), style: AtlasText.subtitle.copyWith(color: color)),
      ]),
    );
  }
}

/// Titolo di un gruppo di scelte, con "1 di 2" a destra e, se c'è [help] (codice di
/// GlossaryTerm, 29/12/2026), il "?" del glossario.
class CreationSectionTitle extends StatelessWidget {
  const CreationSectionTitle(this.title, {super.key, this.count, this.of, this.help});

  final String title;
  final int? count;
  final int? of;
  final String? help;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AtlasSpacing.sm, bottom: AtlasSpacing.xs),
        child: Row(children: [
          Expanded(child: Text(title, style: AtlasText.optionTitle.copyWith(color: context.atlas.textPrimary))),
          if (help case final term?) GlossaryHelpButton(termId: term),
          if (count != null && of != null) CreationCount(count: count!, of: of!),
        ]),
      );
}
