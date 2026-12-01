# Questionario 4 — Impostazioni e Localizzazione (risposte del proprietario, 01/12/2026)

Risposte al report `docs/audit/IMPOSTAZIONI-L10N-2026-12-01.md`. **Prevalgono** sulla preferenza "lista senza sottopagine" del passaggio (§3) e del report.

## Struttura
- Come Amaterasu: **menu a card che aprono sottopagine**, righe espandibili come le sue.
- Il carosello "Scegli il dado" resta a tutto schermo.
- Togliere il doppione della pagina Gameplay (resta una sola sottopagina), la rotta doppia e i file vuoti.

## "Funzionalità in arrivo"
Un solo componente condiviso: la voce si vede; al tocco compare un messaggio tipo "Funzionalità in arrivo nelle prossime versioni". Usato per: Riduci animazioni, Unità metri/piedi, Suoni, Vibrazione, Modalità principiante, Notifiche ("arriverà con le campagne"), Backup/Export/Import, pulsante Discord.

## Aspetto
- Lexend: interruttore, ora.
- Dimensione del testo: 100/110/120/130 %.
- Tema chiaro e scuro **ora**: prima la palette chiara da approvare; nel tema anche gli 80 colori scritti a mano.

## Lingua
- Pagina a parte come Amaterasu, solo Italiano ed English, letta prima che l'app si apra.
- Termini inglesi accanto all'italiano: salvato ora, si mostra con il compendio.

## Gameplay
Modalità di lancio e test dei dadi nella pagina Gameplay, senza toccare la logica.

## Account
- Mostrare username ed email.
- Cambio username e cancellazione **dall'app**, come Amaterasu (le due app simili): regole nuove (S13) con spiegazione dell'impatto, prova sull'emulatore, pubblicazione solo con ok.
- Cambio password come Amaterasu, con l'avviso per chi entra solo con Google.
- Logout tramite il controller.
- Foto del profilo **ora**: cosa attivare in console (Storage), limite di dimensione, aggiornare COSTI.md; librerie proposte da Claude con il motivo.
- Sessioni e account collegati ora, come Amaterasu.
- Scelte salvate solo sul dispositivo; online insieme a S13.

## Dati e privacy
Informativa come testo nell'app, come Amaterasu. Bozza da rileggere.

## Informazioni
- Versione con le Novità; crediti; licenze con la pagina di Flutter, più Lexend e i dadi.
- Novità: elenco + pannello una volta dopo ogni aggiornamento.
- Segnala un problema / Suggerisci un'idea: email già compilata a `atlaslanternproject@gmail.com` (indirizzo scelto dal proprietario, pubblico nel repository).

## Localizzazione
- Inglese come lingua di riferimento dei file (come Amaterasu); prefissi per zona; controllo IT/EN a ogni passo.
- Inglese scritto da Claude, riletto dal proprietario.
- I ~111 testi esistenti spostati in questo passo, dopo le Impostazioni.
- Tono fantasy da mantenere ("Bentornato, avventuriero", "pergamena"…), anche in inglese.

## Librerie
Ok a `flutter_localizations`, `intl`, `url_launcher`. Quelle per la foto le propone Claude, con il motivo.

## Sotto-passi (ognuno: analyze, test, controllo l10n, versione + Novità, commit automatico; poi prove)
1. Struttura l10n + pagina Lingua
2. Scheletro delle impostazioni come Amaterasu + componente "in arrivo"
3. Informazioni
4. Aspetto: Lexend e dimensione del testo
5. Palette chiara (da approvare) + colori nel tema + interruttore del tema
6. Account senza regole nuove: username ed email, password, logout, sessioni e account collegati
7. Account con regole nuove: cambio username e cancellazione (S13)
8. Foto del profilo
9. Spostamento dei ~111 testi

## Versioni e commit (nuova regola, in CLAUDE.md)
A ogni sotto-passo completato con i controlli superati: versione aggiornata in automatico, voce nelle Novità IT/EN, commit senza chiedere. Push, unione in `main` e pubblicazioni (sito, regole) solo con ok.
