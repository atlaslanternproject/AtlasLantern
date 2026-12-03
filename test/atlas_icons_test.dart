// Icone del proprietario (assets/icons/ui/, 03/12/2026): ogni costante di
// AtlasIcons punta a un file che esiste e la cartella è registrata nel pubspec.
// Se fallisce: manca il file PNG o la riga "- assets/icons/ui/" nel pubspec.
import 'dart:io';
import 'package:atlaslantern_flutter/core/widgets/icons/atlas_icon.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ogni icona esiste', () {
    for (final asset in AtlasIcons.all) {
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
  });

  test('cartella delle icone registrata', () {
    expect(File('pubspec.yaml').readAsStringSync(), contains('- assets/icons/ui/'));
  });
}
