// PERSONAGGI — aspetto, carattere e storia (campo `base.story`, 30/12/2026, PROPOSTA-STORY.md).
// Sono le parole del giocatore: l'app non propone e non scrive mai niente qui (regola del
// roleplay). Tutti facoltativi: un campo assente = non scritto. [storyLimits] è l'elenco UNICO
// dei campi e delle lunghezze: gli stessi numeri stanno in firestore.rules (validStory) e in
// test/firestore_rules/rules.test.mjs; se ne cambi uno, cambiali tutti e tre (nelle regole il
// limite è uno solo, la somma).
// Solo Dart puro.

/// Campi liberi e lunghezza massima, nell'ordine dei passi Aspetto e Dettagli.
const Map<String, int> storyLimits = {
  'age': 40,
  'height': 40,
  'weight': 40,
  'eyes': 40,
  'skin': 40,
  'hair': 40,
  'appearance': 2000,
  'personality': 1000, // Tratti caratteriali
  'ideals': 1000,
  'bonds': 1000,
  'flaws': 1000,
  'backstory': 8000,
  'allies': 1000, // Alleati e organizzazioni
};

/// Campo con il codice dell'allineamento (REG128).
const String storyAlignment = 'alignment';

/// I nove allineamenti, a righe di tre come nel disegno. I nomi stanno nei dati di REG128.
const List<String> alignmentCodes = ['LG', 'NG', 'CG', 'LN', 'N', 'CN', 'LE', 'NE', 'CE'];

/// Codice del problema: un testo troppo lungo o un campo sconosciuto.
const String problemStory = 'story';

/// Problemi dei testi (vuoto = si possono salvare).
List<String> storyProblems(Map<String, String> story) => story.entries.every((e) =>
        e.value.isEmpty || (e.key == storyAlignment ? alignmentCodes.contains(e.value) : e.value.length <= (storyLimits[e.key] ?? -1)))
    ? const []
    : const [problemStory];

/// Forma salvata: null se non c'è scritto niente; altrimenti SEMPRE tutti i campi ('' = non
/// scritto), perché le regole Firestore li contano così (validStory).
Map<String, String>? encodeStory(Map<String, String> story) => story.values.every((v) => v.isEmpty)
    ? null
    : {for (final k in [...storyLimits.keys, storyAlignment]) k: story[k] ?? ''};

/// Lettura tollerante: campi sconosciuti o rovinati saltati, testi troppo lunghi fermati al limite.
Map<String, String> decodeStory(Object? v) => {
      if (v is Map)
        for (final e in v.entries)
          if (e.value case final String text when text.isNotEmpty)
            if (e.key == storyAlignment && alignmentCodes.contains(text))
              storyAlignment: text
            else if (storyLimits[e.key] case final max?)
              '${e.key}': text.length > max ? text.substring(0, max) : text,
    };
