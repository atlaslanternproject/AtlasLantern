// RICERCA OVUNQUE — un gruppo di risultati (mockup 28/12/2026: Biblioteca, Regole, Nel nome,
// Nel testo): riquadro con icona e titolo, sotto una riga per risultato con icona della voce,
// nome, "Sottoclasse · Warlock" (entry_labels.dart), la parte della classe in cui compare
// (privilegio o supplica: "Supplica · Warlock", 29/12/2026) e la frase trovata con la parola evidenziata.
// Righe alte almeno 48 px (aree toccabili). Colori e caratteri dai token del tema.
import 'package:flutter/material.dart';
import '../../../compendium/domain/class_keys.dart';
import '../../../compendium/domain/global_search.dart';
import '../../../compendium/presentation/browse/entry_labels.dart';
import '../../../compendium/presentation/entry_icon.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../core/widgets/feedback/atlas_new_badge.dart';

/// Icona di ogni gruppo (se non piace: cambiare qui).
IconData searchGroupIcon(SearchGroup g) => switch (g) {
      SearchGroup.library || SearchGroup.inName => Icons.menu_book_outlined,
      SearchGroup.rules || SearchGroup.inText => Icons.description_outlined,
    };

class SearchResultCard extends StatelessWidget {
  const SearchResultCard({super.key, required this.group, required this.results, required this.onOpen});

  final SearchGroup group;
  final List<SearchResult> results;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return AtlasCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(searchGroupIcon(group), color: p.primary),
          const SizedBox(width: AtlasSpacing.sm),
          Expanded(
            child: Text(
              context.l10n.searchGroup(group.name),
              style: AtlasText.optionTitle.copyWith(color: p.textPrimary).withTitleFont(context),
            ),
          ),
        ]),
        const SizedBox(height: AtlasSpacing.sm),
        for (var i = 0; i < results.length; i++) ...[
          if (i > 0) Divider(height: 1, color: p.border),
          _ResultRow(
            key: Key('search-result-${group.name}-$i'),
            result: results[i],
            alsoInText: group == SearchGroup.inName,
            onTap: () => onOpen(i),
          ),
        ],
      ]),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({super.key, required this.result, required this.onTap, this.alsoInText = false});

  final SearchResult result;

  /// Gruppo "Nel nome": la frase si presenta con "Anche nel testo:".
  final bool alsoInText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final l10n = context.l10n;
    final labels = EntryLabels.of(context, result.entry);
    final hit = result.hit;
    final section = hit?.section;
    final where = section == null
        ? null
        : section.level == null
            ? section.title
            : l10n.searchSectionLevel(section.title, section.level!);
    final sub = AtlasText.subtitle.copyWith(color: p.textSecondary);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AtlasRadius.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm),
          child: Row(children: [
            EntryIcon(entry: result.entry, size: 32),
            const SizedBox(width: AtlasSpacing.sm2),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(where ?? labels.name, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold)),
                Text(
                  where == null
                      ? labels.subtitle
                      : section!.key.startsWith('option')
                          ? '${l10n.searchOptionKind(classKeyById[result.entry.id] ?? '')} · ${labels.name}'
                          : '${labels.name} · ${l10n.compTypeName(result.entry.type)}',
                  style: sub,
                ),
                // Fuori dall'SRD (30/12/2026): stessa etichetta delle carte della Biblioteca.
                if (labels.outsideSrd) const AtlasNewBadge.outsideSrd(),
                if (hit != null)
                  Text.rich(
                    TextSpan(style: sub, children: [
                      if (alsoInText) TextSpan(text: '${l10n.searchAlsoInText} '),
                      TextSpan(text: '"${hit.before}'),
                      TextSpan(
                        text: hit.match,
                        style: TextStyle(backgroundColor: p.gold, color: p.background, fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: '${hit.after}"'),
                    ]),
                  ),
              ]),
            ),
            Icon(Icons.chevron_right, color: p.textMuted),
          ]),
        ),
      ),
    );
  }
}
