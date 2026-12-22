// Salvare un file di testo scelto dall'utente (es. "Esporta i miei dati",
// 03/12/2026), senza dipendenze nuove:
// - sito: il browser scarica il file;
// - computer (Windows, macOS, Linux): cartella Download dell'utente;
// - telefono: non si salva (restituisce null) → chi chiama offre un'alternativa.
// Anche isOnline: true/false sul sito, null dove non si può sapere senza plugin.
export 'save_text_file_io.dart' if (dart.library.js_interop) 'save_text_file_web.dart';
