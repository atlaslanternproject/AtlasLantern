# Manuale di AtlasLantern (aggiornato al 04/12/2026, v0.36.0)

Come funziona ogni parte dell'app, in parole semplici. Si aggiorna a ogni tappa insieme a
`STATO-DEL-PROGETTO.md`. Stile e componenti: `GUIDA-STILE.md`.

## Avvio
- All'apertura compare il logo che si accende (AtlasLoader); lingua, aspetto e scelte si leggono **prima** di mostrare l'app.
- Dopo un aggiornamento compaiono una volta le **Novità** (spegnibili in Notifiche).
- Sul sito, tornando sulla scheda, l'app controlla se c'è una versione più nuova e propone **Ricarica**.

## Accesso
- Email e password oppure Google. Discord è pronto ma **spento** finché non si pubblicano le funzioni del server.
- "Rimani connesso": se è spento, alla riapertura si rientra da capo.
- Dopo la registrazione serve verificare l'email.

## Navigazione
- Cinque voci: Home, Personaggi, Campagne, Compendio, Impostazioni.
- Telefono: barra in basso. Tablet e computer: barra laterale (oppure in basso, a scelta in Aspetto).
- Personaggi, Campagne e Compendio sono ancora segnaposto.

## Impostazioni
Menu a card con sottopagine e **Cerca** in alto; in fondo **Ripristina impostazioni** ed **Esci**.
- **Account**: email (cambio con conferma), metodi di accesso (aggiungere password o Google, togliere un metodo se non è l'ultimo), Esci da tutti i dispositivi (in arrivo), elimina account.
- **Profilo**: username, ritratto (ritaglio, max 1 MB), biografia e personaggio principale (in arrivo).
- **Lingua**: italiano/inglese, unità (metri o piedi, kg o libbre) e formato della data.
- **Aspetto**: anteprima, tema, dimensione del testo, texture dello sfondo, navigazione, riduci animazioni.
- **Accessibilità**: carattere Lexend, tavolozza per il daltonismo, alto contrasto.
- **Gameplay**: modalità di tiro (automatico o dado fisico), scelta del dado, prova del tiro con modificatore, animazione 3D/2D, vibrazione, storico dei tiri.
- **Notifiche**: Novità dopo un aggiornamento, nuova versione sul sito; push in arrivo.
- **Dati e privacy**: cosa salviamo e dove, esporta i miei dati, spazio sul dispositivo e svuota cache, informativa, termini (bozza).
- **Permessi**: stato e scopo di foto, fotocamera, notifiche, vibrazione, posizione.
- **Informazioni**: versione e data, FAQ, crediti, licenze, contatti, segnalazioni (problema, idea, sicurezza). 7 tocchi sul logo = modalità sviluppatore (solo per il team, decide il server).

## Dadi
- Un solo motore per tutta l'app (`rollDice`): automatico o dado fisico, vibrazione, storico.
- Il risultato mostra sempre il dettaglio ("14 + 5 = 19"); critico (20 sul d20) con bagliore, fallimento (1) con scossa.

## Dove stanno i dati
- Server (Firebase, UE): account, profilo, username, ritratto.
- Dispositivo: preferenze, storico dei tiri, "Rimani connesso".
- Esportabili da Dati e privacy.
