# Normative — report in sola lettura (04/12/2026, v0.36.1)

Nessuna modifica all'app: solo lo stato attuale e le proposte, per il questionario.
Legenda: ✅ a posto · 🟡 da completare · 🔴 da decidere · DA VERIFICARE = non controllabile dal repository.

## 1. Informativa privacy e Termini d'uso
- ✅ Informativa: pagina nell'app (Dati e privacy), testo approvato (`INFORMATIVA-PRIVACY-BOZZA.md`).
- 🟡 Va aggiornata con le novità dopo l'approvazione: storico dei tiri, preferenze di gameplay e notifiche
  (tutto **sul dispositivo**), esportazione dei dati, modulo di segnalazione (apre l'email dell'utente).
- 🔴 Informativa pubblica per il Play Store: proposta `https://atlaslantern.web.app/privacy`, leggibile senza account.
- 🟡 Termini d'uso: bozza in `docs/decisioni/TERMINI-BOZZA.md`, nell'app come "bozza" (`termsApproved=false`).

## 2. Registro di cosa salviamo
| Dato | Dove | Perché | Si cancella con l'account |
|---|---|---|---|
| Email, metodi di accesso, ultimo accesso | Firebase Authentication (Google) | entrare nell'app | ✅ sì |
| Profilo: username, data di creazione, email | Firestore `players/{uid}` (UE, eur3) | profilo e nome unico | ✅ sì |
| Username prenotato | Firestore `usernames/{nome}` (UE) | nomi non doppi | ✅ sì |
| Preferenze sull'account (regole V2) | Firestore `players/{uid}/settings` (UE) | stesse scelte su ogni dispositivo | ✅ sì, dopo le regole V2 |
| Ritratto | Storage `users/{uid}/profile/avatar` (UE, europe-west1) | immagine del profilo | ✅ sì |
| Preferenze, storico dei tiri, "Rimani connesso" | dispositivo (localStorage / SharedPreferences) | funzionamento locale | 🟡 restano sul dispositivo (si svuotano da Dati e privacy) |
Niente statistiche d'uso, niente pubblicità, niente Analytics/Crashlytics (controllato in `pubspec.yaml`).

## 3. Cancellazione dell'account
- ✅ L'app cancella, in quest'ordine: ritratto (Storage) → impostazioni (solo con regole V2) → profilo + username
  insieme (Firestore) → utente (Authentication). Chiede la password o Google di nuovo.
- 🟡 Se qualcosa si interrompe a metà, i resti li pulisce la funzione `cleanupDeletedUser`: **pronta ma non pubblicata**.
- 🟡 Le preferenze sul dispositivo restano: proposta → svuotarle anche lì dopo l'eliminazione.

## 4. Cookie e dati nel browser
- ✅ Nessun cookie dell'app. Nel browser: localStorage (preferenze), IndexedDB (sessione di Firebase), cache del sito.
  Sono **tecnici** → nessun banner necessario.
- 🔴 **Trovato oggi**: il sito scarica il motore grafico (CanvasKit) da `www.gstatic.com` (Google), quindi l'indirizzo IP
  del visitatore arriva a Google. Proposta: compilare con `--no-web-resources-cdn` (file serviti da Firebase Hosting;
  circa 7 MB in più alla prima visita, poi in cache; costo trascurabile). Va citato nell'informativa oppure tolto.
- 🟡 L'accesso con Google apre la pagina di Google (cookie di Google): da citare nell'informativa (già presente: DA VERIFICARE nel testo finale).

## 5. App Check e limiti anti-abuso
- 🔴 App Check **non attivo** (nessuna libreria). Proteggerebbe Firestore, Storage e funzioni dalle chiamate fuori dall'app.
  Costo: reCAPTCHA Enterprise ha una quota gratuita mensile (soglia esatta DA VERIFICARE); serve un passo in console (proprietario) + una dipendenza.
- ✅ Già oggi: regole Firestore/Storage (ognuno solo i propri dati), ritratto < 1 MB, avviso di spesa (COSTI.md),
  aggiornamento della versione al massimo ogni 30 minuti.
- 🟡 Funzioni del server: nessun limite di istanze impostato → proposta `maxInstances: 2` prima della pubblicazione.

## 6. Librerie, licenze e vulnerabilità
- ✅ Elenco con licenza: Informazioni → Licenze (pagina di Flutter, generata dalle librerie usate) + dadi 3D + caratteri.
- ✅ Dart/Flutter: `pub get` non segnala avvisi di sicurezza.
- 🟡 Funzioni (npm): 8 avvisi **moderati** da `uuid` dentro `firebase-admin`; si chiudono aggiornando firebase-admin
  quando esce la versione corretta. Non toccano l'app.
- ✅ 04/12: `firebase_auth` aggiornato a 6.7.1 (era incompatibile su Android).

## 7. Email per la sicurezza
- ✅ Informazioni → Segnala un problema di sicurezza (modulo → email del progetto).
- 🟡 Proposta: file `SECURITY.md` nel repository (pubblico) con lo stesso indirizzo.

## 8. Crediti
- ✅ SRD 5.2 (CC-BY-4.0, Wizards of the Coast), avviso "non affiliato con Wizards of the Coast", dadi "Dungeons and Dragons
  Dice Set" di JayDesigns3D (CC BY 4.0, modificati), caratteri Cinzel/Alegreya/Lexend (SIL OFL 1.1).
- ✅ 04/12: la scritta ATLAS del logo è disegnata con le forme di Cinzel: la licenza OFL lo permette (citata nei crediti).

## 9. Licenza del codice
- Amaterasu (sola lettura): **nessun file di licenza**, il README non ne parla → "tutti i diritti riservati" per legge.
- AtlasLantern: anche qui nessun file `LICENSE`, ma il repository è **pubblico**: chiunque legge, nessuno può riusare.
- 🔴 Da decidere: (a) nessuna licenza come Amaterasu (consigliato per ora: il codice resta tuo); (b) MIT/Apache (riuso libero);
  (c) GPL (riuso solo restando aperto). In ogni caso i dati SRD restano CC-BY-4.0.

## 10. Accessibilità
- ✅ Etichette per i lettori di schermo su pulsanti e icone (un test controlla ogni `IconButton`); Lexend; daltonismo
  (4 tavolozze); alto contrasto; Riduci animazioni; testo fino al 130%.
- 🟡 Tester del daltonismo con simboli (richiesto il 04/12) e "ogni colore ha un simbolo" sulle voci del compendio (quando ci saranno).

## 11. Note
- Regolamento macchine 2027: non riguarda Atlas. Cyber Resilience Act: tocca poco finché l'app resta gratuita e per il gruppo.
- Firme C2PA ("fatto con Claude") nei file grafici: la regola "niente AI" riguarda le funzioni dell'app, non è un blocco.
