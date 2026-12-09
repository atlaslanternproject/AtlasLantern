// Novità a pezzi (prove del 09/12/2026): sul telefono il fumetto restava troppo alto.
// Ogni pezzo è corto; il primo ha solo titolo e presentazione; il testo è
// sempre quello del changelog, solo diviso. Se fallisce: lucien_news.dart.
import 'package:atlaslantern_flutter/features/mascot/domain/battute.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_news.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('una riga per pezzo, righe lunghe in battute, niente testo perso', () {
    final long = List.filled(12, 'Frase di prova abbastanza lunga.').join(' ');
    final parts = newsParts('Titolo', 'Intro', ['Prima.', long, 'Ultima.']);
    expect(parts.first, 'Titolo\n\nIntro');
    expect(parts[1], '• Prima.');
    expect(parts.last, '• Ultima.');
    expect(parts.length, greaterThan(4));
    for (final p in parts.skip(1)) {
      expect(p.length, lessThanOrEqualTo(battutaMaxChars));
    }
    expect(parts.skip(2).take(parts.length - 3).join(' ').replaceAll('• ', ''), long);
  });
}
