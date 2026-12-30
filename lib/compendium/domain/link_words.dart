// COMPENDIO — quali voci un testo deve COLLEGARE (29/12/2026, Parte 9; spostato da tool/fill_links.dart
// senza cambiarlo): tipi da collegare, parole comuni mai collegate da sole, collegamenti esclusi
// e [expectedLinks], usato dallo strumento che riempie i `links`, dalla pagina "Cosa manca" e dal
// test che controlla che nessuna voce pubblica perda collegamenti. Dart puro.
// Se un nome comune viene collegato per sbaglio: aggiungerlo a [commonWords].
import 'text_links.dart';

/// Tipi da collegare nei testi.
const Set<String> linkTypes = {'spell', 'condition', 'rule', 'item', 'weapon', 'armor', 'tool', 'feat', 'monster'};

/// Nomi che sono anche parole comuni (per lingua, minuscolo): mai aggiunti in automatico.
const Map<String, Set<String>> commonWords = {
  'it': {
    'tiro',
    'lancia',
    'velocità',
    'luce',
    'resistenza',
    'libro',
    'dadi',
    'fulmine',
    'simbolo',
    'pergamena',
    'acido',
    'creazione',
    'viola',
    'scudo',
    'aiuto',
    'paura',
    'comando',
    'guarigione',
    'teletrasporto',
    'al giorno',
    'oscurità',
    'corno',
    'inviare',
    'sembrare',
    'salto',
    'saltare',
    'scavare',
    'volare',
    'guida',
    'difesa',
    'abile',
    'desiderio',
    'messaggio',
    'trasformazione',
    'silenzio',
    'sonno',
    'portale',
    'riparare',
    'identificare',
    'ricarica',
    'strisciare',
    'risveglio',
    'caduta',
    'lottatore',
    'allerta',
  },
  'en': {
    'light',
    'resistance',
    'per day',
    'book',
    'symbol',
    'acid',
    'skilled',
    'dice',
    'darkness',
    'fly',
    'command',
    'creation',
    'teleport',
    'teleportation',
    'slow',
    'shield',
    'harm',
    'horn',
    'alarm',
    'alert',
    'dream',
    'heal',
    'aid',
    'fear',
    'sleep',
    'wish',
    'message',
    'jump',
    'chest',
    'defense',
    'identify',
    'mending',
    'gate',
    'silence',
    'knock',
    'string',
    'guidance',
    'suggestion',
    'daylight',
    'blur',
    'grappler',
  },
};

/// Collegamenti da non aggiungere mai (voce → codici), per errori dei testi segnalati in
/// DA-CONFERMARE (fino al 30/12/2026: CND006 Incapacitato diceva "paralizzato", n. 58).
/// 30/12/2026: vuoto, il testo di CND006 è corretto (DA-CONFERMARE 61).
const Map<String, Set<String>> excludedLinks = {};

/// Codici che il testo di ogni voce nomina (italiano e inglese, testo e livelli superiori), tolti
/// i titoli in grassetto, la voce stessa, le parole comuni ed [excludedLinks]. Generica: lo
/// strumento passa le voci come mappe, l'app come CompendiumEntry.
Map<String, Set<String>> expectedLinks<T>(
  List<T> all, {
  required String Function(T) id,
  required String Function(T) type,
  required List<String> Function(T, String lang) names,
  required String Function(T, String lang) text,
}) {
  List<LinkTarget> targets(String lang) => [
        for (final e in all)
          if (linkTypes.contains(type(e)))
            LinkTarget(type: type(e), id(e), [
              for (final n in names(e, lang))
                if (!(commonWords[lang] ?? const {}).contains(n.toLowerCase()))
                  ...linkForms(n, condition: type(e) == 'condition'),
            ]),
      ];
  final byLang = {for (final l in ['it', 'en']) l: targets(l)};
  return {
    for (final e in all)
      if (type(e) != 'spell_action')
        id(e): {
          for (final l in ['it', 'en'])
            for (final para in text(e, l).split('\n'))
              for (final (i, part) in para.split('**').indexed)
                if (i.isEven) ...linkedIds(part, byLang[l]!, selfId: id(e), fromType: type(e)),
        }..removeAll(excludedLinks[id(e)] ?? const {}),
  };
}

/// Voci con lo stesso nome (30/12/2026): codice → altri codici che hanno un suo nome o alias
/// (italiano o inglese), tra i tipi da collegare. Un collegamento verso un omonimo conta come
/// fatto ("Cosa manca") e lo strumento lo sostituisce con quello giusto.
Map<String, Set<String>> linkHomonyms<T>(
  List<T> all, {
  required String Function(T) id,
  required String Function(T) type,
  required List<String> Function(T, String lang) names,
}) {
  final byName = <String, Set<String>>{};
  for (final e in all) {
    if (!linkTypes.contains(type(e))) continue;
    for (final l in ['it', 'en']) {
      for (final n in names(e, l)) {
        (byName['$l:${n.trim().toLowerCase()}'] ??= {}).add(id(e));
      }
    }
  }
  final out = <String, Set<String>>{};
  for (final ids in byName.values) {
    if (ids.length < 2) continue;
    for (final i in ids) {
      (out[i] ??= {}).addAll(ids.where((x) => x != i));
    }
  }
  return out;
}
