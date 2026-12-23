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
