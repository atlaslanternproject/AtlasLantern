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
  // I colori a tavolozza non si possono mescolare: prima si portano a colori pieni.
  var image = decoded.hasPalette ? decoded.convert(numChannels: decoded.hasAlpha ? 4 : 3) : decoded;
  // JPEG non ha trasparenza: si appoggia sullo sfondo dell'app PRIMA di rimpicciolire (altrimenti i
  // punti trasparenti sporcano i bordi) e senza una seconda copia, per la memoria del telefono.
  if (image.hasAlpha) _onBackground(image);
  final longest = image.width > image.height ? image.width : image.height;
  if (longest > maxSide) {
    // Media dei punti vicini (31/12/2026): linee pulite. Prima se ne teneva uno solo ogni tanti.
    const how = img.Interpolation.average;
    image = image.width >= image.height
        ? img.copyResize(image, width: maxSide, interpolation: how)
        : img.copyResize(image, height: maxSide, interpolation: how);
  }
  return Uint8List.fromList(img.encodeJpg(image, quality: atlasJpegQuality));
}

/// Mescola ogni punto trasparente con lo sfondo dell'app (AtlasColors.background).
void _onBackground(img.Image image) {
  const bg = AtlasColors.background;
  final max = image.maxChannelValue;
  for (final p in image) {
    final a = p.a / max;
    if (a >= 1) continue;
    p.setRgba(p.r * a + bg.r * max * (1 - a), p.g * a + bg.g * max * (1 - a), p.b * a + bg.b * max * (1 - a), max);
  }
}
