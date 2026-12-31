// PERSONAGGI — limiti dei dati (F5.1, 22/12/2026).
// Gli stessi numeri andranno nelle regole Firestore di F5.2: se ne cambi uno qui,
// cambialo anche là (e nel test test/characters/character_limits_test.dart).
// Servono a tenere piccolo il documento di un personaggio (costi bassi, lettura veloce)
// e a fermare dati rovinati. Solo Dart puro.

/// Personaggi per account.
const int maxCharacters = 20;

/// Lunghezza massima del nome di un personaggio.
const int maxCharacterNameLength = 40;

/// Righe dell'inventario per personaggio (una riga può avere quantità > 1).
const int maxInventoryItems = 300;

/// Quantità massima in una riga (es. 9999 frecce).
const int maxItemQuantity = 9999;

/// Monete massime di un tipo nella borsa.
const int maxCoinsPerType = 9999999;

/// Lunghezza degli identificativi delle righe dell'inventario (vedi item_ids.dart).
const int itemIdLength = 10;

/// Peso massimo di un pezzo di un "Oggetto personale", in libbre (F5.5b).
const double maxPersonalWeightLb = 10000;

// Schema 2 (26/12/2026, docs/decisioni/SCHEMA-PERSONAGGIO-2.md): stessi numeri in firestore.rules.

/// Lunghezza di un codice del compendio (SPC009, ABL013, TLN048…).
const int maxCodeLength = 10;

/// Lunghezza dell'opzione della specie (discendenza, lignaggio, retaggio).
const int maxOptionLength = 30;

/// Lingue delle origini.
const int maxLanguages = 10;

// Stato di gioco (31/12/2026, game_state.dart): stessi numeri in firestore.rules (validState).

/// Punti ferita persi e temporanei, e ogni conto di slot, dadi e usi.
const int maxStatePoints = 999;

/// Tipi di slot (1–9 e patto), classi con Dadi Vita, usi diversi, condizioni insieme.
const int maxSlotKinds = 10;
const int maxHitDiceKinds = 4;
const int maxUseKinds = 60;
const int maxConditions = 20;
const int maxExhaustion = 6;

/// Durata di una condizione, scritta a mano.
const int maxDurationLength = 40;

/// Classi (1 nella v1: il multiclasse arriva dopo).
const int maxClasses = 1;

/// Competenze di una classe.
const int maxClassSkills = 4;

/// Livelli (uno per punti ferita presi a ogni livello).
const int maxLevel = 20;

/// Scelte di una classe (chiavi) e codici per scelta.
const int maxClassChoices = 40;
const int maxCodesPerChoice = 30;

/// Lunghezza della chiave di una scelta (privilegio_livello_pick_livello).
const int maxChoiceKeyLength = 40;

/// Talenti, e scelte di un talento (chiavi × codici).
const int maxFeats = 30;
const int maxFeatChoices = 10;
const int maxCodesPerFeatChoice = 10;

/// Trucchetti, incantesimi preparati, libro degli incantesimi.
const int maxCantrips = 12;
const int maxPreparedSpells = 40;
const int maxSpellbook = 100;

/// Correzioni a mano e lunghezza del loro percorso.
const int maxOverrides = 40;
const int maxOverridePathLength = 60;
