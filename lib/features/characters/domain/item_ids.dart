// PERSONAGGI — identificativi delle righe dell'inventario (F5.1, 22/12/2026).
// Casuali e non progressivi ("i1", "i2"…): se telefono e PC aggiungono un oggetto
// mentre uno dei due è senza connessione, con un contatore avrebbero lo stesso numero e
// un oggetto cancellerebbe l'altro. Con 10 caratteri casuali (36^10 combinazioni) non
// succede in pratica. Solo lettere minuscole e cifre: niente punti, così l'identificativo
// si può usare nei percorsi dei campi di Firestore ("play.items.<id>.qty").
// Solo Dart puro.
import 'dart:math';

import 'character_limits.dart';

const String _alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';

/// Nuovo identificativo; [random] solo nei test (per avere risultati ripetibili).
String newItemId([Random? random]) {
  final r = random ?? Random.secure();
  return String.fromCharCodes([
    for (var i = 0; i < itemIdLength; i++) _alphabet.codeUnitAt(r.nextInt(_alphabet.length)),
  ]);
}

/// Un identificativo valido (stessa forma di [newItemId]).
bool isValidItemId(String id) => RegExp('^[a-z0-9]{$itemIdLength}\$').hasMatch(id);
