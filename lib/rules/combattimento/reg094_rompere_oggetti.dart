// REG094 — Rompere gli oggetti e soglia di danno (cartella: combattimento).
// Regola: CA suggerita per materiale: stoffa, carta, corda 11; cristallo, vetro, ghiaccio 13; legno 15; pietra 17; ferro, acciaio 19; mithral 21; adamantio 23. PF suggeriti (fragile/resistente): Minuscolo 2 (1d4)/5 (2d4), Piccolo 3 (1d6)/10 (3d6), Medio 4 (1d8)/18 (4d8), Grande 5 (1d10)/27 (5d10); oggetti più grandi si dividono in sezioni. Gli oggetti sono immuni ai danni da veleno e psichici, non hanno caratteristiche e falliscono i tiri salvezza. Soglia di danno: un colpo che non la raggiunge non fa nulla, uno che la raggiunge fa tutti i danni. Un oggetto fragile si rompe con un'azione. Valori suggeriti: decide il DM.
// Fonte: SRD 5.2.1 p. 177 (inglese).
// Esempio: porta di legno → CA 15; soglia 10: 9 danni → 0, 11 danni → 11.
// Test: test/rules/combattimento/reg094_rompere_oggetti_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../carico/reg031_carico.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg094Info = RuleInfo(code: 'REG094', folder: 'combattimento', file: 'reg094_rompere_oggetti', srdPage: 177);

/// Materiali della tabella "Classe Armatura degli oggetti".
enum ObjectMaterial { cloth, crystal, wood, stone, iron, mithral, adamantine }

/// CA suggerita per il materiale.
int objectAc(ObjectMaterial m) => const [11, 13, 15, 17, 19, 21, 23][m.index];

/// PF suggeriti (media, dado) per taglia, fragile o resistente; null oltre Grande (si divide in sezioni).
(int, String)? objectHitPoints(CreatureSize size, {required bool resilient}) => switch (size) {
      CreatureSize.tiny => resilient ? (5, '2d4') : (2, '1d4'),
      CreatureSize.small => resilient ? (10, '3d6') : (3, '1d6'),
      CreatureSize.medium => resilient ? (18, '4d8') : (4, '1d8'),
      CreatureSize.large => resilient ? (27, '5d10') : (5, '1d10'),
      _ => null,
    };

/// Danni subiti con una soglia di danno: tutti se la raggiungono, altrimenti nessuno.
int damageAfterThreshold(int damage, int threshold) => damage >= threshold ? damage : 0;
