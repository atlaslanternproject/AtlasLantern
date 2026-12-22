# Manuale di AtlasLantern (aggiornato all'08/12/2026, v0.43.0)

Come funziona ogni parte dell'app, in parole semplici. Si aggiorna a ogni tappa insieme a
`STATO-DEL-PROGETTO.md`. Stile e componenti: `GUIDA-STILE.md`.

## Avvio
- All'apertura compare il logo che si accende (AtlasLoader); lingua, aspetto e scelte si leggono **prima** di mostrare l'app.
- Lingua al primo avvio: quella del dispositivo (italiano o inglese, altrimenti inglese); poi quella scelta.
- Dopo un aggiornamento compaiono una volta le **Novità** (spegnibili in Notifiche).
- Sul sito, tornando sulla scheda, l'app controlla se c'è una versione più nuova e propone **Ricarica**.
- Sul sito è attivo **App Check** (reCAPTCHA Enterprise, invisibile): controlla che le richieste arrivino da Atlas. Per ora solo controllo (enforcement spento).

## Accesso
- Email e password, Google o Discord (funzioni del server pubblicate il 04/12/2026).
- "Rimani connesso" vale per ogni metodo: se è spento, alla riapertura si rientra da capo.
- Dopo la registrazione serve verificare l'email: la pagina mostra l'indirizzo e "Hai sbagliato indirizzo? Cambialo".
- Esci da tutti i dispositivi: in Account.

## Navigazione
- Cinque voci: Home, Personaggi, Campagne, Compendio, Impostazioni.
- Telefono: barra in basso. Tablet e computer: barra laterale (oppure in basso, a scelta in Aspetto).
- Personaggi, Campagne e Compendio sono ancora segnaposto; tutte le pagine hanno la texture scelta.

## Impostazioni
Menu a card con sottopagine e **Cerca** in alto; in fondo **Ripristina impostazioni** ed **Esci**.
Freccia giù = si apre sul posto; freccia a destra = apre una sottopagina; clessidra = in arrivo.
- **Account**: email (cambio con conferma), metodi di accesso con i loghi ufficiali (aggiungere password, Google o Discord; togliere un metodo se non è l'ultimo), esci da tutti i dispositivi, elimina account.
- **Profilo**: username, ritratto (sempre aperto; ritaglio, max 1 MB), biografia, personaggio principale (in arrivo).
- **Lingua**: italiano/inglese con ricerca.
- **Aspetto**: anteprima con **Conferma/Annulla**, tema, texture, navigazione, dimensione del testo, riduci animazioni, formato della data (subito).
- **Accessibilità**: anteprima con Conferma/Annulla, carattere Lexend, daltonismo (con prova dei colori e simboli), alto contrasto. Daltonismo e contrasto cambiano anche pulsanti, interruttori e campi; le immagini caricate da fuori non cambiano.
- **Gameplay**: modalità di tiro, scelta del dado, prova del tiro (+/− da 48 px), animazione 3D/2D, storico dei tiri, distanze e pesi; compendio offline e modalità principiante in arrivo.
- **Notifiche**: Novità, nuova versione; **Vibrazione** e **Suoni** (sottopagine: un interruttore per tipo con "Prova"; i suoni non hanno ancora i file audio).
- **Dati e privacy**: cosa salviamo e dove, esporta i miei dati, su questo dispositivo (spazio e svuota cache), informativa, termini (bozza); cestino, backup e importa in arrivo.
- **Permessi**: stato e scopo di foto, fotocamera, notifiche, vibrazione, posizione.
- **Informazioni**: versione e data, FAQ (17 domande), crediti, licenze, contatti, segnalazioni. 7 tocchi sul logo = modalità sviluppatore (solo il proprietario, controllo sul server).

## Modalità sviluppatore
Informazioni tecniche, griglia di controllo, prove (Novità, critico, fallimento) e il
**prototipo dei dadi 3D disegnati** (d6 e d20 su tutto lo schermo). Non cambia i dati.

## Dadi
- Un solo motore per tutta l'app (`rollDice`): automatico o dado fisico, vibrazione per tipo, storico.
- Il risultato mostra sempre il dettaglio ("14 + 5 = 19"); critico (20 sul d20) con bagliore, fallimento (1) con scossa.
- Prototipo 3D (solo sviluppatore): confronto e consiglio in `docs/decisioni/DADI-3D.md`.

## Dove stanno i dati
- Server (Firebase, UE): account, profilo, username, ritratto, **preferenze** (lingua, aspetto, accessibilità, gameplay, avvisi, modalità di tiro: le ritrovi su ogni dispositivo), collegamento Discord.
- Solo sul dispositivo: navigazione, vibrazione, suoni, cache, storico dei tiri, "Rimani connesso".
- Eliminando l'account si cancellano anche preferenze, ritratto e collegamento Discord; sul dispositivo si cancellano le scelte locali.
- Informativa pubblica: https://atlaslantern.web.app/privacy (generata dai testi dell'app).
