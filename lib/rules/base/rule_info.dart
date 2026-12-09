// MOTORE — scheda di una regola (F2, 09/12/2026): codice REG, cartella, file e pagina
// dell'SRD 5.2.1. Serve alla revisione (codice, nome e spiegazione nel compendio, voce
// REGNNN di tool/compendium/source/rules.json) e al test che controlla che ogni regola
// abbia il suo file di test con lo stesso nome. Non è una regola. Solo Dart puro.

class RuleInfo {
  const RuleInfo({required this.code, required this.folder, required this.file, required this.srdPage});

  /// Codice stabile, es. 'REG002' (= ID della voce nel compendio).
  final String code;

  /// Cartella in lib/rules (minuscolo, senza accenti), es. 'caratteristiche'.
  final String folder;

  /// Nome del file senza .dart, es. 'reg002_modificatore'.
  final String file;

  /// Pagina dell'SRD 5.2.1 inglese da cui viene la regola.
  final int srdPage;

  String get sourcePath => 'lib/rules/$folder/$file.dart';
  String get testPath => 'test/rules/$folder/${file}_test.dart';
}
