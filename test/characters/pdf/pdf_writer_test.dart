// Scheda in PDF: il file (31/12/2026). Se fallisce: domain/pdf/pdf_writer.dart.
import 'dart:convert';
import 'dart:typed_data';
import 'package:atlaslantern_flutter/features/characters/domain/pdf/pdf_writer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ogni posizione dell\'indice porta al suo oggetto; una pagina A4 per immagine', () {
    final bytes = writePdf([for (var i = 0; i < 3; i++) PdfImagePage(Uint8List.fromList([0xFF, 0xD8, i, 0xFF, 0xD9]), 10, 14)], title: 'Kaël "prova"');
    final s = latin1.decode(bytes);
    expect(s, startsWith('%PDF-1.4'));
    expect(s.trimRight(), endsWith('%%EOF'));
    final xref = int.parse(RegExp(r'startxref\n(\d+)').firstMatch(s)!.group(1)!);
    expect(s.substring(xref), startsWith('xref\n0 13'));
    final rows = RegExp(r'(\d{10}) 00000 n ').allMatches(s).toList();
    expect(rows.length, 12);
    for (final (i, r) in rows.indexed) {
      expect(s.substring(int.parse(r.group(1)!)), startsWith('${i + 1} 0 obj'));
    }
    expect('/MediaBox [0 0 595.28 841.89]'.allMatches(s).length, 3);
    expect(s, contains('/Count 3'));
  });

  test('nome del file', () {
    expect(pdfFileName('Kael Vesper'), 'atlaslantern-kael-vesper.pdf');
    expect(pdfFileName('  Èlo/../ì!'), 'atlaslantern-elo-i.pdf');
    expect(pdfFileName('龍'), 'atlaslantern-scheda.pdf');
  });
}
