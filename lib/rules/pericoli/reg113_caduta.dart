// REG113 — Caduta (cartella: pericoli).
// Regola: 1d6 danni contundenti ogni 3 m (10 piedi) di caduta, massimo 20d6; atterrando sei
// Prono, a meno che tu non subisca danni. In acqua o altro liquido: con la Reazione prova di
// Forza (Atletica) o Destrezza (Acrobazia) CD 15; se riesce, i danni sono dimezzati.
// Fonte: SRD 5.2.1 p. 182 (inglese).
// Esempio: caduta di 15 m (50 piedi) → 5d6.
// Test: test/rules/pericoli/reg113_caduta_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg113Info = RuleInfo(code: 'REG113', folder: 'pericoli', file: 'reg113_caduta', srdPage: 182);

/// CD della prova per entrare in acqua di testa o di piedi.
const int fallIntoWaterDc = 15;

/// Numero di d6 per una caduta di [feet] piedi (1 ogni 10, massimo 20).
int fallDamageDice(int feet) {
  final n = feet ~/ 10;
  return n > 20 ? 20 : (n < 0 ? 0 : n);
}

/// Danni finali: dimezzati (per difetto) se cadi in un liquido e la prova riesce.
int fallDamage(int rolled, {bool liquidCheckSucceeded = false}) =>
    liquidCheckSucceeded ? rolled ~/ 2 : rolled;

/// Prono all'atterraggio, salvo nessun danno subito.
bool proneAfterFall(int damageTaken) => damageTaken > 0;
