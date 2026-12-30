// REG105 — Passo di viaggio e ordine di marcia (cartella: movimento).
// Regola: Veloce 400 piedi al minuto, 4 miglia all'ora, 30 al giorno (svantaggio a Percezione, Sopravvivenza e Furtività); Normale 300 / 3 / 24 (svantaggio a Furtività); Lento 200 / 2 / 18 (vantaggio a Percezione e Sopravvivenza). A cavallo il doppio per 1 ora, poi le cavalcature riposano. Il terreno fissa il passo massimo; una buona strada lo alza di un gradino; se qualcuno ha la Velocità dimezzata o meno si va Lenti. Oltre 8 ore al giorno: alla fine di ogni ora in più, tiro salvezza su Costituzione CD 10 + 1 per ogni ora oltre le 8, o 1 livello di Indebolimento. Movimento speciale: miglia all'ora = Velocità ÷ 10. L'ordine di marcia lo decide il gruppo.
// Fonte: SRD 5.2.1 p. 12 (inglese).
// Esempio: 9ª ora di viaggio → CD 11.
// Test: test/rules/movimento/reg105_passo_viaggio_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg105Info = RuleInfo(code: 'REG105', folder: 'movimento', file: 'reg105_passo_viaggio', srdPage: 12);

/// Passi di viaggio, dal più lento al più veloce.
enum TravelPace { slow, normal, fast }

/// Distanza per passo: piedi al minuto, miglia all'ora, miglia al giorno.
({int feetPerMinute, int milesPerHour, int milesPerDay}) travelDistance(TravelPace p) => switch (p) {
      TravelPace.fast => (feetPerMinute: 400, milesPerHour: 4, milesPerDay: 30),
      TravelPace.normal => (feetPerMinute: 300, milesPerHour: 3, milesPerDay: 24),
      TravelPace.slow => (feetPerMinute: 200, milesPerHour: 2, milesPerDay: 18),
    };

/// CD del tiro salvezza su Costituzione alla fine dell'ora [hour] di viaggio (null fino all'8ª).
int? extendedTravelDc(int hour) => hour <= 8 ? null : 10 + (hour - 8);

/// Movimento speciale (es. volare a lungo): miglia all'ora = Velocità ÷ 10 (per difetto).
int specialMilesPerHour(int speedFt) => speedFt ~/ 10;

/// Passo massimo con una buona strada: un gradino in più.
TravelPace withGoodRoad(TravelPace max) => TravelPace.values[(max.index + 1).clamp(0, TravelPace.values.length - 1)];
