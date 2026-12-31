// SCHEDA IN PDF — la pagina (disegno "pdf", 31/12/2026): ingranaggio della scheda > Scheda in PDF.
// Telefono e tablet: i fogli in piccolo in fila, sotto le scelte. Computer: i fogli grandi a
// sinistra, le scelte a destra. Tocca un foglio per vederlo in grande. Non salva niente nel personaggio.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/app_routes.dart';
import '../../../../../compendium/providers/spell_action_providers.dart';
import '../../../../../core/files/save_bytes_file.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/brand/atlas_loader.dart';
import '../../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../../../core/widgets/layout/atlas_page_inset.dart';
import '../../../../../core/widgets/layout/atlas_page_list.dart';
import '../../../../../core/widgets/media/atlas_image_viewer.dart';
import '../../../../creation/presentation/creation_theme.dart';
import '../../../../settings/provider/account_provider.dart';
import '../../../../settings/provider/regional_provider.dart';
import '../../../domain/character.dart';
import '../../../domain/pdf/pdf_writer.dart';
import '../../../providers/character_providers.dart';
import '../../../providers/portrait_providers.dart';
import '../../../providers/sheet_providers.dart';
import 'paper_parts.dart';
import 'pdf_export.dart';
import 'pdf_options.dart';
import 'pdf_sheets.dart';
import 'sheet_paper_data.dart';

const String _mime = 'application/pdf';

class SheetPdfPage extends ConsumerStatefulWidget {
  const SheetPdfPage({super.key, required this.characterId});
  final String characterId;

  @override
  ConsumerState<SheetPdfPage> createState() => _SheetPdfPageState();
}

class _SheetPdfPageState extends ConsumerState<SheetPdfPage> {
  PdfOptions _options = const PdfOptions();
  final _keys = <GlobalKey>[];
  bool _busy = false;

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoutes.character(widget.characterId));

  /// Prepara il file e poi [use]; ogni errore si dice, la pagina resta usabile.
  Future<void> _make(Character c, int count, Future<void> Function(dynamic bytes) use) async {
    setState(() => _busy = true);
    try {
      final portrait = ref.read(characterPortraitProvider(c.id));
      if (portrait != null) await precacheImage(portrait, context, onError: (_, _) {});
      await WidgetsBinding.instance.endOfFrame;
      final bytes = await pdfOf(_keys.take(count).toList(), title: c.base.name);
      if (mounted) await use(bytes);
    } catch (_) {
      if (mounted) await showAtlasMessage(context, context.l10n.pdfFailed, icon: Icons.error_outline);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _save(Character c, int count) => _make(c, count, (bytes) async {
        final l10n = context.l10n, saved = await saveBytesFile(pdfFileName(c.base.name), bytes, mime: _mime);
        if (mounted) await showAtlasMessage(context, saved == null ? l10n.pdfOnlySite : l10n.pdfSaved(saved), title: l10n.pdfTitle, icon: saved == null ? Icons.info_outline : Icons.download_done);
      });

  /// Il browser apre una scheda nuova solo da un tocco: per questo il pulsante dopo la preparazione.
  Future<void> _print(Character c, int count) => _make(c, count, (bytes) async {
        final l10n = context.l10n;
        if (await showAtlasConfirm(context, title: l10n.pdfReady, message: l10n.pdfPrintNote, confirmText: l10n.pdfOpen)) openBytesFile(bytes, mime: _mime);
      });

  Future<void> _enlarge(int i, String label) async {
    final picture = await sheetPicture(_keys[i]);
    if (mounted) await showAtlasImage(context, MemoryImage(picture), label: label);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n, async = ref.watch(characterListProvider), c = async.value?.byId(widget.characterId);
    Widget body;
    if (async.hasError && !async.hasValue) {
      body = AtlasPageList(children: [AtlasErrorBox(message: l10n.characterLoadError, lucien: true)]);
    } else if (!async.hasValue || !ref.watch(sheetReadyProvider)) {
      body = const Center(child: AtlasLoader());
    } else if (c == null) {
      body = AtlasPageList(children: [AtlasErrorBox(message: l10n.characterNotFound, info: true)]);
    } else {
      body = Builder(builder: (context) => _content(context, c));
    }
    return CreationTheme(
      child: AtlasFixedHeaderPage(
        compactOnPhone: true,
        title: l10n.pdfTitle,
        subtitle: c == null ? null : l10n.pdfSubtitle(c.base.name),
        onBack: _leave,
        contentWidth: (available) => AtlasLayout.sheetContentWidth(available, screenWidth: MediaQuery.sizeOf(context).width),
        body: body,
      ),
    );
  }

  Widget _content(BuildContext context, Character c) {
    final l10n = context.l10n, p = context.atlas, inset = AtlasPageInset.of(context);
    final wide = AtlasLayout.formFactor(MediaQuery.sizeOf(context).width) == AtlasFormFactor.computer;
    final data = SheetPaperData(context, c, ref.watch(sheetCatalogProvider), {for (final e in ref.watch(spellActionsProvider).entries) e.key: e.value.action}, ref.watch(atlasFormatsProvider),
        player: ref.watch(usernameProvider).value ?? '');
    final sheets = pdfSheets(context, data, _options, portrait: ref.watch(characterPortraitProvider(c.id)));
    while (_keys.length < sheets.length) {
      _keys.add(GlobalKey());
    }
    Widget sheet(int i) => Semantics(
          button: true,
          label: l10n.imageOpenLarge(sheets[i].$1),
          excludeSemantics: true,
          onTap: _busy ? null : () => _enlarge(i, sheets[i].$1),
          child: GestureDetector(
            key: Key('pdf-sheet-$i'),
            onTap: _busy ? null : () => _enlarge(i, sheets[i].$1),
            child: AspectRatio(
              aspectRatio: paperSize.aspectRatio,
              child: ClipRRect(borderRadius: BorderRadius.circular(AtlasRadius.sm), child: FittedBox(child: RepaintBoundary(key: _keys[i], child: sheets[i].$2))),
            ),
          ),
        );
    final note = Text(l10n.pdfTapNote, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.textSecondary));
    final options = PdfOptionsCard(
      options: _options,
      onChanged: (o) => setState(() => _options = o),
      busy: _busy,
      onSave: () => _save(c, sheets.length),
      onPrint: () => _print(c, sheets.length),
    );
    final pad = EdgeInsets.fromLTRB(inset, 0, inset, AtlasSpacing.md);
    // Non un elenco "pigro": tutti i fogli devono essere disegnati per finire nel file.
    if (wide) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: inset),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(children: [for (var i = 0; i < sheets.length; i++) Padding(padding: const EdgeInsets.only(bottom: AtlasSpacing.md), child: sheet(i))]),
            ),
          ),
          const SizedBox(width: AtlasSpacing.lg),
          SizedBox(width: AtlasLayout.sheetSideWidth, child: SingleChildScrollView(child: Column(children: [options, const SizedBox(height: AtlasSpacing.sm), note]))),
        ]),
      );
    }
    return SingleChildScrollView(
      padding: pad,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var r = 0; r < sheets.length; r += _perRow)
          Padding(
            padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (var i = r; i < r + _perRow; i++) ...[
                if (i > r) const SizedBox(width: AtlasSpacing.sm),
                Expanded(
                  child: i >= sheets.length
                      ? const SizedBox.shrink()
                      : Column(children: [
                          sheet(i),
                          const SizedBox(height: AtlasSpacing.xs),
                          Text(sheets[i].$1, textAlign: TextAlign.center, style: AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2)),
                        ]),
                ),
              ],
            ]),
          ),
        if (sheets.isNotEmpty) ...[note, const SizedBox(height: AtlasSpacing.sm2)],
        options,
      ]),
    );
  }
}

/// Fogli per riga su telefono e tablet.
const int _perRow = 3;
