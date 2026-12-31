// Test del ritratto: limite di dimensione uguale a storage.rules (se uno cambia
// senza l'altro, il test lo segnala) e JPEG del ritaglio ben sotto il limite.
// Se fallisce: lib/features/profile/data/profile_photo_repository.dart,
// lib/core/media/image_processing.dart e storage.rules.
import 'dart:io';
import 'dart:typed_data';
import 'package:atlaslantern_flutter/core/media/image_processing.dart';
import 'package:atlaslantern_flutter/core/widgets/media/atlas_crop_shape.dart';
import 'package:atlaslantern_flutter/features/profile/data/profile_photo_repository.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Immagine "rumorosa" (il caso peggiore per il peso), con trasparenza.
Uint8List noisyPng(int width, int height) {
  final image = img.Image(width: width, height: height, numChannels: 4);
  var seed = 7;
  for (final p in image) {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    p.setRgba(seed & 255, (seed >> 8) & 255, (seed >> 16) & 255, (seed >> 4) & 255);
  }
  return img.encodePng(image);
}

void main() {
  test('limite di 1 MB uguale in app e in storage.rules', () {
    expect(maxPhotoBytes, 1024 * 1024);
    final rules = File('storage.rules').readAsStringSync();
    expect(rules, contains('request.resource.size < 1024 * 1024'));
    expect(rules, contains('image/(jpeg|png|webp)'));
  });

  test('ritratto: JPEG, 512 px, molto sotto 1 MB', () {
    final jpeg = toAtlasJpeg(noisyPng(1500, 1500), maxSide: AtlasCropShape.portrait.maxSide);
    expect(jpeg.sublist(0, 2), [0xFF, 0xD8]); // firma del JPEG
    final out = img.decodeJpg(jpeg)!;
    expect([out.width, out.height], [512, 512]);
    expect(jpeg.length, lessThan(maxPhotoBytes ~/ 3));
  });

  test('immagine rettangolare: lato più lungo al massimo maxSide', () {
    final out = img.decodeJpg(toAtlasJpeg(noisyPng(800, 400), maxSide: 300))!;
    expect([out.width, out.height], [300, 150]);
  });

  test('rimpicciolire fa la media: righe sottili grigie, non a caso bianche o nere', () {
    final lines = img.Image(width: 1000, height: 1000);
    for (final p in lines) {
      final v = p.x.isEven ? 255 : 0;
      p.setRgb(v, v, v);
    }
    final out = img.decodeJpg(toAtlasJpeg(img.encodePng(lines), maxSide: 500))!;
    for (final x in [10, 101, 250, 499]) {
      expect(out.getPixel(x, 250).r, closeTo(128, 6));
    }
  });

  test('trasparenza: sfondo dell\'app, senza aloni del colore nascosto; anche a tavolozza', () {
    final bg = AtlasColors.background;
    final clear = img.Image(width: 800, height: 800, numChannels: 4);
    for (final p in clear) {
      // Metà piena azzurra, metà trasparente con un rosso nascosto che non si deve vedere.
      p.x < 401 ? p.setRgba(80, 160, 240, 255) : p.setRgba(255, 0, 0, 0);
    }
    for (final source in [clear, clear.convert(withPalette: true, numChannels: 4)]) {
      final out = img.decodeJpg(toAtlasJpeg(img.encodePng(source), maxSide: 200))!;
      final empty = out.getPixel(180, 100), full = out.getPixel(20, 100);
      expect([empty.r, empty.g, empty.b], [closeTo(bg.r * 255, 6), closeTo(bg.g * 255, 6), closeTo(bg.b * 255, 6)]);
      expect(full.b, greaterThan(200));
      expect([for (var x = 95; x < 106; x++) out.getPixel(x, 100).r].every((r) => r < 110), isTrue, reason: 'alone rosso');
    }
  });

  test('foto grande (12 megapixel): dimensioni giuste e sotto il limite', () {
    final jpeg = toAtlasJpeg(img.encodeJpg(img.Image(width: 4000, height: 3000)..clear(img.ColorRgb8(90, 120, 60))), maxSide: 1024);
    final out = img.decodeJpg(jpeg)!;
    expect([out.width, out.height], [1024, 768]);
    expect(jpeg.length, lessThan(maxPhotoBytes));
  });

  test('immagine piccola: non viene ingrandita', () {
    final out = img.decodeJpg(toAtlasJpeg(noisyPng(100, 60), maxSide: 512))!;
    expect([out.width, out.height], [100, 60]);
  });

  test('dati che non sono un\'immagine: errore chiaro', () {
    expect(() => toAtlasJpeg(Uint8List.fromList([1, 2, 3]), maxSide: 512),
        throwsA(isA<ImageProcessingException>()));
  });
}
