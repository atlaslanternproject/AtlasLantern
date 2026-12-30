// COMPENDIO — aggiornamenti dei pacchetti pubblici da Hosting (Questionario 9):
// - controllo AL MASSIMO una volta al giorno ([checkEvery]); una sola richiesta per
//   il manifest + una per pacchetto davvero più nuovo (mai richieste in ciclo);
// - il pacchetto scaricato si accetta solo se l'impronta sha256 coincide con il
//   manifest E passa tutti i controlli (pack_validator.dart);
// - se qualcosa va storto (rete, impronta, controlli) resta il pacchetto di prima;
// - sul sito non serve: il sito pubblicato ha sempre i pacchetti più nuovi.
// Costi: Hosting, pochi KB al giorno per dispositivo (docs/audit/COSTI.md).
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../domain/compendium_pack.dart';
import '../domain/pack_validator.dart';
import 'pack_store.dart';

/// Indirizzo dei pacchetti pubblicati con il sito (cartella assets di Flutter web).
const String compendiumUpdateBase = 'https://atlaslantern.web.app/assets/assets/compendium/';

/// Ogni quanto si controlla (se troppo spesso: cambiare qui).
const Duration checkEvery = Duration(days: 1);

/// Scarica i byte di un indirizzo (http nell'app, finto nei test). Errore = eccezione.
typedef FetchBytes = Future<List<int>> Function(Uri url);

enum UpdateResult { skippedRecently, upToDate, updated, failed }

class PackUpdater {
  PackUpdater({required this.store, required this.fetch, this.base = compendiumUpdateBase, this.knownIds = const {}});

  final PackStore store;

  /// ID delle voci pubbliche già presenti (29/12/2026): un pacchetto che collega voci di un altro
  /// pacchetto pubblico è valido (prima veniva scartato in silenzio, come il privato).
  final Set<String> knownIds;
  final FetchBytes fetch;
  final String base;

  /// [current] = versione in uso per ogni pacchetto (incluse dell'app o già salvate).
  Future<UpdateResult> check(Map<String, int> current, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    final last = await store.lastCheck();
    if (last != null && at.difference(last) < checkEvery) return UpdateResult.skippedRecently;
    try {
      final manifest = jsonDecode(utf8.decode(await fetch(Uri.parse('${base}manifest.json'))));
      await store.setLastCheck(at);
      final packs = (manifest as Map)['packs'] as Map;
      var updated = false;
      for (final MapEntry(:key, :value) in packs.entries) {
        final info = value as Map;
        final version = info['version'] as int;
        if (version <= (current[key] ?? 0)) continue;
        final bytes = await fetch(Uri.parse('$base${info['file']}'));
        if (sha256.convert(bytes).toString() != info['sha256']) continue; // impronta diversa: scartato
        final text = utf8.decode(bytes);
        final pack = CompendiumPack.fromJson(jsonDecode(text) as Map<String, Object?>);
        if (pack.version != version || validatePack(pack, public: true, knownIds: knownIds).isNotEmpty) continue;
        await store.write(key as String, text);
        updated = true;
      }
      return updated ? UpdateResult.updated : UpdateResult.upToDate;
    } catch (_) {
      return UpdateResult.failed; // si riprova al prossimo avvio
    }
  }
}
