// COMPENDIO — testo di una voce con PARAGRAFI e TABELLE VERE (24/12/2026), UNICO per ogni
// scheda che mostra il testo di una voce (EntryView: Biblioteca, Revisione, ospiti).
// Il testo si divide con parseTextBlocks (domain/text_blocks.dart); le tabelle si
// disegnano con il componente comune AtlasTable, mai a mano. Grassetto "**" rispettato.
// 29/12/2026 (Parte 7), solo quando il testo si mostra (i testi salvati non cambiano):
// - NOMI CHE SI TOCCANO: i codici nei `links` della voce (entry_text_scope.dart), tra le voci che
//   chi guarda può vedere, con lo stesso confronto dello strumento (domain/text_links.dart);
//   niente collegamenti nel grassetto (titoli); un collegamento per voce in ogni paragrafo;
//   sottolineati e colorati (mai il colore da solo);
// - MISURE: metri e chili in piedi e libbre se Torre > Lingua lo chiede (core/format/text_units.dart).
// Se tra paragrafo e tabella lo spazio è troppo: cambiare _gap.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/format/atlas_formats.dart';
import '../../core/format/text_units.dart';
import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/atlas_palette.dart';
import '../../core/theme/atlas_spacing.dart';
import '../../core/theme/atlas_typography.dart';
import '../../core/widgets/tables/atlas_table.dart';
import '../../features/settings/provider/regional_provider.dart';
import '../domain/compendium_entry.dart';
import '../domain/text_blocks.dart';
import '../domain/text_links.dart';
import '../providers/compendium_providers.dart';
import 'browse/entry_viewer.dart';
import 'entry_text_scope.dart';

/// Spazio tra un paragrafo e una tabella (o tra due tabelle).
const double _gap = AtlasSpacing.sm2;

class EntryText extends ConsumerStatefulWidget {
  const EntryText(this.text, {super.key});

  final String text;

  @override
  ConsumerState<EntryText> createState() => _EntryTextState();
}

class _EntryTextState extends ConsumerState<EntryText> {
  final List<TapGestureRecognizer> _taps = [];

  void _clearTaps() {
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    _clearTaps();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _clearTaps();
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final body = AtlasText.body.copyWith(color: context.atlas.textPrimary);
    final bold = body.copyWith(fontWeight: FontWeight.bold);
    final link = body.copyWith(color: context.atlas.primary, decoration: TextDecoration.underline);
    final entry = EntryTextScope.of(context);
    final regional = ref.watch(atlasFormatsProvider).settings;
    final feet = regional.lengthUnit == lengthFeet;
    final pounds = regional.weightUnit == weightPounds;
    var text = widget.text;
    if ((feet || pounds) && !noAutoConvert.contains(entry?.id)) {
      text = convertTextUnits(
        text,
        UnitWords(
          foot: l10n.unitFoot, feet: l10n.unitFeet, mile: l10n.unitMile, miles: l10n.unitMiles,
          inch: l10n.unitInch, inches: l10n.unitInches, pound: l10n.unitPound, pounds: l10n.unitPounds,
          squareFeet: l10n.unitSquareFeet, squareSide: l10n.unitSquareSide, range: l10n.unitRange,
        ),
        feet: feet,
        pounds: pounds,
        locale: lang,
      );
    }
    // Voci collegate visibili (mai quelle che chi guarda non può vedere).
    final byId = {
      if (entry != null && entry.links.isNotEmpty)
        for (final e in ref.watch(visibleCompendiumProvider).value ?? const <CompendiumEntry>[])
          if (entry.links.contains(e.id)) e.id: e,
    };
    final targets = [
      for (final e in byId.values)
        LinkTarget(e.id, [
          for (final n in [e.displayName(lang), ...?e.aliases[lang]]) ...linkForms(n, condition: e.type == 'condition'),
        ]),
    ];
    List<InlineSpan> spans(String para) {
      final parts = para.split('**');
      final used = <String>{};
      return [
        for (var i = 0; i < parts.length; i++)
          if (i.isOdd)
            TextSpan(text: parts[i], style: bold)
          else
            for (final p in linkify(parts[i], targets, selfId: entry?.id, used: used))
              if (p.id == null)
                TextSpan(text: p.text)
              else
                TextSpan(
                  text: p.text,
                  style: link,
                  semanticsLabel: l10n.compLinkHint(p.text),
                  recognizer: (TapGestureRecognizer()..onTap = () => openEntryViewer(context, [byId[p.id]!], 0))
                    ..let(_taps.add),
                ),
      ];
    }

    final blocks = parseTextBlocks(text);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < blocks.length; i++) ...[
        if (i > 0) const SizedBox(height: _gap),
        switch (blocks[i]) {
          TextParagraph(:final text) => Text.rich(TextSpan(style: body, children: spans(text))),
          TextTable(:final header, :final rows) => AtlasTable(header: header, rows: rows),
        },
      ],
    ]);
  }
}

extension<T> on T {
  T let(void Function(T) f) {
    f(this);
    return this;
  }
}
