// REG072 — Scatto [azione] (cartella: azioni).
// Regola: con l'azione Scatto ottieni movimento in più per il turno, pari alla tua Velocità
//   DOPO i modificatori. Se hai una velocità speciale (volare, nuotare…) puoi usare quella.
// Fonte: SRD 5.2.1 p. 180 (inglese), "Dash [Action]".
// Esempio: Velocità 30 piedi → fino a 60 in questo turno; ridotta a 15 → fino a 30.
// Test: test/rules/azioni/reg072_scatto_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg072Info = RuleInfo(code: 'REG072', folder: 'azioni', file: 'reg072_scatto', srdPage: 180);

/// Movimento totale del turno in piedi con [dashes] azioni Scatto (di solito una).
/// [speedFt] = Velocità già modificata (es. dimezzata, ridotta dall'Indebolimento).
Explained<int> dashMovement(int speedFt, {int dashes = 1}) => Explained.sum([
      ExplainStep('speed', speedFt < 0 ? 0 : speedFt),
      for (var i = 0; i < dashes; i++) ExplainStep('dash', speedFt < 0 ? 0 : speedFt),
    ]);
