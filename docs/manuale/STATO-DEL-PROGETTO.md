# Stato del progetto (08/12/2026, v0.43.0)

Si aggiorna a ogni tappa. Dettagli dei sotto-passi: `docs/PROGRESS.md`.
Scelte prese di notte da confermare: `docs/decisioni/DA-CONFERMARE.md`.

## Scaletta (decisa il 03/12/2026)
1. **Uniformità** — fatta (in `main`).
2. **Riordino dadi** — fatto (v0.24.3–v0.24.4).
2b. **Impostazioni complete** — fatte (v0.26–v0.43), con le correzioni delle prove del 04/12; manca l'unione in `main` (dopo le prove del proprietario).
3. **Normative** — report del 04/12 fatto; informativa pubblica su /privacy; licenza "tutti i diritti riservati".
4. **Progetto database** — proposta in `docs/decisioni/PROPOSTA-DATABASE.md` (da approvare).
5. **Motore di base** — piano in `docs/decisioni/PIANO-MOTORE-BASE.md` (da approvare).
6. **Struttura del compendio** — da fare.
7. **Contenuti dal basso verso l'alto** — da fare.
8. Poi **personaggi**.

> Nota (Q11-2, 08/12/2026): le immagini di **Lucien** (mascotte) sono generate con AI e sono del proprietario. Prima di una pubblicazione sugli store servono immagini con diritti chiari.

## Fatto
- Accesso email, Google, Discord; verifica email; Rimani connesso; esci da tutti i dispositivi.
- Profilo con username, ritratto, biografia.
- Impostazioni: 10 pagine + Vibrazione/Suoni, ricerca, ripristina, anteprime con Conferma; preferenze salvate sull'account.
- Accessibilità: daltonismo e alto contrasto su tutta l'app (anche i componenti Material).
- Motore dei dadi unico con storico; prototipo 3D disegnato (solo sviluppatore).
- Sicurezza: funzioni del server (max 2 istanze), regole Firestore V2, App Check sul sito (solo controllo).
- Sito: https://atlaslantern.web.app · informativa pubblica: /privacy.
- Android: identificativo `com.atlaslantern.app`, chiave di caricamento creata, SHA-1/SHA-256 registrati.

## Da fare con il proprietario
- Pacchetto `.aab` firmato: la password in `key.properties` non apre la chiave (DA-CONFERMARE n. 1).
- Primo caricamento su Play Console (test interno), poi SHA-1 di "Firma dell'app".
- App Check: enforcement dopo le metriche; Android dopo Play Integrity.
- Termini d'uso (bozza da approvare); unione in `main`.

## In arrivo (voci visibili come "in arrivo")
- Notifiche push, file dei suoni, modalità principiante, compendio offline, cestino, backup e importa, personaggio principale.
