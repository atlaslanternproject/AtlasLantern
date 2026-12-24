// REG066 — Privilegi e colonne della classe a un livello (cartella: classi).
// Regola: a ogni livello di classe si ottengono i privilegi indicati nella tabella della classe
//   per quel livello; i valori delle altre colonne (Ire, Dado bardico, Attacco furtivo…) sono
//   quelli della riga del livello.
// Fonte: SRD 5.2.1 p. 23 (inglese), "Gaining a Level", passo 3; tabelle delle classi pp. 28-82.
// Esempio: Barbaro di 3° livello → Sottoclasse del barbaro, Conoscenza primordiale; Ire 3.
// Dati: features e columns della classe (class_data.dart).
// Test: test/rules/classi/reg066_privilegi_livello_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'class_data.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg066Info = RuleInfo(code: 'REG066', folder: 'classi', file: 'reg066_privilegi_livello', srdPage: 23);

void _checkLevel(int level) {
  if (level < 1 || level > 20) throw RangeError.range(level, 1, 20, 'level');
}

/// Privilegi ottenuti esattamente al livello [level].
List<ClassFeature> classFeaturesAt(ClassData c, int level) {
  _checkLevel(level);
  return [for (final f in c.features) if (f.level == level) f];
}

/// Tutti i privilegi fino al livello [level] compreso.
List<ClassFeature> classFeaturesUpTo(ClassData c, int level) {
  _checkLevel(level);
  return [for (final f in c.features) if (f.level <= level) f];
}

/// Valore della colonna [code] al livello [level] (null = "—" o colonna assente).
Object? classColumnAt(ClassData c, String code, int level) {
  _checkLevel(level);
  return c.column(code)?.values[level - 1];
}
