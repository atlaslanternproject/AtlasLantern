// REG118 — Slot, componenti e focus (cartella: incantesimi).
// Regola: un incantesimo di livello 1+ consuma uno slot del suo livello o superiore; in un turno
// puoi consumare un solo slot. Componenti: V (parlare con voce normale: niente se imbavagliato o nel
// silenzio magico), S (almeno una mano), M (una mano libera, anche la stessa di S). Se il materiale
// non ha costo e non si consuma, basta una borsa delle componenti o un focus (se un privilegio lo permette).
// Fonte: SRD 5.2.1 pp. 104-105 (inglese).
// Esempio: Dardo incantato con uno slot di 2° livello: ok; poi nello stesso turno un altro slot: no.
// Test: test/rules/incantesimi/reg118_slot_componenti_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg118Info = RuleInfo(code: 'REG118', folder: 'incantesimi', file: 'reg118_slot_componenti', srdPage: 104);

/// Uno slot di [slotLevel] può contenere un incantesimo di [spellLevel] (1–9).
bool slotFits(int spellLevel, int slotLevel) => spellLevel >= 1 && slotLevel >= spellLevel && slotLevel <= 9;

/// In un turno si consuma un solo slot per lanciare incantesimi.
bool canExpendSlotThisTurn(int slotsAlreadyExpended) => slotsAlreadyExpended == 0;

/// Componenti richieste e situazione di chi lancia → si può lanciare?
/// [materialPaid]: il materiale ha un costo o si consuma (allora serve il materiale vero).
bool componentsMet({
  bool verbal = false,
  bool somatic = false,
  bool material = false,
  bool materialPaid = false,
  bool canSpeak = true,
  bool handFree = true,
  bool hasMaterial = false,
  bool hasPouchOrFocus = false,
}) {
  if (verbal && !canSpeak) return false;
  if ((somatic || material) && !handFree) return false;
  if (material && !hasMaterial && (materialPaid || !hasPouchOrFocus)) return false;
  return true;
}
