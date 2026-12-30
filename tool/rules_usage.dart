// STRUMENTO — quali REGOLE (lib/rules/*/regNNN_*.dart) nessuna schermata usa ancora (29/12/2026,
// Parte 9). Tutti i file importano rules.dart, quindi gli import non bastano: per ogni regola
// legge i nomi pubblici che dichiara (funzioni, classi, enum, costanti; non la scheda xxxInfo) e
// li cerca nel resto di lib/ fuori da lib/rules/. Una regola è "usata" se almeno un nome compare.
//   dart run tool/rules_usage.dart          → scrive assets/compendium/checks/rules_usage.json
//   dart run tool/rules_usage.dart --check  → dice solo se il file è da rifare
// Il file lo mostra la pagina "Cosa manca" (Modalità sviluppatore); il test
// test/compendium/completeness_test.dart controlla che sia aggiornato.
// Se un nome viene trovato per sbaglio (parola troppo comune): è un limite noto, vedi [_minLength].
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/rules_usage.dart';

/// Nomi più corti di così non si cercano (troppo facile trovarli per caso).
const int _minLength = 4;

final _decl = [
  RegExp(r'^(?:abstract\s+|sealed\s+|final\s+)?(?:class|enum|mixin|extension|typedef)\s+([A-Za-z]\w*)'),
  RegExp(r'^(?:const|final)\s+(?:[\w<>?,() ]+\s+)?([A-Za-z]\w*)\s*='),
  // Funzioni: tipo (senza parentesi) + nome + '(' o '<'; il tipo si legge il più corto possibile.
  RegExp(r'^(?!import|export|part|library|return|const|final)[\w<>?,]+?(?:<[\w<>?, ]*>)?\??\s+([A-Za-z]\w*)\s*[(<]'),
  RegExp(r'^(?!import|export)[\w<>?,() ]+\s+get\s+([A-Za-z]\w*)'),
];

/// Nomi pubblici dichiarati in [source] (righe senza rientro).
Set<String> publicNames(String source) => {
  for (final line in const LineSplitter().convert(source))
    if (line.isNotEmpty && line[0] != ' ' && line[0] != '\t') // solo righe senza rientro
      for (final re in _decl)
        if (re.firstMatch(line)?.group(1) case final n? when !n.endsWith('Info') && n.length >= _minLength) n,
};

/// Codice REG → {file, used, names}. [rulesDir] = lib/rules, [libDir] = lib.
Map<String, Object> rulesUsage(Directory rulesDir, Directory libDir) {
  // Barre uguali su Windows e altrove (su Windows i percorsi misti non si confrontano).
  String norm(FileSystemEntity f) => f.absolute.path.replaceAll('\\', '/');
  final rulesPath = '${norm(rulesDir)}/';
  final others = [
    for (final f in libDir.listSync(recursive: true).whereType<File>())
      // Fuori: le regole stesse e le traduzioni; dai file si tolgono le righe di commento.
      if (f.path.endsWith('.dart') && !norm(f).startsWith(rulesPath) && !norm(f).contains('/lib/l10n/'))
        for (final line in f.readAsLinesSync())
          if (!line.trimLeft().startsWith('//')) line,
  ].join('\n');
  final out = <String, Object>{};
  final files = rulesDir.listSync(recursive: true).whereType<File>().toList()..sort((a, b) => a.path.compareTo(b.path));
  for (final f in files) {
    final name = f.uri.pathSegments.last;
    final m = RegExp(r'^reg(\d{3})_.*\.dart$').firstMatch(name);
    if (m == null) continue;
    final names = publicNames(f.readAsStringSync()).toList()..sort();
    final used = names.where((n) => RegExp('\\b$n\\b').hasMatch(others)).toList();
    out['REG${m.group(1)}'] = {
      'file': '${f.parent.uri.pathSegments.where((s) => s.isNotEmpty).last}/${name.replaceAll('.dart', '')}',
      'used': used.isNotEmpty,
      'usedNames': used,
    };
  }
  return {'note': 'Generato da tool/rules_usage.dart: non modificare a mano.', 'rules': out};
}

String rulesUsageJson() =>
    '${const JsonEncoder.withIndent(' ').convert(rulesUsage(Directory('lib/rules'), Directory('lib')))}\n';

void main(List<String> args) {
  final text = rulesUsageJson();
  final file = File(rulesUsageAsset);
  if (args.contains('--check')) {
    stdout.writeln(file.existsSync() && file.readAsStringSync() == text ? 'Aggiornato.' : 'Da rifare.');
    return;
  }
  file.writeAsStringSync(text);
  final rules = (jsonDecode(text) as Map)['rules'] as Map;
  final unused = [
    for (final MapEntry(:key, :value) in rules.entries)
      if ((value as Map)['used'] != true) key,
  ];
  stdout.writeln('Regole: ${rules.length}, non usate da nessuna schermata: ${unused.length}.');
}
