// Scelta + ritaglio di un'immagine (componente unico per tutta l'app):
// 1) pop-up che spiega cosa succede (come AmaterasuTrip) con Galleria / Fotocamera;
// 2) la scelta parte SUBITO dal clic sul pulsante (sul web il browser lo richiede);
// 3) ritaglio con la forma decisa da chi chiama; risultato JPEG qualità 85.
// Permessi: sul sito nessuno (il browser apre la sua finestra dei file); sul telefono
// la galleria usa il selettore di sistema (nessun permesso su Android), la fotocamera
// l'app fotocamera. Se un permesso è negato: messaggio con come riattivarlo.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../widgets/icons/atlas_icon.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../l10n/l10n_extension.dart';
import '../utils/error_description.dart';
import '../widgets/feedback/atlas_popup.dart';
import '../widgets/media/atlas_crop_shape.dart';
import '../widgets/media/atlas_image_cropper.dart';

/// Lato massimo dell'immagine scelta, PRIMA del ritaglio (abbastanza per ritagliare bene).
const double _pickMaxSide = 2048;

/// null se l'utente annulla in qualsiasi punto.
Future<Uint8List?> pickAndCropImage(
  BuildContext context, {
  required AtlasCropShape shape,
}) async {
  final navigator = Navigator.of(context);
  final picked = await showAtlasPopup<Future<XFile?>>(context, (popupContext) {
    final l10n = popupContext.l10n;
    // La scelta parte dentro onPressed, senza attese prima (gesto dell'utente).
    void start(ImageSource source) => Navigator.pop(
          popupContext,
          ImagePicker().pickImage(
            source: source,
            maxWidth: _pickMaxSide,
            maxHeight: _pickMaxSide,
            imageQuality: 95,
          ),
        );
    return AtlasPopup(
      iconAsset: AtlasIcons.setGallery,
      title: l10n.imageSourceTitle,
      message: kIsWeb ? l10n.imageSourceBodyWeb : l10n.imageSourceBodyPhone,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(popupContext),
          child: Text(l10n.commonCancel),
        ),
        OutlinedButton.icon(
          onPressed: () => start(ImageSource.camera),
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(l10n.imageSourceCamera),
        ),
        AtlasPopupButton(
          text: l10n.imageSourceGallery,
          onPressed: () => start(ImageSource.gallery),
        ),
      ],
    );
  });
  if (picked == null) return null; // pop-up chiuso

  XFile? file;
  try {
    file = await picked;
  } on PlatformException catch (e) {
    debugPrint('SCELTA IMMAGINE ERRORE: ${describeError(e)}');
    if (!navigator.mounted) return null;
    final l10n = navigator.context.l10n;
    final denied = e.code.contains('access_denied') || e.code.contains('permission');
    await showAtlasMessage(
      navigator.context,
      denied ? l10n.imagePermissionDeniedBody : l10n.imagePickError,
      title: denied ? l10n.imagePermissionDeniedTitle : null,
      icon: denied ? Icons.no_photography_outlined : Icons.error_outline,
    );
    return null;
  }
  if (file == null || !navigator.mounted) return null; // scelta annullata
  final bytes = await file.readAsBytes();
  if (!navigator.mounted) return null;
  return showAtlasImageCropper(navigator.context, bytes, shape: shape);
}
