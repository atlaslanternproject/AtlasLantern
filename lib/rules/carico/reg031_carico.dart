// REG031 — Carico (capacità di trasporto) (cartella: carico).
// Regola: creature Piccole e Medie: Forza × 15 libbre (= Forza × 7,5 kg). Minuscola ×0,5, Grande
//   ×2, Enorme ×4, Mastodontica ×8. Trascinare, sollevare o spingere: il doppio. Oltre il carico
//   solo un avviso: puoi solo trascinare, sollevare o spingere fino al doppio, con Velocità al
//   massimo 1,5 m.
// Fonte: SRD 5.2.1 p. 179 (inglese).
// Esempio: Forza 10, Media → 150 libbre (75 kg); 160 libbre → avviso.
// Test: test/rules/carico/reg031_carico_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../scheda/reg025_controlli_scheda.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg031Info = RuleInfo(code: 'REG031', folder: 'carico', file: 'reg031_carico', srdPage: 179);

/// Taglie delle creature.
enum CreatureSize { tiny, small, medium, large, huge, gargantuan }

/// Moltiplicatore della taglia (Piccola e Media = 1).
double carryMultiplier(CreatureSize size) => switch (size) {
      CreatureSize.tiny => 0.5,
      CreatureSize.small || CreatureSize.medium => 1,
      CreatureSize.large => 2,
      CreatureSize.huge => 4,
      CreatureSize.gargantuan => 8,
    };

/// Capacità di trasporto in libbre (Forza × 15 per Piccole e Medie).
double carryCapacityLb(int strength, {CreatureSize size = CreatureSize.medium}) =>
    strength * 15 * carryMultiplier(size);

/// Massimo da trascinare, sollevare o spingere (il doppio della capacità).
double dragLiftPushLb(int strength, {CreatureSize size = CreatureSize.medium}) =>
    2 * carryCapacityLb(strength, size: size);

/// Avviso (mai una penalità automatica) se il carico supera la capacità.
RuleNotice? checkLoad(double loadLb, {required int strength, CreatureSize size = CreatureSize.medium}) {
  final cap = carryCapacityLb(strength, size: size);
  return loadLb > cap ? RuleNotice('overloaded', NoticeKind.choice, sheet: loadLb, rules: cap) : null;
}
