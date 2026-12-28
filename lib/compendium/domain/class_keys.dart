// COMPENDIO — a quale CLASSE appartiene una voce (mockup 28/12/2026, ricerca "solo Warlock"
// e sottoclassi dentro la loro classe). UNICO punto che collega:
// - il codice della classe (CLS001…, fisso per sempre, uguale all'icona);
// - la parola usata negli incantesimi (data.classes: 'warlock', 'wizard'…, nome in
//   compClassName).
// Una voce è "della classe" se è la classe stessa, una sua sottoclasse (data.class) o un
// incantesimo della sua lista. Solo Dart puro.
import 'compendium_entry.dart';

/// Codice della classe → parola degli incantesimi (ordine delle icone CLS).
const Map<String, String> classKeyById = {
  'CLS001': 'barbarian',
  'CLS002': 'bard',
  'CLS003': 'cleric',
  'CLS004': 'druid',
  'CLS005': 'fighter',
  'CLS006': 'rogue',
  'CLS007': 'wizard',
  'CLS008': 'monk',
  'CLS009': 'paladin',
  'CLS010': 'ranger',
  'CLS011': 'sorcerer',
  'CLS012': 'warlock',
};

/// Parola degli incantesimi → codice della classe.
final Map<String, String> classIdByKey = {for (final e in classKeyById.entries) e.value: e.key};

/// Classi (parole) a cui appartiene la voce [e]; vuoto se nessuna.
Set<String> classKeysOf(CompendiumEntry e) => switch (e.type) {
      'class' => {?classKeyById[e.id]},
      'subclass' => {?classKeyById['${e.data['class']}']},
      _ => {...((e.data['classes'] as List?) ?? const []).map((c) => '$c')},
    };
