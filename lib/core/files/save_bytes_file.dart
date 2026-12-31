// Salvare o aprire un file già pronto (la scheda in PDF, 31/12/2026), come save_text_file.dart:
// - sito: il browser scarica il file, oppure lo apre in un'altra scheda per stamparlo;
// - computer: cartella Download; telefono: null, chi chiama lo spiega.
export 'save_bytes_file_io.dart' if (dart.library.js_interop) 'save_bytes_file_web.dart';
