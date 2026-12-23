// F5.2 — strada A e caso 6, PIÙ SCHEDE: copia dei dati sul dispositivo accesa anche sul
// sito, con le schede che la condividono (senza, la seconda scheda darebbe errore).
// Anche la pulizia della copia all'uscita, riprovata all'apertura se non riesce.
// Se fallisce: lib/core/firebase/firestore_offline.dart (e main.dart che la chiama).
import 'dart:io';

import 'package:atlaslantern_flutter/core/firebase/firestore_offline.dart';
import 'package:atlaslantern_flutter/core/storage/device_wipe.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // serve alla pulizia del dispositivo (immagini)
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

  // Pulizia all'uscita non riuscita (sito aperto in un'altra scheda): segnata, riprovata
  // da sola alla prossima apertura, prima di ogni lettura.
  Future<bool?> pending() async => (await SharedPreferences.getInstance()).getBool(cacheClearPendingKey);

  test('uscita: la pulizia non riesce (altra scheda) → segnata', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await clearOrMarkPending(() async => throw StateError('altra scheda aperta')), isFalse);
    expect(await pending(), isTrue);
  });

  test('apertura dopo: si riprova e, se riesce, il segno sparisce', () async {
    SharedPreferences.setMockInitialValues({cacheClearPendingKey: true});
    var cleared = 0;
    await retryPendingCacheClear(() async => cleared++);
    expect(cleared, 1);
    expect(await pending(), isNull);
  });

  test('apertura con le altre schede ancora aperte: il segno resta, l\'app parte lo stesso', () async {
    SharedPreferences.setMockInitialValues({cacheClearPendingKey: true});
    await retryPendingCacheClear(() async => throw StateError('ancora aperta'));
    expect(await pending(), isTrue);
  });

  test('nessun segno: all\'apertura non si svuota niente', () async {
    SharedPreferences.setMockInitialValues({});
    var cleared = 0;
    await retryPendingCacheClear(() async => cleared++);
    expect(cleared, 0);
  });

  test('il segno resta anche dopo la pulizia del dispositivo', () async {
    SharedPreferences.setMockInitialValues({cacheClearPendingKey: true, 'appearance.theme': 'light'});
    await wipeDeviceData();
    expect(await pending(), isTrue);
  });

  test('main.dart riprova la pulizia subito dopo aver acceso la copia, prima di ogni lettura', () {
    final main = File('lib/main.dart').readAsStringSync();
    final offline = main.indexOf('enableFirestoreOffline(FirebaseFirestore.instance)');
    final retry = main.indexOf('await retryPendingCacheClear(');
    expect(retry, greaterThan(offline));
    expect(main.substring(0, retry).contains('FirebaseFirestore.instance.collection'), isFalse);
  });
}
