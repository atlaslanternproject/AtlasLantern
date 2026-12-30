// REG141 — Creare oggetti non magici e pozioni di guarigione (cartella: equipaggiamento).
// Regola: materie prime = metà del costo d'acquisto (arrotondato per difetto); giorni (8 ore
// al giorno) = costo in mo diviso 10, arrotondato per eccesso; chi lavora insieme divide il
// tempo per il numero di personaggi (di solito un solo aiutante, il DM può concederne di più).
// Pozione di guarigione: competenza nella borsa da erborista, 25 mo e 1 giorno.
// Fonte: SRD 5.2.1 p. 103 (inglese).
// Esempio: Armatura a piastre (1.500 mo) → 750 mo di materie prime, 150 giorni; con un aiutante 75.
// Arrotondamento delle materie prime: nella moneta del prezzo (25 mo → 12 mo; DA-CONFERMARE 54).
// Test: test/rules/equipaggiamento/reg141_creare_oggetti_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';
import '../monete/mon.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg141Info = RuleInfo(code: 'REG141', folder: 'equipaggiamento', file: 'reg141_creare_oggetti', srdPage: 103);

/// Mo di valore creati in un giorno di lavoro (se il manuale cambia: qui).
const int craftingGpPerDay = 10;

/// Ore di lavoro in un giorno di creazione.
const int craftingHoursPerDay = 8;

/// Pozione di guarigione: costo delle materie prime e giorni.
const int healingPotionCostCp = 2500;
const int healingPotionDays = 1;

/// Moneta in cui è scritto il prezzo (la più grande che lo divide esattamente).
Coin _priceCoin(int cp) => cp % Coin.gp.valueCp == 0 ? Coin.gp : cp % Coin.sp.valueCp == 0 ? Coin.sp : Coin.cp;

/// Materie prime, in monete di rame: metà del prezzo, arrotondata per difetto nella sua moneta.
int craftingMaterialsCp(int priceCp) {
  if (priceCp <= 0) return 0;
  final coin = _priceCoin(priceCp);
  return (priceCp ~/ coin.valueCp ~/ 2) * coin.valueCp;
}

/// Giorni di lavoro: prezzo in mo ÷ 10 per eccesso, diviso per chi lavora (per eccesso).
/// Passaggi: 'craft.base' (giorni da soli), 'craft.workers' (persone al lavoro, detail).
Explained<int> craftingDays(int priceCp, {int workers = 1}) {
  final w = workers < 1 ? 1 : workers;
  final perDayCp = craftingGpPerDay * Coin.gp.valueCp;
  final alone = priceCp <= 0 ? 0 : (priceCp + perDayCp - 1) ~/ perDayCp;
  final days = (alone + w - 1) ~/ w;
  return Explained(days, [
    ExplainStep('craft.base', alone),
    ExplainStep('craft.workers', w, detail: '$w'),
  ]);
}
