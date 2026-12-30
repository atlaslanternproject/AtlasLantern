// REG143 — Spese: stile di vita, gregari e incantesimi a pagamento (cartella: equipaggiamento).
// Regola: lo stile di vita si paga a giorni (miserabile gratis … aristocratico 10 mo); gregari
// abili 2 mo al giorno, inesperti 2 ma, messaggero 2 mr per miglio (1,5 km); incantesimi a
// pagamento secondo il livello, più le componenti costose.
// Fonte: SRD 5.2.1 pp. 101–102 (inglese).
// Esempio: stile modesto per 7 giorni → 7 mo; Ristorare inferiore (2°) → 200 mo.
// Test: test/rules/equipaggiamento/reg143_spese_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg143Info = RuleInfo(code: 'REG143', folder: 'equipaggiamento', file: 'reg143_spese', srdPage: 101);

/// Stili di vita (codici stabili), dal più povero.
enum Lifestyle {
  wretched(0), squalid(10), poor(20), modest(100), comfortable(200), wealthy(400), aristocratic(1000);

  const Lifestyle(this.cpPerDay);

  /// Costo al giorno in monete di rame.
  final int cpPerDay;
}

/// Costo di uno stile di vita per [days] giorni.
int lifestyleCostCp(Lifestyle l, int days) => l.cpPerDay * (days < 0 ? 0 : days);

/// Paga minima al giorno dei gregari (monete di rame).
const int skilledHirelingCpPerDay = 200;
const int untrainedHirelingCpPerDay = 20;
const int messengerCpPerMile = 2;

int hirelingCostCp({required bool skilled, required int days, int count = 1}) =>
    (skilled ? skilledHirelingCpPerDay : untrainedHirelingCpPerDay) * (days < 0 ? 0 : days) * (count < 0 ? 0 : count);

/// Messaggero: 2 mr per miglio, per eccesso sulle miglia intere.
int messengerCostCp(double miles) => miles <= 0 ? 0 : messengerCpPerMile * miles.ceil();

/// Dove si trova chi lancia l'incantesimo.
enum Settlement { village, town, city }

/// Costo e insediamento minimo per livello (0 = trucchetto … 9), senza componenti.
const List<(int costCp, Settlement where)> spellcastingServices = [
  (3000, Settlement.village), (5000, Settlement.village), (20000, Settlement.village),
  (30000, Settlement.town), (200000, Settlement.town), (200000, Settlement.town),
  (2000000, Settlement.city), (2000000, Settlement.city), (2000000, Settlement.city),
  (10000000, Settlement.city),
];

/// Prezzo di un incantesimo a pagamento più le componenti costose; null fuori da 0–9.
int? spellcastingServiceCp(int spellLevel, {int componentsCp = 0}) =>
    spellLevel < 0 || spellLevel > 9 ? null : spellcastingServices[spellLevel].$1 + componentsCp;

/// Si trova in [where]? (un villaggio non ha incantesimi dal 3° in su).
bool spellcastingAvailable(int spellLevel, Settlement where) =>
    spellLevel >= 0 && spellLevel <= 9 && where.index >= spellcastingServices[spellLevel].$2.index;
