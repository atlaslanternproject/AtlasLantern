// Test del ritratto (sotto-passo 8): tipi ammessi e limite di dimensione
// uguale a storage.rules (se uno cambia senza l'altro, il test lo segnala).
// Se fallisce: lib/features/profile/data/profile_photo_repository.dart e storage.rules.
import 'dart:io';
import 'package:atlaslantern_flutter/features/profile/data/profile_photo_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tipi di immagine ammessi', () {
    expect(allowedPhotoType('image/jpeg'), 'image/jpeg');
    expect(allowedPhotoType('image/png'), 'image/png');
    expect(allowedPhotoType('image/webp'), 'image/webp');
    expect(allowedPhotoType('image/gif'), isNull);
    expect(allowedPhotoType('application/pdf'), isNull);
    expect(allowedPhotoType(null), isNull);
  });

  test('limite di 1 MB uguale in app e in storage.rules', () {
    expect(maxPhotoBytes, 1024 * 1024);
    final rules = File('storage.rules').readAsStringSync();
    expect(rules, contains('request.resource.size < 1024 * 1024'));
    expect(rules, contains("image/(jpeg|png|webp)"));
  });
}
