// Trattamento delle immagini dell'app (ritratti, e in futuro mappe, campagne...):
// il risultato del ritaglio si salva SEMPRE in JPEG, qualità 85, con il lato più
// lungo al massimo [maxSide] (decisione del 02/12/2026). Funziona anche sul web
// (libreria "image", solo Dart). Coperto da test/image_processing_test.dart.
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '../theme/atlas_colors.dart';

/// Qualità JPEG di tutte le immagini salvate.
const int atlasJpegQuality = 85;

class ImageProcessingException implements Exception {
  const ImageProcessingException();
}

/// Converte [bytes] (PNG, JPEG, WebP...) in JPEG qualità 85, rimpicciolito se
/// il lato più lungo supera [maxSide]. La trasparenza diventa sfondo scuro Atlas.
Uint8List toAtlasJpeg(Uint8List bytes, {required int maxSide}) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const ImageProcessingException();
  var image = decoded;
  final longest = image.width > image.height ? image.width : image.height;
  if (longest > maxSide) {
    image = image.width >= image.height
        ? img.copyResize(image, width: maxSide)
        : img.copyResize(image, height: maxSide);
  }
  if (image.hasAlpha) {
    // JPEG non ha trasparenza: si appoggia l'immagine su uno sfondo pieno.
    // Colore dello sfondo dell'app, dal tema (AtlasColors.background).
    const bg = AtlasColors.background;
    final background = img.Image(width: image.width, height: image.height)
      ..clear(img.ColorRgb8((bg.r * 255).round(), (bg.g * 255).round(), (bg.b * 255).round()));
    image = img.compositeImage(background, image);
  }
  return Uint8List.fromList(img.encodeJpg(image, quality: atlasJpegQuality));
}
