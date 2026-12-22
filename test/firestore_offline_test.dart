// F5.2 — strada A e caso 6, PIÙ SCHEDE: copia dei dati sul dispositivo accesa anche sul
// sito, con le schede che la condividono (senza, la seconda scheda darebbe errore).
// Se fallisce: lib/core/firebase/firestore_offline.dart (e main.dart che la chiama).
import 'dart:io';

import 'package:atlaslantern_flutter/core/firebase/firestore_offline.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sito: copia sul dispositivo condivisa tra più schede', () {
    final s = firestoreOfflineSettings(web: true);
    expect(s.persistenceEnabled, isTrue);
    expect(s.webPersistentTabManager, isA<WebPersistentMultipleTabManager>());
  });

  test('telefono e computer: copia sul dispositivo accesa', () {
    expect(firestoreOfflineSettings(web: false).persistenceEnabled, isTrue);
  });

  test('main.dart la accende subito dopo Firebase.initializeApp', () {
    final main = File('lib/main.dart').readAsStringSync();
    final init = main.indexOf('await Firebase.initializeApp(');
    final offline = main.indexOf('enableFirestoreOffline(FirebaseFirestore.instance)');
    expect(init, greaterThan(0));
    expect(offline, greaterThan(init));
    // Nessuna lettura di Firestore prima (dopo, le impostazioni non si possono più cambiare).
    expect(main.substring(0, offline).contains('FirebaseFirestore.instance.collection'), isFalse);
  });
}
