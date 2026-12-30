// COMPENDIO — quale termine del glossario spiega una riga dei dati di una carta (29/12/2026).
// Le righe sono (etichetta, valore) già tradotte (entry_facts.dart): qui si legano le etichette
// ai codici di GlossaryTerm. Riga senza termine = niente "?". Per aggiungere un "?": una riga qui.
import '../../../l10n/app_localizations.dart';
import '../../domain/glossary.dart';

/// Etichetta della riga → codice del termine.
Map<String, String> factGlossary(AppLocalizations l10n) => {
      l10n.compConcentration: GlossaryTerm.concentration,
      l10n.compRitual: GlossaryTerm.ritual,
      l10n.compArmorClass: GlossaryTerm.armorClass,
      l10n.compItemAttunement: GlossaryTerm.attunement,
      l10n.compClassHitDie: GlossaryTerm.hitPointDice,
      l10n.compClassSaves: GlossaryTerm.savingThrow,
      l10n.compClassArmorLabel: GlossaryTerm.armorTraining,
      l10n.compSpeciesCreatureTypeLabel: GlossaryTerm.creatureType,
      l10n.compSpeciesSpeedLabel: GlossaryTerm.speed,
      l10n.compBgSkills: GlossaryTerm.skill,
      l10n.compToolUtilizeDc: GlossaryTerm.difficultyClass,
    };
