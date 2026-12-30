// COMPENDIO — FILE PRIVATI (29/12/2026, Parte 5): icone dei piani, mappe del Multiverso e dati
// della mappa, che arrivano SOLO con il pacchetto privato. Nel manifest privato:
//   "files": {"PNI502.png": {"sha256": "…", "bytes": 15393}, "map_data.json": {…}, …}
// (cartella unica su Storage, compendium/privato/, nomi in codice). Regole:
// - si scarica un file solo se la sua impronta è cambiata, e si tiene solo se l'impronta torna;
// - sul dispositivo: chiave "privato.file.<nome>" con {sha256, b64} (PackStore, come i pacchetti),
//   quindi forgetPrivatePacks e l'uscita dalla lista cancellano anche i file;
// - i file che il manifest non elenca più si cancellano;
// - in memoria: core/widgets/icons/private_pictures.dart (le icone le usa ThemedPictureIcon).
// Se un file non arriva: guardare impronta e dimensione nel manifest.
import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import '../../core/widgets/icons/private_pictures.dart';
import 'compendium_repository.dart' show privatePackPrefix;
import 'pack_store.dart';

/// Prefisso dei file privati salvati (dentro quello dei pacchetti privati).
const String privateFilePrefix = '${privatePackPrefix}file.';

/// Dimensione massima di un file privato (se una mappa cresce: alzare qui).
const int privateFileMaxBytes = 2 * 1024 * 1024;

bool isPrivateFileKey(String name) => name.startsWith(privateFilePrefix);

/// Scarica i file cambiati di [files] (dal manifest). true se qualcosa è cambiato.
/// [onMissing] (30/12/2026): un file non è arrivato (rete, impronta, memoria): si riprova
/// all'apertura dopo.
Future<bool> syncPrivateFiles(PackStore store, Map files, Future<List<int>> Function(String) download, {void Function()? onMissing}) async {
  var changed = false;
  final wanted = <String>{};
  for (final MapEntry(:key, :value) in files.entries) {
    final name = '$key';
    if (name.contains('/') || value is! Map) continue; // un solo livello, nomi in codice
    wanted.add(name);
    final sha = '${value['sha256']}';
    final saved = await store.read('$privateFilePrefix$name');
    if (saved != null && (jsonDecode(saved) as Map)['sha256'] == sha) continue;
    try {
      final bytes = await download(name);
      if (bytes.length > privateFileMaxBytes || sha256.convert(bytes).toString() != sha) {
        onMissing?.call();
        continue;
      }
      await store.write('$privateFilePrefix$name', jsonEncode({'sha256': sha, 'b64': base64Encode(bytes)}));
      changed = true;
    } catch (_) {
      onMissing?.call(); // rete o memoria piena: resta quello di prima, si riprova all'apertura dopo
    }
  }
  for (final n in await store.names()) {
    if (isPrivateFileKey(n) && !wanted.contains(n.substring(privateFilePrefix.length))) {
      await store.remove(n);
      changed = true;
    }
  }
  return changed;
}

/// Mette in memoria i file privati salvati ([include] false = ospite: si svuota).
Future<void> loadPrivateFiles(PackStore store, {required bool include}) async {
  final out = <String, Uint8List>{};
  if (include) {
    for (final n in await store.names()) {
      if (!isPrivateFileKey(n)) continue;
      try {
        final m = jsonDecode((await store.read(n)) ?? '') as Map;
        out[n.substring(privateFilePrefix.length)] = base64Decode('${m['b64']}');
      } catch (_) {} // copia rovinata: si ignora
    }
  }
  PrivatePictures.files.value = Map.unmodifiable(out);
}
