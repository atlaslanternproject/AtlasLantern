// REG066 — Privilegi e colonne della classe a un livello (cartella: classi).
// Regola: a ogni livello di classe si ottengono i privilegi indicati nella tabella della classe
//   per quel livello; i valori delle altre colonne (Ire, Dado bardico, Attacco furtivo…) sono
//   quelli della riga del livello.
// Fonte: SRD 5.2.1 p. 23 (inglese), "Gaining a Level", passo 3; tabelle delle classi pp. 28-82.
// Esempio: Barbaro di 3° livello → Sottoclasse del barbaro, Conoscenza primordiale; Ire 3.
//   Le scelte (Suppliche occulte, Metamagia…) si contano con choiceCountAt: es. Warlock 5° → 5 suppliche;
//   Ladro 11° → 2 effetti di Colpo astuto insieme (Colpo astuto migliorato).
// Dati: features, columns e choices della classe (class_data.dart).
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

/// Quante opzioni della scelta [choice] si hanno al livello [level] (0 prima del suo livello):
/// numero fisso, valore della colonna (Suppliche occulte) o quante in tutto da quel livello (Metamagia).
/// Scelte a ogni uso: quanti effetti insieme (Colpo brutale: 1, dal 17° 2); con pool il limite è
/// quello della scelta indicata (Colpi subdoli usa quello di Colpo astuto).
int choiceCountAt(ClassData c, ClassChoice choice, int level) {
  _checkLevel(level);
  if (level < choice.level) return 0;
  final pool = choice.pool == null ? null : c.choices.where((o) => o.feature == choice.pool).firstOrNull;
  if (pool != null) return choiceCountAt(c, pool, level);
  if (choice.countColumn != null) return (classColumnAt(c, choice.countColumn!, level) as num?)?.toInt() ?? 0;
  if (choice.countByLevel.isEmpty) return choice.count;
  var n = 0;
  for (final MapEntry(:key, :value) in choice.countByLevel.entries) {
    if (key <= level && key >= 1) n = value > n ? value : n;
  }
  return n;
}
