// FILE PRIVATI (29/12/2026, Parte 5): immagini e dati della mappa arrivano solo con il
// pacchetto privato. Tutto FINTO: nessun contenuto fuori SRD.
// - si tengono solo i file con l'impronta giusta e non troppo grandi;
// - un file già sul dispositivo con la stessa impronta non si riscarica;
// - i file che il manifest non elenca più si cancellano; un nome con "/" si ignora;
// - chi esce dalla lista (o l'ospite) perde anche i file; in memoria restano solo per chi è dentro.
import 'dart:convert';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/data/private_files.dart';
import 'package:atlaslantern_flutter/compendium/data/private_pack.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/private_pictures.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object> _entry(List<int> b) => {'sha256': sha256.convert(b).toString(), 'bytes': b.length};

void main() {
  final a = utf8.encode('immagine finta A');
  final b = utf8.encode('immagine finta B');

  test('impronta giusta: si salva; sbagliata o troppo grande: no; nessun riscaricamento', () async {
    final store = MemoryPackStore();
    final asked = <String>[];
    Future<List<int>> dl(String n) async {
      asked.add(n);
      return n == 'big.png' ? List.filled(privateFileMaxBytes + 1, 0) : (n == 'A.png' ? a : b);
    }

    final files = {
      'A.png': _entry(a),
      'B.png': {'sha256': 'sbagliata', 'bytes': 1},
      'big.png': {'sha256': sha256.convert(List.filled(privateFileMaxBytes + 1, 0)).toString(), 'bytes': 1},
      'cartella/C.png': _entry(a),
    };
    expect(await syncPrivateFiles(store, files, dl), isTrue);
    expect(await store.names(), ['${privateFilePrefix}A.png']);
    expect(asked, isNot(contains('cartella/C.png')));
    asked.clear();
    expect(await syncPrivateFiles(store, {'A.png': _entry(a)}, dl), isFalse);
    expect(asked, isEmpty);
  });

  test('il file tolto dal manifest si cancella; in memoria solo per chi è nella lista', () async {
    final store = MemoryPackStore();
    Future<List<int>> dl(String n) async => n == 'A.png' ? a : b;
    await syncPrivateFiles(store, {'A.png': _entry(a), 'B.png': _entry(b)}, dl);
    await loadPrivateFiles(store, include: true);
    expect(PrivatePictures.of('A.png'), a);
    expect(PrivatePictures.of('B.png'), b);
    expect(await syncPrivateFiles(store, {'B.png': _entry(b)}, dl), isTrue);
    expect(await store.names(), ['${privateFilePrefix}B.png']);
    await loadPrivateFiles(store, include: false);
    expect(PrivatePictures.files.value, isEmpty);
  });

  test('uscire dalla lista cancella anche i file', () async {
    final store = MemoryPackStore();
    await syncPrivateFiles(store, {'A.png': _entry(a)}, (_) async => a);
    await forgetPrivatePacks(store);
    expect(await store.names(), isEmpty);
  });

  test('nome delle icone: tema chiaro = .light.png', () {
    expect(PrivatePictures.nameForAsset('assets/models/items/PNI900.png'), 'PNI900.png');
    expect(PrivatePictures.nameForAsset('assets/models/items_light/PNI900.png'), 'PNI900.light.png');
  });
}
