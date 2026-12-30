// COMPENDIO — caricamento (08/12/2026). Ordine:
// 1. pacchetti pubblici SRD dentro l'app (assets/compendium/): offline da subito;
// 2. aggiornamenti salvati sul dispositivo (pack_updater.dart), se più nuovi e validi;
// 3. pacchetto PRIVATO salvato sul dispositivo (solo per la lista del gruppo:
//    private_pack.dart), mai negli asset;
// 4. (v2) compendio della campagna su Firestore: solo le voci del DM.
// Un pacchetto rovinato non blocca gli altri: si salta e si usa quello di prima.
// Ospiti (22/12/2026): con includePrivate = false il punto 3 si salta, e guestVisible
// tiene solo le voci SRD approvate.
import 'dart:convert';
import '../domain/compendium_entry.dart';
import '../domain/compendium_pack.dart';
import 'pack_store.dart';

/// Pacchetti pubblici inclusi nell'app (se se ne aggiunge uno: scriverlo qui).
const List<String> bundledPacks = ['armor', 'backgrounds', 'classes', 'conditions', 'feats', 'glossary', 'languages', 'monsters', 'objects', 'rules', 'species', 'spell_actions', 'spells', 'tools', 'weapons'];

/// Prefisso dei pacchetti privati salvati sul dispositivo ('privato.spells', …).
const String privatePackPrefix = 'privato.';

/// Legge un asset come testo (rootBundle nell'app, finto nei test).
typedef LoadAsset = Future<String> Function(String path);

class CompendiumData {
  CompendiumData(this.packs) : byId = _withExtraAliases(packs);

  // Voci di tutti i pacchetti + i nomi in più del pacchetto privato (solo per cercare).
  static Map<String, CompendiumEntry> _withExtraAliases(List<CompendiumPack> packs) {
    final byId = {for (final p in packs) for (final e in p.entries) e.id: e};
    for (final p in packs) {
      for (final MapEntry(key: id, value: extra) in p.extraAliases.entries) {
        final e = byId[id];
        if (e == null) continue;
        byId[id] = e.copyWith(aliases: {
          for (final lang in {...e.aliases.keys, ...extra.keys}) lang: [...?e.aliases[lang], ...?extra[lang]],
        });
      }
    }
    return byId;
  }

  final List<CompendiumPack> packs;
  final Map<String, CompendiumEntry> byId;

  /// Versione in uso di ogni pacchetto PUBBLICO (per gli aggiornamenti del sito). I privati
  /// hanno lo stesso nome ("feats") ma versioni loro: non devono prendere il posto dei pubblici.
  Map<String, int> get versions => {for (final p in packs) if (p.source != EntrySource.privato) p.pack: p.version};

  /// Voci visibili: solo le approvate, oppure anche le bozze (modalità sviluppatore).
  List<CompendiumEntry> visible({required bool includeDrafts}) => [
        for (final e in byId.values)
          if (includeDrafts || e.isApproved) e,
      ];

  /// Voci per chi NON ha fatto l'accesso: solo SRD 5.2 approvate, mai private o bozze.
  /// Prese dai pacchetti SRD così come sono (non da [byId]): niente nomi in più del
  /// pacchetto privato, anche se fosse caricato per sbaglio.
  List<CompendiumEntry> get guestVisible => [
        for (final p in packs)
          if (p.source == EntrySource.srd52)
            for (final e in p.entries)
              if (e.isApproved && e.source == EntrySource.srd52) e,
      ];

  /// Attribuzioni da mostrare nei Crediti (una per testo diverso).
  Set<String> get attributions => {for (final p in packs) if (p.attribution != null) p.attribution!};
}

class CompendiumRepository {
  CompendiumRepository({required this.loadAsset, required this.store, this.includePrivate = true});

  final LoadAsset loadAsset;
  final PackStore store;

  /// false = ospite: i pacchetti privati salvati sul dispositivo non si leggono.
  final bool includePrivate;

  Future<CompendiumData> load() async {
    final packs = <CompendiumPack>[];
    for (final name in bundledPacks) {
      var best = await _parse(() => loadAsset('assets/compendium/${name}_srd.json'));
      final saved = await _parse(() async => (await store.read(name)) ?? '');
      if (saved != null && (best == null || saved.version > best.version)) best = saved;
      if (best != null) packs.add(best);
    }
    for (final name in includePrivate ? await store.names() : const <String>[]) {
      // I file privati (immagini, dati della mappa, 29/12/2026) non sono pacchetti.
      if (!name.startsWith(privatePackPrefix) || name.startsWith('${privatePackPrefix}file.')) continue;
      final priv = await _parse(() async => (await store.read(name)) ?? '');
      if (priv != null && priv.source == EntrySource.privato) packs.add(priv);
    }
    return CompendiumData(packs);
  }

  static Future<CompendiumPack?> _parse(Future<String> Function() read) async {
    try {
      final text = await read();
      if (text.isEmpty) return null;
      return CompendiumPack.fromJson(jsonDecode(text) as Map<String, Object?>);
    } catch (_) {
      return null; // pacchetto rovinato: si salta (la partita non si ferma)
    }
  }
}
