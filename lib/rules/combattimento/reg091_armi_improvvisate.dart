// REG091 — Armi improvvisate (cartella: combattimento).
// Regola: un oggetto usato come arma (o un'arma usata in modo improprio: un'arma a distanza in mischia, un'arma da mischia senza Lancio lanciata) non aggiunge il bonus di competenza al tiro per colpire, fa 1d4 danni di un tipo scelto dal DM e, se lanciata, ha gittata 6/18 m. Se somiglia a un'arma vera, il DM può trattarla come quell'arma.
// Fonte: SRD 5.2.1 p. 183 (inglese).
// Esempio: gamba di tavolo → 1d4, oppure come una Clava se il DM lo decide.
// Test: test/rules/combattimento/reg091_armi_improvvisate_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg091Info =
    RuleInfo(code: 'REG091', folder: 'combattimento', file: 'reg091_armi_improvvisate', srdPage: 183);

/// Dado dei danni di un'arma improvvisata.
const String improvisedDamageDice = '1d4';

/// Gittata in piedi se lanciata (normale, lunga).
const (int, int) improvisedThrowRangeFt = (20, 60);

/// Bonus di competenza da aggiungere al tiro per colpire: nessuno con un'arma improvvisata.
int improvisedProficiency(int proficiency) => 0;
