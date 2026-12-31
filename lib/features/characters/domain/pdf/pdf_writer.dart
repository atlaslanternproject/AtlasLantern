// SCHEDA IN PDF — scrive il file (31/12/2026): un foglio A4 per ogni immagine JPEG. Il formato PDF è
// semplice e questa è l'unica cosa che serve, quindi niente libreria in più. Solo Dart puro.
// Se un lettore di PDF dice "file danneggiato": controllare le posizioni (xref) qui sotto.
import 'dart:convert';
import 'dart:typed_data';

/// Una pagina già disegnata.
class PdfImagePage {
  const PdfImagePage(this.jpeg, this.width, this.height);
  final Uint8List jpeg;
  final int width;
  final int height;
}

/// A4 in punti tipografici (1/72 di pollice).
const double pdfPageWidth = 595.28;
const double pdfPageHeight = 841.89;

Uint8List writePdf(List<PdfImagePage> pages, {required String title}) {
  final out = BytesBuilder();
  final offsets = <int>[];
  void text(String s) => out.add(latin1.encode(s));
  void object(String head, [Uint8List? stream]) {
    offsets.add(out.length);
    text('${offsets.length} 0 obj\n$head\n');
    if (stream != null) {
      text('stream\n');
      out.add(stream);
      text('\nendstream\n');
    }
    text('endobj\n');
  }

  // Titolo in UTF-16 esadecimale: così vanno bene anche gli accenti.
  final name = ['FEFF', for (final u in title.codeUnits) u.toRadixString(16).padLeft(4, '0')].join();
  const first = 4; // 1 catalogo, 2 elenco delle pagine, 3 titolo; poi tre oggetti per pagina
  text('%PDF-1.4\n');
  out.add([0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
  object('<< /Type /Catalog /Pages 2 0 R >>');
  object('<< /Type /Pages /Count ${pages.length} /Kids [${[for (var i = 0; i < pages.length; i++) '${first + i * 3} 0 R'].join(' ')}] >>');
  object('<< /Title <$name> /Producer (AtlasLantern) >>');
  for (final (i, p) in pages.indexed) {
    final n = first + i * 3;
    object('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 $pdfPageWidth $pdfPageHeight] /Resources << /XObject << /P ${n + 2} 0 R >> >> /Contents ${n + 1} 0 R >>');
    final draw = latin1.encode('q $pdfPageWidth 0 0 $pdfPageHeight 0 0 cm /P Do Q');
    object('<< /Length ${draw.length} >>', draw);
    object('<< /Type /XObject /Subtype /Image /Width ${p.width} /Height ${p.height} /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /DCTDecode /Length ${p.jpeg.length} >>', p.jpeg);
  }
  final start = out.length;
  text('xref\n0 ${offsets.length + 1}\n0000000000 65535 f \n');
  for (final o in offsets) {
    text('${'$o'.padLeft(10, '0')} 00000 n \n');
  }
  text('trailer\n<< /Size ${offsets.length + 1} /Root 1 0 R /Info 3 0 R >>\nstartxref\n$start\n%%EOF\n');
  return out.takeBytes();
}

/// "Kael Vesper" → "atlaslantern-kael-vesper.pdf" (solo lettere e numeri semplici).
String pdfFileName(String name) {
  final clean = name.toLowerCase().replaceAll(RegExp(r'[àáâä]'), 'a').replaceAll(RegExp(r'[èéêë]'), 'e').replaceAll(RegExp(r'[ìíîï]'), 'i').replaceAll(RegExp(r'[òóôö]'), 'o').replaceAll(RegExp(r'[ùúûü]'), 'u')
      .replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  return 'atlaslantern-${clean.isEmpty ? 'scheda' : clean}.pdf';
}
