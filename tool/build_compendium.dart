// SCRIPT DEL COMPENDIO (08/12/2026): dalle sorgenti ai pacchetti JSON.
// I pacchetti NON si scrivono mai a mano: si cambiano le sorgenti e si rilancia.
//
//   dart run tool/build_compendium.dart                 → pacchetti pubblici (SRD)
//   dart run tool/build_compendium.dart --check         → solo controllo (niente scritture)
//   dart run tool/build_compendium.dart --reviews-in <file>
//        → unisce le revisioni copiate dalla Revisione compendio, poi rigenera
//   dart run tool/build_compendium.dart --private <cartella sorgenti> --out <cartella>
//        → pacchetto PRIVATO, solo FUORI dal repository (lo script rifiuta il contrario)
//   … --private <sorgenti> --out <cartella> --reviews-file <file>
//        → approvazioni lette da un file FUORI dal repository (es. approvazioni.json del
//          privato, 29/12/2026): solo lettura, niente viene scritto in tool/compendium/reviews.json
//   … --files <cartella>  → icone e mappe private copiate nel pacchetto e elencate nel manifest
//
// Cosa fa:
// 1. legge tool/compendium/source/*.json (solo SRD 5.2), le cartelle con pack.json (una
//    sottocartella per voce con dati.json + testi.json, es. source/objects/) e
//    tool/compendium/reviews.json;
// 2. stato: "approvata" solo se il proprietario l'ha approvata nella Revisione compendio;
// 3. versione: +1 per ogni voce cambiata rispetto al pacchetto precedente;
// 4. controlli (lib/compendium/domain/pack_validator.dart): se uno fallisce si ferma e
//    dice quale voce e perché;
// 5. scrive assets/compendium/<pacchetto>.json + manifest.json (versione + sha256);
// 4b. avvisi "metà dei danni" (30/12/2026, half_save_check.dart): dati di tiro con onSave
//    diverso da quello che dice il testo italiano; eccezioni con il motivo in
//    tool/compendium/half_save_exceptions.json (privato: lo stesso nome accanto alle sorgenti).
// 6. copia le revisioni in assets/compendium/reviews.json (la Revisione parte da lì).
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/half_save_check.dart';
import 'package:atlaslantern_flutter/compendium/domain/pack_validator.dart';
import 'compendium/pack_builder.dart';

const _sourceDir = 'tool/compendium/source';
const _reviews = 'tool/compendium/reviews.json';
const _outDir = 'assets/compendium';

Future<void> main(List<String> args) async {
  final check = args.contains('--check');
  final privIdx = args.indexOf('--private');
  final isPrivate = privIdx >= 0;
  final src = isPrivate ? args[privIdx + 1] : _sourceDir;
  final out = isPrivate ? args[args.indexOf('--out') + 1] : _outDir;
  if (isPrivate && _insideRepo(out)) {
    stderr.writeln('STOP: il pacchetto privato non può stare nel repository ($out).');
    exit(2);
  }
  final inIdx = args.indexOf('--reviews-in');
  if (inIdx >= 0) {
    final n = mergeReviews(File(args[inIdx + 1]), File(_reviews));
    stdout.writeln('Revisioni unite: $n.');
  }
  // Approvazioni del privato (29/12/2026): da un file esterno, letto e mai copiato nel repository.
  final revIdx = args.indexOf('--reviews-file');
  if (revIdx >= 0 && (!isPrivate || _insideRepo(File(args[revIdx + 1]).parent.path))) {
    stderr.writeln('STOP: --reviews-file solo con --private e con un file fuori dal repository.');
    exit(2);
  }
  final reviews = readReviews(File(revIdx >= 0 ? args[revIdx + 1] : _reviews));
  final sources = Directory(src).listSync().where((f) =>
      (f is File && f.path.endsWith('.json')) || (f is Directory && File('${f.path}/pack.json').existsSync())).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final packs = <BuiltPack>[];
  for (final f in sources) {
    final source = f is Directory ? readDirSource(f) : jsonDecode((f as File).readAsStringSync()) as Map<String, Object?>;
    final name = source['pack']! as String;
    final file = isPrivate ? '${name}_privato.json' : '${name}_srd.json';
    final prevFile = File('$out/$file');
    final previous = prevFile.existsSync()
        ? CompendiumPack.fromJson(jsonDecode(prevFile.readAsStringSync()) as Map<String, Object?>)
        : null;
    packs.add(buildPack(source, previous, reviews, file: file));
  }
  // Il privato può citare voci SRD (29/12/2026): si aggiungono gli ID dei pacchetti pubblici.
  final known = {
    for (final p in packs) ...p.pack.entries.map((e) => e.id),
    if (isPrivate) ...publicIds(Directory(_outDir)),
  };
  final problems = [
    for (final p in packs) ...validatePack(p.pack, public: !isPrivate, knownIds: known),
  ];
  if (problems.isNotEmpty) {
    stderr.writeln('${problems.length} problemi: correggere le sorgenti e rilanciare.');
    problems.forEach(stderr.writeln);
    exit(1);
  }
  _halfSaveWarnings(packs, isPrivate ? '$src/../half_save_exceptions.json' : 'tool/compendium/half_save_exceptions.json', isPrivate);
  for (final p in packs) {
    final target = File('$out/${p.file}');
    final same = target.existsSync() && target.readAsStringSync() == p.json;
    stdout.writeln('${p.pack.pack}: versione ${p.pack.version}, ${p.pack.entries.length} voci, '
        '${p.approved} approvate, ${p.changed} cambiate${same ? '' : ' → DA SCRIVERE'}');
    if (check && !same) {
      stderr.writeln('Pacchetto ${p.file} non aggiornato: lanciare lo script senza --check.');
      exit(1);
    }
    if (!check && !same) target.writeAsStringSync(p.json);
  }
  // File privati (29/12/2026): --files <cartella> (fuori dal repository), un livello, nomi in codice.
  final filesIdx = args.indexOf('--files');
  final files = <String, Map<String, Object>>{};
  if (filesIdx >= 0) {
    if (!isPrivate || _insideRepo(args[filesIdx + 1])) {
      stderr.writeln('STOP: --files solo con --private e con una cartella fuori dal repository.');
      exit(2);
    }
    final list = Directory(args[filesIdx + 1]).listSync().whereType<File>().toList()..sort((a, b) => a.path.compareTo(b.path));
    for (final f in list) {
      final name = f.uri.pathSegments.last;
      final bytes = f.readAsBytesSync();
      files[name] = {'sha256': sha256.convert(bytes).toString(), 'bytes': bytes.length};
      final target = File('$out/$name');
      if (!check && (!target.existsSync() || sha256.convert(target.readAsBytesSync()) != sha256.convert(bytes))) {
        target.writeAsBytesSync(bytes);
      }
    }
    stdout.writeln('File privati: ${files.length}.');
  }
  final manifest = manifestJson(packs, files: files);
  final mFile = File('$out/manifest.json');
  if (!check && (!mFile.existsSync() || mFile.readAsStringSync() != manifest)) mFile.writeAsStringSync(manifest);
  if (!isPrivate) {
    // Revisioni già riportate, lette dall'app (F3): stesso contenuto di reviews.json.
    final shipped = shippedReviewsJson(File(_reviews));
    final rFile = File('$out/reviews.json');
    final same = rFile.existsSync() && rFile.readAsStringSync() == shipped;
    if (check && !same) {
      stderr.writeln('assets/compendium/reviews.json non aggiornato: lanciare lo script senza --check.');
      exit(1);
    }
    if (!check && !same) rFile.writeAsStringSync(shipped);
  }
  stdout.writeln(check ? 'Controllo superato.' : 'Pacchetti pronti in $out.');
}

bool _insideRepo(String path) {
  final repo = Directory.current.absolute.path.replaceAll('\\', '/').toLowerCase();
  // normalizePath risolve "../": prima "../risorse" sembrava dentro il repository.
  final target = Directory(path)
      .absolute
      .uri
      .normalizePath()
      .toFilePath()
      .replaceAll('\\', '/')
      .toLowerCase();
  return target.startsWith('$repo/') || '$target/'.startsWith('$repo/');
}

/// ID delle voci dei pacchetti pubblici già costruiti in [dir] (assets/compendium/*_srd.json):
/// il pacchetto privato può citarli (un background privato verso talenti e abilità SRD).
Set<String> publicIds(Directory dir) => {
      for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('_srd.json')))
        ...CompendiumPack.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, Object?>).entries.map((e) => e.id),
    };

/// Avvisi "metà dei danni" (non fermano lo script): incantesimi dai pacchetti costruiti e,
/// per il privato, anche da quelli pubblici.
void _halfSaveWarnings(List<BuiltPack> packs, String exceptionsPath, bool isPrivate) {
  final all = <CompendiumEntry>[
    for (final p in packs) ...p.pack.entries,
    if (isPrivate)
      for (final f in Directory(_outDir).listSync().whereType<File>().where((f) => f.path.endsWith('_srd.json')))
        ...CompendiumPack.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, Object?>).entries,
  ];
  final ex = File(exceptionsPath);
  final exceptions = ex.existsSync() ? (jsonDecode(ex.readAsStringSync()) as Map).cast<String, String>() : const <String, String>{};
  final warnings = halfSaveWarnings([for (final p in packs) ...p.pack.entries], {for (final e in all) e.id: e}, exceptions);
  for (final w in warnings) {
    stderr.writeln('AVVISO $w');
  }
}
