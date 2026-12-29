// REG096 — Morte istantanea e creatura stabile (cartella: combattimento).
// Regola: un mostro muore a 0 PF (il DM può trattarlo come un personaggio). Si muore anche se i PF massimi arrivano a 0, o per danno massiccio: se il danno porta a 0 PF e quello che resta è pari o superiore ai PF massimi. A 0 PF un colpo pari o superiore ai PF massimi uccide. Stabilizzare: azione Aiuto con Saggezza (Medicina) CD 10. Stabile: niente tiri contro la morte, resta Privo di sensi, riprende 1 PF dopo 1d4 ore; se subisce danni torna a tirare. Tiri contro la morte: REG020.
// Fonte: SRD 5.2.1 p. 17 (inglese).
// Esempio: PF massimi 12, attuali 6, subisce 18 → restano 12: morte.
// Test: test/rules/combattimento/reg096_morte_stabile_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg096Info = RuleInfo(code: 'REG096', folder: 'combattimento', file: 'reg096_morte_stabile', srdPage: 17);

/// CD della prova di Saggezza (Medicina) per stabilizzare.
const int stabilizeDc = 10;

/// Dado delle ore dopo cui una creatura stabile non curata torna a 1 PF.
const String stableRecoveryDice = '1d4';

/// Morte istantanea per danno massiccio. [hp] = PF prima del colpo (0 se già a terra).
bool diesFromMassiveDamage({required int hp, required int maxHp, required int damage}) =>
    damage - hp >= maxHp && damage >= hp;
