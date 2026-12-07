# Proposta: Progetto database (08/12/2026) — SOLO REPORT, nessun codice

Come salvare le voci del compendio, i nomi IT/EN e gli alias di ricerca, gli
identificativi, gli aggiornamenti offline e il compendio della campagna. Per ogni
scelta: opzioni, pro e contro, consiglio. Decide il proprietario.

Vincoli già decisi (CLAUDE.md): D&D 2024; originali del compendio **mai modificati**,
solo istanze (riferimento + modifiche); personaggio base + istanza per campagna; gli
aggiornamenti del catalogo non sovrascrivono i dati personali e le correzioni arrivano
alle istanze tranne i campi cambiati a mano; identificativi stabili indipendenti dalla
lingua; costi entro 5 €/mese, nessuna chiamata esterna per ogni elemento; homebrew
solo predisposto; il DM ha l'ultima parola.

---

## 0. Attenzione prima di tutto: cosa può entrare nell'app
- Il repository e il sito sono **pubblici**. Dentro l'app può andare solo il contenuto
  con licenza libera: **SRD 5.2 (CC-BY 4.0)**, con l'attribuzione già prevista
  (crediti).
- In `risorse/database/` ci sono fogli "incantesimi_dnd_2024" con voci che potrebbero
  **non** essere nell'SRD (es. dai manuali a pagamento). Quelle **non** vanno nel
  repository né nell'app: al massimo l'utente se le scrive come homebrew privato.
- Proposta: ogni voce ha il campo `source` (`srd52`, `homebrew`) e lo script di
  conversione **rifiuta** le voci senza fonte SRD. DA VERIFICARE: elenco SRD 5.2
  ufficiale come riferimento per il controllo.

## 1. Dove vive il catalogo (le voci ufficiali)

| Opzione | Pro | Contro |
|---|---|---|
| A. File JSON dentro l'app (assets) | offline da subito, zero costi, semplice | per correggere una voce serve una nuova versione dell'app |
| B. Firestore (una raccolta per tipo) | aggiornabile in qualsiasi momento | ogni voce letta = costo; offline solo con cache; contro la regola "niente chiamate per ogni elemento" |
| C. Database SQLite nell'app (es. drift) | ricerche veloci anche con migliaia di voci | libreria nuova, sul sito funziona male/pesante, migrazioni |
| **D. "Pacchetti" JSON versionati: uno nell'app + aggiornamenti come file statici su Hosting** | offline da subito; correzioni senza nuova app; 1 richiesta piccola al giorno al massimo; costo ≈ 0 | un po' di lavoro in più (manifesto, controllo, cambio sicuro) |

**Consiglio: D.** Il catalogo non è un "database online": è un libro che si aggiorna
ogni tanto. Firestore resta per i dati delle persone (personaggi, campagne).

Come funziona D:
- Pacchetti per tipo: `spells`, `items`, `monsters`, `rules`, … (`assets/compendium/<tipo>.json`).
- Manifesto `compendium/manifest.json` su Hosting: per ogni pacchetto `version`,
  `sha256`, `count`. L'app lo controlla **al massimo una volta al giorno** (e mai in un
  ciclo); se un pacchetto è più nuovo lo scarica, controlla lo `sha256`, lo salva e lo
  usa dal prossimo avvio. Se qualcosa va storto resta quello di prima.
- In memoria: 391 incantesimi sono pochi KB: si caricano tutti all'avvio del compendio.

## 2. Forma di una voce
```json
{
  "id": "spell.fireball",
  "type": "spell",
  "source": "srd52",
  "version": 3,
  "name": { "it": "Palla di fuoco", "en": "Fireball" },
  "aliases": { "it": ["palla di fuoco", "pdf"], "en": ["fire ball"] },
  "iconCode": "EVO012",
  "data": { "level": 3, "school": "evocation", "classes": ["sorcerer", "wizard"],
            "castingTime": "action", "range": { "feet": 150 }, "concentration": false },
  "text": { "it": "…", "en": "…" },
  "links": ["condition.prone"]
}
```
- `data`: SOLO valori che servono alle regole (numeri, codici), mai frasi; le unità
  sempre in piedi/libbre (la conversione in metri/kg la fa già `AtlasFormats`).
- `text`: il testo della voce, nelle due lingue. I collegamenti nel testo come
  `[[condition.prone]]`, così l'app li rende toccabili e li traduce.
- Valori come scuole, classi, condizioni: codici inglesi stabili (`evocation`), i nomi
  visibili nei file di traduzione.

## 3. Identificativi

| Opzione | Esempio | Pro | Contro |
|---|---|---|---|
| **Tipo + nome inglese "slug"** | `spell.fireball` | leggibile, stabile, uguale in tutte le lingue (regola già scritta in CLAUDE.md) | se il nome inglese cambia, l'id resta vecchio (va bene: l'id non si mostra) |
| Codice numerato | `EVO012` (come le icone) | corto | illeggibile, facile sbagliare |
| UUID | `3f2a…` | mai collisioni | illeggibile; inutile per un catalogo curato |

**Consiglio: slug** (`spell.fireball`), mai cambiato dopo la pubblicazione. Il codice
delle icone resta come campo `iconCode` (le 391 icone già fatte non si rinominano).
Homebrew: `hb.<uid>.<slug>` (niente collisioni con il catalogo).

## 4. Nomi IT/EN e ricerca
- Si cerca **sempre in entrambe le lingue**, qualunque lingua sia scelta (al tavolo
  capita di sentire "Fireball" anche in italiano).
- Normalizzazione: minuscole, senza accenti, senza apostrofi e trattini
  ("Palla-di-fuoco" = "palla di fuoco").
- Alias scritti a mano nella voce (abbreviazioni del gruppo, vecchi nomi della 5e
  2014, errori comuni). Niente alias generati automaticamente.
- Indice in memoria all'apertura del compendio (pochi millisecondi per migliaia di
  voci); in futuro, se serve, tolleranza agli errori di battitura.

## 5. Istanze, correzioni e campi cambiati a mano
Stesso meccanismo per voci del compendio della campagna e per i personaggi:
```json
{ "ref": "spell.fireball", "refVersion": 3,
  "overrides": { "data.range.feet": 120 }, "note": "versione della casa del DM" }
```
- Valore mostrato = voce del catalogo **attuale** + `overrides` sopra.
- Correzione del catalogo (versione 4): arriva da sola su tutti i campi **non** in
  `overrides`; l'app mostra "Aggiornata dal catalogo" e, se un campo cambiato a mano è
  stato corretto anche nel catalogo, chiede al proprietario dell'istanza quale tenere
  (il DM per la campagna). Mai sovrascritto in silenzio.
- Voce tolta dal catalogo: l'istanza resta e mostra "voce non più nel catalogo".

## 6. Compendio della campagna (Firestore)
- `campaigns/{cid}/compendium/{id}`: SOLO ciò che il DM aggiunge o modifica
  (istanze e homebrew), più un documento `settings` con i pacchetti attivi e le regole
  opzionali (le "Regole opzionali" tolte dalle Impostazioni il 04/12 vanno qui).
- Lettura: un solo documento indice per campagna con l'elenco compatto delle voci del
  DM (1 lettura all'apertura + 1 ascolto), il testo completo di una voce solo quando la
  si apre.
- Regole Firestore (da scrivere e provare sull'emulatore prima): scrive solo il DM,
  leggono i membri della campagna. Nessuna modifica alle regole senza il tuo ok.

## 7. Personaggi (anticipo)
- `players/{uid}/characters/{id}` = personaggio base; `campaigns/{cid}/characters/{id}`
  = istanza (`baseRef` + `overrides` + stato di gioco: PF, slot, condizioni).
- Le scelte del giocatore (classe, incantesimi) sono **riferimenti** a id del catalogo.

## 8. Dal foglio Excel ai pacchetti
- Lo script (in `tool/`, Dart) legge i CSV/XLSX di `risorse/database/`, controlla:
  id unici, nomi IT ed EN presenti, `source` = `srd52`, campi obbligatori per tipo,
  collegamenti esistenti; poi scrive i pacchetti JSON. I JSON **non** si modificano a
  mano. Un test controlla che i pacchetti nell'app siano validi.
- Il vecchio `Atlas_db_v0.0.db` resta come riferimento in `risorse/` (fuori da Git).

## 9. Costi stimati
- Catalogo: 0 letture Firestore; Hosting: un manifesto di pochi KB al giorno per
  utente + i pacchetti solo quando cambiano → ben dentro la quota gratuita.
- Campagne: 1 lettura + 1 ascolto per campagna aperta; scritture solo del DM.

## 10. Da decidere (le tue risposte bastano in una riga ciascuna)
1. Catalogo come pacchetti JSON + aggiornamenti da Hosting (D)? **Consiglio: sì.**
2. Id = `tipo.slug-inglese`, codici icone come `iconCode`? **Consiglio: sì.**
3. Solo SRD 5.2 nell'app, il resto solo come homebrew privato? **Consiglio: sì (obbligatorio per la licenza).**
4. Ricerca sempre in IT ed EN con alias scritti a mano? **Consiglio: sì.**
5. Primo pacchetto di prova: 20 incantesimi + le condizioni (servono al Motore di base).
