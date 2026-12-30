# Proposta: campo `story` del personaggio (Aspetto e Dettagli) — 29/12/2026

**Aggiornamento del 30/12/2026 (v0.122.0): scritto e provato, non ancora pubblicato.** Differenze dalla proposta qui sotto:
- in più il campo `allies` (Alleati e organizzazioni, 1000 caratteri), come nel disegno;
- quando c'è almeno un testo si salvano **sempre tutti i 14 campi** (`''` = non scritto) e le regole controllano un limite solo, la somma (15240 caratteri). Con un controllo per campo si superavano le 1000 espressioni permesse;
- misura sull'emulatore, margine nel caso peggiore: creazione da circa 126 a 52 espressioni, passaggio schema 1→2 circa 24, modifica di tutto circa 77. Prove 182/182.

Proposta originale: serve per i passi 8–9 della creazione guidata (Aspetto, Dettagli).

## Perché serve
Oggi le regole Firestore accettano nel personaggio (`base`, schema 2) solo i campi `name, size, abilities, abilityMethod, species, background, languages, classes, feats, spells, equipment, overrides` (`validBase2` in `firestore.rules`). Qualunque campo in più viene **rifiutato**: senza una modifica, aspetto e storia non si possono salvare.

## Cosa si aggiunge
Un campo `base.story` (facoltativo), **solo testo scritto dal giocatore** (regola del roleplay: l'app non propone mai frasi):

| Campo | Tipo | Limite |
|---|---|---|
| `alignment` | codice fra i 9 allineamenti (es. `LG`, `N`, `CE`) | elenco fisso |
| `appearance` | testo | 2000 caratteri |
| `personality` | testo | 1000 |
| `ideals` | testo | 1000 |
| `bonds` | testo | 1000 |
| `flaws` | testo | 1000 |
| `backstory` | testo | 8000 |
| `age`, `height`, `weight`, `eyes`, `skin`, `hair` | testo breve | 40 ciascuno |

Nella regola: `validStory(s)` = `s.keys().hasOnly([...])` + ogni campo `is string` e `size() <= limite` + `alignment in [...]`; in `validBase2` la riga `&& (!('story' in ch) || !('story' in b) || validStory(b.story))` e `'story'` nell'elenco di `hasOnly`.

## Impatto
- **Personaggi esistenti**: nessuno. Il campo è facoltativo; chi non lo ha resta valido.
- **Versioni vecchie dell'app**: non scrivono `story`, quindi continuano a salvare. Una versione vecchia che riscrive un personaggio con `story` lo lascia com'è (non lo tocca).
- **Limite di 1000 controlli per regola**: ogni campo aggiunge 2–3 controlli; si stima circa 40 in più. Da **misurare sull'emulatore** con il personaggio "al massimo di tutto" (il margine oggi è circa 100–300).
- **Dimensione del documento**: con tutti i testi al massimo circa 16 KB in più, lontano dal limite di 1 MB.
- **Costi**: nessuna lettura in più (sta nello stesso documento).
- **Sicurezza**: solo il proprietario scrive il proprio personaggio (regola invariata); i testi sono controllati in lunghezza.

## Ordine proposto
1. Modifica di `firestore.rules` + prove sull'emulatore (personaggio vuoto, completo, al massimo, campo sconosciuto rifiutato, testo troppo lungo rifiutato).
2. Spiegazione dei risultati a Yato e **pubblicazione solo con il suo ok**.
3. Poi i passi 8–9 e il Riepilogo con il salvataggio.
