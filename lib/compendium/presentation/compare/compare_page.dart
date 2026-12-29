// COMPENDIO — CONFRONTO di due voci dello stesso tipo (29/12/2026, Parte 8, disegno
// "confronto"): in alto i nomi delle due voci (azzurro, linea sotto), la riga "Icona" e una riga
// per ogni dato (entry_facts.dart, gli stessi del riquadro DATI) con i due valori affiancati e
// centrati; un dato che una voce non ha mostra "—". Sotto i 480 px (formMaxWidth) l'etichetta va
// sopra i due valori, perché in tre colonne le parole si spezzavano (prova a 390 px).
// Solo dati già scritti: nessun giudizio su quale voce sia "meglio".
// Indirizzo: /compendium/compare?a=<id>&b=<id>; una voce che non c'è (ospite, link vecchio)
// → frase "non trovata". Larghezza massima dalla misura comune delle pagine.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../../../features/settings/provider/regional_provider.dart';
import '../../domain/compendium_entry.dart';
import '../../providers/compendium_providers.dart';
import '../entry_facts.dart';
import '../entry_icon.dart';
import '../entry_view.dart';
import 'compare_rows.dart';

/// Parte della larghezza al massimo per la colonna delle etichette.
const double _labelShare = 0.34;

class ComparePage extends ConsumerWidget {
  const ComparePage({super.key, required this.a, required this.b});

  final String a;
  final String b;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    final visible = ref.watch(visibleCompendiumProvider).value ?? const <CompendiumEntry>[];
    final byId = {for (final e in visible) e.id: e};
    final (left, right) = (byId[a], byId[b]);
    final body = AtlasText.body.copyWith(color: p.textPrimary);
    final bold = body.copyWith(fontWeight: FontWeight.bold);
    Widget content;
    if (left == null || right == null || left.type != right.type) {
      content = Padding(
        padding: const EdgeInsets.all(AtlasSpacing.lg),
        child: Text(l10n.compCompareMissing, key: const Key('compare-missing'), textAlign: TextAlign.center, style: body),
      );
    } else {
      final formats = ref.watch(atlasFormatsProvider);
      final nameOf = entryNamesIn(visible, lang);
      final rows = compareRows(
        entryFacts(l10n, left, formats, nameOf: nameOf),
        entryFacts(l10n, right, formats, nameOf: nameOf),
      );
      final name = bold.copyWith(color: p.primary);
      final muted = AtlasText.subtitle.copyWith(color: p.textSecondary);
      Widget cell(Widget child, {bool start = false}) => Padding(
            padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm, horizontal: AtlasSpacing.xs),
            child: start ? child : Center(child: child),
          );
      Widget text(String t, TextStyle style, {bool start = false}) =>
          cell(Text(t, textAlign: start ? TextAlign.start : TextAlign.center, style: style), start: start);
      final icons = [cell(EntryIcon(entry: left, size: 48)), cell(EntryIcon(entry: right, size: 48))];
      final heads = [text(left.displayName(lang), name), text(right.displayName(lang), name)];
      content = AtlasCard(
        child: LayoutBuilder(builder: (context, box) {
          // Stretto (telefono): etichetta sopra e i due valori sotto, così le parole non si spezzano.
          if (box.maxWidth < AtlasLayout.formMaxWidth) {
            Widget pair(List<Widget> two) => Row(children: [for (final w in two) Expanded(child: w)]);
            return Column(key: const Key('compare-table'), children: [
              DecoratedBox(
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.primary, width: 2))),
                child: pair(heads),
              ),
              pair(icons),
              for (final r in rows)
                DecoratedBox(
                  key: ValueKey('compare-row-${r.label}'),
                  decoration: BoxDecoration(border: Border(top: BorderSide(color: p.border))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    text(r.label, muted, start: true),
                    pair([text(r.left ?? '—', body), text(r.right ?? '—', body)]),
                  ]),
                ),
            ]);
          }
          return Table(
            key: const Key('compare-table'),
            // Etichette: larghe quanto la più lunga, ma al massimo un terzo (se vanno a capo a metà
            // parola: alzare _labelShare).
            columnWidths: const {0: MinColumnWidth(IntrinsicColumnWidth(), FractionColumnWidth(_labelShare))},
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder(horizontalInside: BorderSide(color: p.border)),
            children: [
              TableRow(
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.primary, width: 2))),
                children: [const SizedBox.shrink(), ...heads],
              ),
              TableRow(children: [text(l10n.compCompareIcon, body, start: true), ...icons]),
              for (final r in rows)
                TableRow(key: ValueKey('compare-row-${r.label}'), children: [
                  text(r.label, body, start: true),
                  text(r.left ?? '—', body),
                  text(r.right ?? '—', body),
                ]),
            ],
          );
        }),
      );
    }
    return AtlasFixedHeaderPage(
      title: l10n.compCompare,
      onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.compendium),
      body: Builder(
        builder: (context) => ListView(
          padding: EdgeInsets.symmetric(horizontal: AtlasPageInset.of(context), vertical: AtlasSpacing.sm),
          children: [content],
        ),
      ),
    );
  }
}
