# PROGRESS — diario dei lavori AtlasLantern

Ripartenza: leggere prima `CLAUDE.md`, poi l'ultima tappa qui sotto.

## Stato attuale
- **01/12/2026 — NUOVO ORDINE DI LAVORO e passaggio dalla chat: leggere `docs/decisioni/PASSAGGIO-2026-12-01.md`** (impostazioni → compendio con motore delle regole → resto; icone create in `assets/models/items/`; percorso Flutter di VS Code da correggere). Prevale su "Prossima tappa proposta" qui sotto.
- Branch di lavoro: `setup/base-lavoro` (da `main`, commit `d3cd794`).
- **PROGETTO IN PAUSA dal 24/11/2026**: il proprietario chiude prima Amaterasu Trip. Si riparte dal Passo 1 (meglio dall'estensione Claude di VS Code).
- Ancora da verificare: dadi 3D e carosello sul web dopo la correzione di `web/index.html` (canale "prova" lasciato scadere il 01/12/2026; si verifica alla prossima pubblicazione).
- Tappa completata: **Passo 0 — Preparazione** (solo documenti, nessun codice).
- Tappa completata: **Audit completo 01/12** → `docs/audit/AUDIT-2026-12-01.md` (da approvare).
- **Prossima tappa: Passo 1 — Sicurezza** (elenco S1–S13 nel §7 dell'audit). Poi localizzazione, uniformità.

## Ripresa del 01/12/2026
Fatto:
- Percorso di Flutter in VS Code corretto (impostazioni utente, fuori dal repository): ora `C:\Users\UTENTE\flutter`.
- Controlli: `flutter analyze` nessun problema; `flutter test` 1 test fallito (lo stesso del 24/11); `git diff --check` ok.
- Anteprime delle icone spostate da `assets/models/items/Claude outputs/` a `risorse\anteprime_icone\` (fuori dal repository).
- `.firebase/` (cache del deploy) aggiunto a `.gitignore`. Ripristinati i 7 file `generated_plugin...` (cambiavano solo i fine riga).
- Icone: 348 PNG (non 376), nessun SVG residuo.
- Sito di prova: lasciato scadere (decisione del proprietario).

**Ordine deciso dal proprietario (01/12):** 1) audit completo → 2) Passo 1 sicurezza → 3) localizzazione → 4) uniformità → poi impostazioni → **Riordino dadi** → compendio, come da passaggio.

**Riordino dadi (prima del compendio, da approvare quando ci si arriva):** regole dei dadi in una sola copia che usa lo stampo `DiceRules` (oggi 3 copie, una dentro un widget: audit 01/12 §6.3), **senza cambiare funzionamento né aspetto**. Serve da modello per il motore delle regole del compendio.

## Tappa — Audit completo (01/12/2026)
Valutazione: esiste già? sì, `AUDIT.md` del 24/11 → resta come storico, il nuovo rapporto è un file separato. Tocca solo `docs/`. Test: nessun codice cambiato; `flutter analyze` ok, `flutter test` 1 fallito (come prima).

Risultati principali:
- Il login con username è **rotto** con le regole attuali (la ricerca dell'email viene rifiutata) e l'errore non si vede a schermo. Va tolto (Decisione A).
- Username: il doppio nome è già bloccato dalle regole; restano scritture non atomiche, nessun controllo del formato, infiniti nomi per utente.
- Router: legge ancora Firestore a ogni pagina; logica doppia con `AuthGate`.
- Email e UID finiscono nei log.
- Le regole dei dadi esistono in 3 copie; lo "stampo" `DiceRules`, indicato come modello del motore delle regole, non è usato.
- ~111 testi nel codice, 80 colori fuori tema, 87 file senza intestazione, 3 file sopra le 200 righe, 21 file vuoti, 16 mai usati.

Prove per il proprietario (max 8):
1. In console Firebase → Firestore → Regole: il testo è uguale a `firestore.rules`?
2. Leggi il §7 di `docs/audit/AUDIT-2026-12-01.md`: le priorità ti tornano?
3. Decidi il tono dei messaggi: stile "taverna" (pergamena, corvo) ovunque o testi semplici?
4. (Facoltativa) Sul telefono prova ad accedere scrivendo l'username invece dell'email: atteso nessun accesso e nessun messaggio.

## Roadmap (da docs/audit/AUDIT.md, approvata solo il passo 0)
0. Preparazione: cartella nuova, branch, CLAUDE.md, docs, controlli di partenza.
1. Sicurezza e basi: privacy login con username, creazione username sicura, regole Firestore nel repository, router senza letture continue, pulizia doppioni.
2. Fondamenta: traduzioni IT/EN, tema completo (tipografia, oro), colori solo da token, intestazioni nei file.
3. Web pubblicabile: build web, Google Sign-In web, registrazione con invito, Firebase Hosting (deploy solo con ok), installabile dal browser.
4. Catalogo: schema definitivo, conversione foglio Google + database, caricamento offline su Android e web.
5. Compendio v1 (Manuale del Giocatore 2024) → Personaggi (base + istanze) → dadi completi → campagne (v2).

---

## Fuori tappa — Primo sito di prova (24/11/2026)
- Regole Firestore aperte (`allow read, write: if true`) sostituite dal proprietario in console con quelle di `firestore.rules`. Decisione A: si entra con email o Google; l'username è solo il nome visibile (il login con username va tolto dal codice nel Passo 1).
- Aggiunti `.firebaserc`, `firebase.json` (Hosting + regole), `firestore.rules`.
- `flutter build web` ok. Pubblicato SOLO il canale di prova: https://atlaslantern-533e8--prova-g8iaxduu.web.app (scade il 01/12/2026). Il sito principale non è stato toccato.
- Risultati: login Google NON funziona sul web (atteso: manca la configurazione web). Dadi 3D e carosello dei dadi NON funzionano sul web.
- Causa dadi trovata: `model_viewer_plus` sul web richiede uno script in `web/index.html`, che mancava. Aggiunto (1 riga). Da ricostruire e ripubblicare sul canale di prova per verificare.

## Tappa 0 — Preparazione (24/11/2026)
Valutazione:
- Esiste già? No: nessun CLAUDE.md né cartella docs nel repository.
- Scelta: nuovi file di sola documentazione, nessun modulo toccato.
- Tocca: solo `CLAUDE.md` e `docs/`. Test: nessuno (nessun codice cambiato).

Fatto:
- Creata `Desktop\AtlasLantern_v2` (copia, la vecchia cartella è intatta): `app` = clone da GitHub, `risorse` = database, grafica, strumenti.
- Creato il branch `setup/base-lavoro`.
- Aggiunti: `CLAUDE.md`, `docs/PROGRESS.md`, `docs/audit/AUDIT.md`, `docs/audit/INVENTARIO-UI.md`, `docs/audit/COSTI.md`, `docs/decisioni/` (questionari, note mockup).

Da fare per chiudere la tappa:
- [x] Il proprietario controlla i documenti (approvati).
- [x] Commit `c9aceff` sul branch `setup/base-lavoro` (non ancora inviato a GitHub).
- [x] Vecchia cartella `Desktop\AtlasLantern` cancellata (nel Cestino: svuotarlo dopo il primo `flutter run` riuscito da AtlasLantern_v2).
- [x] Controlli di partenza (24/11/2026), vedi sotto.

Controlli di partenza (riferimento per le modifiche future):
- `flutter pub get`: ok. 67 librerie hanno versioni più nuove non compatibili con i vincoli attuali: NON aggiornare ora (eventuale aggiornamento = tappa dedicata).
- `flutter analyze`: **No issues found** (17,5 s).
- `flutter test`: **1 test, fallito** (atteso). Cause: il test avvia l'app senza Firebase (`[core/no-app] No Firebase App`) dentro il router, e cerca un testo "AtlasLantern" che non è a schermo. Da sistemare nel Passo 1 (test che non dipendono da Firebase).

Prove per il proprietario (max 8):
1. Apri `AtlasLantern_v2\app\CLAUDE.md`: le regole sono quelle che vuoi?
2. Apri `docs\audit\AUDIT.md`: lo stato descritto corrisponde a quello che ricordi?
3. In PowerShell, dentro `AtlasLantern_v2\app`: `git status` deve mostrare solo i file nuovi (CLAUDE.md e docs).
4. La vecchia cartella `Desktop\AtlasLantern` è ancora tutta lì.
