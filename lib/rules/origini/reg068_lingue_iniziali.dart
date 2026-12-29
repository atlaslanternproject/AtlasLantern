// REG068 — Lingue iniziali (cartella: origini).
// Regola: ogni personaggio conosce almeno tre lingue: il Comune più due lingue a scelta (o
//   tirate) dalla tabella delle Lingue standard. Classe e altri privilegi possono darne altre.
// Fonte: SRD 5.2.1 p. 20 (inglese), "Step 2: Character Origin" → Choose Languages.
// Esempio: Comune + Elfico + Nanico → valida; Comune + Infernale → no (rara, e ne manca una);
//   Comune + Elfico + Elfico → no (due volte la stessa).
// Dati: data.rarity ("standard" | "rare") e data.everyCharacter (il Comune) delle voci LNG.
// Test: test/rules/origini/reg068_lingue_iniziali_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg068Info = RuleInfo(code: 'REG068', folder: 'origini', file: 'reg068_lingue_iniziali', srdPage: 20);

/// Lingue da scegliere oltre a quelle che hanno tutti.
const int startingLanguagePicks = 2;

/// Lingua che conoscono tutti i personaggi (il Comune).
bool isEveryCharacterLanguage(Map data) => data['everyCharacter'] == true;

/// Lingua standard che si può scegliere all'inizio.
bool isStartingLanguageChoice(Map data) => data['rarity'] == 'standard' && !isEveryCharacterLanguage(data);

/// Scelta valida: esattamente [startingLanguagePicks] lingue diverse, tutte fra quelle che si possono scegliere.
/// [languages] = dati delle lingue per codice (LNG…).
bool areValidStartingLanguages(List<String> picks, Map<String, Map> languages) =>
    picks.length == startingLanguagePicks &&
    picks.toSet().length == picks.length &&
    picks.every((id) => languages[id] != null && isStartingLanguageChoice(languages[id]!));
