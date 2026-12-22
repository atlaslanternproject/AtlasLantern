// REG024 — Livello della sottoclasse (cartella: scheda).
// Regola: tutte le classi 2024 scelgono la sottoclasse al 3° livello di classe.
// Fonte: SRD 5.2.1 p. 28 (inglese).
// Esempio: sottoclasse al livello 2 → avviso "dal livello 3".
// Test: test/rules/scheda/reg024_livello_sottoclasse_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'reg025_controlli_scheda.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg024Info = RuleInfo(code: 'REG024', folder: 'scheda', file: 'reg024_livello_sottoclasse', srdPage: 28);

/// Livello di classe in cui si sceglie la sottoclasse (tutte le classi 2024).
const int subclassLevel = 3;

/// Sottoclasse scritta prima del 3° livello di quella classe.
RuleNotice? checkSubclass(
  String code, {
  required int classLevel,
  required bool hasSubclass,
}) => hasSubclass && classLevel < subclassLevel
    ? RuleNotice(
        code,
        NoticeKind.suggestion,
        sheet: classLevel,
        rules: subclassLevel,
      )
    : null;
