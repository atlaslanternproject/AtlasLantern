// PERSONAGGI — da quali liste una classe sceglie gli incantesimi (31/12/2026): la propria e, per il
// Bardo dal 10º livello, quelle dei Segreti magici (SRD 5.2.1 p. 33). Lo stesso conto per la salita
// di livello, la provenienza nella scheda e "Aggiungi al personaggio". Solo Dart puro.
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';

const String _magicalSecrets = 'magicalSecrets';
const List<String> _secretLists = ['cleric', 'druid', 'wizard'];

/// Liste della classe [e] al livello [level]; i Segreti magici non valgono per i trucchetti.
List<String> spellListsOf(ClassData data, CompendiumEntry e, int level, {required bool cantrips}) => [
      classSpellListCode(e.slug),
      if (!cantrips && classFeaturesUpTo(data, level).any((f) => f.code == _magicalSecrets)) ..._secretLists,
    ];
