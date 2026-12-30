// CLASSI — i privilegi (REG066) che cambiano un NUMERO fisso della scheda (30/12/2026), dal testo SRD 5.2.1:
// - Movimento veloce (Barbaro 5, EN p. 29) e Girovago (Ranger 6): +10 piedi senza armatura pesante;
// - Movimento senza armatura (Monaco 2): la colonna della tabella, senza armatura né scudo;
// - Resilienza draconica (Stregone draconico 3): +3 punti ferita e +1 a ogni livello dopo, cioè il
//   livello da stregone; CA 10 + Destrezza + Carisma senza armatura (lo scudo si può usare);
// - Factotum (Bardo 2): metà competenza, per difetto, nelle abilità senza competenza;
// - Aura di protezione (Paladino 6): Carisma, minimo +1, a tutti i tiri salvezza;
// - Esperto di sopravvivenza disciplinato (Monaco 14): tutti i tiri salvezza; Mente sfuggente (Ladro 15):
//   Saggezza e Carisma;
// - Campione primordiale (Barbaro 20) e Corpo e mente (Monaco 20): +4 a due punteggi, massimo 25.
//   Questi si salvano nel personaggio quando sale al 20º (level_up_result.dart).
// La chiave è il codice del privilegio nei dati. Test: test/rules/classi/class_number_bonuses_test.dart.
// Solo Dart puro.
import '../caratteristiche/ast.dart';

/// Con quale armatura il bonus alla velocità non vale.
enum SpeedLimit { heavyArmor, anyArmorOrShield }

class FeatureBonus {
  const FeatureBonus({this.hpPerClassLevel = 0, this.unarmoredAbility, this.speed = 0, this.speedColumn, this.speedLimit, this.saves = const {}, this.saveAura, this.halfSkills = false, this.abilities = const {}, this.abilityMax = 20});

  final int hpPerClassLevel;

  /// Difesa senza armatura: 10 + Destrezza + questa.
  final Ast? unarmoredAbility;

  /// Piedi in più; [speedColumn] = colonna della tabella della classe al suo posto.
  final int speed;
  final String? speedColumn;
  final SpeedLimit? speedLimit;

  /// Tiri salvezza con competenza.
  final Set<Ast> saves;

  /// Caratteristica che si somma a tutti i tiri salvezza (minimo +1).
  final Ast? saveAura;
  final bool halfSkills;
  final Map<Ast, int> abilities;
  final int abilityMax;
}

const Map<String, FeatureBonus> featureBonuses = {
  'fastMovement': FeatureBonus(speed: 10, speedLimit: SpeedLimit.heavyArmor),
  'roving': FeatureBonus(speed: 10, speedLimit: SpeedLimit.heavyArmor),
  'unarmoredMovement': FeatureBonus(speedColumn: 'unarmoredMovement', speedLimit: SpeedLimit.anyArmorOrShield),
  'draconicResilience': FeatureBonus(hpPerClassLevel: 1, unarmoredAbility: Ast.cha),
  'jackOfAllTrades': FeatureBonus(halfSkills: true),
  'auraOfProtection': FeatureBonus(saveAura: Ast.cha),
  'disciplinedSurvivor': FeatureBonus(saves: {Ast.str, Ast.dex, Ast.con, Ast.int_, Ast.wis, Ast.cha}),
  'slipperyMind': FeatureBonus(saves: {Ast.wis, Ast.cha}),
  'primalChampion': FeatureBonus(abilities: {Ast.str: 4, Ast.con: 4}, abilityMax: 25),
  'bodyAndMind': FeatureBonus(abilities: {Ast.dex: 4, Ast.wis: 4}, abilityMax: 25),
};
