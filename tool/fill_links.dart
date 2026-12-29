// STRUMENTO — riempie il campo `links` delle voci PUBBLICHE leggendo i testi (29/12/2026, Parte 7).
//   dart run tool/fill_links.dart --stats   → nomi trovati più spesso (per scegliere le parole comuni)
//   dart run tool/fill_links.dart --check   → cosa cambierebbe, senza scrivere
//   dart run tool/fill_links.dart           → scrive SOLO `links` nei sorgenti (testi, dati e approvazioni no)
// Stesso confronto della schermata (lib/compendium/domain/text_links.dart). Si collegano incantesimi,
// condizioni, regole, oggetti, armi, armature, strumenti, talenti e creature. I collegamenti già
// presenti restano; i nomi che sono anche parole comuni ([commonWords]) non si aggiungono mai da
// soli: si mettono a mano nei `links` se servono. Poi: dart run tool/build_compendium.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/text_links.dart';

const _source = 'tool/compendium/source';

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
/// DA-CONFERMARE: CND006 Incapacitato dice "paralizzato" nel testo italiano (n. 58).
const Map<String, Set<String>> excludedLinks = {
  'CND006': {'CND009'},
};

String _enc(Object o) => '${const JsonEncoder.withIndent(' ').convert(o)}\n';

void main(List<String> args) {
  final stats = args.contains('--stats');
  final check = args.contains('--check');
  // Sorgenti: file unici (pack.json con entries) e cartelle (una per voce).
  final files = <String, Map<String, Object?>>{};
  final dirEntries = <String, Map<String, Object?>>{}; // dati.json → voce completa
  final all = <Map<String, Object?>>[];
  for (final f in Directory(_source).listSync()..sort((a, b) => a.path.compareTo(b.path))) {
    if (f is File && f.path.endsWith('.json')) {
      final j = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
      files[f.path] = j;
      all.addAll((j['entries']! as List).cast());
    } else if (f is Directory) {
      final head = jsonDecode(File('${f.path}/pack.json').readAsStringSync()) as Map;
      if (head['source'] != 'srd52') continue;
      for (final d in f.listSync().whereType<Directory>()) {
        final e = {
          ...jsonDecode(File('${d.path}/dati.json').readAsStringSync()) as Map<String, Object?>,
          ...jsonDecode(File('${d.path}/testi.json').readAsStringSync()) as Map<String, Object?>,
        };
        dirEntries['${d.path}/dati.json'] = e;
        all.add(e);
      }
    }
  }
  List<LinkTarget> targets(String lang) => [
    for (final e in all)
      if (linkTypes.contains(e['type']))
        LinkTarget('${e['id']}', [
          for (final n in [(e['name'] as Map?)?[lang], ...(((e['aliases'] as Map?)?[lang] as List?) ?? const [])])
            if (n is String && !(commonWords[lang] ?? const {}).contains(n.toLowerCase()))
              ...linkForms(n, condition: e['type'] == 'condition'),
        ]),
  ];
  final byLang = {
    for (final l in ['it', 'en']) l: targets(l),
  };
  String textOf(Map e, String lang) =>
      [(e['text'] as Map?)?[lang], (e['higherLevels'] as Map?)?[lang]].whereType<String>().join('\n');
  final found = <String, Set<String>>{};
  final count = <String, int>{};
  for (final e in all) {
    if (e['type'] == 'spell_action') continue;
    final ids = <String>{};
    for (final l in ['it', 'en']) {
      for (final para in textOf(e, l).split('\n')) {
        // Niente collegamenti nei titoli (parti in grassetto).
        final parts = para.split('**');
        final used = <String>{};
        for (var i = 0; i < parts.length; i += 2) {
          ids.addAll(linkedIds(parts[i], byLang[l]!, selfId: '${e['id']}'));
          for (final p in linkify(parts[i], byLang[l]!, selfId: '${e['id']}', used: used)) {
            if (p.id != null && stats) {
              count['$l:${p.text.toLowerCase()}'] = (count['$l:${p.text.toLowerCase()}'] ?? 0) + 1;
            }
          }
        }
      }
    }
    found['${e['id']}'] = ids;
  }
  if (stats) {
    final top = count.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    for (final t in top.take(int.tryParse(args.lastOrNull ?? '') ?? 80)) {
      stdout.writeln('${t.value}\t${t.key}');
    }
    return;
  }
  var changed = 0;
  var added = 0;
  Map<String, Object?> withLinks(Map<String, Object?> e) {
    final old = ((e['links'] as List?) ?? const []).map((x) => '$x').toList();
    final extra = (found['${e['id']}'] ?? const {})
        .where((id) => !old.contains(id) && !(excludedLinks['${e['id']}'] ?? const {}).contains(id))
        .toList()
      ..sort();
    if (extra.isEmpty) return e;
    changed++;
    added += extra.length;
    return {
      ...e,
      'links': [...old, ...extra],
    };
  }

  for (final MapEntry(key: path, value: j) in files.entries) {
    final entries = [for (final e in (j['entries']! as List).cast<Map<String, Object?>>()) withLinks(e)];
    if (!check) File(path).writeAsStringSync(_enc({...j, 'entries': entries}));
  }
  for (final MapEntry(key: path, value: e) in dirEntries.entries) {
    final before = changed;
    final next = withLinks(e);
    if (check || changed == before) continue;
    final dati = jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
    File(path).writeAsStringSync(_enc({...dati, 'links': next['links']}));
  }
  stdout.writeln('${check ? 'Da cambiare' : 'Cambiate'}: $changed voci, $added collegamenti nuovi.');
}
