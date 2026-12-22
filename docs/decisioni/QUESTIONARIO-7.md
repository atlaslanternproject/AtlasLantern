# Questionario 7 — decisioni del proprietario (03/12/2026)

Da **salvare**, non da sviluppare ora. Dove c'è contrasto con documenti più vecchi vale questo.
Correzioni successive del 04/12/2026: vedi la nota in fondo.

## Visione
- "Il compagno digitale del tavolo di D&D", per tutti; gioco dal vivo (a distanza → v2+).
- Atlas sostituisce il manuale: si parte dai testi ufficiali, poi si sistemano.
- Resta per il gruppo; **mai contenuti a pagamento**. Obiettivo: "so come fare una scheda".
- Tono fantasy leggero, ma errori chiari.

## Identità visiva
- Azzurro + oro; l'oro come accento solo per cose rare (leggendari, livello su, critici).
- Colori fissi per rarità, scuola di magia e tipo di danno, **sempre con un simbolo** (daltonici).
- Texture discreta pergamena/pietra; cornici decorative solo su card importanti (scheda, incantesimo).
- Illustrazioni line-art; ritratti caricati + cornice Atlas; tema chiaro nello stesso stile.
- Idea futura per lo splash: figura che cammina con la lanterna.

## Animazioni
- Flutter CustomPainter + shader; 1–2 s, saltabili con un tocco; niente suoni per ora; vibrazione opzionale.
- Si fanno dopo il Motore di base, insieme alle voci del compendio.
- Anteprima nel compendio solo in modalità sviluppatore (visibile solo al proprietario, anche per provare level up ecc.).
- Concept approvato come riferimento: https://claude.ai/artifact/TAPPMLezKDUPAnshwpDMqB

## Navigazione
- Home, Personaggi, Campagne, Compendio, Impostazioni; Home = riepilogo di tutto.
- v1: ricerca globale, preferiti, cronologia, collegamenti tra voci ("Prono" apre la condizione).
- "?" accanto ai termini apre il glossario. Niente tutorial per ora, niente scorciatoie da tastiera.

## Compendio
- Capitoli come il manuale; filtri completi; vista lista/griglia scelta dall'utente (**dentro il compendio**, decisione 04/12).
- Niente numeri di pagina; fonte sì. Ricerca in tutte le lingue + per ID + tollerante agli errori.
- Etichetta "modificato rispetto al 2014"; SRD e manuale non distinguibili; ordine alfabetico per lingua.
- "Compendio campagna" per i contenuti custom del DM (visibili solo alla campagna).
- Funzione "compara" (v2), anche per scelte di level up e armi.

## Personaggi
- Creazione guidata come il manuale. Metodo caratteristiche: fuori campagna sceglie il giocatore, in campagna il DM.
- Scheda a tab; level up guidato (suggerisce e conferma).
- HP media/tiro, peso/carico informativo, slot e riposi: impostati dal DM alla creazione della campagna (anche "riposo per tutti").
- Tiri dalla scheda (in campagna il DM può chiedere un tiro a un giocatore); vantaggio/svantaggio con un tocco.
- Esporta PDF con scheda Atlas (v1); niente import da altre app; Hero Forge idea futura.
- Futuro: "Genera personaggio casuale" (segue le regole, scelte casuali, blocca/rigenera).
- Prove dei personaggi una alla volta, partendo da **Lucien Vael** (Tiefling, Warlock + Mago).
- Mira degli incantesimi: area massima di lancio (gittata dal Motore, cambia con talenti/metamagia) + area dell'effetto che si sposta.

## Dadi
- 3D + opzione 2D; tiri multipli; formula libera (v1).
- Storico illimitato nella sessione, salvato sul dispositivo; dado fisico a mano; skin e statistiche v2.

## Campagne (v2)
- Invito con codice/link ed email; il DM vede le schede e propone modifiche che il giocatore accetta.
- Regole della casa; integrazione mappe (import file Azgaar / Watabou / Dungeon Alchemist).

## Gruppo
- Profilo = username + ritratto visibile ai compagni.
- v1: lista amici, condividi personaggio in sola lettura, accesso Discord. Niente chat interna, niente segnalazioni.

## Dati
- Compendio offline; scheda offline con sincronizzazione (v1); conflitti → chiede quale tenere (stile "compara").
- Esportazione dati (v1); backup; cestino 30 giorni; aggiornamenti del compendio scaricati dall'app.
- Niente statistiche d'uso; tetto 5 €/mese.

## Contenuti
- Nomi originali per i contenuti fuori SRD (il nome del manuale resta cercabile); SRD con nomi ufficiali + attribuzione.
- Testi: Claude scrive, il proprietario approva. Errata IT ufficiale PHB 2024 per i nomi italiani.
- Niente homebrew condiviso pubblicamente.

## Lingue e accessibilità
- Inglese v1; metri/piedi a scelta (predefinito metri); glossario IT↔EN; verifica accessibilità a ogni tappa.

## Metodo
- Questionario prima di ogni tappa; report semplice; test automatici per ogni regola del motore (testo 2024 + manuale).
- `main` solo dopo le prove del proprietario; audit ogni 3 tappe o a fine lotto.
- Beta con il gruppo dopo compendio + personaggi; feedback dentro l'app + Discord/WhatsApp.

## Nota 04/12/2026 (prove del proprietario sul sito)
- Vista lista/griglia, conferma degli effetti e regole opzionali **non** sono impostazioni globali: andranno nei filtri del compendio e nelle impostazioni della campagna (annotato in `docs/PROGRESS.md`).
