// STRUMENTO — riempie il campo `links` delle voci PUBBLICHE leggendo i testi (29/12/2026, Parte 7).
//   dart run tool/fill_links.dart --stats   → nomi trovati più spesso (per scegliere le parole comuni)
//   dart run tool/fill_links.dart --check   → cosa cambierebbe, senza scrivere
//   dart run tool/fill_links.dart           → scrive SOLO `links` nei sorgenti (testi, dati e approvazioni no)
//   dart run tool/fill_links.dart --private <cartella>  → (29/12/2026) legge anche i sorgenti PRIVATI
//     (fuori dal repository) e scrive SOLO i loro `links`; i pubblici non si toccano.
// Stesso confronto della schermata (lib/compendium/domain/text_links.dart). Si collegano incantesimi,
// condizioni, regole, oggetti, armi, armature, strumenti, talenti e creature. I collegamenti già
// presenti restano; i nomi che sono anche parole comuni ([commonWords], in
// lib/compendium/domain/link_words.dart dal 29/12/2026) non si aggiungono mai da soli: si mettono
// a mano nei `links` se servono. Poi: dart run tool/build_compendium.dart.
// 30/12/2026: tra due voci con lo stesso nome (linkHomonyms) un collegamento verso quella sbagliata
// si sostituisce con quella giusta (linkRank in text_links.dart: es. scurovisione → la regola).
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/link_words.dart';
import 'package:atlaslantern_flutter/compendium/domain/text_links.dart';

const _source = 'tool/compendium/source';

String _enc(Object o) => '${const JsonEncoder.withIndent(' ').convert(o)}\n';

void main(List<String> args) {
  final stats = args.contains('--stats');
  final check = args.contains('--check');
  final privateDir = args.contains('--private') ? args[args.indexOf('--private') + 1] : null;
  final privateFiles = <String, Map<String, Object?>>{};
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
  // Sorgenti privati (un file per pacchetto): servono come nomi da collegare e si aggiornano solo loro.
  if (privateDir != null) {
    for (final f in Directory(privateDir).listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final j = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
      if (j['entries'] is! List) continue;
      privateFiles[f.path] = j;
      all.addAll((j['entries']! as List).cast());
    }
  }
  String textOf(Map e, String lang) =>
      [(e['text'] as Map?)?[lang], (e['higherLevels'] as Map?)?[lang]].whereType<String>().join('\n');
  List<String> namesOf(Map e, String lang) => [
        for (final n in [(e['name'] as Map?)?[lang], ...(((e['aliases'] as Map?)?[lang] as List?) ?? const [])])
          if (n is String) n,
      ];
  // Stesso calcolo della pagina "Cosa manca" e del test (link_words.dart).
  final found = expectedLinks<Map<String, Object?>>(all,
      id: (e) => '${e['id']}', type: (e) => '${e['type']}', names: namesOf, text: textOf);
  final homonyms = linkHomonyms<Map<String, Object?>>(all, id: (e) => '${e['id']}', type: (e) => '${e['type']}', names: namesOf);
  final count = <String, int>{};
  if (stats) {
    final targets = {
      for (final l in ['it', 'en'])
        l: [
          for (final e in all)
            if (linkTypes.contains(e['type']))
              LinkTarget('${e['id']}', [
                for (final n in namesOf(e, l))
                  if (!(commonWords[l] ?? const {}).contains(n.toLowerCase()))
                    ...linkForms(n, condition: e['type'] == 'condition'),
              ]),
        ],
    };
    for (final e in all) {
      for (final l in ['it', 'en']) {
        for (final para in textOf(e, l).split('\n')) {
          final used = <String>{};
          for (final (i, part) in para.split('**').indexed) {
            if (i.isOdd) continue;
            for (final p in linkify(part, targets[l]!, selfId: '${e['id']}', used: used)) {
              if (p.id != null) count['$l:${p.text.toLowerCase()}'] = (count['$l:${p.text.toLowerCase()}'] ?? 0) + 1;
            }
          }
        }
      }
    }
    final top = count.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    for (final t in top.take(int.tryParse(args.lastOrNull ?? '') ?? 80)) {
      stdout.writeln('${t.value}\t${t.key}');
    }
    return;
  }
  var changed = 0;
  var added = 0;
  var swapped = 0;
  Map<String, Object?> withLinks(Map<String, Object?> e) {
    final want = found['${e['id']}'] ?? const <String>{};
    final all0 = ((e['links'] as List?) ?? const []).map((x) => '$x').toList();
    // Omonimo sbagliato: c'è la voce giusta tra quelle che il testo nomina.
    final wrong = {for (final y in all0) if (!want.contains(y) && (homonyms[y]?.any(want.contains) ?? false)) y};
    final old = [for (final y in all0) if (!wrong.contains(y)) y];
    final extra = want
        .where((id) => !old.contains(id) && !(excludedLinks['${e['id']}'] ?? const {}).contains(id))
        .toList()
      ..sort();
    if (extra.isEmpty && wrong.isEmpty) return e;
    if (wrong.isNotEmpty) stdout.writeln('${e['id']}: ${wrong.join(', ')} → omonimo giusto');
    changed++;
    added += extra.length;
    swapped += wrong.length;
    return {
      ...e,
      'links': [...old, ...extra],
    };
  }

  if (privateDir != null) {
    for (final MapEntry(key: path, value: j) in privateFiles.entries) {
      final entries = [for (final e in (j['entries']! as List).cast<Map<String, Object?>>()) withLinks(e)];
      if (!check) File(path).writeAsStringSync(_enc({...j, 'entries': entries}));
    }
    stdout.writeln('Privati: ${check ? 'da cambiare' : 'cambiate'} $changed voci, $added collegamenti nuovi.');
    return;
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
  stdout.writeln('${check ? 'Da cambiare' : 'Cambiate'}: $changed voci, $added collegamenti nuovi, $swapped omonimi sostituiti.');
}
