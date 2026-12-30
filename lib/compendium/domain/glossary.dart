// COMPENDIO — glossario delle regole (29/12/2026, SRD 5.2.1 pp. 176–191, prompt compendio al 100%,
// Parte 2). Ogni termine è una voce GLO: se il termine ha già una voce (regola, condizione) la
// richiama con data.ref e il testo resta scritto una volta sola; altrimenti ha un testo breve suo.
// Qui: i codici dei termini usati dal "?" e la definizione da mostrare. Solo Dart puro.
// Se un "?" apre il termine sbagliato: cambiare il codice qui sotto.
import 'compendium_entry.dart';

/// Tipo delle voci del glossario.
const String glossaryType = 'glossary';

/// Icona dei termini senza voce propria (riquadro Glossario, mappa_icone.json).
const String glossaryIcon = 'CAT004';

/// Codici dei termini usati dal "?" nelle carte, nella scheda e nella creazione guidata.
abstract final class GlossaryTerm {
  static const abilityScore = 'GLO002';
  static const armorClass = 'GLO009';
  static const armorTraining = 'GLO010';
  static const attunement = 'GLO014';
  static const cantrip = 'GLO024';
  static const concentration = 'GLO031';
  static const creatureType = 'GLO037';
  static const difficultyClass = 'GLO055';
  static const heroicInspiration = 'GLO077';
  static const hitPointDice = 'GLO080';
  static const hitPoints = 'GLO081';
  static const initiative = 'GLO090';
  static const passivePerception = 'GLO107';
  static const proficiency = 'GLO113';
  static const ritual = 'GLO120';
  static const savingThrow = 'GLO122';
  static const size = 'GLO127';
  static const skill = 'GLO128';
  static const speed = 'GLO129';
}

/// Voce richiamata dal termine (null = il termine ha un testo suo).
String? glossaryRef(CompendiumEntry term) => term.data['ref'] as String?;

/// Testo nella lingua [lang], poi italiano, poi inglese.
String? _textOf(CompendiumEntry e, String lang) => e.textIn(lang) ?? e.textIn('it') ?? e.textIn('en');

/// Definizione da mostrare: il testo del termine; se richiama una regola, il primo blocco del suo
/// testo (la parte "Regola.", senza l'esempio); se richiama un'altra voce (condizione), il suo testo.
/// [target] = la voce richiamata, solo se chi guarda la può vedere.
String? glossaryDefinition(CompendiumEntry term, CompendiumEntry? target, String lang) {
  if (glossaryRef(term) == null) return _textOf(term, lang);
  if (target == null) return null;
  return target.type == 'rule' ? ruleDefinition(target, lang) : _textOf(target, lang);
}

/// Primo blocco del testo di una regola (la parte "Regola.", senza l'esempio).
String? ruleDefinition(CompendiumEntry rule, String lang) =>
    _textOf(rule, lang)?.split('\n\n').first.replaceFirst(RegExp(r'^\*\*(Regola|Rule)\.\*\*\s*'), '');
