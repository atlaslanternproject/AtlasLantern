// SCRIPT DEL COMPENDIO — costruzione di un pacchetto (usato da build_compendium.dart).
// - stato dalle revisioni del proprietario (reviews.json): solo "approvata" rende
//   visibile una voce a tutti; "da_correggere" resta bozza con la nota;
// - versione della voce +1 se il contenuto cambia rispetto al pacchetto precedente;
// - versione del pacchetto +1 se cambia qualcosa (anche solo uno stato);
// - JSON stabile (stesso contenuto = stessi byte = stesso sha256).
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:crypto/crypto.dart';

class BuiltPack {
  BuiltPack(this.pack, this.file, this.changed)
      : json = '${const JsonEncoder.withIndent(' ').convert(pack.toJson())}\n';

  final CompendiumPack pack;
  final String file;
  final int changed;
  final String json;

  int get approved => pack.entries.where((e) => e.isApproved).length;
  String get sha256Hex => sha256.convert(utf8.encode(json)).toString();
}

/// Revisioni: {ID: stato} con stato 'approvata' o 'da_correggere'.
Map<String, String> readReviews(File f) {
  if (!f.existsSync()) return const {};
  final j = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
  final r = (j['reviews'] as Map? ?? const {});
  return {for (final MapEntry(:key, :value) in r.entries) key as String: (value as Map)['status'] as String};
}

/// Copia delle revisioni per l'app (assets/compendium/reviews.json, F3 09/12/2026): la
/// Revisione compendio parte da qui, così le decisioni già riportate non si perdono mai.
String shippedReviewsJson(File f) {
  final r = f.existsSync() ? (jsonDecode(f.readAsStringSync()) as Map)['reviews'] as Map? ?? const {} : const {};
  final ids = r.keys.map((k) => k as String).toList()..sort();
  final body = const JsonEncoder.withIndent(' ').convert({'reviews': {for (final id in ids) id: r[id]}});
  return '$body\n';
}

/// Unisce le revisioni copiate dall'app ([incoming]) in reviews.json ([target]).
/// Restituisce quante voci sono state aggiunte o cambiate.
int mergeReviews(File incoming, File target) {
  final add = (jsonDecode(incoming.readAsStringSync()) as Map)['reviews'] as Map;
  final base = target.existsSync()
      ? jsonDecode(target.readAsStringSync()) as Map<String, Object?>
      : <String, Object?>{'reviews': {}};
  final merged = {...(base['reviews'] as Map), ...add};
  final ids = merged.keys.map((k) => k as String).toList()..sort();
  base['reviews'] = {for (final id in ids) id: merged[id]};
  target.writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(base)}\n');
  return add.length;
}

/// Contenuto di una voce senza stato e versione (per capire se è cambiata).
String _content(CompendiumEntry e) {
  final j = e.toJson()..remove('status')..remove('version');
  return jsonEncode(j);
}

BuiltPack buildPack(Map<String, Object?> source, CompendiumPack? previous, Map<String, String> reviews,
    {required String file}) {
  final prev = {for (final e in previous?.entries ?? const <CompendiumEntry>[]) e.id: e};
  var changed = 0;
  var statusChanged = false;
  final entries = <CompendiumEntry>[];
  for (final raw in source['entries']! as List) {
    final base = CompendiumEntry.fromJson(Map<String, Object?>.from(raw as Map));
    final old = prev[base.id];
    final status = reviews[base.id] == 'approvata' ? EntryStatus.approvata : EntryStatus.bozza;
    var version = 1;
    if (old != null) {
      final same = _content(old) == _content(base);
      version = same ? old.version : old.version + 1;
      if (!same) changed++;
      if (old.status != status) statusChanged = true;
    } else {
      changed++;
    }
    entries.add(base.copyWith(status: status, version: version));
  }
  final removed = prev.keys.toSet().difference(entries.map((e) => e.id).toSet()).isNotEmpty;
  // Nomi in più (solo sorgente privata, campo "extraAliases"): letti come nel pacchetto.
  final extra = CompendiumPack.fromJson({...source, 'version': 0, 'entries': const []}).extraAliases;
  final aliasesChanged = jsonEncode(extra) != jsonEncode(previous?.extraAliases ?? const {});
  final touched = changed > 0 || statusChanged || removed || aliasesChanged;
  final source0 = EntrySource.values.byName(source['source']! as String);
  final pack = CompendiumPack(
    pack: source['pack']! as String,
    source: source0,
    version: previous == null ? 1 : previous.version + (touched ? 1 : 0),
    attribution: source0 == EntrySource.srd52 ? srd52Attribution : null,
    entries: entries,
    extraAliases: extra,
  );
  return BuiltPack(pack, file, previous == null ? entries.length : changed);
}

/// Manifest per gli aggiornamenti: versione e sha256 di ogni pacchetto.
/// [files] (solo privato, 29/12/2026): nome → {sha256, bytes} di icone e mappe.
String manifestJson(List<BuiltPack> packs, {Map<String, Map<String, Object>> files = const {}}) => '${const JsonEncoder.withIndent(' ').convert({
      'packs': {
        for (final p in packs)
          p.pack.pack: {'file': p.file, 'version': p.pack.version, 'sha256': p.sha256Hex, 'entries': p.pack.entries.length},
      },
      if (files.isNotEmpty) 'files': files,
    })}\n';

/// Sorgente a cartelle (F4, 09/12/2026): [dir]/pack.json ({pack, source}) e una
/// sottocartella per voce (es. obj047_forziere/) con dati.json (id, slug, tipo, dati,
/// collegamenti) e testi.json (nomi, alias, testi IT/EN). Ordine = nome della cartella.
Map<String, Object?> readDirSource(Directory dir) {
  Map<String, Object?> read(String p) => jsonDecode(File(p).readAsStringSync()) as Map<String, Object?>;
  final head = read('${dir.path}/pack.json');
  final items = dir.listSync().whereType<Directory>().toList()..sort((a, b) => a.path.compareTo(b.path));
  return {
    ...head,
    'entries': [
      for (final d in items) {...read('${d.path}/dati.json'), ...read('${d.path}/testi.json')},
    ],
  };
}
