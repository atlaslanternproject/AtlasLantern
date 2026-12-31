// SCHEDA IN PDF — dai fogli sullo schermo al file (31/12/2026): ogni foglio diventa un'immagine JPEG
// e poi una pagina A4 (domain/pdf/pdf_writer.dart). Si vede uguale su ogni dispositivo e non serve
// nessuna libreria in più; il testo però non si può selezionare.
// Se in stampa è sgranato: alzare [_scale]. Se il file pesa troppo: abbassare [_quality].
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:image/image.dart' as img;
import '../../../domain/pdf/pdf_writer.dart';

const double _scale = 2.5;
const int _quality = 88;

/// [sheets] = le chiavi dei RepaintBoundary, già disegnati.
Future<Uint8List> pdfOf(List<GlobalKey> sheets, {required String title}) async {
  final pages = <PdfImagePage>[];
  for (final key in sheets) {
    pages.add(await _page(key));
    // Un respiro all'interfaccia tra un foglio e l'altro.
    await Future<void>.delayed(const Duration(milliseconds: 16));
  }
  return writePdf(pages, title: title);
}

/// Un foglio come immagine, per vederlo in grande.
Future<Uint8List> sheetPicture(GlobalKey sheet) async => (await _page(sheet)).jpeg;

Future<PdfImagePage> _page(GlobalKey key) async {
  final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final picture = await box.toImage(pixelRatio: _scale);
  try {
    final data = await picture.toByteData(format: ui.ImageByteFormat.rawRgba);
    final raw = img.Image.fromBytes(width: picture.width, height: picture.height, bytes: data!.buffer, numChannels: 4);
    return PdfImagePage(img.encodeJpg(raw, quality: _quality), picture.width, picture.height);
  } finally {
    picture.dispose();
  }
}
