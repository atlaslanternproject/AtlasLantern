// Test del ritratto: limite di dimensione uguale a storage.rules (se uno cambia
// senza l'altro, il test lo segnala) e JPEG del ritaglio ben sotto il limite.
// Se fallisce: lib/features/profile/data/profile_photo_repository.dart,
// lib/core/media/image_processing.dart e storage.rules.
import 'dart:io';
import 'dart:typed_data';
import 'package:atlaslantern_flutter/core/media/image_processing.dart';
import 'package:atlaslantern_flutter/core/widgets/media/atlas_crop_shape.dart';
import 'package:atlaslantern_flutter/features/profile/data/profile_photo_repository.dart';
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

  test('immagine piccola: non viene ingrandita', () {
    final out = img.decodeJpg(toAtlasJpeg(noisyPng(100, 60), maxSide: 512))!;
    expect([out.width, out.height], [100, 60]);
  });

  test('dati che non sono un\'immagine: errore chiaro', () {
    expect(() => toAtlasJpeg(Uint8List.fromList([1, 2, 3]), maxSide: 512),
        throwsA(isA<ImageProcessingException>()));
  });
}
