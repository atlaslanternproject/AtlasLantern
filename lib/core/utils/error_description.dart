// Descrizione leggibile di un errore per i log: codice e messaggio, non il nome
// del tipo (che sul web, nel codice compresso, diventa illeggibile, es. "minified:GW").
// Da usare SOLO per errori tecnici (Storage, plugin): niente email o dati personali.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';

String describeError(Object error) {
  return switch (error) {
    FirebaseException e => 'firebase/${e.plugin} ${e.code}: ${e.message}',
    MissingPluginException e => 'plugin mancante: ${e.message}',
    PlatformException e => 'piattaforma ${e.code}: ${e.message}',
    _ => error.toString(),
  };
}
