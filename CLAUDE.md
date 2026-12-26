# CLAUDE.md — AtlasLantern

Istruzioni fisse per chi lavora sul progetto (Claude incluso). Ripartenza dopo un'interruzione: **"Riprendi da docs/PROGRESS.md"**.

## Cos'è
App + web app per creare e gestire personaggi e campagne di D&D. Edizione di riferimento: **D&D 2024**. Flutter + Firebase (progetto `atlaslantern-533e8`). Repository: github.com/atlaslanternproject/AtlasLantern.
Decisioni prese: `docs/decisioni/`. Stato attuale: `docs/audit/`.
**Frase guida** (Q10): "la migliore app per giocare D&D 2024 al tavolo fisico, dal telefono, in italiano, offline, chiara e affidabile". Gioco dal vivo al centro; niente tavolo virtuale completo, abbonamenti, negozio; solo regole 2024.

## CONTENUTI E LICENZE (obbligatoria, Q9)
- Repository, sito e asset dell'app sono PUBBLICI: dentro va **solo contenuto SRD 5.2** (CC-BY-4.0, attribuzione nei Crediti).
- Contenuti fuori SRD: solo nel **pacchetto privato** su Firebase Storage (lista del gruppo), mai nel repository, negli asset o su Hosting. Ogni voce ha `source` (`srd52`/`privato`/`homebrew`); i pacchetti si generano con `tool/build_compendium.dart`, mai a mano.
- Motore delle regole in `lib/rules/` (Dart puro, un file per concetto, risultati spiegati, il DM può correggere). Ogni regola verificata sul testo SRD 5.2 prima del codice.

## REGOLA FONDAMENTALE: ROLEPLAY E NIENTE AI (obbligatoria)
- L'app aiuta il tavolo, non lo sostituisce. Se una funzione rischia di sostituire o intralciare il roleplaying: **FERMARSI e segnalarlo** prima di procedere.
- Niente AI e strumenti di AI: niente immagini generate, niente chat, narrazione o testi di gioco generati. Tutta la logica è codice tradizionale (regole, calcoli, database).
- Da bloccare o segnalare: descrizioni/dialoghi scritti dall'app al posto dei giocatori, decisioni prese al posto del DM, suggerimenti su cosa dire o fare in gioco, generatori di immagini o storie.
- Ammesso: testi fissi scritti a mano, calcoli e controlli delle regole, strumenti controllati dal DM.
- **Il DM ha l'ultima parola**: l'app avvisa, il DM decide.

## Chi fa cosa
- Il proprietario è principiante con Flutter e Firebase. Claude fa le modifiche e spiega in breve cosa ha fatto e perché. Italiano semplice, un passo alla volta.
- Nessuna supposizione presentata come certezza: se un dato non è nel repository → "DA VERIFICARE".
- Se ci sono più strade: opzioni con pro e contro + consiglio. Se la richiesta non è chiara: chiedere prima.

## Regole fisse
1. **Valutare prima di modificare**: controllare se esiste già. In `docs/PROGRESS.md` valutazione in 3 righe: esiste già? modificarlo, estrarlo in un MODULO CONDIVISO o unificarlo in un MODULO UNICO? cosa tocca e quali test servono. Riusare sempre in modo identico, mai varianti nuove.
2. **Codice manutenibile**: file piccoli (meno di ~200 righe), ripetizioni in moduli dedicati. Ogni file Dart con intestazione in italiano (cosa fa) e commenti sulle righe da cambiare se qualcosa non va. Spostare/riordinare file solo se la funzionalità non cambia e dopo approvazione.
3. **Testi** sempre nei file di traduzione (IT ora, EN dopo). **Colori e stili** solo dai token del tema, mai scritti a mano.
4. **Moduli approvati**: non cambiare funzioni, dati o regole oltre quanto richiesto. L'aspetto cambia solo dopo ok su una tabella di coerenza. Se serve toccarli: fermarsi e chiedere.
5. **Uniformità**: stesse sezioni, stesso stile, stessi componenti. A fine lavoro audit di uniformità anche sui moduli approvati.
   **Telefono, tablet e computer**: ogni pagina si adatta ai tre formati con le stesse misure (soglie, margini, larghezze massime), prese da un solo file: `lib/core/theme/atlas_layout.dart`. Mai misure di pagina scritte a mano.
   **Fluidità** (08/12/2026): ogni animazione e scena deve restare **fluida su un telefono di fascia media** (obiettivo 60 fotogrammi al secondo). Se il dispositivo fatica, la scena si **semplifica da sola** (meno particelle o meno fotogrammi della scena: `style_scenes/scene_governor.dart`), mai scatti dell'interfaccia.
   **Aree toccabili**: ogni elemento che si tocca o si clicca (pulsanti, voci, icone) misura almeno **48×48 px** (AtlasLayout.minTouchTarget), su tutti i formati.
   **Icone delle voci** (26/12/2026): ogni voce senza icona propria mostra l'**icona di riserva** `assets/models/items/fallback.png` (`items_light/fallback.png` nel tema chiaro), mai uno spazio vuoto né l'icona di un'altra voce. Un solo posto: `ThemedPictureIcon` (chiara → scura → riserva), anche offline. Eccezioni decise: icona unica delle lingue (LNG000), dati di tiro con l'icona del loro incantesimo, simboli dei tipi di danno, libro per le regole REG.
6. **Separazione** tra dati, regole, logica di gioco, interfaccia e persistenza. Nessuna regola di gioco nei widget. Identificativi stabili indipendenti dalla lingua (es. `fireball`). **Originali del compendio mai modificati: solo istanze** (riferimento all'originale + modifiche). Anche i personaggi: personaggio base + istanza per campagna. Gli aggiornamenti del catalogo non sovrascrivono mai i dati personali; le correzioni arrivano alle istanze tranne i campi cambiati a mano.
7. **Sicurezza**: nessun segreto, chiave, `.env` o credenziale nel repository (il repository è PUBBLICO). Firebase di AtlasLantern indipendente da altri progetti. Non toccare le regole Firestore senza spiegarne l'impatto.
8. **Costi**: piano Blaze, uso dell'app entro 5 €/mese con avviso di spesa. Nessuna chiamata esterna in cicli o per ogni elemento; ogni servizio esterno dichiarato in `docs/audit/COSTI.md` con limiti e termini d'uso.

## Come si lavora
- Una attività alla volta: analisi → progetto → implementazione → verifica. "Completata" solo dopo i controlli: non basta che la schermata si apra.
- Controlli a ogni passo: `flutter analyze`, `flutter test`, `git diff --check`, più quelli pertinenti.
- Sempre su un branch, **mai su `main`**. Si lavora a **sotto-passi**.
- **Fine di ogni sotto-passo** (solo con i controlli superati: analyze, test, controllo IT/EN delle traduzioni, `git diff --check`): Claude, **senza chiedere**, (1) aggiorna la versione in `pubspec.yaml` secondo la regola qui sotto, (2) aggiunge la voce delle Novità in `assets/changelog/changelog.json` in italiano e inglese, (3) fa **il commit**, (4) fa il **push del branch di lavoro** su GitHub (mai `main`), (5) `flutter clean` + `flutter build web --no-web-resources-cdn` (motore grafico servito dal nostro Hosting, niente richieste a Google: decisione del 04/12/2026; il `clean` evita che una cache vecchia lasci fuori la parte web di una libreria nuova: è successo il 02/12/2026 con il ritratto) e **pubblica il sito** (`firebase deploy --only hosting`, solo Hosting). Poi scrive le prove da fare sul sito e si ferma.
- **Solo con autorizzazione esplicita del proprietario**: l'unione in `main` (dopo le prove) e la pubblicazione delle regole Firestore/Storage (prima: spiegazione dell'impatto e prova sull'emulatore). Anche tag e push di `main` solo con ok.
- **Regola delle versioni** `MAGGIORE.MINORE.CORREZIONE+BUILD` (unica fonte: `pubspec.yaml`; l'app la legge da lì): sotto-passo con **funzioni nuove** → MINORE +1 e CORREZIONE a 0; **pulizie, correzioni, ritocchi e riordini** (anche come sotto-passo intero) → solo CORREZIONE +1 (es. 0.23.0 → 0.23.1; regola del 03/12/2026: la v0.22 "pulizia" andava come correzione); BUILD +1 a **ogni** nuova versione (non torna mai indietro: serve ad Android); MAGGIORE resta 0 fino alla prima versione data al gruppo (lo decide il proprietario). Fase "versione 1" (Q10): dopo le impostazioni approvate si lavora per la v1 (personaggi + compendio + dadi); **1.0.0** solo quando le tre parti sono pronte e provate con il gruppo.
- **Errori** (Q10): ogni errore dice perché è successo e come risolverlo, nel riquadro comune (`AtlasErrorBox`); se un calcolo si rompe il resto resta usabile. Prima di ogni pubblicazione gira la **prova fissa "Lucien"** (`test/regression/lucien_test.dart`).
- **Verifiche che può fare solo il proprietario** (console, zone, impostazioni del suo account): Claude non si ferma. Le chiede **in una riga alla fine del resoconto**, intanto continua con tutto il resto lasciando la parte che ne dipende **"in arrivo" o spenta**, e la completa appena arriva la risposta.
- **Fermarsi davvero solo per**: rischio per i dati o la sicurezza; controlli che falliscono e non si riescono a sistemare; decisioni che cambiano qualcosa di già approvato.
- A fine tappa: massimo 8 prove da fare in `docs/PROGRESS.md`. Riepiloghi brevi, dettagli a richiesta.
- **FAQ**: a ogni tappa si aggiungono le domande nuove in Impostazioni > Informazioni > Domande frequenti (testi IT/EN `faqQn`/`faqAn` + una riga in `faq_page.dart`).
- Indicare sempre quale file si modifica e perché. Avvisare prima delle modifiche rischiose.

## Amaterasu Trip
L'altro progetto del proprietario (`Documents\Progetti\AmaterasuTrip`) è **SEMPRE E SOLO IN LETTURA**: si studiano e si riscrivono qui le soluzioni (vedi `docs/decisioni/DA-AMATERASU.md`), mai modificare i suoi file né copiarne chiavi o configurazioni Firebase.

## Non fare ora
Homebrew (solo predisporre i dati), motore universale, altri dadi prima dell'ok sul D20, nuove dipendenze senza motivo, riscritture di interi moduli.

## Cartelle sul computer
`Documents\Progetti\AtlasLantern_v2\app` = questo repository. `Documents\Progetti\AtlasLantern_v2\risorse` = materiale fuori da Git (database originale, grafica, DiceMaker: **DiceMaker non va mai nel repository**, la sua licenza vieta di ridistribuirlo). Le cartelle stavano sul Desktop fino al 22/12/2026, poi sono state spostate in `Documents\Progetti`; la vecchia `Desktop\AtlasLantern` non esiste più.
