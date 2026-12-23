// Carattere ad alta leggibilità (Lexend, Impostazioni > Accessibilità) caricato SOLO quando
// è acceso (23/12/2026, prima apertura del sito): prima stava tra i caratteri di pubspec.yaml
// e il sito lo scaricava a ogni apertura anche per chi non lo usa. Ora i file sono solo asset
// (pubspec.yaml, assets/fonts/lexend/) e qui si registrano la prima volta che servono; la
// scritta si ridisegna da sola appena il carattere è pronto. Vale sul sito e sul telefono.
// Senza rete i file restano nella copia del sito (lib/core/offline/site_offline.dart).
// Se il carattere non cambia: controllare che i due file qui sotto esistano e siano in pubspec.
import 'package:flutter/services.dart';

import 'atlas_typography.dart';

/// File di Lexend (normale e grassetto: il peso lo legge dal file stesso).
const List<String> dyslexiaFontFiles = [
  'assets/fonts/lexend/Lexend-400.ttf',
  'assets/fonts/lexend/Lexend-700.ttf',
];

Future<void>? _loading;

/// Registra Lexend una volta sola (le chiamate successive aspettano la stessa).
Future<void> loadDyslexiaFont() => _loading ??= () async {
      final loader = FontLoader(atlasDyslexiaFont);
      for (final f in dyslexiaFontFiles) {
        loader.addFont(rootBundle.load(f));
      }
      await loader.load();
    }().catchError((Object _) {
      _loading = null; // si riprova la prossima volta (es. file non arrivato senza rete)
    });
