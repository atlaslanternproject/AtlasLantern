// Ritaglio delle immagini (componente unico, come le foto su WhatsApp): l'immagine
// con la griglia, si sposta e si ingrandisce, si sceglie la zona, poi Conferma o Annulla.
// Libreria crop_your_image (solo Flutter: uguale su sito e telefono).
// Il risultato è SEMPRE JPEG qualità 85 (core/media/image_processing.dart).
import 'dart:typed_data';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';
import '../../media/image_processing.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_spacing.dart';
import '../feedback/atlas_popup.dart';
import '../brand/atlas_loader.dart';
import '../layout/atlas_fixed_header_page.dart';
import 'atlas_crop_shape.dart';

/// Apre il ritaglio a tutto schermo; null se l'utente annulla.
Future<Uint8List?> showAtlasImageCropper(
  BuildContext context,
  Uint8List image, {
  required AtlasCropShape shape,
}) {
  return Navigator.of(context).push<Uint8List>(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _AtlasImageCropperPage(image: image, shape: shape),
  ));
}

class _AtlasImageCropperPage extends StatefulWidget {
  const _AtlasImageCropperPage({required this.image, required this.shape});
  final Uint8List image;
  final AtlasCropShape shape;

  @override
  State<_AtlasImageCropperPage> createState() => _AtlasImageCropperPageState();
}

class _AtlasImageCropperPageState extends State<_AtlasImageCropperPage> {
  final _controller = CropController();
  bool _working = false;

  void _onCropped(CropResult result) {
    final navigator = Navigator.of(context);
    switch (result) {
      case CropSuccess(:final croppedImage):
        try {
          navigator.pop(toAtlasJpeg(croppedImage, maxSide: widget.shape.maxSide));
        } on ImageProcessingException {
          _fail();
        }
      case CropFailure():
        _fail();
    }
  }

  void _fail() {
    if (!mounted) return;
    setState(() => _working = false);
    showAtlasMessage(context, context.l10n.imageCropError);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtlasFixedHeaderPage(
      title: l10n.imageCropTitle,
      subtitle: l10n.imageCropHint,
      onBack: () => Navigator.pop(context),
      fullWidth: true, // l'immagine da ritagliare usa tutto lo spazio
      body: Column(
        children: [
          Expanded(
            child: Crop(
              image: widget.image,
              controller: _controller,
              aspectRatio: widget.shape.aspectRatio,
              withCircleUi: widget.shape.circle,
              interactive: true, // spostare e ingrandire l'immagine
              baseColor: context.atlas.background,
              maskColor: context.atlas.scrim,
              onCropped: _onCropped,
              progressIndicator: const AtlasLoader(),
              overlayBuilder: (context, rect) => const _CropGrid(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AtlasSpacing.md),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: AtlasSpacing.md,
              children: [
                TextButton(
                  onPressed: _working ? null : () => Navigator.pop(context),
                  child: Text(l10n.commonCancel),
                ),
                AtlasPopupButton(
                  text: l10n.commonConfirm,
                  onPressed: _working
                      ? null
                      : () {
                          setState(() => _working = true);
                          _controller.crop(); // il file resta quadrato anche col cerchio
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Griglia dei terzi sopra l'area scelta (come nelle app di foto).
class _CropGrid extends StatelessWidget {
  const _CropGrid();

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: context.atlas.textFaint);
    Widget row(List<Widget> children) =>
        Expanded(child: Row(children: children));
    Widget cell({bool right = true, bool bottom = true}) => Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                right: right ? line : BorderSide.none,
                bottom: bottom ? line : BorderSide.none,
              ),
            ),
          ),
        );
    return IgnorePointer(
      child: Column(children: [
        row([cell(), cell(), cell(right: false)]),
        row([cell(), cell(), cell(right: false)]),
        row([cell(bottom: false), cell(bottom: false), cell(right: false, bottom: false)]),
      ]),
    );
  }
}
