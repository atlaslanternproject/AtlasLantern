// REG077 — Influenza [azione] (cartella: azioni).
// Regola: chi gioca descrive o interpreta come comunica con il mostro; il DM decide se il mostro
//   è disposto (nessuna prova, accetta), contrario (nessuna prova, rifiuta) o esitante. Solo se
//   esitante si fa una prova scelta dal DM (Inganno, Intimidire, Intrattenere, Persuasione o
//   Addestrare animali), con CD 15 o il punteggio di Intelligenza del mostro, il più alto.
//   Atteggiamento: Amichevole → vantaggio, Ostile → svantaggio, Indifferente → nessuno. Se
//   fallisci, aspetti 24 ore (o quanto dice il DM) prima di riprovare allo stesso modo.
//   L'app non suggerisce MAI cosa dire: calcola solo la CD e il vantaggio (regola del roleplay).
// Fonte: SRD 5.2.1 p. 184 (inglese), "Influence [Action]"; atteggiamenti pp. 182, 183.
// Esempio: mostro con Intelligenza 18 → CD 18; Intelligenza 6 → CD 15.
// Test: test/rules/azioni/reg077_influenza_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg077Info = RuleInfo(code: 'REG077', folder: 'azioni', file: 'reg077_influenza', srdPage: 184);

/// Atteggiamento di un mostro verso un personaggio (deciso dal DM).
enum Attitude { friendly, indifferent, hostile }

/// Come reagisce il mostro alla richiesta (deciso dal DM): solo "esitante" richiede la prova.
enum Willingness { willing, unwilling, hesitant }

/// CD predefinita della prova di Influenza: 15 o l'Intelligenza del mostro, la più alta.
int influenceDc(int monsterIntelligence) => monsterIntelligence > 15 ? monsterIntelligence : 15;

/// Vantaggio (+1), nessuno (0) o svantaggio (−1) dato dall'atteggiamento.
int attitudeAdvantage(Attitude a) => switch (a) {
      Attitude.friendly => 1,
      Attitude.indifferent => 0,
      Attitude.hostile => -1,
    };

/// Serve una prova? Solo se il mostro è esitante.
bool influenceNeedsCheck(Willingness w) => w == Willingness.hesitant;
