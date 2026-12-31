// SCHEDA IN PDF — le scelte (disegno "pdf", 31/12/2026): quali fogli, righe vuote, a colori o in
// bianco e nero. Restano solo finché la pagina è aperta.
import 'package:flutter/material.dart';
import '../../../../../core/files/save_bytes_file.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';
import '../sheet_card.dart';
import '../sheet_segments.dart';

/// Che cosa si può mettere nel PDF, nell'ordine dei fogli; [blank] = righe vuote per gli incantesimi.
enum PdfPart { sheet, story, spells, bag, blank }

class PdfOptions {
  const PdfOptions({this.parts = const {PdfPart.sheet, PdfPart.story, PdfPart.spells, PdfPart.blank}, this.color = true});
  final Set<PdfPart> parts;
  final bool color;

  /// Almeno un foglio.
  bool get any => parts.any((p) => p != PdfPart.blank);
  PdfOptions toggle(PdfPart p) => PdfOptions(parts: parts.contains(p) ? ({...parts}..remove(p)) : {...parts, p}, color: color);
  PdfOptions withColor(bool color) => PdfOptions(parts: parts, color: color);
}

class PdfOptionsCard extends StatelessWidget {
  const PdfOptionsCard({super.key, required this.options, required this.onChanged, required this.busy, required this.onSave, required this.onPrint});

  final PdfOptions options;
  final ValueChanged<PdfOptions> onChanged;
  final bool busy;
  final VoidCallback onSave;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n, p = context.atlas;
    final ready = options.any && !busy;
    const size = Size(double.infinity, AtlasLayout.minTouchTarget);
    return SheetCard(
      title: l10n.pdfInclude,
      icon: AtlasIcon(AtlasIcons.setExport, color: p.primary),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final part in PdfPart.values)
          MergeSemantics(
            child: InkWell(
              key: Key('pdf-part-${part.name}'),
              onTap: busy ? null : () => onChanged(options.toggle(part)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
                child: Row(children: [
                  Checkbox(value: options.parts.contains(part), onChanged: busy ? null : (_) => onChanged(options.toggle(part))),
                  Expanded(child: Text(l10n.pdfPart(part.name), style: AtlasText.body.copyWith(color: p.textPrimary, height: 1.2))),
                ]),
              ),
            ),
          ),
        const SizedBox(height: AtlasSpacing.sm),
        SheetSegments(
          keyPrefix: 'pdf-color',
          options: [('color', l10n.pdfColor), ('mono', l10n.pdfMono)],
          selected: options.color ? 'color' : 'mono',
          onChanged: (v) => busy ? null : onChanged(options.withColor(v == 'color')),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        Text(options.any ? l10n.pdfBlankNote : l10n.pdfNothing, style: AtlasText.subtitle.copyWith(color: options.any ? p.textSecondary : p.error)),
        const SizedBox(height: AtlasSpacing.sm),
        FilledButton.icon(
          key: const Key('pdf-save'),
          style: FilledButton.styleFrom(minimumSize: size, backgroundColor: p.gold, foregroundColor: p.readableOn(p.gold)),
          onPressed: ready ? onSave : null,
          icon: busy ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const AtlasIcon(AtlasIcons.setExport),
          label: Text(busy ? l10n.pdfBusy : l10n.pdfDownload),
        ),
        // Stampare dal browser: solo sul sito.
        if (canOpenBytesFile) ...[
          const SizedBox(height: AtlasSpacing.sm),
          OutlinedButton(key: const Key('pdf-print'), style: OutlinedButton.styleFrom(minimumSize: size), onPressed: ready ? onPrint : null, child: Text(l10n.pdfPrint)),
        ],
      ]),
    );
  }
}
