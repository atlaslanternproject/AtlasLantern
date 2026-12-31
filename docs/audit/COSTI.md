# Costi e servizi esterni — 24/11/2026 (aggiornato 01/12/2026)

Limite deciso: piano Blaze, uso dell'app entro **5 €/mese**.
Avviso di spesa: **FATTO il 01/12/2026** — budget "AtlasLantern - Sicurezza costi" nella console Google Cloud, solo per il progetto `atlaslantern-533e8`, solo avvisi (nessun blocco automatico), soglie 50/90/100%. Il budget di AmaterasuTrip (che copre entrambi i progetti) è separato e non è stato toccato.

## Servizi esterni usati oggi
| Servizio | Uso | Costo previsto |
|---|---|---|
| Firebase Authentication (email, Google) | accesso | gratuito ai volumi previsti (DA VERIFICARE se si aggiunge l'SMS: a pagamento) |
| Cloud Firestore | profilo giocatore, username | quota gratuita giornaliera ampia per un gruppo di amici |
| Google Sign-In | accesso con Google (telefono: google_sign_in; web: finestra di Firebase) | gratuito |
| Firebase Hosting | sito https://atlaslantern.web.app (dal 01/12/2026) | quota gratuita (valori attuali DA VERIFICARE); sito di pochi MB. Dal 04/12/2026 anche il motore grafico (CanvasKit, ~7 MB alla prima visita, poi in cache) è servito da qui (`--no-web-resources-cdn`): niente richieste a `gstatic.com` |
| Firebase Hosting: controllo `version.json` (dal 03/12/2026) | avviso "Nuova versione disponibile" sul sito: 1 lettura di un file di ~100 byte quando si torna sulla scheda, **al massimo ogni 30 minuti** (mai in cicli); spegnibile in Impostazioni > Notifiche | ≈ 0 € (traffico trascurabile dentro la quota di Hosting) |
| Firebase Hosting: aggiornamenti del compendio (dal 08/12/2026) | solo nell'app installata (non sul sito): `manifest.json` (~400 byte) **al massimo una volta al giorno**, poi solo i pacchetti davvero più nuovi (incantesimi ~500 KB, condizioni ~8 KB) | ≈ 0 €: 100 dispositivi × 1 controllo/giorno ≈ 1 MB/mese; un aggiornamento completo 100 × 0,5 MB = 50 MB, dentro i 10 GB/mese gratuiti di Hosting |
| Emulatore Firestore (Firebase CLI) | prove delle regole sul computer (`test/firestore_rules/`) | gratuito, tutto in locale, nessuna chiamata a Firebase |
| Nessun altro servizio (niente AI, niente API a pagamento) | | |

## Letture/scritture Firestore per utente (dal Passo 1, 01/12/2026)
| Momento | Operazioni |
|---|---|
| Avvio app / dopo il login | **1 ascolto** su `players/{uid}`: 1 lettura all'inizio + 1 a ogni cambiamento del profilo (non più una lettura a ogni cambio pagina) |
| Cambio pagina | 0 letture |
| Mappa (dal 31/12/2026) | ascolta l'elenco dei personaggi per mostrare quello attivo: 1 lettura per personaggio (massimo 20) all'apertura, poi solo i cambiamenti. Prima succedeva aprendo la Taverna: stesso ascolto, non uno in più |
| Login (email o Google) | 0 letture in più (il login con username è stato tolto) |
| Creazione username | 2 letture (controlli in anticipo) + 1 scrittura in batch con 2 documenti |
| Preferenze sull'account (A7, 04/12/2026) | **1 lettura** di `players/{uid}/settings/preferences` a ogni accesso/avvio con accesso + **1 scrittura** per gruppo di modifiche (attesa di 2 s: dieci tocchi di fila = 1 scrittura). Dal 08/12/2026 (G6) **ascolto dal vivo** dello stesso documento mentre l'app è aperta: 1 lettura in più all'avvio + 1 lettura per ogni cambio fatto da un altro dispositivo (le proprie scritture no). Con 10 persone: poche decine di letture al giorno, gratis. Eliminazione account: 1 cancellazione in più |

Stima oggi: poche letture per utente al giorno → **≈ 0 €**.

## Servizi previsti (da dichiarare qui prima di usarli)
| Servizio | Per cosa | Note costi |
|---|---|---|
| Firebase App Check (07/12/2026: ACCESO sul sito, solo controllo; enforcement spento fino all'ok del proprietario; Android dopo Play Integrity) | accetta solo richieste dalla nostra app | reCAPTCHA Enterprise (sito): 10.000 controlli/mese gratis, poi 8 $ fissi fino a 100.000, poi 1 $ ogni 1.000 (cloud.google.com/recaptcha/docs/billing-information). Un controllo circa all'apertura e poi circa ogni ora di uso. Play Integrity (Android): quota gratuita giornaliera, DA VERIFICARE in Play Console |
| Cloud Storage | **ritratto del profilo** (attivo dal 02/12/2026, zona europe-west1 Belgio); ritratto dei personaggi (30/12/2026, **spento** finché le regole Storage non sono pubblicate); in futuro mappe | richiede Blaze. Limiti messi da noi: 1 file per utente e 1 per personaggio (al massimo 20), ridotti a 512 px, **max 1 MB** (regola sul server). Ritratti dei personaggi: 1 richiesta di elenco per apertura e 1 indirizzo per ritratto mostrato; caso pieno 100 utenti × 20 × ~100 KB = ~200 MB. Stima: 100 utenti × ~100 KB = ~10 MB → ≈ 0 €. Quota gratuita solo nelle zone USA "senza costi"; nelle zone europee prezzo per GB molto basso (valori attuali DA VERIFICARE sul listino Google Cloud). Librerie: `firebase_storage`, `image_picker` (gratuite) |
| Cloud Functions (**pubblicate il 04/12/2026** con l'ok del proprietario) | accesso/collegamento Discord, "Esci da tutti i dispositivi", controllo modalità sviluppatore, pulizia all'eliminazione account | richiede Blaze. Zona europe-west1, **max 2 istanze** per funzione. Una chiamata solo quando l'utente preme il pulsante (mai in cicli). Quota gratuita mensile ampia (valori attuali DA VERIFICARE sul listino); stima per un gruppo di amici ≈ 0 €. Piccolo costo possibile: le immagini delle funzioni in Artifact Registry (pochi centesimi al mese): **pulizia automatica attiva** dal 04/12/2026 (immagini più vecchie di 1 giorno cancellate). Anche `cleanupDeletedUser` (1ª gen.) ha max 2 istanze |
| Secret Manager | Client Secret di Discord (`DISCORD_CLIENT_SECRET`, salvato dal proprietario il 03/12/2026, versione 1 attiva) | pochi segreti e poche letture: dentro la quota gratuita (DA VERIFICARE) |
| Discord API (OAuth2) | accesso con Discord: 2 chiamate per accesso (token + utente), permessi `identify email` | gratuita; termini d'uso per sviluppatori Discord da rispettare (niente uso dei dati oltre l'accesso) |
| Lista del gruppo + pacchetto privato del compendio (08/12/2026, PRONTO ma NON pubblicato) | contenuti fuori SRD solo per gli account nella lista | Firestore: 1 lettura al giorno per persona (sono nella lista?) + 1 lettura per ogni download (controllo della regola Storage). Storage europe-west1: pacchetti di pochi MB, scaricati al massimo 1 volta al giorno e solo se cambiano → centesimi al mese (prezzo per GB DA VERIFICARE sul listino). Funzione `groupMembers`: una chiamata per pulsante del proprietario |
| Firestore (personaggi, campagne) | dati personali | attenzione agli ascoltatori in tempo reale nelle campagne (v2) |
| Login Apple | rimandato | abbonamento Apple Developer annuale |

## Regole
- Nessuna chiamata esterna dentro cicli o per ogni elemento di una lista.
- Il catalogo (compendio) è locale nell'app: zero letture online per consultarlo.
- Ogni nuovo servizio va aggiunto a questa tabella con limiti e termini d'uso prima di essere usato.

## Stato di gioco (31/12/2026, ancora spento)
I tocchi vicini su − e + si raggruppano in un solo salvataggio. Stima, da verificare al tavolo: poche centinaia di scritture per personaggio a serata. Nessun servizio esterno in più.
