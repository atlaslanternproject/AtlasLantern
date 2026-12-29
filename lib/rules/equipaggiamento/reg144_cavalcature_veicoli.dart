// REG144 — Cavalcature, bardature e navi (cartella: equipaggiamento).
// Regola: un animale che tira un veicolo sposta fino a 5 volte la sua capacità di trasporto,
// veicolo compreso; più animali sommano le capacità. Bardatura: 4 volte il costo e 2 volte il
// peso dell'armatura. Riparare una nave: 1 PF = 1 giorno e 20 mo; in un cantiere navale tempo e
// costo dimezzati. Alloggi privati: un quinto dei passeggeri.
// Fonte: SRD 5.2.1 pp. 100–101 (inglese).
// Esempio: due cavalli da tiro (540 lb ciascuno) → 5.400 lb con il carro.
// Test: test/rules/equipaggiamento/reg144_cavalcature_veicoli_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg144Info = RuleInfo(code: 'REG144', folder: 'equipaggiamento', file: 'reg144_cavalcature_veicoli', srdPage: 100);

/// Moltiplicatore del peso tirato (se il manuale cambia: qui).
const int pullMultiplier = 5;

/// Peso (libbre) che gli animali possono tirare, veicolo compreso.
double pullCapacityLb(Iterable<double> carryingCapacitiesLb) =>
    pullMultiplier * carryingCapacitiesLb.fold<double>(0, (a, c) => a + c);

/// Bardatura dall'armatura: (costo, peso).
(int costCp, double weightLb) bardingFrom(int armorCostCp, double armorWeightLb) => (armorCostCp * 4, armorWeightLb * 2);

/// Riparazione di [hp] punti ferita: (giorni, costo). Nel cantiere metà, per eccesso sui giorni.
(int days, int costCp) shipRepair(int hp, {bool shipyard = false}) {
  final h = hp < 0 ? 0 : hp;
  return shipyard ? ((h + 1) ~/ 2, h * 1000) : (h, h * 2000);
}

/// Passeggeri con alloggi privati: un quinto (per difetto).
int privateCabinPassengers(int hammockPassengers) => hammockPassengers ~/ 5;
