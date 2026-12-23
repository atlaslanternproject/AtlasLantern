// REG049 — Armatura senza addestramento (cartella: equipaggiamento).
// Regola: chi indossa un'armatura leggera, media o pesante senza l'addestramento ha
//   svantaggio a ogni test del d20 che usa Forza o Destrezza e non può lanciare incantesimi.
//   Con uno scudo senza addestramento non si ottiene il bonus alla CA (vedi REG046).
// Fonte: SRD 5.2.1 p. 92 (inglese), "Armor Training".
// Esempio: mago con una Cotta di maglia senza addestramento → svantaggio alle prove di
//   Atletica e ai TS su Destrezza, niente incantesimi.
// Test: test/rules/equipaggiamento/reg049_addestramento_armature_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../caratteristiche/ast.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg049Info =
    RuleInfo(code: 'REG049', folder: 'equipaggiamento', file: 'reg049_addestramento_armature', srdPage: 92);

/// Effetti di un'armatura indossata senza addestramento.
class UntrainedArmor {
  const UntrainedArmor({required this.disadvantageOn, required this.canCastSpells});

  /// Caratteristiche dei test del d20 con svantaggio.
  final Set<Ast> disadvantageOn;
  final bool canCastSpells;

  static const UntrainedArmor none = UntrainedArmor(disadvantageOn: {}, canCastSpells: true);
}

/// [wearingArmor] = armatura leggera, media o pesante (non lo scudo); [trained] = addestrato.
UntrainedArmor untrainedArmor({required bool wearingArmor, required bool trained}) =>
    wearingArmor && !trained
        ? const UntrainedArmor(disadvantageOn: {Ast.str, Ast.dex}, canCastSpells: false)
        : UntrainedArmor.none;
