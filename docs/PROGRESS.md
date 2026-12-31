# PROGRESS — diario dei lavori AtlasLantern

Ripartenza: leggere prima `CLAUDE.md`, poi l'ultima tappa qui sotto.

## Stato attuale
- **04/12/2026 — SCALETTA AGGIORNATA (prevale sulle roadmap più vecchie qui sotto):** Uniformità (fatta) → 2. Riordino dadi (fatto) → 2b. Impostazioni complete (in corso: correzioni delle prove del 04/12) → 3. Normative → 4. Progetto database → 5. Motore di base → 6. Struttura del compendio → 7. Contenuti dal basso verso l'alto → personaggi. Stato in parole semplici: `docs/manuale/STATO-DEL-PROGETTO.md`; manuale `docs/manuale/MANUALE.md`; guida di stile `docs/manuale/GUIDA-STILE.md`; decisioni del Questionario 7: `docs/decisioni/QUESTIONARIO-7.md`.
- **01/12/2026 — NUOVO ORDINE DI LAVORO e passaggio dalla chat: leggere `docs/decisioni/PASSAGGIO-2026-12-01.md`** (impostazioni → compendio con motore delle regole → resto; icone create in `assets/models/items/`; percorso Flutter di VS Code da correggere). Prevale su "Prossima tappa proposta" qui sotto.
- Branch di lavoro: `setup/base-lavoro` (da `main`, commit `d3cd794`).
- **PROGETTO IN PAUSA dal 24/11/2026**: il proprietario chiude prima Amaterasu Trip. Si riparte dal Passo 1 (meglio dall'estensione Claude di VS Code).
- Ancora da verificare: dadi 3D e carosello sul web dopo la correzione di `web/index.html` (canale "prova" lasciato scadere il 01/12/2026; si verifica alla prossima pubblicazione).
- Tappa completata: **Passo 0 — Preparazione** (solo documenti, nessun codice).
- Tappa completata: **Audit completo 01/12** → `docs/audit/AUDIT-2026-12-01.md` (da approvare).
- **Passo 1 — Sicurezza: chiuso e unito in `main`** (push del 01/12, `276836a`); regole Firestore pubblicate; sito https://atlaslantern.web.app. Restano a bassa priorità S10, S12, S13 e la prova con l'APK.
- **Cambio di piano (01/12):** la Localizzazione si fa **insieme alle Impostazioni**. Branch `feat/impostazioni-localizzazione`. Report `docs/audit/IMPOSTAZIONI-L10N-2026-12-01.md`; **decisioni del proprietario in `docs/decisioni/QUESTIONARIO-4.md`** (prevalgono: struttura come Amaterasu, 9 sotto-passi).
- **Nuova regola (CLAUDE.md, 01/12):** a fine sotto-passo con i controlli ok → versione + Novità IT/EN + commit automatico; push, unione in `main` e pubblicazioni solo con ok.
- **Tappa Impostazioni + Localizzazione: sotto-passi 1–9 completati** (02/12/2026, v0.11.0+10, branch `feat/impostazioni-localizzazione`, NON unito in `main`). Report finale e prove (8, tutte insieme, **da fare**): `docs/audit/REPORT-IMPOSTAZIONI-L10N.md`. In attesa del proprietario: prove sul sito, palette chiara, regole S13, attivazione di Storage, informativa, rilettura dell'inglese, unione in `main`.

## Tappa Impostazioni + Localizzazione — Sotto-passo 1: struttura l10n + pagina Lingua (01/12/2026, v0.3.0+2)
Valutazione:
- Esiste già? No l10n; esiste il salvataggio sul dispositivo (`LocalSettingsStorage`) → **riusato** per la lingua; esistono `AtlasSettingsHeader` e lo schema della sottopagina Gameplay → **riusati** uguali.
- Moduli condivisi nuovi: `context.l10n` (`lib/core/l10n/`), `SettingsOptionTile` (riga di scelta, la useranno anche testo/tema/unità).
- Tocca: avvio (`main.dart`), `app.dart`, router, pagina Impostazioni (una riga). Test: chiavi IT/EN, Novità, lingua (valori, salvataggio, pagina).

Fatto:
- Librerie approvate: `flutter_localizations`, `intl`. `l10n.yaml` (riferimento **inglese**, `nullable-getter: false`), testi in `lib/l10n/app_en.arb` / `app_it.arb` con prefisso di zona (`common…`, `settings…`, `language…`), tono fantasy.
- Pagina **Impostazioni > Lingua** (`language_settings_page.dart`, come Amaterasu: elenco + Conferma), solo Italiano ed English; lingua salvata sul dispositivo (`app_language`) e **letta prima di aprire l'app** (`main.dart`).
- Versione: unica fonte `pubspec.yaml` (`0.3.0+2`); tolta la versione `0.0.0` da `AppConstants`. Novità in `assets/changelog/changelog.json` (IT/EN; la pagina che le mostra arriva nel sotto-passo 3).
- Controlli automatici dentro `flutter test`: `l10n_keys_test.dart` (IT/EN uguali), `changelog_test.dart` (versione ↔ Novità), `language_test.dart`.
- Controlli: `flutter analyze` ok, `flutter test` **26/26**, `flutter build web` ok, `git diff --check` ok.
- Nuova regola applicata (01/12): commit `eb97abf` + `cb9a557` (regola in CLAUDE.md), **push del branch** `feat/impostazioni-localizzazione` su GitHub, **sito pubblicato** (solo Hosting) con la v0.3.0+2 (verificato `version.json`). Nota: Firebase tiene in cache alcuni file fino a 1 ora → per le prove ricaricare con Ctrl+F5 o usare l'incognito. Proposta futura: intestazioni "no-cache" per `index.html`/`version.json` in `firebase.json`.
- Nota: per ora solo i testi nuovi sono tradotti; gli altri ~111 restano in italiano fino al sotto-passo 9 (cambiando lingua, il resto dell'app resta in italiano: è atteso).

Prove per il proprietario (sotto-passo 1) — sul sito https://atlaslantern.web.app (Ctrl+F5 o incognito):
1. Impostazioni → riga **Lingua** → si apre la pagina con Italiano ed English.
2. Scegli English → Confirm: titolo e pulsante diventano in inglese, compare "Language changed: the scrolls have been rewritten.".
3. Chiudi e riapri l'app: si apre già in inglese (pagina Lingua in inglese, senza scatto).
4. Torna a Italiano: tutto torna in italiano.
5. Rileggi i testi inglesi (tono fantasy) in `lib/l10n/app_en.arb`.

## Sotto-passo 2: scheletro delle impostazioni come Amaterasu + "in arrivo" + cache del sito (01/12/2026, v0.4.0+3)
Valutazione:
- Esiste già? Sì: pagina Impostazioni a sezioni, sottopagina Gameplay (+ doppione), `SettingsSection`/`SettingsTitle`, `AtlasSettingsHeader`, `LogoutButton`, `AboutModule` → **modificati/riusati**; doppione e file vuoti **tolti** (decisione Questionario 4).
- Moduli condivisi nuovi: `AtlasSettingsCard` (card come `AmaterasuSettingsCard`: apre, "in arrivo" o si espande), `showComingSoon` (unico "Funzionalità in arrivo"), `SettingsSubpage` (base di tutte le sottopagine), `settings_routes.dart`.
- Tocca: menu Impostazioni, 7 sottopagine, router, pulsante Discord, `firebase.json` (cache). Test: menu, "in arrivo", apertura sottopagina, regola della cache.

Fatto:
- **Menu a card come Amaterasu**: Account, Profilo, Lingua, Aspetto, Gameplay, Notifiche, Dati e privacy, Informazioni; logout in fondo. Ogni card apre la sua sottopagina (`/settings/...`); Notifiche: "Le notifiche arriveranno con le campagne." (nessuna pagina).
- **Sottopagine**: Account (Email, Password, Account collegati, Sessione, Elimina), Profilo (Username, Ritratto), Lingua (ora sulla base comune), Aspetto (Tema, Dimensione del testo, Lexend, Riduci animazioni), Gameplay (modalità di lancio, scelta e test dei dadi **invariati** + Unità, Suoni, Vibrazione, Principiante), Dati e privacy (Informativa, Backup, Importa), Informazioni (righe attuali, rifatte nel sotto-passo 3).
- **"Funzionalità in arrivo"**: un solo componente (`lib/core/widgets/feedback/coming_soon.dart`); usato dalle voci non pronte (icona a clessidra) e dal pulsante Discord. Le voci dei prossimi sotto-passi (3–8) per ora sono "in arrivo"; restano "in arrivo" in modo stabile: Riduci animazioni, Unità, Suoni, Vibrazione, Principiante, Notifiche, Backup, Importa, Discord.
- **Tolti**: `gameplay_page.dart` (doppione mai usato) e 8 file vuoti delle impostazioni (`models/app_settings.dart`, `account_module`, `appearance_module`, `theme_selector`, `gameplay/dice/*` ×3, `measurement_selector`). La rotta doppia era già stata tolta nel Passo 1. I file vuoti dei **dadi** e `atlas_typography.dart` restano (Riordino dadi / sotto-passo 5).
- **Cache del sito** (`firebase.json`, `headers`): pagina principale e codice (`html, js, mjs, json, wasm`) `no-cache` = ricontrollati a ogni apertura (se non cambiano, il controllo è velocissimo); immagini, font, modelli 3D in cache 7 giorni (se si sostituisce un'immagine **con lo stesso nome**, alcuni la vedranno vecchia fino a 7 giorni).
- Testi nuovi tutti in IT/EN (anche "Indietro" dell'intestazione).
- Controlli: `flutter analyze` ok, `flutter test` **31/31**, foto del menu e delle sottopagine (pagina di prova temporanea, poi cancellata).

Prove per il proprietario (sotto-passo 2) — sul sito https://atlaslantern.web.app (**una volta** Ctrl+F5: da questa versione la cache non dovrebbe più servire):
1. Impostazioni: 8 card (Account … Informazioni) con freccia, Notifiche con la clessidra; Logout in fondo.
2. Tocca Notifiche → "Le notifiche arriveranno con le campagne."
3. Apri ogni card: si apre la sua pagina con la freccia indietro; le voci con la clessidra mostrano "Funzionalità in arrivo…".
4. Gameplay: modalità di lancio, "Scegli dado" (carosello a tutto schermo) e test dei dadi funzionano come prima.
5. Lingua → English: menu e sottopagine in inglese (titoli, sottotitoli, "in arrivo").
6. Login: il pulsante Discord mostra "Funzionalità in arrivo" (anche in Registrazione).
7. Dopo la prossima pubblicazione: riaprendo il sito senza Ctrl+F5 si vede subito la versione nuova.

## Ripresa del 01/12/2026
Fatto:
- Percorso di Flutter in VS Code corretto (impostazioni utente, fuori dal repository): ora `C:\Users\UTENTE\flutter`.
- Controlli: `flutter analyze` nessun problema; `flutter test` 1 test fallito (lo stesso del 24/11); `git diff --check` ok.
- Anteprime delle icone spostate da `assets/models/items/Claude outputs/` a `risorse\anteprime_icone\` (fuori dal repository).
- `.firebase/` (cache del deploy) aggiunto a `.gitignore`. Ripristinati i 7 file `generated_plugin...` (cambiavano solo i fine riga).
- Icone: 348 PNG (non 376), nessun SVG residuo.
- Sito di prova: lasciato scadere (decisione del proprietario).

**Ordine deciso dal proprietario (01/12):** 1) audit completo → 2) Passo 1 sicurezza → 3) localizzazione → 4) uniformità → poi impostazioni → **Riordino dadi** → compendio, come da passaggio.

**Prima di dare il link fuori dal gruppo di amici (decisione 01/12):** due tappe dedicate, obbligatorie:
- **App Check** (nuova dipendenza `firebase_app_check`, da approvare in quel momento; si parte in sola osservazione).
- **Inviti**: registrazione solo con invito (decisione dei questionari). Fino ad allora la registrazione resta aperta, il link lo hanno solo il proprietario e gli amici a cui lo dà.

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

## Passo 1 — Sicurezza (01/12/2026, branch `fix/sicurezza-base`)
Valutazione:
- Esiste già? Sì: login, username, router e regole esistono; si **modificano** (niente moduli nuovi paralleli). Nuovi solo i moduli condivisi: regole username e punto unico di accesso.
- Scelte: regole username in `features/profile/domain/username_rules.dart` (unica copia, ripetuta lato server); decisione di accesso in `features/auth/access/access_rules.dart` (funzione pura); `AuthGate` eliminato.
- Tocca: accesso, registrazione, crea username, Google, verifica email, router, avvio, regole Firestore. Test: regole username, accesso alle pagine, avvio senza Firebase.

Fatto (S1–S5):
- S1 Login solo con email; eliminata la ricerca dell'email partendo dall'username. Gestiti `invalid-credential` ed errori non-Auth (prima non si vedevano).
- S2 Username creato con **un'unica operazione** (batch), errori con codice (`UsernameException`), non più confronto sul testo.
- S3 Regole username: 3–20 caratteri, `A-Z a-z 0-9 _`, maiuscole = minuscole, uno per utente. Controllate nell'app (anche **prima** di creare l'account) e nelle regole Firestore preparate.
- S4 Un solo punto decide l'accesso: `accessRedirect` usato dal router. Firestore non viene più letto a ogni pagina: c'è **un solo ascolto** sul profilo. Niente logout nascosto. Rotta doppia tolta. "Rimani connesso" controllato una volta all'avvio (`remember_me_startup.dart`).
- S5 Email, codici utente e username tolti dai log (restano solo codici d'errore).
- In più: pulsante "Riprova" della pagina Google ora funziona; test di avvio sistemato.
- Controlli: `flutter analyze` nessun problema; `flutter test` **11/11 superati**; `git diff --check` ok.

Regole Firestore preparate (`firestore.rules`, NON pubblicate) — impatto:
- Nuovi username devono rispettare il formato; un utente con profilo non può prenotare altri nomi; nome e profilo devono arrivare insieme e coerenti (minuscolo, email dell'account, data del server).
- **La nuova app e le nuove regole vanno insieme**: con le regole attuali in console la nuova app NON riesce a creare l'username (il batch viene rifiutato); con le nuove regole la vecchia app non ci riesce più. Pubblicare le regole quando si prova la nuova app.
- Dati esistenti: non vengono toccati. Username già creati con caratteri ora non ammessi restano validi (le regole valgono solo per le nuove scritture).
- Letture: nessun cambiamento su chi legge cosa. Costi: più bassi (un ascolto invece di una lettura a ogni pagina).

**Prova n. 1 superata (01/12, proprietario):** le regole in console sono identiche a `risorse\firestore-rules-prima.txt` (cambiano solo i commenti). Username esistenti (indicati dal proprietario): `yato`, `atlas` → entrambi rispettano le nuove regole.

Commit S1–S5: `659b4c2`. Regole di prima salvate in `risorse\firestore-rules-prima.txt` (per il confronto con la console).

Prova delle regole sull'emulatore locale (01/12, progetto finto `demo-atlas`, nessun dato reale): **33/33 come atteso**.
- Consentito: creare nome + profilo insieme; nomi di 3 e di 20 caratteri; leggere il proprio profilo; controllare se un nome è libero (con accesso); creare un nome rimasto libero dopo tentativi rifiutati.
- Rifiutato: secondo nome per lo stesso utente; nome già preso (anche con maiuscole diverse); formati non validi (`ab`, 21 caratteri, spazio, accenti, `-`, `.`); minuscolo incoerente; email diversa; data dal telefono; campi in più; nome intestato a un altro; nome senza profilo e profilo senza nome; scritture senza accesso; leggere il profilo altrui; ricerca email per username (vecchio login); modifiche e cancellazioni; altre collezioni.
- Confermato l'impatto: con le **regole di prima** la nuova app viene rifiutata, e un utente può prenotare più nomi.
- Lo script di prova è nella cartella temporanea della sessione (non nel repository): tenerlo nel repository richiede Node/npm come strumento di test (S8, da decidere).

S6 — Errori visibili (fatto, non committato):
- Recupero password: errori sotto il campo (email non valida, troppi tentativi, altro); dialogo spostato in `password_reset_dialog.dart` (`login_card` scende a 185 righe); corretto lo SnackBar che usava il contesto del dialogo già chiuso.
- Pagina di attesa: se il profilo non si legge (es. senza rete) mostra messaggio + "Riprova" + "Esci" invece di restare bloccata.
- Verifica email: errori di rete e "troppi tentativi" visibili.
- **Correzione di un effetto di S4**: il router ora tiene su "Verifica email" e "Crea username" chi non ha finito; aggiunto "Esci" in entrambe le pagine (es. email sbagliata).
- Già fatti in S1–S5: `invalid-credential`, errori non-Auth al login, "Riprova" Google.

Commit S6: `13255b6`.

S8 — Test (fatto, non committato):
- Test Flutter (già in S1–S5): regole username, accesso alle pagine, avvio senza Firebase → `flutter test` 11/11.
- Prove delle regole in `test/firestore_rules/` (fuori dall'app, con `README.md` per lanciarle: `npm install` poi `npm test`). Usano Node/npm + emulatore, progetto finto `demo-atlas`, nessun costo né dato reale. Risultato: **31/31 come atteso**. `node_modules/` escluso da Git.
- Le 2 prove "regole di prima" non sono nello script del repository (servivano una volta sola per l'impatto).

S9 — "Rimani connesso" con Google (fatto, non committato):
- Il pulsante Google della pagina di login salva la scelta della casella prima di aprire Google (prima restava il valore vecchio).
- Lettura unica all'avvio tramite `RememberMeStorage` (già fatto in S4).
- Decisione del proprietario: casella "Rimani connesso" anche nella **registrazione** (email e Google). Fatto con un componente unico `remember_me_checkbox.dart`, usato da login e registrazione (aspetto identico a prima).
- `register_card.dart` sale a 225 righe: da dividere in Uniformità (U5).
- Commit: S8 `9b0c0cc`, S9 `51b8138`, casella registrazione (commit seguente).

Limiti noti / da verificare:
- DA VERIFICARE sul telefono: dopo "Ho verificato" il passaggio automatico alla Home.
- I file `generated_plugin…` cambiano (solo fine riga) a ogni `flutter pub get`: si ripristinano a mano; proposta futura un `.gitattributes`.

Procedura: pubblicare le regole e provare l'app (tutto dal branch `fix/sicurezza-base`)
- A. Controllo: `cd test/firestore_rules` → `npm test` → deve finire con `31/31 come atteso`. **Fatto 01/12: 31/31.**
- B. Pubblicazione (solo con ok): dalla cartella `app`: `firebase deploy --only firestore:rules --project atlaslantern-533e8` (tocca SOLO le regole, non Hosting né dati). **Fatto 01/12 con ok del proprietario: "rules compiled successfully", "released rules", "Deploy complete!". Il `firestore.rules` del branch (ultima modifica nel commit `659b4c2`) è ATTIVO in console.**
- C. Verifica: console → Firestore Database → Regole: data di pubblicazione di oggi e testo uguale a `firestore.rules`.
- D. Sito: https://atlaslantern.web.app (vedi "Sito pubblicato"). Facoltativo, per Google: telefono con "Debug USB", `flutter devices`, poi `flutter run` dalla cartella `app`.
- E. Prove 1–8 qui sotto. Gli account di prova restano nel progetto vero: cancellarli dopo dalla console (Authentication + Firestore `players`/`usernames`).
- Ritorno indietro se qualcosa non va: console → Regole → incollare `risorse\firestore-rules-prima.txt` e pubblicare (oppure cronologia delle versioni a sinistra). Attenzione: con le regole di prima la nuova app non crea l'username.

### Sito pubblicato (01/12/2026, con ok del proprietario)
- `firebase.json`: aggiunto `"site": "atlaslantern"` nella sezione `hosting` → `firebase deploy --only hosting` pubblica sul sito `atlaslantern` invece che sul sito predefinito `atlaslantern-533e8` (quello del vecchio canale di prova). Modifica NON committata.
- `flutter build web` ok (dal branch `fix/sicurezza-base`, commit `42c46ae` + `firebase.json`). Pubblicato: 56 file, "release complete".
- **Indirizzo: https://atlaslantern.web.app** — controllato: pagina, `main.dart.js`, script `model-viewer` e modelli `.glb` dei dadi rispondono (200).
- Il sito contiene il codice di un branch NON ancora unito in `main`.
- Da sapere: il sito è raggiungibile da chiunque abbia l'indirizzo e la registrazione è aperta (niente inviti). Restano da fare prima di diffonderlo: S11 (limitare chiave API e domini, App Check) e U11 (titolo della scheda e manifest dicono ancora `atlaslantern_flutter`).

Risultati prove sul sito (proprietario, 01/12): **tutto ok tranne i dadi 3D** (carosello fermo, dadi invisibili). Google non provato (atteso). Il proprietario ha aggiunto `atlaslantern.web.app` ai domini autorizzati di Authentication.

Correzione dadi sul web (eccezione approvata sul modulo dadi, solo questo):
- Causa: sul web `model_viewer_plus` passa il percorso al browser così com'è; `assets/models/dice/d4.glb` non esiste sul sito → Firebase risponde con `index.html` → errore `"<!DOCTYPE"… is not valid JSON`. Il file vero è in `assets/assets/models/dice/…` (verificato: risponde `model/gltf-binary`).
- `lib/core/dice/3d/dice_3d_viewer.dart`: sul web si aggiunge `assets/` davanti al percorso; **sul telefono la stringa è identica a prima** (nessun telefono collegato al computer: da confermare nella prova sul telefono).
- Refuso `shadow-intensity="1}"`: **non è nel nostro codice**, è nella libreria `model_viewer_plus` 1.10.0 (`html_builder.dart`, riga 311). Noi passiamo `1.0` corretto. Non si corregge da qui: opzioni nel passo "Riordino dadi" (aggiornare la libreria quando sarà corretta, o segnalarlo agli autori). Non toccato.
- DA VERIFICARE: se il carosello ora scorre. Sul web i visualizzatori 3D possono "catturare" il trascinamento del dito/mouse: se il carosello resta fermo, va nel "Riordino dadi".
- **Il resto del modulo dadi resta per il passo "Riordino dadi".**

Carosello "Scegli il dado" sul web (seconda eccezione mirata sul modulo dadi, 01/12):
- Segnalato: pagina vuota al centro (solo titolo, "D4", "Conferma"), carosello fermo. Ipotesi del proprietario: `AnimatedScale`/`Opacity` impediscono di disegnare il 3D sul web.
- Verifica con una pagina di prova temporanea (compilata per il web, aperta in Chrome sul computer, fotografata; poi cancellata): **ipotesi smentita**, il 3D si vede anche dentro `Opacity` 0,45 e `AnimatedScale`, e il carosello si vede (anche aperto con `Navigator.push` come nell'app). La pagina vuota **non si riproduce**: causa più probabile una versione vecchia rimasta nella memoria del browser (DA VERIFICARE: aprire il sito in una finestra in incognito).
- Causa vera dello **scorrimento bloccato** (riprodotta trascinando con il mouse simulato): (1) Flutter di base non fa scorrere le liste col **mouse** (solo dita/touchpad); (2) sopra il dado il trascinamento lo prende il visualizzatore 3D (ruota il dado).
- Soluzione, **solo web** (telefono identico: `kIsWeb`): in `dice_selector_page.dart` scorrimento anche col mouse e dado del carosello che non riceve tocchi (`IgnorePointer`); in `dice_3d_viewer.dart` niente "manina" di suggerimento a ruotare (non si può più ruotare nel carosello web). Aspetto invariato.
- Verificato sulla pagina di prova: col mouse D4 → D6 → D8; col dito in finestra da telefono scorre; dadi visibili, vicini sbiaditi come prima. Sito ricompilato e ripubblicato. `flutter analyze` ok, `flutter test` 11/11.
- Dado di partenza sbagliato (chiesto d20 → D4): **corretto** su richiesta del proprietario (commit `943ec8f`, con test).
- Commit dello scorrimento sul web: `db3993e`.

Carosello adattivo alla larghezza (01/12, richiesta del proprietario; commit `3ebc1ab`):
- Problema: a finestra intera (~1.670 px) si vedeva solo il dado centrale (ogni dado occupava il 55% della larghezza).
- Regole in `lib/core/dice/selector/dice_carousel_layout.dart` (solo calcoli, con test): **telefono < 600 px identico a prima** (55%, dado 150); **tablet 600–1.099 px: 3 dadi**; **computer ≥ 1.100 px: 5 dadi**; grandezza del dado da 140 a 210 (il selezionato ×1,25), più piccola se la finestra è bassa.
- Allargando o stringendo la finestra con la pagina aperta il carosello si ricalcola e resta sullo stesso dado.
- Provato sulla pagina di prova temporanea (poi cancellata) a 390, 820 e 1.670 px, più stringi/riallarga e trascinamento: tutto ok, nessun errore. Foto in `risorse\screenshot-carosello-2026-12-01\`.
- Sito ricompilato e ripubblicato (ok del proprietario). `flutter analyze` ok, `flutter test` 17/17.
- Sul web nel carosello il dado non si può più ruotare a mano (sul telefono sì, come prima).

U11 — Nome e logo sul web (fatto):
- Icone web (scheda del browser e installazione) generate da `assets/icons/atlas_logo.jpeg` con `flutter_launcher_icons` (già nel progetto), configurazione temporanea **solo web**: icone Android/iOS non toccate.
- `web/manifest.json`: nome "AtlasLantern", descrizione in italiano, colori `#071321` (= `AtlasColors.background`, scritto a mano perché il manifest non può leggere i token: se cambia il token, cambiarlo anche qui).
- `web/index.html`: titolo "AtlasLantern", descrizione, nome per iPhone.
- Ricompilato e ripubblicato su https://atlaslantern.web.app (ok del proprietario). Verificato: titolo, manifest, icone, percorso dei dadi.

Login Google sul web (fatto nel codice, NON pubblicato, NON committato):
- `auth_repository.dart`: sul web si usa la finestra popup di Firebase (`signInWithPopup`, con scelta dell'account); sul telefono resta `google_sign_in` (invariato). Al logout sul web non si chiama più `google_sign_in`.
- Non serve un ID client nel codice: bastano il provider Google attivo in Authentication (lo è, funziona su Android) e il dominio autorizzato (aggiunto dal proprietario).
- Se il browser blocca la finestra: messaggio "Il browser ha bloccato la finestra di Google. Premi Riprova." ("Riprova" è un clic, quindi il browser la lascia aprire). Finestra chiusa dall'utente → si torna al login.
- Si prova solo pubblicando (o con `flutter run -d chrome`, che usa `localhost`, già autorizzato di base).

S11 — Prima di dare il link a qualcuno (azioni in console del proprietario, nessuna modifica al codice):
1. **Chiave API del web** (finisce con `…GyLs`, in `lib/firebase_options.dart` sezione `web`): Google Cloud console → progetto `atlaslantern-533e8` → "API e servizi" → "Credenziali" → la chiave con quel finale (di solito "Browser key (auto created by Firebase)") → "Restrizioni dell'applicazione" = **Referrer HTTP (siti web)**, aggiungere **esattamente questi due**: `https://atlaslantern.web.app/*` e `https://atlaslantern-533e8.firebaseapp.com/*`. Il secondo è **indispensabile**: da lì partono la finestra del login Google e le pagine dei link nelle email (verifica e recupero password); senza, quelle funzioni si rompono. Niente localhost né altri siti (decisione del proprietario: non usa più `flutter run` sul web né l'app Windows). **Non** cambiare "Restrizioni API" (rischio di bloccare l'accesso). Impatto accettato: l'app **Windows** usa la stessa chiave e smette di collegarsi. Se dopo il salvataggio il sito non fa entrare: attendere qualche minuto (le modifiche alla chiave non sono immediate), poi riprovare; se ancora no, togliere la restrizione e avvisare.
2. **Domini autorizzati** (Authentication → Impostazioni → Domini autorizzati): tenere `atlaslantern.web.app` e `atlaslantern-533e8.firebaseapp.com` (quest'ultimo serve a Firebase). `localhost` e `atlaslantern-533e8.web.app` si possono togliere. Togliere eventuali altri.
3. **Protezione dall'enumerazione delle email** (Authentication → Impostazioni → "Azioni utente"/"Protezione enumerazione email"): verificare che sia **attiva** (impedisce di scoprire se un'email è registrata).
4. **Avviso di spesa** (COSTI.md: "DA FARE"): Google Cloud console → Fatturazione → Budget e avvisi → budget 5 €/mese con avvisi al 50/90/100%.
5. **Chiave Android** (finisce con `…jKcs`): limitarla a pacchetto + impronta SHA-1 va fatto insieme a S12 (`applicationId` definitivo, oggi `com.example…`), altrimenti va rifatta.
6. **App Check** — DECISO: tappa dedicata prima di dare il link fuori dal gruppo (vedi in alto).
7. **Registrazione** — DECISO: per ora aperta (solo amici con il link); tappa "Inviti" prima di diffondere il link (vedi in alto).
Approvato dal proprietario (01/12): punto 1 con i soli indirizzi del sito; i passi in console li fa lui seguendo questa guida.

Messaggi con la protezione dall'enumerazione attiva (controllo 01/12, NON committato, ma già sul sito):
- Login sbagliato → Firebase dà solo `invalid-credential` → "Nessun avventuriero trovato con queste credenziali." (già chiaro, invariato).
- Recupero password: con email non registrata Firebase non dà errore → messaggio cambiato in "Se l'email è registrata, ti abbiamo inviato una pergamena… Controlla anche lo spam." (prima diceva "Abbiamo inviato", non sempre vero).
- Troppi tentativi di login (`too-many-requests`) → nuovo messaggio "Troppi tentativi. Riprova tra qualche minuto." (prima "Accesso negato").
- Registrazione con email già usata: la protezione non la cambia (`email-already-in-use`, messaggio invariato).

Sul web, cosa non può ancora funzionare o va verificato:
- **Google:** sul sito pubblicato NON funziona ancora; la correzione è pronta nel codice (vedi "Login Google sul web"), da pubblicare con ok.
- **Dadi 3D: DA RIPROVARE** dopo la correzione del percorso (vedi sopra).
- "Rimani connesso": provato dal proprietario, funziona.

Prove del primo giro sul sito (1–8: account esistente, registrazione, username non valido, login con username, Google, "Rimani connesso", logout, senza rete): **superate** tranne i dadi 3D (01/12).

Prove per il proprietario (max 8) — secondo giro, sul sito https://atlaslantern.web.app ricaricato (Ctrl+F5):
1. Scheda del browser: titolo "AtlasLantern" e icona del logo Atlas.
2. "Scegli il dado" (meglio in incognito la prima volta): a finestra intera si vedono 5 dadi, sul telefono il centrale e un pezzo dei vicini come prima; si apre sul dado scelto prima (es. D20).
3. Il carosello scorre col mouse e col dito, anche partendo sopra il dado; allargando/stringendo la finestra si adatta e resta sullo stesso dado.
4. Login Google con un account già registrato → si apre la finestra di Google → Home.
5. Google con un account nuovo → "Crea username" → Home. Se compare "Il browser ha bloccato la finestra", premere Riprova.
6. Chiudere la finestra di Google senza scegliere → si torna al login, senza errori.
7. Dopo i passi S11 in console (attendere qualche minuto): login con email, login Google e link "Password dimenticata?" funzionano ancora.
8. Dal **browser del telefono** (sito): "Scegli il dado" come prima (dado centrale + un pezzo dei vicini), si vede e scorre col dito.
   **DA RIPROVARE con l'app installata quando ci sarà l'APK** (decisione 01/12: oggi non si usa più `flutter run`): dadi, carosello, login Google e "Rimani connesso" sull'app Android, dove il codice segue la strada "non web" (non ancora provata dopo le modifiche del 01/12).
Dopo le prove: cancellare gli account di prova dalla console (Authentication + Firestore `players`/`usernames`).

**Risultato secondo giro (proprietario, 01/12, dopo S11 e cache svuotata): prove 1–8 tutte ok** (login con email, Google, "Password dimenticata?", carosello su computer e browser del telefono). Resta da fare con l'APK la parte "app installata" della prova 8.

**S11 fatto in console dal proprietario (01/12):**
- Chiave del browser limitata ai referrer `https://atlaslantern.web.app/*` e `https://atlaslantern-533e8.firebaseapp.com/*`; "Restrizioni API" non toccate.
- Domini autorizzati sistemati.
- Protezione dall'enumerazione delle email attiva.
- Budget "AtlasLantern - Sicurezza costi": solo progetto `atlaslantern-533e8`, solo avvisi, soglie 50/90/100%. Il budget di AmaterasuTrip (che copre entrambi i progetti) non è stato toccato.
- Restano per dopo: chiave Android con S12, App Check e Inviti (tappe prima di dare il link fuori dal gruppo).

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

## Sotto-passo 3: Informazioni (01/12/2026, v0.5.0+4)
Valutazione: esistevano 3 righe (Versione, Crediti e Licenze non funzionanti) → **sostituite** e tolte (`about/`, `settings_section.dart`, `settings_tile.dart` rimasti senza uso). Nuovi moduli condivisi: `core/changelog/` (Novità + pannello), `features/support/support_email.dart`, `core/licenses/app_licenses.dart`, `core/config/feature_flags.dart` (voci in attesa di ok). Libreria approvata: `url_launcher`.
Fatto: Informazioni come Amaterasu (Versione → pagina Novità; Crediti espandibili; Licenze di Flutter + dadi 3D; Segnala un problema / Suggerisci un'idea via email precompilata a atlaslanternproject@gmail.com, solo versione/build/lingua/piattaforma); pannello "Cosa c'è di nuovo" una volta dopo ogni aggiornamento (mai alla prima installazione). Informativa privacy: pagina pronta, testo in bozza (`docs/decisioni/INFORMATIVA-PRIVACY-BOZZA.md`), voce "in arrivo" fino all'ok. Test: 35/35.

## Sotto-passo 4: Aspetto — Lexend e dimensione del testo (01/12/2026, v0.6.0+5)
Valutazione: non esisteva; modello e salvataggio **come AmaterasuAppearance** (scelte 100/110/120/130 %, `MediaQuery.textScaler` su tutta l'app), salvate sul dispositivo (`appearance.v1`) e lette prima di aprire l'app. Riusati `SettingsOptionTile`, `AtlasSettingsCard` (+ parametro `trailing` per l'interruttore), `LocalSettingsStorage`.
Fatto: carattere Lexend (file 400/700 da Fontsource, licenza SIL OFL 1.1 in `assets/fonts/lexend/OFL.txt`, nessuna libreria) con interruttore; Dimensione del testo apribile sul posto; licenza Lexend in Informazioni > Licenze. Riduci animazioni resta "in arrivo". Test: 38/38.

## Sotto-passo 5: palette chiara, colori nel tema, interruttore del tema (01/12/2026, v0.7.0+6)
Valutazione: esisteva solo `AtlasColors` (statici) + ~80 colori scritti a mano → **modulo unico** `AtlasPalette` (ThemeExtension, `context.atlas.<ruolo>`), con versione scura **identica a prima** e versione chiara **proposta**. Tocca 28 file (anche il modulo dadi approvato: solo i colori, valori scuri invariati). Test: palette scura invariata, contrasto del chiaro, nessun colore scritto a mano.
Fatto: tutti i colori dei widget passano dalla palette (eccezioni: 4 file dei dadi mai usati → Riordino dadi); 5 superfici scure quasi uguali tenute separate (unificazione = proposta per la tabella di coerenza); Aspetto > Tema: Scuro / Chiaro (anteprima), salvato sul dispositivo, letto all'avvio. Oro chiaro scurito a #8C6A10 per il contrasto. Foto di confronto in `risorse\anteprima-tema-2026-12-01\`. Test: 41/41. **Palette chiara DA APPROVARE.**

## Sotto-passo 6: Account senza regole nuove (01/12/2026, v0.8.0+7)
Valutazione: esistevano solo logout (diretto su FirebaseAuth) e lettura dello username (`getUsernameFromUid`, mai usata) → **riusati**; nuovi `domain/account_access.dart` (come `AccountProviderAccess` di Amaterasu), `ChangePasswordForm`, `account_info_rows.dart`, `usernameProvider`. Nessuna regola Firestore toccata (`players` già leggibile dal proprietario).
Fatto: Account → Email con stato di verifica; Password con cambio sul posto (nuovo accesso + nuova password, come Amaterasu; per chi entra solo con Google un avviso) e "Dimenticata?"; Account collegati (email/password, Google) e Sessione (ultimo accesso, creazione) in sola lettura — in Amaterasu sono ancora vuote; Elimina account "in arrivo" (S13). Profilo → username visibile "@nome" (cambio "in arrivo", S13). Logout tramite il controller (prima `FirebaseAuth.signOut` diretto); corretto anche il rischio di usare il contesto del dialogo già chiuso. Test: 45/45.

## Sotto-passo 7: cambio username ed eliminazione dell'account — regole S13 (02/12/2026, v0.9.0+8)
Valutazione: esistevano creazione dell'username (batch) e regole con `update/delete: false` → **estesi** (stesso stile: tutto in un'unica operazione, controlli con `getAfter/existsAfter`). Codice come Amaterasu (nuovo accesso → profilo+nome cancellati insieme → utente cancellato). Tocca `firestore.rules`, `UserRepository`, `AuthRepository`, `AuthController`, Profilo, Account. Test: emulatore + widget.
Fatto: regole S13 in `firestore.rules` (**NON pubblicate**): cambio username solo di `username/usernameLower`, nuovo nome prenotato e vecchio liberato insieme; eliminazione solo del proprio profilo insieme al nome; nessun nome "orfano". Prove sull'emulatore **45/45** (`test/firestore_rules`, 14 casi S13 nuovi). Codice: `changeUsername`, `deleteProfile`, `reauthenticate` (password o Google), `deleteAccount`; dialogo "Cambia username"; sezione "Elimina account" con conferma finale. Le due voci restano **"in arrivo"** (`FeatureFlags.accountRulesPublished = false`) finché le regole non sono approvate e pubblicate. Test Flutter 47/47.

## Sotto-passo 8: ritratto del profilo (02/12/2026, v0.10.0+9)
Valutazione: non esisteva; schema **come Amaterasu** (Storage, un file per utente), con limiti più stretti. Librerie proposte e aggiunte: `firebase_storage` (salvataggio su Cloud Storage) e `image_picker` (scelta dell'immagine e **ridimensionamento prima dell'invio**). Tocca Profilo, eliminazione dell'account, `firebase.json` (sezione storage), prove sull'emulatore.
Fatto: `storage.rules` (**NON pubblicate**; solo `users/{uid}/profile/avatar`, immagine < 1 MB, lettura con accesso) provate sull'emulatore **11/11**; `ProfilePhotoRepository` (scegli, carica, rimuovi, 512 px); sezione Ritratto; con l'eliminazione dell'account si cancella anche la foto; `storage-cors.json` per il sito. Voce **"in arrivo"** (`FeatureFlags.profilePhotoEnabled = false`). Istruzioni per la console: `docs/decisioni/ATTIVARE-STORAGE.md`; COSTI.md aggiornato. Aggiornati anche i file dei plugin per Windows/macOS/Linux (generati, differenze reali). Test Flutter 49/49.

## Sotto-passo 9: spostamento dei testi rimasti nei file di traduzione (02/12/2026, v0.11.0+10)
Valutazione: i ~111 testi dell'audit (in parte già spostati nei sotto-passi 1–8) → **77 chiavi nuove** con prefisso di zona (`common…`, `nav…`, `auth…`, `createUsername…`, `username…`, `googleAuth…`, `loading…`, `verify…`, `logout…`, `dice…`); italiano **identico** a prima (tono fantasy ed emoji compresi), inglese scritto nuovo con lo stesso tono. Tocca 20 file (anche i widget dei dadi: solo i testi). Test: chiavi IT/EN + nuovo controllo "nessun testo scritto a mano".
Fatto: accesso, registrazione, recupero password, verifica email, crea username, accesso Google, attesa, barra in basso e segnaposto della Home, logout, modalità e test dei dadi, scelta del dado; messaggi dell'username con i limiti come segnaposto; `AtlasPasswordField`/`AtlasDivider` con testo predefinito tradotto; un messaggio letto dopo un'attesa spostato prima (avviso dell'analisi). Restano in italiano solo 2 file dei dadi mai usati (Riordino dadi) e il testo legale delle licenze (bilingue). Test 50/50.


## Sotto-passo "Questionario 5": risposte al report (02/12/2026, v0.12.0+11)
Valutazione: tutto su moduli esistenti → **modificati**; nuovi moduli unici `AtlasPopup` (tutti i pop-up) e `ProfileAvatar` (ritratto con riserva). Tocca tema, Profilo/Account, Informazioni, Dati e privacy, 10 punti con pop-up, regole Firestore (pubblicate con ok). Test: pop-up unico, menu, interruttori.
Fatto:
- Decisioni: `docs/decisioni/QUESTIONARIO-5.md`.
- **Tema**: palette chiara approvata; terza scelta "Come il dispositivo"; predefinito Scuro. Le 5 superfici scure si unificano in Uniformità.
- **Regole Firestore S13 pubblicate** (ok del proprietario; prove 45/45 subito prima) → accesi cambio username ed eliminazione dell'account.
- **Informativa** completata (titolare, zona eur3 = Europa, nessuna età minima) e attivata.
- **Crediti e Licenze**: dadi 3D "Dungeons and Dragons Dice Set" di JayDesigns3D, CC BY 4.0, link, "modificati per AtlasLantern (colori e numeri)"; tolto "creati dal proprietario".
- **Pop-up**: un solo componente `lib/core/widgets/feedback/atlas_popup.dart` (card al centro, "Ho capito", si chiude toccando fuori) per in arrivo, conferme, messaggi, moduli (recupero password, cambio username, test dei dadi: solo la cornice), Novità, logout, eliminazione. Nessuna SnackBar/AlertDialog altrove (test).
- **Informazioni da computer**: il contenuto delle card che si aprono occupa tutta la larghezza, allineato a sinistra (`AtlasSettingsCard`: vale per tutte le sottopagine). Verificato con foto a 1.280 px.
- **Ritratto**: come Amaterasu, immagine di riserva `assets/images/profile/avatar_fallback.png` anche se la foto non si carica (`ProfileAvatar`); foto caricata con `no-cache` e memoria svuotata dopo il cambio. Da Amaterasu NON ripreso ora: indirizzo della foto salvato nel profilo Firestore (serve una regola nuova; utile quando le foto saranno negli elenchi). **Ritratto ancora spento**: si accende dopo "Storage attivo" del proprietario (regole Storage: ok già dato).
- Test 52/52.


## Sotto-passo "intestazione fissa" (02/12/2026, v0.13.0+12)
Valutazione: esisteva `AtlasSettingsHeader` (dentro la lista, quindi scorreva via) → **riusato** dentro un nuovo modulo unico `AtlasFixedHeaderPage` (intestazione fissa + contenuto che scorre). Tocca Impostazioni, `SettingsSubpage` (tutte le sottopagine), "Scegli il dado" (solo il titolo; carosello invariato). Test: titolo fermo mentre la lista scorre.
Fatto:
- Intestazione fissa (titolo, sottotitolo, freccia indietro facoltativa) per Impostazioni (senza freccia), tutte le sottopagine e "Scegli il dado" (al posto del titolo grande, con lo sfondo del carosello).
- Icone: `FOR DES COS INT SAG CAR` rinominate dal proprietario in `AST001–AST006` (stesso ordine); elenco aggiornato in `docs/decisioni/PASSAGGIO-2026-12-01.md`.
- **Storage**: lo spazio `atlaslantern-533e8.firebasestorage.app` **esiste** (risposta 403 "Permission denied", non 404) e il nome **coincide** con `firebase_options.dart`; CORS fatto dal proprietario. La **zona NON è stata verificata** da qui (nessun `gcloud`; la lettura con le credenziali di Firebase CLI è stata bloccata dal sistema di permessi, giustamente) → regole di Storage **NON pubblicate** e ritratto **spento** finché il proprietario non conferma la zona in console.
- Test 53/53.


## Sotto-passo "Storage attivo" (02/12/2026, v0.14.0+13)
Valutazione: tutto pronto dal sotto-passo 8 → solo pubblicazione e accensione. Tocca `FeatureFlags`, informativa, documenti. Test: interruttori.
Fatto:
- Zona di Storage **europe-west1 (Belgio)** verificata dal proprietario in Cloud Shell; CORS impostato dal proprietario.
- Regole di Storage riprovate sull'emulatore (11/11) e **pubblicate** (ok già dato): `firebase deploy --only storage`.
- **Ritratto acceso** (`FeatureFlags.profilePhotoEnabled = true`).
- Informativa: zone precise (Firestore eur3 Europa, Storage europe-west1 Belgio).
- **Nuova regola in CLAUDE.md**: verifiche che può fare solo il proprietario → chiederle in una riga a fine resoconto, intanto continuare lasciando quella parte "in arrivo"/spenta; fermarsi solo per rischio dati/sicurezza, controlli falliti non risolvibili, decisioni che cambiano qualcosa di approvato.
- Prossimo: prove del proprietario (6 del report + intestazioni fisse + ritratto), poi unione in `main` con ok.


## Correzione: ritratto sul sito (02/12/2026, v0.14.1+14, branch `fix/ritratto-web`)
Problema (trovato dal proprietario): sul sito il caricamento falliva con MissingPluginException → veniva chiamata la versione "telefono" dei plugin.
Confronto con AmaterasuTrip (sola lettura):
- **Librerie**: identiche (firebase_storage 13.6.1 / firebase_storage_web 3.11.13, image_picker 1.2.4 / image_picker_for_web 3.1.1); nessuna configurazione web in più.
- **Scelta**: Amaterasu sul web apre il picker **direttamente dal clic** (dialogo apposito, nessuna attesa prima); qualità 90, **senza** maxWidth/maxHeight; su telefono anche fotocamera e recupero della foto persa.
- **Invio**: come noi, `readAsBytes` + `putData` (nessun `putFile`, nessun file locale) → adatto al web. Amaterasu usa un nome di file nuovo a ogni caricamento e salva indirizzo e percorso nel profilo Firestore.
- **Errori/annullamento**: scelta annullata = niente; errore = messaggio; limite 5 MB nelle regole.
- **Foto**: `Image.network` con `errorBuilder` → immagine di riserva (già ripreso in v0.12.0).
**Causa vera in Atlas**: non il codice, ma la **cache di compilazione** (`.dart_tool/flutter_build`): il registro dei plugin web dell'app era stato creato prima di aggiungere firebase_storage e image_picker e non era stato rigenerato → nel sito pubblicato i plugin web non venivano registrati (in `main.dart.js` c'era solo il canale "telefono").
Fatto:
- `flutter clean` e ricompilazione: il registro ora contiene FirebaseStorageWeb e ImagePickerPlugin. Da ora `flutter clean` prima di ogni pubblicazione (CLAUDE.md).
- Come Amaterasu: la finestra di scelta parte **subito dal clic** (nessuna attesa prima).
- Rimpicciolimento tenuto (512 px, qualità 80): **funziona nel browser** (image_picker_for_web usa il canvas).
- Log degli errori con **codice e messaggio** (`core/utils/error_description.dart`), non il nome compresso del tipo.
- **Provato in Chrome sul computer** con gli emulatori di Auth e Storage e le regole vere: immagine 2500×2500 da 20,5 MB → inviata ridotta a 792 KB (image/png, no-cache), foto visibile subito; "Rimuovi" → torna il ritratto di riserva e il file sparisce. Nessun errore.
- Nota: una PNG "rumorosa" a 512 px pesa ~0,8 MB, vicina al limite di 1 MB; le foto vere (JPEG) pesano molto meno. Se una PNG supera il limite compare "immagine troppo pesante".
- Test 56/56.


## Sotto-passo: ritaglio delle immagini + permessi (02/12/2026, v0.15.0+15, branch `fix/ritratto-web`)
Prova del ritratto v0.14.1 da parte del proprietario: **da confermare** (risposta lasciata in bianco).
Valutazione (regola 1):
- Esiste già? No: c'era solo la scelta del file dentro il repository del ritratto. Nessun componente di ritaglio.
- Scelta: **MODULO CONDIVISO** unico per tutte le immagini (ritratti, mappe, campagne): `core/media/pick_image_flow.dart` (pop-up + scelta + ritaglio), `core/widgets/media/atlas_image_cropper.dart` (ritaglio), `core/widgets/media/atlas_crop_shape.dart` (forma decisa da chi chiama), `core/media/image_processing.dart` (JPEG 85).
- Tocca: ritratto (repository + sezione), Dati e privacy (card Permessi), rotte, Info.plist iOS, traduzioni. Test: JPEG, dimensioni, peso, dati non validi.
Libreria (nuova): **crop_your_image** 2.0.1 — solo Flutter, uguale su sito e telefono, cerchio e proporzioni fisse già pronti, nessuna configurazione web. Scartata image_cropper: usa le schermate native di Android/iOS e sul web richiede script esterni (Cropper.js) nell'index.html. Più **image** 4.x (solo Dart) per il JPEG qualità 85.
Permessi (studiati da AmaterasuTrip, sola lettura, riscritti qui):
- Amaterasu: nessuna libreria di permessi, si appoggia a image_picker; sul web un pop-up spiega prima e la scelta parte dal clic su "Continua"; se negato solo un errore generico; pagina "Permessi" in privacy (Notifiche, Foto, Posizione).
- Atlas: stesso schema, con in più il messaggio "Permesso negato" + come riattivarlo (Android, iPhone, sito) e la pagina Permessi (galleria, fotocamera, notifiche non usate, posizione non usata, come riattivare).
- **Sito**: nessun permesso da chiedere: il browser apre la sua finestra dei file (sul telefono offre anche la fotocamera). Serve solo che la scelta parta dal clic (fatto).
- **Android**: il selettore foto di sistema e l'app fotocamera non chiedono permessi all'app → nessun permesso aggiunto al manifest (CAMERA non dichiarato apposta: se dichiarato, Android lo esigerebbe).
- **iOS**: aggiunti i testi obbligatori NSPhotoLibraryUsageDescription e NSCameraUsageDescription in Info.plist.
Fatto: ritaglio con griglia, sposta/ingrandisci, Conferma/Annulla; ritratto quadrato mostrato a cerchio, salvato JPEG 512 px qualità 85; contentType sempre image/jpeg.
Verifica: analyze pulito, test 59/59, IT/EN 231/231, `git diff --check` ok. **Provato in Chrome** (pagina di prova temporanea, poi cancellata): pop-up → Galleria → file 19,7 MB 3000×2000 → ritaglio a cerchio, spostamento → Conferma → JPEG 512×512 da 338 KB (immagine "rumore", il caso peggiore).
Da provare sul telefono quando ci sarà l'app installata: fotocamera e permesso negato (sul sito non si possono provare davvero).


## Tappa Uniformità — sotto-passo 1: tabella di coerenza (02/12/2026, v0.16.0+16, branch `feat/uniformita`)
Branch creato da `fix/ritratto-web` (v0.15.0), che **non è ancora unito in main**: serve l'ok esplicito del proprietario.
Valutazione (regola 1):
- Esiste già? In parte: token di spaziature e angoli, palette, componenti unici (pop-up, intestazione fissa, card). Mancano tipografia (file vuoto), misure per tablet e computer, riquadro di errore unico.
- Scelta: **MODULI CONDIVISI** nei token del tema: `atlas_typography.dart`, `atlas_layout.dart` (nuovo), `AtlasErrorBox`. Moduli approvati (dadi, Gameplay) esclusi salvo ok riga per riga.
- Tocca: tema, componenti comuni, pagine di accesso e impostazioni. Test: palette, nessun testo o colore scritto a mano, pop-up uniformi, più quelli nuovi su misure e tipografia.
Fatto: `docs/audit/TABELLA-COERENZA.md` (sezioni A–G e 6 domande). Nuova regola in CLAUDE.md: telefono, tablet e computer con le stesse misure, prese da `lib/core/theme/atlas_layout.dart`.
Trovato: sul sito, su **computer** la pagina di accesso mostra solo l'immagine e il riquadro di login resta sotto, fuori vista; su **tablet** il riquadro è largo quanto lo schermo. Si corregge nel sotto-passo 4 dopo l'ok.
**In attesa**: ok del proprietario sulla tabella, poi i sotto-passi 2–7 di fila e un report unico.


## Uniformità — sotto-passo 2: superfici (02/12/2026, v0.17.0+17)
Valutazione: esiste già (palette) → MODIFICARE la palette, nessun file nuovo. Tocca la palette e i 3 widget che usavano le superfici; test: palette_test.
Fatto (approvato): navBar, dialogSurface e panelSurface diventano un solo ruolo `raisedSurface` (#1B1F2A scuro, #FFFFFF chiaro). Cancellato `diceDialog`, che non era mai usato. `diceStage` resta com'è.
Verifica: analyze pulito, test superati.


## Uniformità — sotto-passo 3: tipografia (02/12/2026, v0.18.0+18)
Valutazione: il file `atlas_typography.dart` esisteva ma era vuoto → riempito come MODULO CONDIVISO (`AtlasText`). Tocca intestazione, pulsante principale, barra di navigazione, accesso, registrazione, verifica email, Google, Crea username e nome del dado. Test: `typography_test.dart`.
Fatto: 7 stili comuni (pageTitle 28, cardTitle 26, button 18, lead 18, body 16, subtitle 14, caption 11) con gli stessi valori di prima. L'unico cambiamento a vista è il titolo di "Crea username", da 22 a 26 (approvato). Nuovo test: nessun `fontSize` scritto a mano fuori dal tema, esclusi i numeri dei dadi (modulo approvato).
Carattere fantasy dei titoli: proposta in `docs/decisioni/CARATTERE-TITOLI.md` con anteprima in `risorse/anteprime_caratteri/anteprima_titoli.png`. Consigliato Cinzel. **Non applicato: aspetta l'ok.**
Verifica: analyze pulito, test 61/61.


## Uniformità — sotto-passo 4: spazi, angoli, misure per telefono/tablet/computer (02/12/2026, v0.19.0+19)
Valutazione: token di spaziature e angoli già esistenti → MODIFICATI (aggiunto `sm2` = 12). Misure di pagina inesistenti → nuovo MODULO CONDIVISO `lib/core/theme/atlas_layout.dart`. Navigazione: la barra in basso esisteva → UNIFICATA in un componente unico `AtlasNavigation`, che sceglie da solo tra barra in basso e barra laterale. Test nuovi: `atlas_layout_test.dart` e `text_scale_test.dart`.
Fatto (approvato):
- `atlas_layout.dart`: soglie 600/1100, margini 16/24/32, moduli max 480, elenchi max 720/840, pop-up 420, immagine d'ingresso max 40% dell'altezza, area toccabile minima 48. Il carosello dei dadi legge le soglie da qui (stessi valori).
- Componenti nuovi: `AtlasEntryPage` (accesso, registrazione, verifica email), `AtlasPageInset` + `AtlasPageList` (titolo ed elenco allineati e centrati), `AtlasNavigation` / `AtlasSideBar` / `atlas_nav_destinations.dart` (voci scritte una volta sola).
- Barra laterale: tablet 112 px (nome sotto l'icona), computer 200 px (icona e nome sulla stessa riga), voce attiva evidenziata.
- Immagini d'ingresso del proprietario (`assets/images/hero/`): accesso (anche verifica email) e registrazione. Sui computer molto larghi l'immagine si ferma a 2,4 volte la sua altezza e sfuma ai lati, così porta e viandante restano interi. Controllato a 390, 820 e 1440 px.
- Spaziature e angoli scritti a mano → token (20→24, 40→32, 12→`sm2`, angoli 12/16→14, 20→24). L'angolo di "Scegli il dado" (28) resta: si decide nel Riordino dadi.
- Regola dei 48 px in CLAUDE.md; nel tema `materialTapTargetSize: padded`.
- Testo al 130% e Lexend: foto su telefono, tablet e computer + test automatico. Trovati e corretti 2 punti deboli: il testo dei pulsanti principali ora si rimpicciolisce invece di sbordare, "Rimani connesso" va a capo.
Cambia a vista: sul telefono i riquadri di accesso e registrazione hanno ora 16 px di margine ai lati (prima toccavano i bordi), come da regola approvata.
Verifica: analyze pulito, test 76/76; foto in Chrome (pagina di prova temporanea, poi tolta dal repository).


## Correzione: accesso con Google dal telefono (02/12/2026, v0.19.1+20, branch `feat/uniformita`)
Problema (segnalato dal proprietario): sul sito da telefono compare "Impossibile completare l'accesso con Google". Da computer: "funziona" secondo il proprietario. Io non posso entrare con un account Google: ho controllato solo fino alla pagina di Google.
Causa probabile: il sito è su `atlaslantern.web.app`, ma il dominio di accesso (authDomain) era `atlaslantern-533e8.firebaseapp.com`. I browser recenti dei telefoni (Safari, Chrome, Firefox) separano i dati tra domini diversi, e lo scambio con Google si perde. In più le finestre popup sui telefoni sono fragili.
Valutazione: l'accesso Google esisteva (auth_repository) → MODIFICATO. Due file nuovi e piccoli: `google_web_mode.dart` (telefono = reindirizzamento, computer = popup; dominio di accesso) e `google_redirect_startup.dart` (ritorno letto all'avvio). Test: `google_web_mode_test.dart`.
Fatto:
- Sito da **telefono**: reindirizzamento alla pagina di Google e ritorno al sito, con dominio di accesso = `atlaslantern.web.app` (il sito risponde già a `/__/auth/handler`, controllato). Sito da **computer**: popup come prima, dominio invariato. App: invariata.
- Il ritorno da Google si legge all'avvio, PRIMA di "Rimani connesso". Altrimenti, con la casella spenta, chi tornava da Google veniva fatto uscire subito (difetto trovato durante il lavoro).
- Gli errori mostrano il codice tecnico (es. `auth/redirect-result-missing`): nella pagina di Google sul computer, nel riquadro di accesso sul telefono.
**Serve un passo in console (solo il proprietario)**: in Google Cloud → API e servizi → Credenziali → client OAuth "Web client (auto created by Google Service)" → "URI di reindirizzamento autorizzati" → aggiungere `https://atlaslantern.web.app/__/auth/handler`. Controllare anche che `atlaslantern.web.app` sia in Firebase → Authentication → Impostazioni → Domini autorizzati.
Verifica: analyze pulito, test superati.


## Uniformità – sotto-passo 5: riquadro di errore unico e "Crea username" (02/12/2026, v0.20.0+21, branch `feat/uniformita`)
Valutazione: gli errori erano disegnati a mano in 4 pagine (accesso, registrazione, verifica email, Google) → estratti in un MODULO CONDIVISO `core/widgets/feedback/atlas_error_box.dart`. "Crea username" riscritta con i componenti dell'accesso; al campo comune `AtlasTextField` aggiunto solo `maxLength` facoltativo. Test: `error_box_test.dart` (+ "crea username" nel test del testo al 130%).
Fatto:
- `AtlasErrorBox`: icona + messaggio (perché + cosa fare) + "Codice: auth/..." selezionabile; versione "avviso" per "Email inviata di nuovo".
- Testi di errore riscritti IT/EN in tono semplice (prima avevano il tono da taverna); tolta la chiave `googleAuthFailedCode` (ora il codice sta nel riquadro) e `createUsernameTitle` (non più usata).
- "Crea username": immagine d'ingresso, riquadro, titolo 26, pulsante principale con attesa, "Esci".
Verifica: analyze pulito, test superati, chiavi IT/EN allineate, `git diff --check` pulito.


## Uniformità – sotto-passo 6: intestazioni e divisione di register_card (02/12/2026, v0.21.0+22, branch `feat/uniformita`)
Valutazione: 58 file senza intestazione (53 contati prima + 5 tra componenti e file da togliere) → aggiunta solo una descrizione (commenti), codice invariato, dadi compresi. `register_card.dart` (204 righe) → modulo nuovo `register_social_footer.dart` (Google, Discord, "Hai già un account?"), comportamento identico. Test: `file_headers_test.dart` controlla che ogni file in lib/ abbia l'intestazione.
Trovato nei dadi (solo annotato nelle intestazioni, non toccato): 13 file vuoti; regole d4–d20 e `dice_engine` non usati; `dice_type_controller.dart` doppione di `dice_type_provider.dart`; `dice_mode_extension.dart` con testi in italiano scritti nel codice; `dice_colors.dart` con colori fuori dal tema; `dice_mode_selector` e `dice_test_section` oltre 200 righe. Tutto per il Riordino dadi.
Verifica: analyze pulito, test superati, `git diff --check` pulito.


## Uniformità – sotto-passo 7: pulizia (02/12/2026, v0.22.0+23, branch `feat/uniformita`)
Valutazione: prima di cancellare ho cercato ogni riferimento nel codice, nei test e nelle cartelle delle piattaforme: nessuno. Analyze e test superati dopo la cancellazione.
Fatto:
- Cancellati `app_constants.dart`, `remember_me_provider.dart`, `firebase_service.dart` (restano nella storia di Git).
- Tolta la libreria `flutter_3d_controller` (i registri dei plugin di Windows/macOS si sono aggiornati da soli). `model_viewer_plus` resta.
- Cancellate le immagini vecchie `assets/branding/banner_login.png` e `banner_home.png` (sostituite dalle immagini d'ingresso nel sotto-passo 4).
- Descrizione nel pubspec: "AtlasLantern: personaggi e campagne di D&D 2024."
- `image_processing.dart`: lo sfondo delle immagini trasparenti prende il colore dal tema (`AtlasColors.background`), stesso colore di prima.
- File dei dadi non toccati.
Verifica: analyze pulito, test superati, `git diff --check` pulito.

## Report finale – tappa Uniformità (sotto-passi 2–7, v0.17.0 → v0.22.0)
Tutto è sul branch `feat/uniformita`, pubblicato sul sito. **Non è unito in `main`**: serve l'ok del proprietario dopo le prove.
Cambiamenti visibili: una sola superficie in rilievo; stili comuni dei testi; margini 16/24/32 e larghezze massime; barra in basso sul telefono e barra laterale su tablet e computer; nuove immagini d'ingresso; errori in un riquadro unico (perché + cosa fare + codice), senza il tono da taverna; "Crea username" come l'accesso; accesso con Google dal telefono con reindirizzamento.
In attesa del proprietario:
- **Carattere dei titoli**: proposta in `docs/decisioni/CARATTERE-TITOLI.md` (consigliato Cinzel), non applicato.
- **Google dal telefono**: aggiungere in Google Cloud → Credenziali → "Web client (auto created by Google Service)" l'URI `https://atlaslantern.web.app/__/auth/handler`.

### Prove da fare (massimo 8)
1. Telefono: accesso con password sbagliata → riquadro con il perché, cosa fare e "Codice: auth/...".
2. Registrazione con campi vuoti e poi con due password diverse → riquadro con il messaggio giusto.
3. Telefono, dopo il passo in console: "Accedi con Google" → si va su Google e si torna dentro l'app.
4. Computer: "Accedi con Google" funziona ancora con la finestra.
5. Account Google nuovo → "Crea username" con lo stesso aspetto dell'accesso; un nome non valido mostra il riquadro di errore.
6. Verifica email: "Reinvia" → riquadro di avviso; "Ho verificato" senza aver aperto il link → riquadro di errore.
7. Tablet e computer: barra laterale con la voce attiva evidenziata; immagini d'ingresso con il soggetto visibile allargando e stringendo la finestra.
8. Impostazioni → Profilo: carica un ritratto PNG trasparente → sfondo scuro come prima.


## Uniformità – carattere dei titoli Cinzel (02/12/2026, v0.23.0+24, branch `feat/uniformita`)
Decisione del proprietario: Cinzel approvato (`docs/decisioni/CARATTERE-TITOLI.md`).
Valutazione: gli stili dei titoli esistono già (`AtlasText.pageTitle`, `cardTitle`) → MODIFICATO il modulo della tipografia con `.withTitleFont(context)`, usato nei 6 punti dove ci sono i titoli. Test: `typography_test.dart` (Cinzel normalmente, Lexend se attivo).
Fatto:
- File Cinzel 400/700 dentro l'app (`assets/fonts/cinzel/`, licenza SIL OFL 1.1): nessuna chiamata a Google mentre si usa l'app, nessun costo.
- Solo i titoli cambiano carattere; il testo normale resta com'è. Con Lexend attivo anche i titoli sono in Lexend.
- Licenza aggiunta in Informazioni → Licenze.
- Nota: anche il nome del dado nella pagina "Scegli il dado" usa lo stile cardTitle, quindi è in Cinzel (cambiato solo lo stile della riga, come da proposta approvata).
Google dal telefono: confermato funzionante dal proprietario (origine e URI aggiunti in console).
Unione in `main`: in attesa dell'esito delle prove 1, 2, 4–8 (non ancora comunicato).
Verifica: analyze pulito, test superati, `git diff --check` pulito.


## Unione in main della tappa Uniformità (03/12/2026)
Prove del proprietario: tutte superate (Google dal telefono compreso). `feat/uniformita` unito in `main` (commit `1b1579d`) e caricato su GitHub, dopo analyze e test su `main`. Il sito aveva già la v0.23.0, identica a `main`.
Nuovo branch di lavoro: `feat/lotto-2026-12-03`.

## Navigazione: barra laterale sempre visibile e scelta in Aspetto (03/12/2026, v0.24.0+25)
Decisione del proprietario: barra laterale approvata; deve restare nelle sottopagine e in "Scegli il dado"; nuova scelta "Navigazione" in Aspetto (solo tablet e computer).
Valutazione: la navigazione era dentro la Home e le sottopagine si aprivano sopra di lei → MODULO CONDIVISO `app/main_shell.dart` (cornice comune, ShellRoute di go_router) che contiene Home, sottopagine e dadi. `AtlasNavigation` MODIFICATO (parametri `mainPage`, `preferSideBar`). Voce scelta in `navIndexProvider`. Test: `main_shell_test.dart`.
Fatto:
- Tablet e computer: barra laterale sempre visibile; nelle sottopagine resta evidenziata "Impostazioni"; toccando una voce da una sottopagina si torna alla pagina principale.
- Telefono: come prima (barra in basso solo sulle pagine principali).
- Aspetto → Navigazione: "Barra laterale" (predefinita) o "Barra in basso"; la card compare solo dove c'è la barra laterale. Salvata sul dispositivo come le altre preferenze di Aspetto.
Verifica: analyze pulito, test superati, screenshot a 1440 e 820 px (sottopagina, "Scegli il dado", barra in basso).


## Icone dell'interfaccia del proprietario (03/12/2026, v0.24.1+26)
Decisione del proprietario: sostituire le icone con quelle in `risorse/grafica/icone_ui/` (nav_* navigazione, set_* card delle impostazioni, set_permessi, set_in_arrivo), colorate dal tema.
Valutazione: le icone erano di Flutter, scritte in ogni card → MODULO CONDIVISO `core/widgets/icons/atlas_icon.dart` (`AtlasIcons` = percorsi, `AtlasIcon` = icona colorata). `AtlasSettingsCard` MODIFICATA (`iconAsset`). Nessuna libreria: si usano i PNG (gli SVG richiederebbero `flutter_svg`, non serve). Test: `atlas_icons_test.dart`.
Fatto: 18 PNG in `assets/icons/ui/`; navigazione (barra in basso e laterale), card del menu Impostazioni, Permessi, Novità, Crediti, Logout e segno "in arrivo". Colori: spente/attive dal tema, anche nel tema chiaro. Le icone dentro le sottopagine (es. Tema, Password) restano quelle di Flutter: non c'erano file per loro.
Regola delle versioni corretta in CLAUDE.md (decisione del 03/12/2026): pulizie, correzioni, ritocchi e riordini → solo CORREZIONE; MINORE solo per funzioni nuove. Applicata da questa versione.
Nota: i file grafici (icone, logo, immagini d'ingresso) contengono la firma "fatto con Claude" (metadati C2PA). La regola "niente AI" riguarda le funzioni dell'app; con la decisione "Claude scrive, io approvo" non è un blocco.
Verifica: analyze pulito, test superati, screenshot tema scuro, chiaro, telefono e computer.


## Carattere Alegreya per i testi (03/12/2026, v0.24.2+27)
Decisione del proprietario: Cinzel per i titoli, Alegreya per tutti gli altri testi, dentro l'app (nessuna chiamata a Google), licenza OFL in Informazioni → Licenze; Lexend prevale sempre.
Valutazione: il carattere dei testi arriva da un solo punto (`app_theme.dart`) → MODIFICATO lì; costante `atlasBodyFont` in `atlas_typography.dart`. Test: `typography_test.dart`.
Fatto:
- Alegreya 400/500/600/700 in `assets/fonts/alegreya/` con la licenza; Lexend (se attivo) vale per tutto, titoli compresi.
- Cifre "allineate" in tutta l'app: Alegreya di serie scrive i numeri all'antica (altezze diverse), meno leggibili in punteggi e dadi.
- Controllo leggibilità: screenshot sul telefono a 100% e 130% e ingrandimento a densità reale (DPR 3) di sottotitoli e voci della barra: leggibili. Misure dei testi invariate.
Uniformità, audit finale: restano 4 errori scritti in rosso semplice (cambio password, eliminazione account, ritratto, reset password): passano al riquadro unico nelle card Account e Profilo (impostazioni complete, 6b). Manifest del sito: con il logo (punto 5).
Verifica: analyze pulito, test superati.


## Riordino dadi – sotto-passo 1: cancellazioni (03/12/2026, v0.24.3+28)
Decisione del proprietario: piano dei 6 punti approvato; punto 3 = A (cancellare regole d4–d20, dice_engine, dice_state); angolo di "Scegli il dado" 24; posizione del pulsante dadi invariata.
Valutazione: ogni file controllato prima (nessuno lo usava); dopo la cancellazione analyze e test superati. Le eccezioni nei test di colori, testi, pop-up e misure sono state tolte: i dadi rispettano le stesse regole del resto dell'app.
Cancellati (restano nella storia di Git): 13 file vuoti; `dice_selector_dialog.dart` (vecchia finestra), `dice_theme.dart`, `dice_colors.dart`, `dice_shadow.dart`, `dice_mode_extension.dart` (testi italiani nel codice), `dice_type_controller.dart` (doppione); regole d4–d20, `dice_engine.dart`, `dice_state.dart` e di conseguenza `rules/dice_rules.dart` (base delle sole regole cancellate). Il numero di facce resta in `dice_service.dart`.
Nota animazioni: critico → il dado brilla; fallimento critico → il dado si rompe. Il messaggio del 03/12 (punto 6b, Gameplay) chiede di farle ORA nel motore dei dadi, rispettando "Riduci animazioni": si fanno nella card Gameplay delle impostazioni complete.
Verifica: analyze pulito, test superati.


## Riordino dadi – sotto-passo 2: misure, divisioni, angolo (03/12/2026, v0.24.4+29)
Valutazione: le misure dei testi dei dadi erano scritte a mano → 3 stili nuovi nel tema (`AtlasText.sectionTitle` 20, `optionTitle` 18, `rollResult` 42, stesse misure di prima). Il numero di facce era scritto in 2 posti → MODULO UNICO `DiceTypeSides.sides` in `dice_type.dart`. Test: `dice_test.dart`, `typography_test.dart`.
Fatto:
- `dice_mode_selector.dart` (222 righe) → + `dice_mode_tile.dart` (la card della singola modalità).
- `dice_test_section.dart` (214 righe) → + `manual_roll_popup.dart` (pop-up del dado fisico).
- Spazi e angoli dei dadi con i token approvati (20→24, 16→14, 12→12, 6→8); angolo del lucchetto in "Scegli il dado" 28→24.
- Note "da riordinare" tolte dalle intestazioni dei dadi; eccezioni dei test tolte.
Posizione del pulsante dadi: invariata. Tutti i file dei dadi sotto le 200 righe.
Verifica: analyze pulito, test superati, screenshot della pagina Gameplay sul telefono (aspetto invariato).


## Logo, nome breve e motto (03/12/2026, v0.24.5+30)
Decisione del proprietario: logo approvato (bussola + lanterna, azzurro con fiamma oro) per icona dell'app (sito, Android, Windows), avvio e intestazione; scritta ATLAS in Cinzel; nome breve "Atlas"; motto nei file di traduzione.
Valutazione: nessun logo nell'app → MODULO CONDIVISO `core/widgets/brand/`: `atlas_emblem_painter.dart` (simbolo disegnato con il codice, stessa geometria dell'SVG, colori dal tema; servirà anche ad AtlasLoader) e `atlas_brand.dart` (`AtlasEmblem`, `AtlasBrand`, `atlasShortName`). Nuovi colori del tema `emblemLine`/`emblemFlame` (scuro = colori del logo; chiaro = scuriti). Test: `brand_test.dart`.
Fatto:
- Icone: create dagli SVG con Chrome (nitide): sito (favicon, 192/512, "maskable" con il simbolo nella zona sicura), Android (icona normale + adattiva con fondo #0B1220), Windows (app_icon.ico) con `flutter_launcher_icons`. iOS: no. Vecchio `atlas_logo.jpeg` tolto.
- Nome "Atlas": titolo della scheda del browser, app installata dal sito, etichetta Android, finestra e descrizione Windows. Il nome completo AtlasLantern resta in manifest, licenze e testi legali.
- Marchio: barra laterale (computer simbolo + ATLAS, tablet simbolo), Home (simbolo grande, ATLAS e motto: la Home è ancora un segnaposto), Informazioni (logo + motto).
- Manifest del sito (U11 dell'audit): nome, nome breve e colori di Atlas.
Verifica: analyze pulito, test superati, screenshot tema scuro e chiaro, telefono, tablet e computer.


### 5b — AtlasLoader e Riduci animazioni (v0.25.0)
- Valutazione: esisteva solo la rotellina di Flutter in 4 punti → MODULO UNICO `lib/core/widgets/brand/atlas_loader.dart` (+ regole in `atlas_loader_look.dart`), riusa AtlasEmblem. Tocca: pulsante principale, ritaglio immagini, accesso Google, pagina di avvio, impostazioni Aspetto, app.dart, web/index.html, avvio Android. Test: `test/atlas_loader_test.dart`.
- Fatto: AtlasLoader (versione B normale, versione A con Riduci animazioni; avanzamento noto/non noto; compare dopo 0,5 s; niente barra). Usato al posto di tutte le rotelline (non c'erano scheletri). "Riduci animazioni" in Aspetto è un interruttore vero, salvato con le altre preferenze; vale anche l'impostazione del dispositivo (app.dart → MediaQuery.disableAnimations). Schermata di avvio del sito (SVG nel file, punte che girano, ferma con prefers-reduced-motion, sparisce al primo disegno) e di Android (sfondo #0B1220 + simbolo; da Android 12 il sistema mostra l'icona).
- Controlli: analyze ok, 104 test ok, diff --check ok.


### 6 — Icone degli incantesimi (v0.25.1)
- Valutazione: non esisteva niente → nuova cartella `assets/icons/spells/` + piccolo modulo `lib/core/widgets/icons/spell_icon.dart` (percorso dall'ID, widget SpellIcon). Nessuna pagina nuova (come chiesto). Test: `test/spell_icons_test.dart`.
- Fatto: estratti i due zip in `risorse/grafica/incantesimi/png` e `/svg` (fuori da Git); copiati i 391 PNG (256×256, CAN001–CAN034 + SPL001–SPL357, nessun buco); registrati in pubspec. Versione solo CORREZIONE: nessuna funzione visibile.
- Nota per il compendio: le icone hanno parti bianche, sul tema chiaro serviranno su un fondo scuro (da decidere con l'aspetto del compendio).
- Controlli: analyze ok, 106 test ok, diff --check ok.


### 6b-0 — Impostazioni: struttura, ricerca e ripristino (v0.26.0)
- Valutazione: menu esistente (settings_page.dart) → modificato, non rifatto. Nuovi moduli piccoli: `settings_search.dart` (indice + filtro), `settings_search_field.dart`, `settings_search_results.dart`, `reset_settings_button.dart`, `provider/settings_reset.dart` (UNICO ripristino), pagina `accessibility_settings_page.dart`. Test: settings_menu_test (ordine, ricerca, ripristino), appearance_test.
- Fatto: ordine Account, Profilo, Lingua, Aspetto, Accessibilità, Gameplay, Notifiche, Dati e privacy, Permessi, Informazioni; in fondo Ripristina ed Esci (rosso, con conferma). Lexend spostato in Accessibilità (stesso dato). Permessi tolto da Dati e privacy. Daltonismo e Alto contrasto "in arrivo" fino al sotto-passo di Accessibilità.
- Manca: icona del proprietario `set_accessibilita` (per ora quella di Flutter).
- Controlli: analyze ok, 109 test ok, diff --check ok; foto telefono e computer ok.


### 6b-1 — Impostazioni > Account (v0.27.0)
- Valutazione: pagina esistente → modificata. Nuovi moduli: `core/format/atlas_formats.dart` (date UNICHE, il formato si sceglierà in Lingua), `auth/data/repositories/account_methods_repository.dart` (cambio email, collega/scollega), widget `change_email_form`, `sign_in_methods_section`, `sign_in_method_row`, `add_password_form`, `account_method_message`. Tolto `account_info_rows.dart` (non più usato) e 5 testi inutili. Test: `test/account_methods_test.dart`.
- Fatto: date in alto; cambio email con verifica al nuovo indirizzo; password + "Dimenticata?"; metodi di accesso con Aggiungi/Rimuovi (mai l'ultimo) e messaggio "appartiene già a un altro profilo Atlas"; eliminazione subito con conferma (già c'era). I 4 errori in rosso semplice ora usano AtlasErrorBox.
- In arrivo (serve la funzione sul server, da pubblicare con ok): Discord ed "Esci da tutti i dispositivi".
- Da ricordare: dopo un cambio email il campo `email` del profilo (players) resta quello vecchio; si sistema con le regole nuove (pacchetto unico da approvare).
- Controlli: analyze ok, 115 test ok, diff --check ok.


### 6b-1b — Funzioni sul server (pronte, NON pubblicate) e Discord nell'app (spento) (v0.27.1)
- Valutazione: non esisteva niente → nuova cartella `functions/` (Node 22, firebase-functions 6, europe-west1, max 2 istanze): `discordAuth` (entrare/collegare/scollegare; collegamenti in `discordLinks/{discordId}`, solo server), `revokeSessions`, `devModeCheck` (solo proprietario con email verificata: nessuna regola Firestore), `cleanupDeletedUser`. Decisioni pure in `src/discord_logic.js`, 6 prove (`npm test`). Nell'app: `discord_oauth.dart`, `discord_start.dart`, `discord_redirect_startup.dart`, `server_functions.dart`, `discord_provider.dart`, `sign_out_all_card.dart`; nuova libreria `cloud_functions`. Test: `test/discord_oauth_test.dart`.
- Interruttore: `FeatureFlags.serverFunctionsPublished = false` → Discord ed "Esci ovunque" restano "in arrivo".
- Segreto: `DISCORD_CLIENT_SECRET` presente in Secret Manager (versione 1 attiva, controllato solo l'elenco versioni, mai il valore).
- Sicurezza: email di Discord già di un profilo Atlas NON collegato → nessuna unione automatica; collegamento già di un altro profilo → errore chiaro; mai togliere l'ultimo metodo; "state" casuale contro i link falsi.
- Android (da fare alla pubblicazione dell'app): indirizzo di ritorno che apra l'app (App Links + assetlinks.json o schema atlas://) registrato anche su Discord.
- npm audit (functions): 8 avvisi "moderate" da `uuid` dentro firebase-admin, parte non usata da noi → nel report Normative.
- Controlli: analyze ok, 120 test ok, prove server 6 ok, diff --check ok.


### 6b-2 — Impostazioni > Profilo (v0.27.2)
- Valutazione: pagina esistente → modificata. Ritaglio stile WhatsApp: esisteva già (atlas_image_cropper.dart) e tutte le immagini passano da pick_image_flow.dart → riusato. Nuovi: `profile_details_repository.dart` (bio), `bio_editor.dart`, `bioProvider`. Test: prove regole 41-54 sull'emulatore.
- Regole Firestore V2 (firestore.rules, NON pubblicate): bio ≤150, email del profilo allineata a quella vera dell'accesso, `players/{uid}/settings/preferences` (solo il proprietario, max 40 voci). Emulatore: 59/59 Firestore + 11/11 Storage come atteso.
- Interruttore `FeatureFlags.accountRulesV2Published = false`: Biografia "in arrivo"; l'eliminazione account cancella anche le impostazioni salvate solo quando le regole V2 sono pubblicate (prima verrebbe bloccata).
- In arrivo: Personaggio principale (con i personaggi), Anteprima del profilo.
- Controlli: analyze ok, 120 test ok, diff --check ok.


### 6b-3 — Impostazioni > Lingua: unità e formato data (v0.28.0)
- Valutazione: pagina Lingua esistente → aggiunta una sezione. Nuovi moduli: `domain/regional_settings.dart`, `provider/regional_provider.dart` (salvataggio regional.v1 letto in main.dart prima dell'avvio + `atlasFormatsProvider`, formattatore UNICO), `regional_settings_section.dart`; `core/format/atlas_formats.dart` esteso con distanze e pesi. Test: `test/regional_test.dart`.
- Fatto: metri/piedi (predefinito m), kg/libbre (predefinito kg), data gg/mm/aaaa (predefinita), mm/dd/yyyy, aaaa-mm-gg; esempi veri nei sottotitoli. Conversione come i manuali italiani: 5 ft = 1,5 m, 1 lb = 0,5 kg. Date dell'Account già dal formattatore unico. Ripristina rimette anche questi. Tolta la voce doppia "Unità di misura" da Gameplay.
- Salvataggio sull'account: con le regole V2 (in attesa di ok); per ora sul dispositivo.
- Controlli: analyze ok, 124 test ok, diff --check ok.


### 6b-4 — Impostazioni > Aspetto (v0.29.0)
- Valutazione: pagina esistente → modificata. Nuovi moduli: `core/widgets/layout/atlas_texture.dart` (texture disegnata dal codice, seme fisso, una volta sola), `core/theme/atlas_texture_kinds.dart` (codici), token `textureInk` nella palette, `settings_preview_card.dart` (anteprima UNICA per Aspetto e Accessibilità). AtlasBackground: texture + modo `fillPage: false`. Test: suite esistente (124 ok).
- Fatto: texture pergamena (predefinita) / pietra / nessuna, salvata con Aspetto e ripristinata con Ripristina; anteprima dal vivo; "Compendio: elenco o griglia" in arrivo. Nessuna scelta del colore d'accento (come deciso).
- Corretto prima della pubblicazione: lo sfondo nell'anteprima chiedeva altezza infinita dentro l'elenco (pagina rotta nei test) → modo fillPage.
- Anteprime per il proprietario: `Desktop/AtlasLantern_v2/risorse/anteprime/` (pergamena scuro/chiaro, pietra scuro/telefono).
- Controlli: analyze ok, 124 test ok, diff --check ok, foto senza errori in console.


### 6b-5 — Impostazioni > Accessibilità (v0.30.0)
- Valutazione: pagina esistente → modificata. Nuovo modulo `core/theme/atlas_palette_adapt.dart` (tavolozze che cambiano SOLO i colori con significato + alto contrasto), `copyWith` completo nella palette, `buildAppTheme(colorVision, highContrast)`. Dati salvati con Aspetto (`colorVision`, `highContrast`), azzerati da Ripristina. Test: nuovo `accessibility_test.dart` + aggiornati 2 test (ora 2 interruttori).
- Fatto: daltonismo (5 scelte), alto contrasto (anche quello del dispositivo, con highContrastTheme), etichette per i lettori di schermo (occhio della password, lucchetto del dado, schede modalità dadi); controllo automatico: ogni IconButton deve avere un tooltip.
- Controllo simboli accanto ai colori: errori (icona di avviso), dado bloccato (lucchetto), scelte (spunta), uscita (icona): già presenti. Il "18" oro dell'anteprima non ha significato.
- Controlli: analyze ok, 131 test ok, diff --check ok, foto (normale, acromatopsia, alto contrasto chiaro) senza errori in console.


### 6b-6 — Impostazioni > Gameplay (v0.31.0)
- Valutazione: modulo dadi approvato → toccato SOLO per le richieste del proprietario. Nuovi moduli UNICI: `core/dice/dice_roll_format.dart` (dettaglio "14 + 5 = 19"), `core/dice/widgets/dice_roll_result_view.dart` + `dice_roll_effects.dart` (risultato, critico/fallimento), `gameplay/dice_roll_action.dart` (rollDice: dado fisico per tiro, vibrazione, storico), `gameplay/confirm_before_apply.dart`, `gameplay_settings.dart` + `gameplay_provider.dart` (gameplay.v1), `roll_history_*` (rollHistory.v1, max 50, solo dispositivo). Dice3DViewer: ora rispetta `autoRotate` (gli altri usi passano false: invariati). Test: nuovo `gameplay_test.dart`.
- Decisioni prese da me (modificabili): animazione predefinita "2D veloce" (leggera su telefono e sito); modificatore di prova da −10 a +20; Ripristina non cancella lo storico. Vibrazione con HapticFeedback di Flutter (nessuna dipendenza nuova; sul sito non vibra).
- La conferma prima di applicare è pronta ma nessuna funzione applica ancora danni: la useranno personaggi e combattimento. Regole opzionali personali, Suoni e Principiante: in arrivo.
- Controlli: analyze ok, 137 test ok, diff --check ok, foto della pagina e di un tiro senza errori in console.


### 6b-7 — Impostazioni > Notifiche (v0.32.0)
- Valutazione: voce "in arrivo" → pagina nuova. Riusati: WhatsNewGate (ora con scelte e controllo al ritorno sulla scheda), pagina Novità. Nuovi: `notification_settings.dart` + `notification_provider.dart` (notifications.v1), `core/update/` (version.json con dart:js_interop, nessuna dipendenza nuova; telefono: niente). COSTI.md aggiornato. Test: nuovo `notifications_test.dart`, 2 test del menu aggiornati.
- Funziona: Novità dopo un aggiornamento (sì/no), Leggi tutte le novità, Nuova versione disponibile (solo sito, max ogni 30 min). In arrivo: notifiche push. Email di sicurezza: restano i modelli di Firebase (email personalizzate: da fare più avanti, serve un dominio/servizio di invio → DA VERIFICARE costi).
- Controlli: analyze ok, 139 test ok, diff --check ok.


### 6b-8 — Impostazioni > Dati e privacy (v0.33.0)
- Valutazione: pagina esistente → modificata. Nuovi moduli: `core/files/save_text_file*.dart` (sito: scaricamento con dart:js_interop; computer: Download; telefono: null → appunti), `settings/data/data_export.dart` (JSON, 1 lettura del profilo solo al tocco), `widgets/data/` (esportazione, dispositivo/cache), `legal_text_page.dart` (pagina UNICA per Informativa e Termini; l'Informativa ora la usa). Riusato `showAtlasConfirm` anche in storico, conferma danni e nuova versione (prima erano pop-up fatti a mano). AtlasSettingsCard: niente freccia se la card non fa nulla. Test: nuovo `data_export_test.dart`.
- In attesa del proprietario: bozza dei Termini (`docs/decisioni/TERMINI-BOZZA.md`, voce "in arrivo"); l'Informativa approvata non cita ancora storico dei tiri/gameplay/notifiche sul dispositivo (serve ok sul nuovo testo). Su telefono il file non si salva ancora (servirebbe un plugin: per ora appunti).
- Controlli: analyze ok, 142 test ok, diff --check ok, foto senza errori in console.


### 6b-9 — Impostazioni > Permessi (v0.34.0)
- Valutazione: pagina esistente → modificata (stesse card aperte). Nuovi: `core/platform/device_settings.dart` (Android: canale nativo in MainActivity.kt; iPhone `app-settings:`; Windows `ms-settings:privacy`; sito: impossibile → spiegazione del lucchetto), `core/platform/browser_permissions*.dart` (navigator.permissions: legge lo stato, non chiede mai), `widgets/permissions/permission_status_row.dart` (icona + testo). Nessun plugin nuovo, nessun permesso nuovo nel manifest.
- Nell'app lo stato è quello che l'app chiede davvero (foto: nessun permesso, si sceglie dal sistema; fotocamera: solo allo scatto; notifiche: non usate; vibrazione: nessun permesso). Leggere lo stato reale del telefono richiederebbe il plugin permission_handler: non aggiunto (DA VALUTARE se servirà con le notifiche push).
- Controlli: analyze ok, 142 test ok, diff --check ok. MainActivity.kt si verifica con la build Android (punto 9).


### 6b-10 — Impostazioni > Informazioni (v0.35.0)
- Valutazione: pagina esistente → modificata. Nuovi: `widgets/information/support_form.dart` (modulo UNICO per problema/idea/sicurezza, prepara l'email; sicurezza con avviso "niente password"), `faq_page.dart` (10 domande IT/EN), rotta `/settings/faq`, `SupportKind.security`. Crediti: SRD 5.2 CC-BY-4.0, "non affiliata con Wizards of the Coast", caratteri OFL, "Team AtlasLantern" (servirà per la modalità sviluppatore). Regola FAQ aggiunta in CLAUDE.md. Test: nuovo `faq_credits_test.dart`.
- Corretto: lo script di chiusura scriveva sempre la data 02/12 nelle Novità → ora usa la data del giorno; sistemate le 19 voci dalla 0.24.0 (03/12/2026).
- Controlli: analyze ok, 146 test ok, diff --check ok.


### 6b-11 — Modalità sviluppatore (v0.36.0)
- Valutazione: funzione server `devModeCheck` già pronta (non pubblicata) → nuovo client. Nuovi: `dev_mode_provider.dart` (solo in memoria), `widgets/information/dev_mode_tap.dart` (7 tocchi sul LOGO, come chiesto il 04/12), `developer_page.dart` (info tecniche, griglia, prove Novità/critico/fallimento, spegni), `core/widgets/layout/dev_grid_overlay.dart` (griglia 8/48 px in app.dart). Decide SEMPRE il server: finché `serverFunctionsPublished` è false compare "in arrivo". Test: nuovo `dev_mode_test.dart`.
- Controlli: analyze ok, 147 test ok, diff --check ok.


### 9 + C — Android pronto al test interno, logo Λ (v0.36.1)
- Valutazione: AtlasBrand è l'unico punto che scrive ATLAS (avvio web = solo simbolo) → nuovo `atlas_wordmark.dart` + `atlas_wordmark_path.dart` (forme di Cinzel-400 generate con lo script `risorse/grafica/Logo/genera_scritta_atlas.mjs`, barra della A tolta); vettoriale in `risorse/grafica/Logo/atlas_scritta_lambda.svg`. Testi Cinzel normali invariati. Test: `wordmark_test.dart`.
- Android: `build.gradle.kts` firma con `key.properties` se presente (altrimenti chiave di prova); firebase_auth 6.5.6 → 6.7.1 (non compilava con firebase_core 4.15.2); `.kotlin/` escluso da Git. AAB 67 MB ok. Windows: manca Visual Studio C++ (proprietario). Guida: `docs/decisioni/PLAY-STORE-TEST-INTERNO.md`.
- Controlli: analyze ok, test ok, diff --check ok.

### Fine lotto 03/12 — prove per il proprietario (04/12/2026, v0.36.1)
1. Home, barra laterale e Informazioni: la scritta ATLAS ha la A senza barra (Λ), tema scuro e chiaro.
2. Impostazioni → Accessibilità: daltonismo e alto contrasto cambiano i colori con significato.
3. Gameplay: Lancia con modificatore, storico dei tiri, Cancella storico con conferma.
4. Notifiche: spegni "Novità" e ricarica: il pannello non compare più.
5. Dati e privacy: Esporta i miei dati (scarica un file sul computer); Svuota cache.
6. Permessi: stato di foto/fotocamera/notifiche sul sito.
7. Informazioni: FAQ, Crediti, Segnala un problema di sicurezza (apre l'email).
8. Informazioni: 7 tocchi sul logo → "in arrivo" (modalità sviluppatore spenta finché il server non è pubblicato).
Report Normative: `docs/audit/NORMATIVE-2026-12-04.md`. Play Store: `docs/decisioni/PLAY-STORE-TEST-INTERNO.md`.


### Approvazioni del 04/12 — server, regole V2, normative, Android (v0.37.0)
- Valutazione: interruttori già pronti (`serverFunctionsPublished`, `accountRulesV2Published`) → accesi dopo la pubblicazione; riusato `resetAllSettings` (ora anche con il container) per `clearDeviceDataAfterDeletion`; nuovo `_alignEmail` dentro l'ascolto del profilo esistente (scrive solo se diversa). Test: nuovo `delete_device_data_test.dart`, regole 59/59 + Storage 11/11 sull'emulatore.
- Pubblicato: 4 funzioni (europe-west1, max 2 istanze anche per `cleanupDeletedUser`), pulizia immagini a 1 giorno, regole Firestore V2. Sito con `--no-web-resources-cdn` (regola in CLAUDE.md). LICENSE "tutti i diritti riservati" (Amaterasu non ha il file: stessa sostanza).
- Android: `com.atlaslantern.app`, nuova app Firebase, `google-services.json` aggiornato, MainActivity spostata. Manca lo SHA-1 della chiave del proprietario (accesso Google su Android). Guida: `docs/decisioni/PLAY-STORE-TEST-INTERNO.md`.
- App Check: quota reCAPTCHA 10.000 verifiche/mese gratis, poi 8 $ fissi fino a 100.000 → in attesa dell'ok.
- Controlli: analyze ok, 150 test ok, diff --check ok.


### 04/12 A–B (parte 1) — Impostazioni riordinate (v0.38.0)
- Valutazione: tutto con i componenti esistenti (AtlasSettingsCard, SettingsOptionTile, SettingsSearchField riusato in Lingua, RegionalSettingsSection con `kinds`); nuovi moduli unici: `appearance_draft.dart` (bozza + anteprima + Conferma/Annulla per Aspetto E Accessibilità), `color_vision_samples.dart`, `remember_me_choice.dart`, `auth_language.dart`. Test aggiornati (appearance, language, settings_menu, accessibility) + nuovi casi.
- Spostati: Distanze/Pesi → Gameplay; Formato data → Aspetto; Compendio offline → Gameplay (in arrivo). Tolti e annotati qui: vista lista/griglia del compendio (→ filtri del compendio), "Conferma prima di applicare" (ora sempre attiva), Regole opzionali (→ impostazioni della campagna), "Leggi novità" in Notifiche (resta in Informazioni > Versione), "Questa volta uso il dado fisico".
- Regole: freccia solo se il tocco fa qualcosa (giù = espande, destra = apre); Permessi chiusi all'apertura; 36 icone nuove in `assets/icons/ui`. Mancano icone per: elimina account, modalità principiante, termini d'uso, cestino, backup, importa, nuova versione, idea, loghi Google/Discord.
- Corretti: barra in basso su tablet/computer anche nelle sottopagine; Rimani connesso (sul sito persistenza Firebase LOCAL/SESSION); errori dell'invio della verifica con codice; email di Firebase nella lingua dell'app; lingua al primo avvio dal dispositivo (it/en, altrimenti en).
- Texture: costanti `_Ink` in atlas_texture.dart, ×1,5 nel tema chiaro.
- Controlli: analyze ok, 151 test ok, IT/EN 443 = 443, diff --check ok.


### 04/12 B — Vibrazione e Suoni in Notifiche (v0.39.0)
- Valutazione: nuova preferenza `feedback.v1` (feedback_settings.dart + feedback_provider.dart, solo dispositivo) al posto di `GameplaySettings.vibration` (tolto; la vecchia scelta si riprende e si salva una volta); schemi UNICI in `core/feedback/atlas_haptics.dart` (nessuna libreria); UNA pagina `feedback_settings_page.dart` per Vibrazione e Suoni. `rollDice` usa i tipi (critico, fallimento, pulsanti). Test: nuovo `feedback_test.dart`.
- Suoni: niente file audio né libreria (da decidere: licenza dei file) → "Prova" in arrivo, scelte già salvate. Tipi futuri in arrivo: Il tuo turno, Livello su.
- Controlli: analyze ok, 154 test ok, IT/EN 465 = 465, diff --check ok.


### 04/12 A7 — Preferenze sull'account (v0.40.0)
- Valutazione: nessun modulo esistente sincronizzava le preferenze; riusati i `toMap/fromMap` già presenti. Nuovi moduli: `domain/account_preferences.dart` (cosa va nel documento) e `data/account_preferences_sync.dart` (1 lettura all'accesso, 1 scrittura 2 s dopo l'ultima modifica). Regole V2 già pronte (`settings/preferences`, solo il proprietario, max 40 voci): nessuna modifica alle regole. Test: nuovo `account_preferences_test.dart`; `widget_test` senza accesso.
- Sull'account: aspetto (senza navigazione), lingua, unità/data, gameplay, avvisi, modalità dei dadi. Sul dispositivo: navigazione, vibrazione, suoni, cache, storico dei tiri. Account già salvato → vince l'account; prima volta → si caricano le scelte del dispositivo; lettura fallita → nessuna scrittura in quella sessione.
- Eliminazione account: il documento era già cancellato da `deleteProfile`. Testi aggiornati: Cosa salviamo, Su questo dispositivo, FAQ 6 e nuova FAQ 14, informativa privacy (ancora da approvare). COSTI.md aggiornato.
- Controlli: analyze ok, 159 test ok, IT/EN 467 = 467, diff --check ok.


### 07/12 — Verifica dei punti del 04/12, daltonismo, icone, App Check (v0.40.1)
- Valutazione: correzione in un solo punto (`adaptScheme` in atlas_palette_adapt.dart, usato da buildAppTheme); loghi in un modulo unico (`atlas_brand_logos.dart`, mai ricolorati); App Check in `core/firebase/app_check_startup.dart` (nuova dipendenza firebase_app_check, ok del proprietario). Test: nuovo `accessibility_theme_test.dart`.
- Causa del daltonismo "che non cambia": la tavolozza Atlas cambiava, ma i componenti Material (campi, interruttori, pulsanti, focus) usavano uno schema generato dal colore di base: errori sempre rossi, acromatopsia ancora colorata (saturazione 0,42), bordi dell'alto contrasto invariati. Ora lo schema segue le scelte; senza scelte resta identico (test).
- Verificati e già fatti: sezioni ripetute (nessuna), telefono/computer (stesse schede e misure, cambia solo la navigazione), verifica email (indirizzo + Cambialo + set_verifica_email; l'arrivo dell'email lo prova il proprietario), +/− 48 px con il vero meno, nota sulle immagini sotto il daltonismo.
- Icone del proprietario: 8 nuove in assets/icons/ui. Loghi ufficiali: Google (kit "Sign in with Google", icona quadrata neutra), Discord (simbolo bianco sui pulsanti, blurple nelle schede).
- App Check: codice pronto, SPENTO (`FeatureFlags.appCheckEnabled=false`, chiave del sito vuota) finché il proprietario non registra il sito in console.
- Da decidere: Home e pagine segnaposto senza texture; icone simili tra "Su questo dispositivo" e "Cestino".
- Controlli: analyze ok, 164 test ok, IT/EN 469 = 469, diff --check ok.


### 07/12 — App Check acceso sul sito, texture nelle pagine principali, Android firmato (v0.41.0)
- Valutazione: nessun modulo nuovo; riusati AtlasBackground (Home e 3 segnaposto), app_check_startup.dart (chiave del sito + `appCheckEnabled=true`, nuovo `appCheckAndroidRegistered=false`), AtlasIcons.setDevice. Test esistenti.
- App Check: solo controllo (enforcement SPENTO, si accende insieme dopo le metriche). Android escluso finché non è registrato con Play Integrity.
- Android: SHA-1 e SHA-256 della chiave di caricamento registrati in Firebase (CLI), `google-services.json` aggiornato (solo il client OAuth Android cambia). `key.properties` presente e ignorato da Git; nessuna chiave nel repository.
- FAQ 16 (reCAPTCHA). COSTI.md e PLAY-STORE-TEST-INTERNO.md aggiornati.
- Controlli: analyze ok, 164 test ok, IT/EN 471 = 471, diff --check ok.


### 07/12 notte — Pagina pubblica /privacy (v0.42.0)
- Valutazione: nessuna pagina pubblica esisteva; nuovo modulo `lib/core/legal/privacy_web_page.dart` che genera `web/privacy/index.html` dai testi (`privacyPolicyBody` IT/EN, unica fonte) con colori e misure dai token; `test/privacy_web_page_test.dart` la rigenera (PRIVACY_UPDATE=1) e fallisce se non coincide. `firebase.json`: rewrite `/privacy` prima di `**`. Impatto e passi Play Console in PLAY-STORE-TEST-INTERNO.md.
- Informativa aggiornata (Discord, reCAPTCHA/App Check, funzioni europe-west1): da rileggere (DA-CONFERMARE.md n. 3). FAQ 17.
- Pacchetto .aab: firma fallita 2 volte (password di key.properties non corrisponde alla chiave). Annotato in DA-CONFERMARE.md n. 1; si riprova dopo la correzione del proprietario.
- Controlli: analyze ok, 166 test ok, IT/EN 474 = 474, diff --check ok.


### 07/12 notte — Prototipo dadi 3D disegnati (v0.43.0)
- Valutazione: il lancio 3D di oggi (`model_viewer` + .glb) non può fermarsi su una faccia né rimbalzare; nuovo modulo separato `lib/core/dice/prototype/` (matematica, forme d6/d20, fisica, disegno, schermata), nessuna libreria nuova; il risultato resta di `DiceService`. Solo in Modalità sviluppatore (card nuova); il lancio normale NON cambia. Test: nuovo `dice_prototype_test.dart` (forme, 40 lanci per dado sempre sul risultato e dentro lo schermo, Riduci animazioni).
- Confronto (a) .glb + fisica vs (b) disegnati, con consiglio (b): `docs/decisioni/DADI-3D.md`.
- Corretto durante i test: il ticker creato solo alla chiusura con "Riduci animazioni" (errore); numeri delle facce con lo stile del tema (regola tipografia).
- FAQ: nessuna nuova (funzione visibile solo al proprietario).
- Controlli: analyze ok, 172 test ok, IT/EN 478 = 478, diff --check ok.


### 08/12 notte — Documenti e controllo accessibilità (v0.43.1)
- a) `docs/manuale/` aggiornati a v0.43.0: MANUALE, STATO-DEL-PROGETTO, GUIDA-STILE (adaptScheme, loghi ufficiali, anteprima con Conferma, testi generati, dati delle scelte, prototipi).
- b) Contrasti misurati (WCAG) nei due temi: testi principali e secondari 8–18 ok; sotto 4,5: testo bianco sui pulsanti blu nello scuro (2,78) e 5 colori del tema chiaro (3,6–4,3). Cambiano moduli approvati → tabella con le proposte in DA-CONFERMARE.md n. 5, NON applicata. Nomi per i lettori di schermo: ritratto = "Ritratto"; loghi e immagine della pagina d'accesso decorativi. Gli elementi toccabili hanno tutti un testo accanto; gli IconButton hanno il tooltip (test già esistente).
- Test: nuovo `accessibility_audit_test.dart`.
- Controlli: analyze ok, 178 test ok, IT/EN 478 = 478, diff --check ok.


## v0.43.2 — test di base + due proposte (08/12/2026, notte)
- Valutazione: test nuovi in un file dedicato (`test/core_basics_test.dart`), nessun codice dell'app toccato; le proposte sono solo documenti.
- Fatto: 5 test (RememberMeStorage, modalità dadi, DiceService su d3–d100, provider del tipo di dado); `docs/decisioni/PROPOSTA-DATABASE.md`; `docs/decisioni/PIANO-MOTORE-BASE.md`.
- Controlli: analyze ok, 183 test ok, diff --check ok, IT/EN 478 = 478.
- Da decidere (proprietario): le domande in fondo ai due documenti.


# TAPPA DATABASE + MOTORE DI BASE (08/12/2026) — branch `feat/database-motore`
Branch nuovo (staccato da `feat/lotto-2026-12-03`, non ancora in main): tappa grande e separata, si può provare e unire a parte.

Piano dei sotto-passi:
1. v0.43.3 decisioni (Q9, Q10, CLAUDE.md);
2. Motore 1: caratteristiche, prova d20, vantaggio/svantaggio, successo/fallimento, CD nascosta → `rollDice` (solo modalità sviluppatore) + prova Lucien;
3. Motore 2: danni, resistenze, PF; riposi;
4. Compendio: modello, script, pacchetti SRD (336 incantesimi bozza, 15 condizioni), caricamento, ricerca, test;
5. Revisione compendio (modalità sviluppatore);
6. Condizioni nel motore; aggiornamenti da Hosting;
7. Pacchetto privato + lista del gruppo (regole preparate, NON pubblicate);
8. /privacy in stile Atlas; screenshot contrasti.

### v0.43.3 — decisioni registrate
- Valutazione: solo documenti. Nuovi `docs/decisioni/QUESTIONARIO-9.md` e `QUESTIONARIO-10.md`; CLAUDE.md: frase guida, regola contenuti/licenze, fase v1, errori, prova Lucien.
- Icone condizioni: le 15 `CND001–015.png` seguono l'**ordine alfabetico italiano** del database originale (`tblCondizioni.csv`), non quello inglese della bozza: controllate a occhio una per una, tutte corrispondono (001 occhio barrato = Accecato … 015 corde = Trattenuto). Nessuna icona senza condizione.
- Tappe successive annotate (non da fare ora): v1 ricerca rapida ovunque, etichetta "cambiato rispetto al 2014", PDF scheda, scelte consigliate, "?" nella creazione, condizioni sui ritratti; v2 personaggi pronti, registro tiri DM, homebrew con automazioni, diario campagna, sessione offline con sincronizzazione, Stato del servizio, "la tua prima sessione", "Perché Atlas".
- Controlli: analyze ok, test ok, diff --check ok.


### v0.44.0 — Motore di base 1 (caratteristiche, prova d20, vantaggio/svantaggio, esito)
- Valutazione: `lib/rules/` non esisteva; bozza di `risorse/bozze` adattata (nessuna copia alla cieca): `explain.dart` (passaggi + `formula` "14 + 5 = 19"), `ability.dart` (anche CD tiri salvezza 8+mod+comp), `advantage.dart` (+ Ispirazione eroica), `d20_test.dart` (+ Indebolimento), `outcome.dart` (+ CD nascosta e `withDmOverride`). Collegato al tiro unico: `DiceService` (generatore fissabile, `fromDice`), `DiceRollResult` (dadi, modalità, CD), `rollDice` (vantaggio/svantaggio + CD; con il dado fisico si scrivono i due d20), storico (campi nuovi facoltativi: le voci vecchie si leggono come prima), riquadro risultato (`dice_roll_outcome_line.dart`: "Con vantaggio", "Contro CD 15: Successo", con CD nascosta solo "Successo"; icona + parola). Opzioni visibili SOLO in modalità sviluppatore e con il d20 (`roll_engine_dev_options.dart`).
- Verifiche SRD 5.2 (08/12/2026, testo SRD 5.2.1 CC-BY 4.0 letto su rules.omnisgm.com, glossario + "Playing the Game"): D20 Test = prove, tiri salvezza, attacchi ✔; vantaggio/svantaggio non si sommano e si annullano ✔; Ispirazione eroica = ritira un dado e usa il nuovo, con vantaggio uno solo ✔; 20/1 naturali automatici SOLO per i tiri per colpire (prove e salvezza no) ✔; critico = dadi dei danni due volte ✔; Indebolimento −2×livello ai d20, −5 ft×livello, morte al 6, riposo lungo −1 ✔; concentrazione CD 10 o metà danno, massimo 30 ✔; resistenza/vulnerabilità una volta sola ✔; riposo lungo: tutti i PF e tutti i Dadi Vita, 16 ore di attesa (non 24), interruzioni ✔; Dado Vita cura minimo 1 ✔; tiri contro la morte ✔. Ancora DA VERIFICARE sul PDF ufficiale: PF temporanei che non si sommano e ordine delle modifiche al danno (testo non leggibile in quella fonte).
- Prova fissa "Lucien": `test/regression/lucien_test.dart` con valori PROVVISORI (sostituire con la scheda vera).
- Test: `test/rules/ability_test.dart`, `d20_outcome_test.dart`, `roll_engine_link_test.dart`, 2 nuovi in `gameplay_test.dart`.
- Controlli: analyze ok, test ok, IT/EN ok, diff --check ok.


### v0.45.0 — Motore di base 2 (danni, resistenze, PF, tiri contro la morte, riposi)
- Valutazione: nuovi file in `lib/rules/` dalla bozza, corretti dove l'SRD 5.2 dice altro: `damage.dart` (critico = dadi doppi, minimo 0, lettura "2d6+3"), `resistance.dart` (spiegato passo passo), `hit_points.dart` (temporanei, morte istantanea, concentrazione max 30), `death_saves.dart` (nuovo: separato dai PF, un concetto per file), `rest.dart` (Dado Vita minimo 1 — la bozza diceva 0 —; attesa 16 ore — la bozza diceva 24 —; riposo breve solo con almeno 1 PF).
- Nessuna schermata: il Motore 2 si vede con la scheda del personaggio (prima in modalità sviluppatore).
- DA VERIFICARE sul PDF SRD 5.2 ufficiale: ordine modifiche→resistenza→vulnerabilità; PF temporanei che non si sommano e che finiscono con il riposo lungo.
- Prova Lucien: aggiunto il caso "palla di fuoco 23 con resistenza al fuoco del Tiefling".
- Test: `test/rules/damage_hp_rest_test.dart`.
- Controlli: analyze ok, test ok, diff --check ok.


### v0.46.0 — Compendio: modello, script, pacchetti SRD, caricamento, ricerca
- Valutazione: `lib/compendium/` non esisteva; bozza adattata. Dominio: `compendium_entry.dart` (+ testo/nome con ripiego, toJson), `entry_instance.dart` (ref + overrides + conflitti: mai sovrascritto in silenzio), `compendium_pack.dart` (+ attribuzione CC-BY), `pack_validator.dart` (controlli UNICI per script, app e test, errori con voce e motivo), `search_index.dart` (IT+EN+alias+ID, accenti, 1–2 errori di battitura). Dati: `pack_store.dart`, `pack_updater.dart` (manifest max 1/giorno, sha256 + controlli, se fallisce resta il vecchio; non sul sito), `compendium_repository.dart` (asset → aggiornamenti → privato; pacchetto rovinato saltato). Provider: solo approvate, bozze in modalità sviluppatore.
- Script `tool/build_compendium.dart` (+ `tool/compendium/pack_builder.dart`): sorgenti `tool/compendium/source/` → `assets/compendium/` + `manifest.json`; `--check`; `--private` solo fuori dal repository. Versioni per voce automatiche. `.gitattributes`: pacchetti senza conversione degli a-capo (impronte stabili).
- Dati: 336 incantesimi SRD (confrontati con l'Excel: stessi ID/livelli/nomi) tutti `bozza`; 14 nomi IT senza i maghi non SRD (DA-CONFERMARE n. 6); 15 condizioni con ID = icone (ordine alfabetico italiano) ed effetti verificati sull'SRD 5.2, testo vuoto (n. 9).
- Guardia del privato: `.gitignore` (`*_privato.json`, `**/privato/`) + `test/compendium/private_guard_test.dart`.
- Librerie: `crypto` e `http` da indirette a dirette (nessun download nuovo). COSTI.md aggiornato.
- Test: `test/compendium/packs_test.dart`, `search_instance_test.dart`, `private_guard_test.dart`.
- Controlli: analyze ok, test ok, diff --check ok.


### v0.47.0 — Revisione compendio (modalità sviluppatore)
- Valutazione: nessuna schermata del compendio esisteva. Scheda UNICA `lib/compendium/presentation/entry_view.dart` (+ `entry_facts.dart`: dati di regola, gittata in metri/piedi da AtlasFormats, scuole e classi tradotte), riusabile poi per tutti. Revisione in `lib/compendium/presentation/review/`: elenco con filtri Da rivedere/Approvate/Da correggere e ricerca (`compendium_review_page.dart`, `review_entry_tile.dart`), scheda con Approva / Da correggere (nota) / Togli (`review_entry_page.dart`), dopo ogni scelta si apre la prossima bozza (`review_logic.dart`). Card in Modalità sviluppatore; rotte `/settings/developer/compendium[/:id]`.
- **Dove si salvano le approvazioni** (proposta semplice, niente regole Firestore nuove): sul dispositivo (`review_store.dart`); "Copia le revisioni" → JSON negli appunti → si incolla a Claude → `dart run tool/build_compendium.dart --reviews-in <file>` le unisce in `tool/compendium/reviews.json` e rigenera i pacchetti → con la pubblicazione del sito le voci approvate si vedono. Le revisioni restano nel repository (storia in Git).
- Icone delle condizioni (`assets/models/items/`, 5,6 MB) non ancora registrate negli asset: per ora un'icona generica (si aggiungono con il compendio visibile a tutti).
- FAQ 18 (dove trovo incantesimi e condizioni).
- Test: `test/compendium/review_test.dart` (filtri, prossima voce, esporta + unione nello script, scheda con testo inglese, metri, Approva → voce successiva).
- Controlli: analyze ok, 241 test ok, IT/EN ok, diff --check ok.


### v0.48.0 — Motore di base 3: condizioni
- Valutazione: nuovo `lib/rules/conditions.dart` che LEGGE i codici di effetto del pacchetto `conditions_srd.json` (dati e regole separati): effetti attivi con le condizioni incluse (Privo di sensi → Incapacitato + Prono), effetto sulle prove d20 (vantaggio/svantaggio/fallimento automatico), effetto su chi attacca (vicino/lontano, critico entro 1,5 m), velocità con Indebolimento. Collegamento `lib/compendium/domain/condition_effects.dart` (`modeWithConditions`). In modalità sviluppatore: scelta delle condizioni nel tiro di prova (`roll_conditions_dev.dart`; senza modalità sviluppatore il tiro non carica il compendio).
- Verifica SRD 5.2: le 15 condizioni lette una per una (vedi v0.44.0 per la fonte); un test controlla che il pacchetto usi solo codici che il motore conosce.
- Prova Lucien: avvelenato + Indebolimento 1.
- Test: `test/rules/conditions_test.dart` (un caso per condizione), `conditions_link_test.dart`.
- Controlli: analyze ok, 254 test ok, IT/EN ok, diff --check ok.


### v0.49.0 — Lista del gruppo + pacchetto privato (PRONTI, SPENTI)
- Valutazione: nessuna lista esisteva. Scelta: documento `groupMembers/{uid}` scritto SOLO dal server (funzione `groupMembers`, solo il proprietario: `functions/src/group.js` + `group_logic.js`), regola Storage che legge Firestore. Pulizia all'eliminazione dell'account (`cleanup.js`).
- Regole preparate in `firestore.rules` e `storage.rules`, provate sull'emulatore: Firestore 65/65, Storage 17/17. **NON pubblicate** (DA-CONFERMARE.md n. 10 con impatto, costi e passi).
- App: `lib/compendium/data/private_pack.dart` (membro? → manifest + pacchetti con sha256 e controlli, max 1/giorno; chi esce perde la copia), `PackStore` con più ambiti e l'elenco dei pacchetti, caricamento di tutti i `privato.*`. Pagina `lib/compendium/presentation/group/group_list_page.dart` (aggiungi per username, togli; errori nel riquadro unico con perché e cosa fare). Tutto spento con `FeatureFlags.groupListPublished = false` (card "in arrivo").
- Errore della revisione ora nel riquadro unico `AtlasErrorBox`.
- Lo script rifiuta `--out` dentro il repository (provato).
- Test: `test/compendium/private_pack_test.dart`, `functions/test/group_logic.test.js` (11/11 funzioni), emulatore.
- Controlli: analyze ok, 257 test ok, IT/EN ok, diff --check ok.


### v0.49.1 — /privacy in stile Atlas
- Valutazione: stessa pagina generata dai testi (mai a mano); aspetto spostato in `lib/core/legal/privacy_web_style.dart`: logo (icona dell'app), scritta ATLAS in Cinzel, testo in Alegreya (caratteri serviti dal nostro sito), texture pergamena come rumore SVG nel colore `textureInk`, card con bordo e angoli del tema, titoletti in oro, tema scuro/chiaro dal dispositivo, margini ridotti sotto 720 px. Rigenerata con `PRIVACY_UPDATE=1`.
- Screenshot (telefono/computer, scuro/chiaro): cartella s08 della scratchpad.
- Controlli: analyze ok, test ok, diff --check ok.


### v0.49.2 — Verifica delle note del 04/12 (Parte 1 del messaggio del 08/12 sera)
- Valutazione: controllate le 30 righe (G, A, P, L, AS, AC, GP, N, D, I, LG) nel codice e nella copia di prova (telefono 412 px, computer 1440 px, scuro/chiaro, barra in basso). Quasi tutto c'era già; sistemate 3 cose nei moduli esistenti, senza moduli nuovi.
- G6 era a metà (preferenze lette dall'account solo all'accesso): ora `account_preferences_sync.dart` ascolta il documento dal vivo (`PreferencesRemote.changes`); le proprie scritture non tornano indietro, una modifica locale in attesa vince. Costo in COSTI.md.
- GP1: la FAQ 5 parlava ancora di "Questa volta uso il dado fisico" → corretta (IT/EN). D2: spazio usato con il separatore della lingua (0,5 KB).
- Test: 2 nuovi in `test/account_preferences_test.dart`. Controlli: analyze ok, 259 test ok, IT/EN ok, diff --check ok.


### v0.49.3 — Contrasti applicati (DA-CONFERMARE n. 5, ok del 08/12)
- Valutazione: una riga per colore in `atlas_palette.dart` (tabella del n. 5). Il blu notte va bene sul pulsante azzurro ma non sui pulsanti rossi né sulle facce scure del dado: nuovo aiuto unico `readableOn` (stesso file) che sceglie tra i due testi del tema il più leggibile; usato dal pulsante rosso del pop-up, da "Elimina account" e dai numeri del dado.
- /privacy rigenerata (usa i colori della palette). Test: un caso nuovo in `test/palette_test.dart`. Controlli: analyze ok, 260 test ok, diff --check ok.


### v0.49.4 — Decisioni del 08/12 sera sul compendio (DA-CONFERMARE 6–10)
- Valutazione: nomi cambiati SOLO nella sorgente `tool/compendium/source/spells.json` e pacchetto rigenerato dallo script (spells versione 2, 2 voci cambiate). 7 e 8 confermati, 9 in attesa del PDF (non c'è in `risorse/database/`).
- 10: sorgenti private generate dalle 55 righe "Solo manuale" in `risorse/compendio_privato/` (fuori dal repository), pacchetto privato costruito lì. Corretto il controllo "dentro il repository" dello script: con `../risorse` dava un falso allarme (ora risolve i `..`; `./build/x` e `../app/assets` restano rifiutati, provato).
- Controlli: analyze ok, test ok, diff --check ok.


### v0.49.5 — Prototipo dadi 3D: correzioni dalle prove del proprietario
- Valutazione: stessi file del prototipo (`lib/core/dice/prototype/`), nessun modulo nuovo; il risultato usa il riquadro UNICO `DiceRollResultView` (senza la sua animazione: il dado l'ha già fatta).
- "Tocca per chiudere" enorme e sottolineato = mancava il `Material` sopra il testo → ora stile del tema, piccolo. Risultato in un riquadro sotto il dado, spazio tenuto fin dall'inizio: il dado non ci passa sopra e si ferma al centro dell'area (`DicePhysics.rest`).
- d6: posa finale con 3 facce in vista (sopra + lato), numero del risultato dritto, numeri "stampati" su ogni faccia visibile anche mentre rotola (`_numberOnFace`). d20 invariato (approvato).
- "Griglia del layout": icona del proprietario (quella della navigazione).
- Test: `test/dice_prototype_test.dart` (centro, 3 facce, riquadro). Controlli: analyze ok, test ok, diff --check ok.


### v0.50.0 — Stili per classe, passo 1: struttura "Stile" + Pietra/Pergamena
- Valutazione: esisteva la "texture" (pergamena/pietra/nessuna) con `AtlasTextureScope` e `AtlasBackground`: ESTESA, non duplicata. Stesso campo salvato (`texture`), ora contiene lo stile. Nuovi: dati `lib/core/theme/atlas_style.dart`, colori `atlas_style_palette.dart` (applicati prima di daltonismo/alto contrasto, che vincono), strato `lib/core/widgets/layout/atlas_style_layer.dart` (texture fissa + scena animata), scene in `style_scenes/` (dipendono solo dal tempo: niente scatti, ferme con "Riduci animazioni"; max 30 disegni/s, solo dello strato).
- Leggibilità calcolata: accento e testi tenui si scuriscono/schiariscono finché il contrasto è ≥ 4,5 (`ensureContrast`); `contrastRatio` ora misura anche i testi trasparenti come appaiono.
- Le prove automatiche fermano le scene (`test/flutter_test_config.dart`), altrimenti `pumpAndSettle` non finisce mai.
- Nomi delle classi: stessa lista del compendio (`compClassName`, aggiunte le 4 classi senza incantesimi). Decisione prudente su Pietra/Pergamena: DA-CONFERMARE n. 11.
- Test: `test/style_test.dart` (contrasti di ogni stile, colori con significato invariati, precedenza dell'accessibilità, scelte salvate). Controlli: analyze ok, test ok, IT/EN ok, diff --check ok.


### v0.51.0 — Stili per classe, passo 2: Barbaro, Bardo, Chierico, Druido
- Valutazione: solo dati (`atlas_style.dart`) + scene (`style_scenes/scenes_a.dart`) sul sistema del passo 1, nessun modulo nuovo. Colori e movimenti dall'anteprima approvata, riscritti in funzione del tempo.
- Contrasti (tutti ≥ 4,5, tabella da `STYLE_TABLE=1 flutter test test/style_test.dart`) e foto scuro/chiaro in `risorse/stili_classe_08-12/`.
- Controlli: analyze ok, test ok, IT/EN ok, diff --check ok.


### v0.52.0 — Stili per classe, passo 3: Guerriero, Ladro, Mago, Monaco
- Valutazione: dati + `style_scenes/scenes_b.dart`. Scintille e luccichio hanno colori propri: nuovo campo `AtlasStyle.extra` (nel tema, mai colori a mano nei widget). Rune del Mago disegnate a linee: i caratteri runici sul sito avrebbero fatto scaricare un font da Google (decisione del 04/12: niente richieste a Google).
- Contrasti tutti ≥ 4,5 (test). Foto in `risorse/stili_classe_08-12/`.
- Controlli: analyze ok, test ok, IT/EN ok, diff --check ok.


### v0.53.0 — Prova Lucien con la scheda vera + avvisi delle regole
- Valutazione: mancavano nel Motore i bonus della scheda e un modo per segnalare le differenze senza toccare i valori. Nuovi (un file per concetto): `lib/rules/bonuses.dart` (tiro salvezza, attacco con arma, Percezione passiva, crescita dei trucchetti 5/11/17) e `lib/rules/sheet_checks.dart` (`RuleNotice`: codice, tipo suggestion/choice, valore della scheda e delle regole; i controlli non modificano mai nulla).
- Verifica SRD 5.2: Percezione passiva = 10 + bonus della prova; trucchetti con il livello del personaggio; talenti di classe a 4/8/12/16; sottoclasse al 3°; Warlock 5 prepara 6 incantesimi.
- `test/regression/lucien_test.dart` riscritto con i dati veri (solo numeri e codici: il repository è pubblico). Sezione C = risultati attesi; sezioni B/D = avvisi. DA-CONFERMARE n. 12 (Percezione passiva 16).
- Test: anche `test/rules/bonuses_checks_test.dart`. Controlli: analyze ok, test ok, IT/EN ok, diff --check ok.


### v0.54.0 — Stili per classe, passo 4: Paladino, Ranger, Stregone, Warlock
- Valutazione: dati + `style_scenes/scenes_c.dart`, stesso sistema. Scaglie dello Stregone raggruppate in 6 disegni per luminosità (prima migliaia di archi a fotogramma: pesante su computer).
- 12 classi complete. Contrasti tutti ≥ 4,5: tabella in `risorse/stili_classe_08-12/contrasti.md`, foto scuro/chiaro per stile nella stessa cartella. FAQ 19 (stili).
- Controlli: analyze ok, test ok, IT/EN 557 = 557, diff --check ok.

### Prove da fare (08/12 sera, v0.49.2–v0.54.0)
1. Cambia il tema sul computer: dopo pochi secondi deve cambiare anche sul telefono.
2. Aspetto > Stile: scegli una classe, guarda l'anteprima e Conferma; poi attiva "Riduci animazioni" e controlla che lo sfondo si fermi.
3. Usa uno stile di classe con Accessibilità > Acromatopsia: tutto deve diventare grigio.
4. Nel tema scuro i pulsanti azzurri hanno il testo blu notte; "Elimina account" resta con il testo bianco.
5. In modalità sviluppatore, nel prototipo dadi lancia d6 e d20: il cubo, il centro e il riquadro.
6. Registra un account nuovo: arriva l'email di verifica? (riga A2)
7. In Dati e privacy, "Su questo dispositivo" mostra lo spazio con la virgola.
8. Sul telefono scorri una pagina lunga con lo stile Stregone o Chierico: deve restare fluida.

### Decisioni del 08/12 sera (DA-CONFERMARE 11 e 12 chiuse)
- 11: Pietra e Pergamena tengono i colori approvati, solo l'animazione. Confermato.
- 12: Percezione passiva = 16 (10 + SAG 2 + competenza 3 + collana +1 a tutte le prove; il mantello no, vale solo per i tiri salvezza). La scheda resta 14 e la prova Lucien controlla l'avviso "secondo le regole 2024: 16".

### v0.54.1 — Card piene e scelta attiva leggibile in tutti gli stili; colori con un significato più scuri nel chiaro
- Valutazione: le scelte attive erano due copie (SettingsOptionTile, DiceModeTile) → MODULO UNICO `core/widgets/cards/atlas_choice_card.dart`; colori in `core/theme/atlas_selection.dart` (fondo delle card, tinta della scelta, voce attiva della barra laterale). Test: `test/selection_test.dart`, `test/style_test.dart`.
- Card del tema scuro piene al 91 % (il valore più basso che passa per tutti gli stili): la scena si vede tra le card, non sotto il testo. Tinta della scelta attiva: dal 25 % scende finché titolo e descrizione arrivano a 4,5 sul caso peggiore (tinta + scena al massimo); la descrizione usa il testo secondario. Voce attiva della barra laterale: stessa regola (prima 4,05 nel chiaro).
- Tema chiaro: successo #256740, errore #AF251D, avviso #805100, oro #73570D (ok del proprietario): ≥ 4,5 su tutte le tinte. Daltonismo: 3 casi sotto 4,5 in attesa (DA-CONFERMARE n. 13).
- Foto prima/dopo (Chierico, Paladino, Stregone): `risorse/verifica_08-12/card_prima_dopo/`.

### v0.55.0 — Icone per il tema chiaro + "Prova icone e contrasti"
- Valutazione: SpellIcon esisteva, l'icona degli elementi no → MODULO CONDIVISO `core/widgets/icons/themed_picture_icon.dart` (sceglie la cartella dal tema, se manca il file chiaro usa lo scuro) usato da `spell_icon.dart` e dal nuovo `item_icon.dart`. Test: `light_icons_test.dart`, `themed_icons_test.dart`.
- `tool/make_light_icons.dart` (Dart, dal prototipo della chat): bianco → blu notte #16263A, colori scuriti fino a 3,2 sulla tinta chiara più scura; legge le tinte da `atlas_style.dart` e `atlas_palette.dart`. Create `assets/icons/spells_light/` (391) e `assets/models/items_light/` (348).
- Controllo: per ogni icona e ogni fondo di ogni stile ≥ 60 % dei pixel visibili a contrasto ≥ 3 (scure sul tema scuro, chiare sul chiaro), anche in grigio (luminanza vera). Peggiore: 62 % (incantesimi chiari), 65 % (elementi chiari).
- Modalità sviluppatore > "Prova icone e contrasti" (`dev_contrast_page.dart`): card normale e selezionata, 4 colori con un significato su fondo e card, campione di icone.
- Peso: ≈ +10,4 MB nell'app (DA-CONFERMARE n. 14); sul sito le icone si scaricano solo quando compaiono. FAQ 20.
- Foto e tabella: `risorse/stili_classe_08-12/` (`<stile>_<tema>.png`, `<stile>_<tema>_prova.png`, `contrasti.md`).

### Prove da fare (contrasti e icone, v0.54.1–v0.55.0)
1. Gameplay con lo stile Chierico, scuro: la scelta "Manuale" si legge bene, la descrizione compresa.
2. Stessa pagina con Paladino e Stregone, scuro e chiaro: i raggi, lo scudo e le squame non passano sotto il testo delle card, ma si vedono tra una card e l'altra.
3. Barra laterale del computer nel tema chiaro: la voce attiva si legge bene.
4. Modalità sviluppatore > Prova icone e contrasti: cambia stile in Aspetto e torna; Successo, Errore, Avviso e Oro si leggono su fondo e card.
5. Stessa pagina nel tema chiaro: le icone degli incantesimi e degli oggetti sono blu notte con i colori più scuri; nel tema scuro restano quelle di prima.
6. Stessa pagina con Accessibilità > Acromatopsia: le icone si distinguono ancora dal fondo.
7. Impostazioni > Domande frequenti: c'è la nuova domanda sulle icone del tema chiaro.
8. Dimmi se approvi i valori del daltonismo (DA-CONFERMARE n. 13) e le icone degli elementi nell'app (n. 14).

### v0.55.1 — Daltonismo: valori approvati (n. 13) + controllo ΔE
- Protanopia/deuteranopia chiaro: successo #195BA1, errore #5E0B16, avviso #6B5800; acromatopsia scuro: errore #8F8F8F. Prove riattivate. Icone degli oggetti nell'app: confermato (n. 14).
- Nuovo `test/color_vision_delta_test.dart` (simulazione Machado 2009, ΔE CIEDE2000 ≥ 20): 4 casi errore–avviso in attesa (DA-CONFERMARE n. 15, prove saltate).

### v0.56.0 — Correzioni dalle prove del 08/12 (branch feat/correzioni-prove-0812)
- Valutazione: tutto esisteva; moduli condivisi nuovi solo dove servivano (errore sotto il campo `atlas_field_error.dart`, testo legale diviso in sezioni `core/legal/legal_sections.dart`, icona della voce `compendium/presentation/entry_icon.dart`, regolatore delle scene `style_scenes/scene_governor.dart`).
- Registrazione: il controllo guardava già solo l'username, ma l'errore compariva nel riquadro comune in fondo e mancavano i suggerimenti di autocompletamento (il browser poteva mettere la password altrove). Ora ogni errore è sotto il suo campo, la password accetta qualunque carattere, `AutofillGroup` con username/email/password nuova. Test: `register_form_test.dart`.
- Icone delle condizioni: `EntryIcon` (icona = ID della voce) nella revisione, nella scheda, nel tiro di prova e nella pagina di prova. Test: `compendium/entry_icons_test.dart`.
- Informativa nell'app con titolo e data, sezioni in card, "Apri la versione pubblica"; stessa divisione della pagina pubblica; test `privacy_in_app_test.dart`.
- Scene nel tema chiaro: inchiostro scurito finché il segno tipico arriva a 1,6 (prima 1,00–1,57; nello scuro 1,67–2,35). Foto in `risorse/verifica_08-12/scene_chiaro/`. Test `scene_visibility_test.dart`.
- Fluidità: regola in CLAUDE.md; regolatore che rallenta la scena se i fotogrammi sono lenti; Stregone disegnato da un'immagine (prima 53–56 fps con la CPU ×4, ora 60). Tabella: `risorse/verifica_08-12/fluidita.md`.
- Revisione compendio: bug dell'approvata che spariva (revisione salvata prima del caricamento → sovrascritta); filtri fonte/livello/scuola/classe/testo italiano mancante; "Approva tutti quelli filtrati" con conferma e annulla. Test `compendium/review_filters_test.dart`.
- Non fatti: unione in main (bloccata dal permesso del computer) e .aab (password ancora sbagliata in key.properties): DA-CONFERMARE n. 16. PDF SRD 5.2.1 non presenti (n. 9). FAQ 21.

### Prove da rifare (correzioni del 08/12)
1. Registrazione con una password con simboli (es. "!", "?", spazio): nessun errore sull'username, poi arriva l'email di verifica.
2. Registrazione con un username sbagliato: l'errore compare sotto il campo Username.
3. Modalità sviluppatore > Prova icone e contrasti: le condizioni hanno le loro icone (anche in Revisione compendio e nel tiro di prova).
4. Impostazioni > Dati e privacy > Informativa: titolo con la data, sezioni in card, "Apri la versione pubblica" apre /privacy.
5. Tema chiaro con lo stile Paladino: la scena (scudo, scintille) si vede tra le card.
6. Stile Stregone sul telefono: le scaglie si muovono fluide.
7. Revisione compendio: approva una voce, chiudi e riapri: resta tra le approvate.
8. Revisione compendio: filtra (es. Livello 1 + Mago), "Approva tutti quelli filtrati", poi "Annulla".

## Questionario 11 (branch feat/q11-home-compendio, da feat/correzioni-prove-0812) — decisioni in docs/decisioni/QUESTIONARIO-11.md

### v0.57.0 — Q11-1 Contrasto AAA
- Valutazione: esisteva già tutto (ensureContrast, styledPalette, test): esteso con un minimo per ruolo (`textStrongContrast` 7 per testo principale e secondario; 4,5 per tenue, accento, colori con un significato) e un passaggio unico `readablePalette` che vale per TUTTI gli stili, sugli sfondi e sulle card.
- Card piene (`cardCover` 1,0): con la scena dietro, al 91 % l'errore e il testo secondario non arrivavano ai minimi. Scelta attiva: titolo e descrizione ≥ 7.
- Errore del tema scuro #FF6363 (era #FF5252), uguale in tutti gli stili. Acromatopsia scuro: proposta #969696 (DA-CONFERMARE n. 17), non cambiata.
- Tabella: `risorse/verifica_q11/q11-1/contrasti.md` (anche in `stili_classe_08-12/`); foto prima/dopo di Pergamena, Chierico, Paladino, Warlock a 412 e 1440 px, scuro e chiaro. FAQ 22.

### Prove da fare (Q11-1)
1. Tema scuro, stile Warlock e Chierico: i testi delle card si leggono bene; lo sfondo animato si vede solo tra le card.
2. Tema chiaro, stile Barbaro e Bardo: il testo secondario delle card è più scuro di prima.
3. Gameplay: la scelta "Manuale" selezionata si legge bene in tutti gli stili.
4. Un errore (es. registrazione con un campo vuoto) nel tema scuro: il rosso è un po' più chiaro e si legge sulla card.
5. Accessibilità > Alto contrasto con uno stile di classe: tutto resta leggibile.

### v0.58.0 — Q11-2 Lucien, mascotte di Atlas
- Valutazione: non esisteva niente di simile (nessuna mascotte, nessun fumetto, nessuna guida). Creati moduli NUOVI e condivisi: `core/widgets/mascot/` (AtlasMascot, AtlasSpeechBubble, effetti, palpebre sperimentali) e `features/mascot/` (preferenze, guida, suggerimenti). Toccati solo per agganciarli: Home, Impostazioni (pagina principale, Gameplay, Informazioni, Sviluppatore), ripristina, main.dart. Test: `mascot_test.dart` + menu delle impostazioni.
- Immagini: 15 espressioni in `assets/mascot/lucien_<espressione>.webp` (512 px, fondo trasparente, 676 KB in tutto); "occhi chiusi" lasciata fuori (solo riferimento). **Generate con AI, del proprietario**: per una pubblicazione futura servono immagini con diritti chiari (anche nella scaletta). Crediti invariati.
- AtlasMascot: respiro 4 s, dissolvenza 180 ms, effetti disegnati (scintille, !, ?, puntini, groviglio, goccia, aura); fermo con "Riduci animazioni".
- Guida alla prima apertura: 4 passi, una volta per account (salvato solo sul dispositivo, con l'identificativo dell'account), si rivede da Informazioni > "Guida di Lucien". Testi adatti alla Home di oggi: con la mappa (Q11-4) i passi 2-4 parleranno dei luoghi.
- Suggerimenti una volta sola (Impostazioni, Gameplay); interruttore "Suggerimenti di Lucien" e "Ripristina i suggerimenti" in Gameplay; anche "Ripristina impostazioni" li rimette.
- Palpebre e bocca: provate (Sviluppatore > Prova Lucien) ma **non convincono** (le palpebre coprono le ciocche sopra gli occhi): restano spente. Foto `risorse/verifica_q11/q11-2/palpebre_aperte_meta_chiuse.png`.
- Foto: `risorse/verifica_q11/q11-2/` (guida, suggerimento, prova; 412 e 1440 px, scuro e chiaro; guida anche a 320 px con testo al 130 %). FAQ 23.

### Prove da fare (Q11-2)
1. Accedi con un account: compare Lucien con la guida (4 passi); "Iniziamo" la chiude e non torna più riaprendo l'app.
2. Impostazioni > Informazioni > "Guida di Lucien": la guida si riapre sulla Home; "Salta la guida" la chiude.
3. Impostazioni: in alto il suggerimento di Lucien; "Ho capito" lo chiude per sempre.
4. Impostazioni > Gameplay: suggerimento sui dadi; spegni "Suggerimenti di Lucien" e poi "Ripristina i suggerimenti": tornano.
5. Aspetto > Riduci animazioni: Lucien resta fermo (niente respiro), la guida funziona uguale.
6. Sviluppatore > Prova Lucien: tocca le 15 espressioni, il cambio è in dissolvenza e gli effetti si muovono.

### v0.59.0 — Q11-3 Compendio: Biblioteca, carte, filtri, carta aperta
- Valutazione: esistevano il visore delle voci (`entry_view.dart`) e la Revisione con i suoi filtri. I filtri sono stati **estratti in un MODULO CONDIVISO** (`domain/entry_filters.dart` + `browse/entry_filters_bar.dart`): la Revisione usa gli stessi (`review_filters_bar.dart` tolto). Nuovi: dominio (`compendium_category/choices/browse`, `entry_sort`), pagine in `presentation/browse/`, colori delle scuole in `core/theme/atlas_school_colors.dart`. Toccati: router, barra di navigazione (Compendio), preferenze dell'account, ripristina, AtlasLoader (errore vecchio alla chiusura sistemato). Test: `browse_test`, `category_page_test`, `school_colors_test`, filtri della Revisione.
- **Biblioteca** (Compendio nella barra): ricerca su tutto (IT, EN, alias), riquadri per categoria con il numero di voci ("In arrivo" se non ci sono), aperti di recente.
- **Elenco di categoria**: carte (cornice del colore della scuola, nome scritto sempre) o elenco compatto; filtri a icone (scuola, livello, classe, fonte, "Altri filtri"); ordine (nome, livello, scuola, recenti, preferiti prima); schede Consigliati / Scelti da me / Tutti; NEW finché non apri la voce (per voce e versione, sul dispositivo). Con il testo grande le carte si allargano (2 per riga al 200 %).
- **Carta aperta**: si gira in 340 ms; ‹ › e scorrimento tra le voci; Preferito; "Aggiungi al personaggio" (in arrivo); riga "Cambiato dal 2014" quando c'è.
- Scelte (vista, ordine, scheda, filtri, preferiti) salvate sull'account in **un solo campo** delle preferenze: nessuna regola nuova (n. 19 in DA-CONFERMARE).
- 8 colori delle scuole distinguibili anche con il daltonismo (ΔE ≥ 8 in 4 visioni, contrasto ≥ 3 sulle card di tutti gli stili: `test/school_colors_test.dart`).
- **Attenzione**: tutte le voci dei pacchetti sono "bozze": un utente normale vede "In arrivo" finché non le approvi in Revisione; in modalità sviluppatore si vedono (336 incantesimi, 15 condizioni).
- Fluidità: 60 fps; con CPU ×4 51–54 al primo passaggio (caricamento delle icone), 60 dopo. Tabella `risorse/verifica_q11/q11-3/fluidita.md`. Foto in `risorse/verifica_q11/q11-3/`. FAQ 24.

### Prove da fare (Q11-3)
1. Compendio (barra in basso): Biblioteca con i riquadri; cerca "fireball" e "palla di fuoco": stessa voce.
2. Incantesimi: carte con la cornice della scuola; tocca la vista per passare all'elenco compatto e ritorno.
3. Filtri: Scuola = Invocazione, poi Livello = 3; "Altri filtri" > Concentrazione; la X li toglie tutti.
4. Ordina per scuola e per nome; esci e rientra: ordine e vista restano.
5. Apri una carta: si gira; ‹ › e scorrimento laterale; Preferito; "Aggiungi al personaggio" dice "in arrivo".
6. Scheda "Scelti da me": c'è il preferito appena messo. "Consigliati": scegli una classe (es. Warlock).
7. NEW: le voci mai aperte hanno NEW; dopo averne aperta una, il NEW sparisce solo su quella.
8. Aspetto > testo al 200 %: le carte diventano 2 per riga e niente esce dai bordi.

### v0.60.0 — Q11-4 Home a mappa
- Valutazione: la Home mostrava solo il marchio di Atlas con il motto (**tolto dalla Home**; `AtlasBrand` resta per le altre pagine). "Continua da dove eri" in realtà non esisteva: creato. Nuovi moduli: `features/home/` (luoghi, mappa, card, elenco, "Continua") e il MODULO CONDIVISO `core/widgets/class_symbols/` (simbolo di ognuna delle 12 classi, da riusare in Q11-5). Riusati: motore delle scene (ticker, regolatore, Riduci animazioni), ProfileAvatar, AtlasSettingsCard, "Scegli il dado". Toccati: Home, cornice comune (ricorda l'ultima pagina), Aspetto (nuovo interruttore), preferenze di Aspetto, ripristina, main.dart, testi della guida di Lucien. Test: `home_map_test.dart` + testo grande.
- **Mappa** disegnata (niente immagini): Taverna = Personaggi, Biblioteca = Compendio, Tavolo da gioco = Campagne, Fucina = Dadi, Torre = Impostazioni, strada dorata che scorre. Animazioni leggere: finestre che tremolano, fumo, scintille della Fucina, aloni che pulsano. Segue lo stile: colori dello stile e simbolo della classe (Warlock: occhio e tentacoli; Chierico: raggi).
- Entrare in un luogo: il luogo si ingrandisce e si apre la pagina (300 ms); con Riduci animazioni dissolvenza di 150 ms.
- In alto: ritratto e nome (finché non ci sono i personaggi: foto del profilo e "Nessun personaggio attivo"; il tocco apre Personaggi "in arrivo" con il ritratto che si allarga), avvisi del DM e Prossima sessione "in arrivo", **Continua** (ultima pagina aperta, salvata sul dispositivo).
- Aspetto > **Home a elenco**: gli stessi cinque luoghi in card. Ogni luogo ha il nome per i lettori di schermo; al 200 % le etichette non escono e non si coprono (la pagina scorre).
- Fluidità: 60 fps anche con CPU ×4 (`risorse/verifica_q11/q11-4/fluidita.md`). Foto in `risorse/verifica_q11/q11-4/`. FAQ 25.

### Prove da fare (Q11-4)
1. Apri l'app: la Home è la mappa con i cinque luoghi e la strada dorata che si muove.
2. Tocca la Biblioteca (il disegno o il nome): si ingrandisce e si apre il Compendio. Prova anche Torre, Taverna, Tavolo e Fucina (si apre "Scegli il dado").
3. Apri una categoria del compendio, torna alla Home: "Continua" mostra quella pagina e la riapre.
4. Tocca il tuo ritratto: si allarga nella pagina Personaggi "in arrivo".
5. Aspetto > Stile Warlock e poi Chierico: la mappa prende i colori, l'occhio e i tentacoli (Warlock), i raggi (Chierico).
6. Aspetto > Riduci animazioni: la mappa sta ferma e i luoghi si aprono con una dissolvenza.
7. Aspetto > "Home a elenco": al posto della mappa cinque card con gli stessi luoghi.
8. Testo al 130 % (o 200 % del telefono): le etichette restano leggibili e non si coprono.

### v0.61.0 — Testi ufficiali SRD 5.2.1 (italiano e inglese)
- Valutazione: i testi c'erano solo in inglese e in parte. Nessun modulo nuovo nell'app: cambiano i dati (sorgenti → `tool/build_compendium.dart` → pacchetti), l'attribuzione nei Crediti, il controllo dei nomi non SRD e un'uscita sicura dalla Revisione. Script di estrazione (fuori dal repository): `risorse/database/estrazione_srd/`.
- **339 incantesimi e 15 condizioni** con testo italiano e inglese presi dai PDF ufficiali, senza tradurre nulla (grassetti, corsivi e tabelle compresi). Tutte le voci SRD approvate (come chiesto): gli utenti vedono tutto il compendio.
- Nomi: il nostro nome italiano resta il principale, quello SRD diverso è un alias cercabile (Capanna, Salto); 4 refusi corretti; 3 incantesimi che sono nell'SRD spostati dal pacchetto privato al pubblico. Tabella: `docs/decisioni/SRD-NOMI.md`. Da confermare: DA-CONFERMARE 21.
- Crediti: attribuzione CC-BY-4.0 italiana e inglese, esattamente come nei PDF.
- Controllo dei pacchetti: i nomi dei maghi non passano; "Otto raggi" (otto = 8) sì.
- Revisione: se non ci sono altre bozze e la scheda era aperta da un link diretto, torna alla lista invece di dare errore.
- FAQ 18 aggiornata, FAQ 26 nuova (perché un incantesimo ha due nomi).

### Prove da fare (testi SRD)
1. Biblioteca > Incantesimi > Palla di fuoco: testo italiano completo, niente "Testo italiano in arrivo".
2. Cambia lingua in inglese: lo stesso incantesimo ha il testo inglese ufficiale.
3. Cerca "Capanna": esce Piccolo rifugio. Cerca "Tiny Hut": stesso risultato.
4. Cerca "Mano arcana": c'è, anche senza essere nel gruppo.
5. Apri un incantesimo con una tabella (es. Spruzzo prismatico): la tabella si legge bene.
6. Biblioteca > Condizioni > Prono: testo italiano dell'SRD.
7. Impostazioni > Informazioni > Crediti: le due attribuzioni CC-BY (italiano e inglese).
8. Domande frequenti: c'è la nuova domanda sui due nomi.

### v0.62.0 — Correzioni Home e Biblioteca (prove del 09/12)
- Valutazione: numeri dei riquadri già letti dai pacchetti (mancava solo l'approvazione, arrivata in v0.61.0) → test nuovo. Riscontro del mouse: MODULO CONDIVISO nuovo `core/widgets/common/atlas_hover.dart` (card, riquadri, voci della barra, luoghi della mappa) + `core/theme/atlas_interaction_theme.dart` (tutti i pulsanti Material). Icone dei luoghi: modulo condiviso `core/widgets/navigation/place_glyphs.dart`. Misure della Biblioteca in `atlas_layout.dart` (libraryGrid), colori delle categorie in `atlas_category_colors.dart`. Toccati: barra di navigazione, intestazione fissa (larghezza del contenuto, facoltativa), Biblioteca, Home, mappa, testi. Test: `correzioni_0912_test.dart`, `compendium/library_counts_test.dart`, `home_map_test.dart`.
1. Riquadri della Biblioteca: 339 incantesimi e 15 condizioni, "In arrivo" solo dove non c'è niente (le voci private contano quando sono approvate).
2. Sul computer ogni elemento cliccabile ha la mano, un alone del colore dello stile, un leggero ingrandimento e l'etichetta più chiara (150 ms); con Tab un contorno ben visibile.
3. Mappa: tolta la Fucina; quattro luoghi a rombo con la strada ad anello. I dadi restano dove sono.
4. Nomi dei luoghi ovunque: barra Mappa, Taverna, Tavolo, Biblioteca, Torre con le icone dei luoghi; titoli "Torre · Impostazioni", "Biblioteca · Compendio delle regole 2024", "Taverna · Personaggi", "Tavolo · Campagne" (presi dagli stessi testi della barra: non possono divergere); il lettore di schermo legge "Taverna, Personaggi". FAQ 25 aggiornata, FAQ 27 nuova, "Mappa a elenco" nella ricerca delle impostazioni.
5. Biblioteca sul computer: contenuto centrato largo al massimo 1100, riquadri fissi da 180 con icona grande e alone del colore della categoria (mockup), titolo e ricerca allineati alla griglia. Corretto anche il margine che prima non veniva letto.
6. Home sul computer: barra e card in alto larghe al massimo come gli elenchi e centrate; la mappa cresce in proporzione (fino a 2,4 volte).
7. Novità: analisi e proposta in DA-CONFERMARE 22, niente cambiato.
8. Stile del Bardo: non toccato.
- Corretto anche: con il compendio vuoto la Biblioteca si ridisegnava senza fine.
- Foto prima/dopo (1440, 820, 412 e tema chiaro): `risorse/verifica_q11/correzioni_0912/`.

### Prove da fare (correzioni 09/12)
1. Biblioteca: Incantesimi 339 e Condizioni 15; le altre "In arrivo".
2. Computer: passa con il mouse su un riquadro, una card delle impostazioni, un luogo della mappa e una voce della barra: mano, alone e leggero ingrandimento.
3. Computer: premi più volte Tab: l'elemento raggiunto ha un contorno ben visibile; Invio lo apre.
4. Mappa: quattro luoghi a rombo (Torre in alto, Biblioteca a sinistra, Tavolo a destra, Taverna in basso), niente Fucina.
5. Barra: Mappa, Taverna, Tavolo, Biblioteca, Torre con le icone dei luoghi; apri Torre e Biblioteca: il titolo comincia con lo stesso nome.
6. Con il lettore di schermo (TalkBack o l'Assistente vocale) una voce della barra si legge "Taverna, Personaggi".
7. Biblioteca su computer: griglia centrata con riquadri quadrati; titolo e ricerca allineati al bordo della griglia; prova anche telefono e tablet.
8. Home su computer: le due card in alto non vanno da un bordo all'altro; la mappa è al centro e più grande su uno schermo grande.

**09/12/2026 — Le 8 prove di v0.61.0 (testi SRD) e le 8 di v0.62.0 (correzioni Home e Biblioteca) sono APPROVATE dal proprietario.**
Risposte a DA-CONFERMARE 21–22: Novità con Lucien sì; alias con i maghi sì ma solo nel pacchetto privato; i 52 incantesimi privati li approva il proprietario in Revisione; nelle FAQ "Torre (Impostazioni) > …" la prima volta, poi "Torre".

### v0.63.0 — Novità con Lucien, alias privati, percorsi nelle FAQ
- Valutazione: le Novità c'erano già (pannello): ora le presenta Lucien con lo stesso schema della guida, estratto nel MODULO CONDIVISO `features/mascot/presentation/lucien_scene.dart` (servirà anche alle guide delle pagine). Gli alias privati usano il pacchetto privato esistente con un campo nuovo (`extraAliases`). Test: `whats_new_test.dart`, `search_instance_test.dart`.
- **Novità**: una volta per versione, nel fumetto di Lucien, con "Salta" e "Avanti, avventuriero!"; dopo la guida e mai insieme. **Difetto corretto**: la versione si segna come vista solo quando l'utente chiude o salta il fumetto (prima si segnava al primo disegno della Home anche se le Novità non comparivano).
- **Alias con i maghi** (17 incantesimi SRD, es. il nome con il mago di Piccolo rifugio): solo nella sorgente privata (`risorse/compendio_privato/sorgenti/spells.json`, campo `extraAliases`; script `risorse/database/estrazione_srd/alias_maghi.cjs`). Il pacchetto privato (versione 3) va ricaricato su Storage insieme al punto 10. I nomi italiani con il mago sono "nostro nome + di <mago>": DA VERIFICARE. Il controllo dei pacchetti rifiuta questi alias nei pacchetti pubblici.
- **FAQ**: "Torre (Impostazioni) > …" la prima volta in ogni risposta, poi "Torre > …".

### Prove da fare (v0.63.0)
1. Modalità sviluppatore > "Prova Novità": si apre la Mappa e Lucien presenta le novità nel fumetto; "Salta" lo chiude.
2. Dopo il prossimo aggiornamento del sito: alla prima apertura Lucien presenta le Novità una volta sola; riaprendo non tornano.
3. Con un account nuovo: prima la guida di Lucien, poi (se c'è un aggiornamento) le Novità, mai insieme.
4. Domande frequenti: le risposte dicono "Torre (Impostazioni) > …" e poi "Torre > …".

### v0.64.0 — Guide di Lucien per pagina (nota a Q11-2)
- Valutazione: la guida iniziale esisteva (4 passi, senza evidenziare niente). Nuovo sistema riusabile in `features/mascot/presentation/guide/`: passi (`guide_steps.dart`), elementi evidenziabili (`guide_target.dart`), strato con il "faro" (`guide_overlay.dart`, `spotlight_painter.dart`), guida di una pagina (`page_guide_gate.dart`); scelte della sessione in `provider/guide_session_provider.dart`. Riusati: LucienScene, fumetto comune, preferenze di Lucien. Test: `page_guide_test.dart`.
- Ogni pagina può avere 1–3 passi; ogni passo: testo fisso IT/EN, espressione di Lucien, elemento evidenziato (il resto si scurisce, l'elemento ha un riquadro luminoso). Pulsanti: "Salta" (torna alla prossima apertura dell'app), "Non mostrare più", "Rivedi la guida di questa pagina" (dal 2° passo) e "Avanti"/"Ho capito"; in più il "?" accanto alla ricerca per rivederla.
- Collegate: la guida iniziale (passo 2 evidenzia la mappa, passo 3 le card in alto) e la Biblioteca (2 passi: ricerca e riquadri). Le altre pagine dopo.
- Mai insieme: prima la guida iniziale, poi le Novità, poi la guida della pagina. Con i suggerimenti spenti le guide delle pagine non compaiono. FAQ 28.

### Prove da fare (v0.64.0)
1. Apri la Biblioteca per la prima volta: Lucien spiega la ricerca (illuminata) e poi i riquadri.
2. Al 2° passo tocca "Rivedi la guida di questa pagina": riparte dal primo.
3. Tocca "Salta", poi il "?" accanto alla ricerca: la guida ricompare.
4. "Non mostrare più": riaprendo la Biblioteca non compare più (torna con Torre > Gameplay > "Ripristina i suggerimenti").
5. Torre > Informazioni > "Guida di Lucien": al passo 2 la mappa è illuminata, al passo 3 le card in alto.

### v0.65.0 — Q11-5 Stili delle classi
- Valutazione: gli stili delle classi esistevano già (colori, scena animata, simbolo della mappa). Aggiunti moduli nuovi in `core/widgets/layout/class_decor/` (texture `class_textures.dart`, bordi `class_borders.dart`, strato fermo `class_decor_layer.dart`), il simbolo grande `core/widgets/class_symbols/class_symbol_badge.dart` (riusa i disegni dei simboli della mappa) e il bagliore `core/theme/class_glow_splash.dart` (nel tema di tutti i pulsanti principali). Il Bardo non è toccato. Test: `class_style_test.dart`.
- Ogni classe tranne il Bardo: texture propria (legno bruciato, marmo, corteccia, metallo spazzolato, cuoio, pergamena runica, carta di riso, metallo lucido, mappa, pietra vulcanica, velluto), bordi ai lati (braci, raggi, rami, rivetti e catene, fumo, rune, nuvole, aura, foglie e piume, scaglie, tentacoli), simbolo grande animato in alto a destra nelle pagine principali, bagliore della classe al tocco (500 ms).
- Fluidità: 60 fps per tutti i 15 stili, anche col processore rallentato 4 volte (tabella nel resoconto). Contrasti: titoli ≥ 10 e sottotitoli ≥ 6,3 sopra la texture più forte (AAA). FAQ 29. Scelte prudenti in DA-CONFERMARE #24.

### Prove da fare (v0.65.0)
1. Torre > Aspetto > Stile Warlock: fondo a puntini di velluto, tentacoli ai lati, occhio in alto a destra che si apre, si chiude e guarda.
2. Prova 2–3 altre classi in tema scuro e chiaro: ogni classe ha fondo, bordi e simbolo suoi; i testi si leggono bene.
3. Stile Bardo: tutto come prima (niente simbolo in alto, niente bordi nuovi).
4. Con uno stile di classe tocca un pulsante pieno (es. "Avanti" della guida): un bagliore breve parte dal bordo.
5. Accendi "Riduci animazioni": il simbolo resta fermo e il bagliore non c'è più.

### v0.66.0 — Q11-6 Traguardi
- Valutazione: non esisteva niente. Nuovo modulo `features/achievements/` (elenco fisso `domain/achievement.dart`, stato e coda degli avvisi `provider/achievements_provider.dart`, pagina, riga, avviso, interruttore). Agganci in tre punti già esistenti: tiro di prova (`dice_roll_action.dart`), voci aperte (`entry_viewer.dart`), fine della guida (`lucien_guide.dart`). Test: `achievements_test.dart`.
- Pagina Torre > Profilo > Traguardi (modello Traguardi.dc.html): ottenuti in oro con la data, "Topo di biblioteca" con barra (x di 50), quattro "in arrivo" (prima sessione, un eroe è nato, per un soffio, veterano del tavolo).
- Avviso: Lucien compiaciuto scende dall'alto con il nome del traguardo, ~4 secondi, un tocco lo chiude. Corretto durante le prove: con "Riduci animazioni" del dispositivo l'avviso spariva subito.
- Interruttore "Avvisi dei traguardi" in Gameplay. FAQ 30. Scelte prudenti in DA-CONFERMARE #25.

### Prove da fare (v0.66.0)
1. Torre > Profilo > Traguardi: 7 voci, 4 "in arrivo"; "Topo di biblioteca" mostra quante voci hai aperto.
2. Torre > Gameplay, tira il d20 finché esce 20: Lucien scende dall'alto con "Primo 20 naturale"; in Traguardi c'è la data.
3. Torre > Informazioni > "Guida di Lucien", arriva fino a "Iniziamo": traguardo "Guida completata".
4. Spegni "Avvisi dei traguardi" in Gameplay: niente più avvisi; la pagina Traguardi lo dice.

### v0.67.0 — Domande frequenti presentate da Lucien
- Valutazione: la pagina FAQ esisteva (risposte a tendina). Riusati gli stessi componenti della guida: LucienScene e AtlasSpeechBubble (aggiunto solo `visibleChars`, il testo "che parla" senza che il fumetto cambi misura). Nuovi: `mascot/presentation/lucien_faq.dart` e `mascot/domain/battute.dart`. Test: `faq_lucien_test.dart`.
- Toccando una domanda Lucien compare con la risposta, che scorre come se parlasse; un tocco mostra tutto, un altro chiude; risposte lunghe in battute ("1 di 3", "Avanti"). Con "Riduci animazioni" o la lettura dello schermo: tutto subito. FAQ 31. DA-CONFERMARE #26.

### Prove da fare (v0.67.0)
1. Torre > Informazioni > Domande frequenti: tocca una domanda, Lucien la dice un po' alla volta; tocca una volta (tutto il testo) e un'altra (chiude).
2. Apri "Cosa sono i traguardi?": la risposta è divisa in pezzi con "Avanti".
3. Con "Riduci animazioni" acceso il testo compare subito intero.

### v0.68.0 — Lucien fermo + set mascotte_v3
- Valutazione: componenti esistenti (AtlasMascot, LucienScene, LucienMood) corretti, niente moduli nuovi. Cause dello spostamento: (1) la scena portava Lucien in alto quando l'elemento illuminato era in basso; (2) il cambio di espressione si ingrandiva dal centro; (3) immagini con margini diversi. Ora Lucien ha un solo posto, il cambio parte dal punto d'appoggio in basso e tutte le immagini sono allineate. Test: `lucien_position_test.dart` (ha trovato 3 immagini 2 px sopra il bordo, corrette).
- 16 immagini nuove (WebP 512 px, 740 kB in tutto). Abbinamenti in `LucienMoods`; Lucien confuso nella ricerca senza risultati. DA-CONFERMARE #27.

### Prove da fare (v0.68.0)
1. Torre > Informazioni > "Guida di Lucien": in tutti e 4 i passi Lucien resta nello stesso punto in basso; al passo 2 sale solo il fumetto.
2. Biblioteca, cerca "zzzz": Lucien confuso dice che non ha trovato niente.
3. Prova Novità e domande frequenti su telefono e computer: Lucien sempre nello stesso posto, con il disegno nuovo.

## Tappa 0+1 — Fondamenta e Oggetti (09/12/2026, branch `tappa-fondamenta-oggetti`)
Proposta F0 approvata (DA-CONFERMARE #28). Q11 era già dentro il branch (nessuna unione necessaria).

### v0.69.0 — F1 Fondamenta + Lucien serio
- Valutazione: esistevano solo elenchi senza codice (`Ability`, `DamageType`, `Condition` in lib/rules) e le icone AST/ABL/monete. Ora voci codificate in `lib/rules/caratteristiche/ast.dart`, `abl.dart`, `danni/dmg.dart`, `monete/mon.dart`, `condizioni/cnd.dart` (le regole usano queste); testi SRD nel pacchetto nuovo `rules_srd.json` (sorgente `tool/compendium/source/rules.json`). Colori `core/theme/atlas_damage_colors.dart`, simboli `core/widgets/icons/damage_symbol.dart`. Test con lo stesso nome in `test/rules/<cartella>/`, più `damage_colors_test.dart` e `lucien_serio_test.dart`. Risultati delle regole invariati (prova Lucien verde).
- Lucien serio: pop-up "distruttivi" (AtlasPopup.lucien) e riquadri di errore di rete/salvataggio (AtlasErrorBox.lucien). FAQ 32. DA-CONFERMARE #29.
- NEW uniformato (richiesta del proprietario): un solo componente `core/widgets/feedback/atlas_new_badge.dart`, rosso come sulla mappa, usato da mappa, riquadri, carte ed elenco della Biblioteca.

### Prove da fare (v0.69.0)
1. Torre > Gameplay > Modalità sviluppatore accesa, Biblioteca > Regole: 42 voci in ordine caratteristiche, abilità, tipi di danno, monete; le carte dicono il tipo e la sigla (es. "Abilità · DES").
2. Apri "Furtività": caratteristica Destrezza (DES) e testo inglese con "Testo italiano in arrivo"; apri "Fuoco": simbolo fiamma arancione e cornice dello stesso colore.
3. Tema chiaro e 2 tavolozze per il daltonismo: i simboli dei danni si leggono e si distinguono.
4. Torre > Gameplay > cronologia dei tiri > cancella: nel pop-up c'è Lucien serio.
5. Biblioteca: il NEW sui riquadri, sulle carte e nell'elenco è rosso come sulla mappa della Home.

### v0.70.0 — F2 Regole, un file per regola
- Valutazione: 12 file del motore con più regole ciascuno → 37 file REG nelle cartelle per argomento (stesso codice, generato e controllato), `rules.dart` solo raccolta, catalogo `base/rule_catalog.dart`, scheda `base/rule_info.dart`. Le 12 regole nuove (REG026–REG037) sono Dart puro con i loro test. Voci REG nel pacchetto `rules_srd.json` (spiegazione, esempio, pagina, test collegato). Test: 37 nuovi + `rule_catalog_test.dart`; i vecchi test e la prova Lucien passano uguali. FAQ 33. DA-CONFERMARE #30.

### Prove da fare (v0.70.0)
1. Modalità sviluppatore, Biblioteca > Regole: dopo le monete ci sono 37 regole (icona del libro, sigla REG001…).
2. Apri "Acquisto a punti" (REG028): regola con i costi 8→0 … 15→9, esempio, "SRD 5.2.1, p. 22", cartella e test collegato.
3. Torre > Gameplay, tira il d20 con vantaggio e una CD: risultati come prima (il motore è stato solo riordinato).

### v0.71.0 — F3 Revisione unica
- Valutazione: la Revisione compendio lavorava già su qualunque voce: estesa, non duplicata. Nuovi: `data/shipped_reviews.dart` (revisioni del pacchetto), filtro Tipo e "da riportare" in `review_logic.dart`; lo script scrive `assets/compendium/reviews.json`. Test `review_saved_test.dart` (bug delle approvazioni perse). FAQ 34. DA-CONFERMARE #31.

### Prove da fare (v0.71.0)
1. Modalità sviluppatore > Revisione compendio: "Copia le revisioni" dice "Niente da riportare"; i 354 incantesimi e condizioni sono tra le Approvate.
2. Filtro Tipo = Regola: 37 voci; apri REG028 e premi Approva: si apre la prossima da rivedere.
3. Chiudi e riapri il sito: REG028 è ancora approvata, con "(da riportare)"; "Copia le revisioni" ne conta 1.
4. Approva tutte le fondamenta e le regole che ti convincono, poi "Copia le revisioni" e incollami il testo: le pubblico e compariranno a tutti.

### v0.72.0 — F4 Oggetti: infrastruttura + Contenitori (16)
- Valutazione: il compendio sapeva già mostrare qualunque voce; aggiunti solo il tipo `item` (validatore), le sorgenti a cartelle (`readDirSource` in `tool/compendium/pack_builder.dart`), il pacchetto `objects`, i colori `core/theme/atlas_item_colors.dart`, il colore unico della cornice `presentation/entry_color.dart` (carta, riga, carta aperta), dati `item_facts.dart`, prezzi e fasce `domain/item_price.dart`, filtri in `EntryFilters` + `item_filter_buttons.dart`, pulsanti `entry_viewer_actions.dart` e `light_timer_popup.dart`. Test: `item_colors_test`, `objects_test`, `item_ui_test`. FAQ 35. DA-CONFERMARE #32.

### Prove da fare (v0.72.0)
1. Modalità sviluppatore, Biblioteca > Oggetti: 16 contenitori con cornice chiara color sabbia, "Contenitore" e il prezzo in alto (es. Forziere 5 mo).
2. Apri Forziere: prezzo 5 mo, cambio "0,5 mp · 50 ma · 500 mr", peso 12,5 kg; Torre > Lingua > libbre: 25 lb.
3. Filtro Peso "Oltre 5 kg": restano Barile e Forziere; aggiungi Prezzo "Fino a 1 mo": resta niente o solo quelli giusti; "Togli i filtri" li toglie tutti.
4. Nella carta aperta: "Aggiungi all'inventario" dice che arriva con la scheda; il Preferito funziona.
5. Revisione compendio, filtro Tipo = Oggetto: le 16 voci da approvare.

### v0.72.1 — F4 Oggetti: Luce e fuoco (7)
- Solo dati (stesso generatore e stesse schede): candela, torcia, lampada, 2 lanterne, olio, acciarino. Lampade e lanterne collegate all'olio (6 ore). Test luci in `objects_test.dart`.

### Prove da fare (v0.72.1)
1. Modalità sviluppatore, Biblioteca > Oggetti, filtro Categoria = Luce e fuoco: 7 voci con cornice gialla chiara.
2. Apri Torcia > "Accendi": "Resta: 1 ora"; tocca 5 volte "Passano 10 minuti": compare "Sta per esaurirsi"; ancora una: "Si è spenta".
3. Apri Lanterna a lente sporgente: durata 6 ore, luce in un cono di 18 m (o 60 ft con i piedi).

### v0.72.2 — Correzioni dalle prove del 09/12 (parte 1)
- Valutazione: l'uscita chiudeva solo l'accesso; ora `AuthController` chiama la pulizia comune `core/storage/device_wipe.dart` e il riavvio `app/restartable_app.dart` (valori iniziali in `app/startup_overrides.dart`, prima in main.dart). "Riduci animazioni": `app.dart` e `class_glow_splash.dart` non leggono più il sistema. Test `device_wipe_test.dart` e `reduce_motion_switch_test.dart`. FAQ 36. DA-CONFERMARE #33.

### Prove da fare (v0.72.2)
1. Entra, aggiungi un preferito in Biblioteca e cambia lo stile; Torre > Account > Esci: si torna al login, e con un altro account niente preferito e stile iniziale.
2. Rientra con il primo account: le scelte salvate sull'account tornano.
3. Sul PC dove gli sfondi erano fermi: con "Riduci animazioni" spento lo sfondo si muove; acceso si ferma.

### v0.72.3 — Correzioni dalle prove del 09/12 (parte 2)
- Valutazione: card a misura fissa (`category_page.dart`, `library_grid.dart`, testo interno al massimo 130% con `AtlasLayout.cardMaxTextScale`). Novità a pezzi (`lucien_news.dart`, `newsParts`) e fumetto mai più alto dello schermo (`lucien_scene.dart`). Guida: più elementi per passo (`guide_steps.dart`), striscia libera nella colonna del fumetto (`guide/guide_layout.dart`), voci della barra (`atlas_navigation.dart` wrapItem) e luoghi della mappa (`map/map_place_targets.dart`) evidenziabili, guida e Novità sopra la barra (`lucien_guide_gate.dart`). Test `guide_layout_test.dart`, `lucien_news_parts_test.dart`, `category_page_test.dart`. FAQ 37. DA-CONFERMARE #34.

### Prove da fare (v0.72.3)
1. Biblioteca e Regole con testo al 200%: tutte le card della stessa misura.
2. Telefono: le Novità stanno nello schermo, si leggono a pezzi con Avanti, Lucien accanto.
3. Computer, guida della Mappa (Torre > Informazioni > Guida di Lucien): passo 2 illumina Taverna e Tavolo (mappa e barra), passo 3 Biblioteca, Torre e Continua; il fumetto non li copre.
4. Telefono, passo 2: Lucien non copre la voce Taverna illuminata.

### v0.72.4 — F4 Oggetti: Consumabili (14)
- Solo dati (stesso generatore e stesse schede): acido, acqua santa, antitossina, fuoco dell'alchimista, veleno base, razioni, pozione di guarigione (comune, magica), pergamena magica trucchetto e livello 1, frecce, quadrelli, aghi, proiettili per fionda e per arma da fuoco. Munizioni a lotti (es. 20 frecce) collegate al loro contenitore (faretra, custodia, borsa). Test consumabili in `objects_test.dart`.

### Prove da fare (v0.72.4)
1. Modalità sviluppatore, Biblioteca > Oggetti, filtro Categoria = Consumabili: 14 voci.
2. Apri Pozione di guarigione: rarità Comune, 50 mo, cornice del colore della rarità.
3. Apri Frecce: quantità 20, 1 mo; Faretra e Frecce si collegano a vicenda.

### v0.72.5 — F4 Oggetti: Focus da incantatore (12)
- Solo dati: focus arcani (cristallo, globo, bacchetta, verga, bastone), druidici (rametto di vischio, bacchetta in legno di tasso, bastone di legno), simboli sacri (amuleto, emblema, reliquiario) e borsa per componenti. Ognuno ha "Focus per" (classi); bastoni anche bastone ferrato. Test focus in `objects_test.dart`.

### Prove da fare (v0.72.5)
1. Biblioteca > Oggetti, Categoria = Focus da incantatore: 12 voci.
2. Apri Focus arcano, bastone: "Focus per: Stregone, Warlock, Mago" e in fondo "Anche bastone ferrato".
3. Apri Simbolo sacro, amuleto: Chierico, Paladino; "Indossato o tenuto in mano".

### v0.72.6 — F4 Oggetti: Attrezzatura (24)
- Solo dati: ariete portatile, asta, attrezzi da scalatore, borsa del guaritore (10 usi), campana, cannocchiale, carrucola e paranco, catena, corda, fischietto, lente, manette, pala, piede di porco, rampino, rete, scala a pioli, serratura, sfere metalliche, spago, specchio, spuntoni di ferro (10), tagliola, triboli. Test in `objects_test.dart`.

### Prove da fare (v0.72.6)
1. Biblioteca > Oggetti, Categoria = Attrezzatura: 24 voci.
2. Apri Borsa del guaritore: "Usi: 10", pulsante "Usa una carica" (in arrivo con la scheda).
3. Filtro Peso = senza peso insieme a Categoria = Attrezzatura: solo gli oggetti senza peso.

### v0.72.7 — F4 Oggetti: Vestiti e campo (14) — F4 completata
- Solo dati: abiti da viaggiatore, abiti eleganti, costume, tunica, coperta, giaciglio, tenda, carta, pergamena, inchiostro, pennino, libro, mappa, profumo. La custodia per mappe ora si collega a carta e pergamena. In tutto 87 oggetti (16 + 7 + 14 + 12 + 24 + 14), tutti bozze da approvare in Revisione. Test in `objects_test.dart`.

### Prove da fare (v0.72.7)
1. Biblioteca > Oggetti: "87 voci"; filtro Categoria = Vestiti e campo: 14.
2. Apri Tenda: 2 mo, 10 kg (o 20 lb con le libbre).
3. Revisione compendio, filtro Tipo = Oggetto: 87 voci da rivedere.

### v0.73.0 — Decisioni del 09/12 (#30, #33, #34)
- Valutazione: domanda nuova in `mascot/presentation/lucien_motion_ask.dart` (riusa LucienScene e i suggerimenti "visti una volta" di mascot_provider), mostrata da `lucien_guide_gate.dart` dopo guida e Novità. Lucien trasparente: `lucien_scene.dart` (mascotFaded) e `guide_overlay.dart`. #30 approvata senza modifiche al codice. Test `motion_ask_test.dart`. FAQ 38 e FAQ 37 aggiornata. Unione in main: in attesa dell'ok dopo le prove.

### Prove da fare (v0.73.0)
1. Telefono, guida della Mappa, passo 2: Lucien trasparente sopra la voce Taverna illuminata, che si vede sotto.
2. Sul PC con le animazioni di Windows spente e "Riduci animazioni" spento nell'app: dopo guida e Novità Lucien chiede se ridurle; "No, lasciale": gli sfondi si muovono e la domanda non torna più.
3. Stessa prova su un altro browser, rispondendo "Sì, riducile": l'interruttore in Torre > Aspetto risulta acceso.

## Ripresa del 22/12/2026 (cartelle spostate in `Documents\Progetti`, branch `tappa-fondamenta-oggetti`)
Ordine deciso dal proprietario: 1 percorsi → 3 margini e "Ordina" → 2 revisione → controllo testi IT → 4 FAQ di Lucien → 5 file delle icone → 6 prove (poi STOP: pubblicazione solo con ok) → 7 unione in main → 8 proposta F5.

### Passo 1 — Percorsi (solo documenti, nessuna versione nuova)
- Corretti `CLAUDE.md` (cartelle del progetto e di Amaterasu), `docs/decisioni/PLAY-STORE-TEST-INTERNO.md` (key.properties), `docs/decisioni/CARATTERE-TITOLI.md` (anteprima). Note storiche (AUDIT.md, PASSAGGIO-2026-12-01.md) lasciate com'erano.
- I file generati di iOS e macOS con il vecchio percorso non sono nel repository: si rifanno con `flutter clean`. Chiave Android (`C:\Users\UTENTE\AtlasLantern-chiavi`) e Flutter non sono cambiati.
- `.claude/worktrees/loving-hypatia-610953`: copia pulita, il suo commit `1b1579d` è già su GitHub e nel branch. Lasciata com'è.

### Passo 3 — Margini e "Ordina" (v0.73.1, correzione)
- Valutazione: esisteva già tutto (AtlasFixedHeaderPage + AtlasPageInset, misure di atlas_layout.dart). Il difetto: `category_page.dart` leggeva il margine FUORI dalla pagina, quindi valeva quello del telefono (16) anche sul computer. Ora lo legge dentro (Builder), come la home della Biblioteca (`library_grid.dart`, già giusta). Tutte le categorie, Regole compresa, usano CategoryPage: una correzione vale per tutte, a griglia e a elenco. Stesso margine anche per errore e "nessun risultato" in `compendium_home_page.dart`.
- "Ordina": niente fumetto che copriva la riga sotto; scritta "Ordina: nome" (`compSortBy` IT/EN, tolta `compSort`); in `category_toolbar.dart` la scritta si accorcia con "…" su telefono stretto e testo grande.
- Test nuovi in `test/compendium/category_page_test.dart`: margini su telefono e computer a griglia e a elenco (sul codice vecchio fallisce: 16 invece di 280), Regole, "Ordina" a 320 px con testo al 200%.

### Prove da fare (v0.73.1)
1. Computer, Biblioteca > Incantesimi, a carte e poi a elenco: le carte non arrivano ai bordi, stessi margini di Torre > Impostazioni.
2. Stessa prova in Biblioteca > Oggetti e Biblioteca > Regole.
3. Il pulsante dice "Ordina: nome"; passandoci sopra con il mouse non compare niente sopra la riga sotto.
4. Telefono con testo al 200%: scegli "preferiti prima": la scritta si accorcia con "…" e il pulsante carte/elenco resta visibile a destra.

### Passo 2 — Revisione (v0.73.2, correzione)
- Decisione del proprietario del 10/12/2026 (ripetuta il 22/12): approvati tutti i contenuti SRD fino alla v0.73.0, comprese ABL005 e ABL017 (il motivo del "da correggere" non era nelle voci: nessuna misura in metri dentro). I 52 incantesimi privati restano al proprietario.
- Fatto con lo script, mai a mano: `dart run tool/build_compendium.dart --reviews-in <file>` con 166 voci (87 oggetti, 6 AST, 18 ABL, 13 DMG, 5 MON, 37 REG). Ora 520 voci SRD su 520 approvate; contenuti invariati (0 cambiate). Effetto: Oggetti e Regole si vedono a tutti, non solo in modalità sviluppatore.
- Test aggiornati ai numeri nuovi: `library_counts_test.dart`, `search_instance_test.dart` (520 visibili), `review_saved_test.dart` (le REG si guardano tra le Approvate).

### Prove da fare (v0.73.2)
1. Senza modalità sviluppatore: Biblioteca mostra Oggetti 87 e Regole 79 (non più "In arrivo").
2. Modalità sviluppatore > Revisione compendio: "Da rivedere" vuoto per le voci SRD; filtro Tipo = Oggetto tra le Approvate: 87.

### Passo 4 — Domanda nella vignetta delle FAQ (v0.73.3, ritocco)
- Valutazione: il fumetto è unico (`core/widgets/mascot/atlas_speech_bubble.dart`): aggiunto solo un campo facoltativo `header` (chi non lo usa resta identico). `lucien_faq.dart` ci mette la domanda in grassetto (textSecondary), uguale in tutte le battute; `faq_page.dart` passa la domanda. Lucien resta fermo in basso (LucienScene, invariata).
- Test `test/faq_lucien_test.dart`: domanda nel fumetto; dopo "Avanti" stessa domanda e Lucien nello stesso posto.

### Prove da fare (v0.73.3)
1. Torre > Informazioni > Domande frequenti, tocca una domanda: nel fumetto, sotto "Lucien", la domanda in grassetto, poi la risposta.
2. Una risposta lunga (es. la 30): premi "Avanti": la domanda resta in cima, Lucien non si muove dal basso.

### Controllo testi italiani (solo controllo, nessuna modifica)
- Su 520 voci SRD solo 2 hanno il solo testo inglese: ABL005 Furtività e ABL017 Sopravvivenza (le altre 16 abilità e tutte le altre voci hanno l'italiano). Quasi certamente è il motivo del vecchio "da correggere".
- Il PDF ufficiale `risorse/database/IT_SRD_CC_v5.2.1.pdf`, p. 9, tabella Abilità: 16 righe invece di 18. **Furtività e Sopravvivenza mancano nell'SRD italiano** (l'inglese, p. 8, le ha). In nessun altro punto del PDF c'è il loro "Esempio d'uso". Proposta al proprietario nel resoconto; in attesa.

### Passo 5 — File delle icone (solo documento)
- `docs/audit/ICONE.md`: compendio senza icone mancanti (520 SRD + 52 privati, scure e chiare, nessun duplicato); generiche o imprecise: REG (libro unico), riquadri Mostri, Regole e Oggetti; 16 icone dell'interfaccia che mancano; 14 punti dove c'è già un'icona del proprietario ma l'app usa un simbolo di sistema (serve un piccolo cambio nel pop-up comune, da chiedere).

### Passo 6 — Controlli e prove (22/12/2026, v0.73.3+104)
- `flutter analyze` pulito, `flutter test` 529 superati (prova "Lucien" compresa), `build_compendium --check` superato, `git diff --check` pulito, chiavi IT/EN uguali. Branch inviato su GitHub. **Sito NON pubblicato: in attesa dell'ok del proprietario.**

### ELENCO UNICO DELLE PROVE (sostituisce gli elenchi da v0.69.0 a v0.73.3)
Novità di oggi
1. Computer, Biblioteca > Incantesimi, Oggetti e Regole, a carte e a elenco: stessi margini di Torre, le carte non toccano i bordi.
2. Pulsante "Ordina: nome": passandoci sopra niente fumetto sulla riga sotto. Telefono, testo al 200%, "preferiti prima": si accorcia con "…", il pulsante carte/elenco resta a destra.
3. Senza modalità sviluppatore: Biblioteca mostra Oggetti 87 e Regole 79. Revisione compendio: "Copia le revisioni" dice "Niente da riportare".
4. Domande frequenti: la domanda in grassetto sopra la risposta; nella 30, dopo "Avanti", la domanda resta e Lucien non si muove dal basso.
v0.73.0
5. Telefono, guida della Mappa, passo 2: Lucien trasparente sopra la voce Taverna illuminata.
6. PC con animazioni di Windows spente e "Riduci animazioni" spento: dopo guida e Novità Lucien chiede; "No, lasciale": gli sfondi si muovono e la domanda non torna. Altro browser, "Sì, riducile": l'interruttore in Torre > Aspetto è acceso.
Oggetti (v0.72.0–v0.72.7)
7. Forziere: 5 mo, cambio "0,5 mp · 50 ma · 500 mr", 12,5 kg (25 lb con le libbre). Filtro Peso "Oltre 5 kg": Barile e Forziere; "Togli i filtri" li toglie tutti.
8. Torcia > Accendi: "Resta: 1 ora"; 5 volte "Passano 10 minuti": "Sta per esaurirsi"; ancora una: "Si è spenta". Lanterna a lente sporgente: 6 ore, cono di 18 m (60 ft).
9. Pozione di guarigione: Comune, 50 mo. Frecce: 20, 1 mo, collegata alla Faretra. Focus arcano, bastone: "Focus per: Stregone, Warlock, Mago" e "Anche bastone ferrato". Tenda: 2 mo, 10 kg.
10. Borsa del guaritore: "Usi: 10"; "Usa una carica" e "Aggiungi all'inventario" dicono che arrivano con la scheda; il Preferito funziona.
Correzioni (v0.72.2–v0.72.3)
11. Esci, entra con un altro account: niente preferito, stile iniziale; rientra con il primo: le scelte tornano.
12. PC dove gli sfondi erano fermi: "Riduci animazioni" spento → si muovono; acceso → fermi.
13. Testo al 200%: in Biblioteca e Regole tutte le carte della stessa misura. Telefono: Novità a pezzi con Avanti, dentro lo schermo.
14. Computer, guida della Mappa: passo 2 illumina Taverna e Tavolo, passo 3 Biblioteca, Torre e Continua; il fumetto non li copre.
Fondamenta e regole (v0.69.0–v0.71.0)
15. Biblioteca > Regole: caratteristiche, abilità, tipi di danno, monete, poi REG001–REG037; carte con tipo e sigla (es. "Abilità · DES"). "Fuoco": fiamma arancione e cornice uguale; tema chiaro e 2 tavolozze del daltonismo leggibili.
16. "Acquisto a punti" (REG028): costi, esempio, "SRD 5.2.1, p. 22", cartella e test. Torre > Gameplay, d20 con vantaggio e CD: risultati come prima.
17. Torre > Gameplay > cronologia dei tiri > cancella: Lucien serio nel pop-up. Il NEW è rosso su riquadri, carte, elenco e mappa.

### v0.74.0 — Testi di Furtività e Sopravvivenza, icone del proprietario (22/12/2026)
- **Testi (strada B, decisione del proprietario)**: ABL005 e ABL017 hanno il testo italiano dato dal proprietario, con "**Esempio d'uso.**" come le altre abilità. Segnate con `data.unofficialText: ["it"]` in `tool/compendium/source/rules.json`; la carta aperta (`entry_view.dart`) scrive sotto "Traduzione non ufficiale, non dall'SRD italiano" (`compUnofficialText`). Citazione nei Crediti (`infoCreditsBody` IT/EN). FAQ 39. Test `test/compendium/unofficial_text_test.dart` e `abl_test.dart` aggiornato.
- **Icone**: il pop-up comune (`atlas_popup.dart`) e la riga dei metodi di accesso accettano `iconAsset` (stessa misura 40 e colore; chi non lo passa resta identico). Usate le icone già pronte nei 14 punti di `docs/audit/ICONE.md` (sezione D). Nei 4 pop-up distruttivi si vede Lucien serio, come prima. Test `test/popup_icon_test.dart`.
- **Percorso fuori dal repository**: corretto `risorse/database/estrazione_srd/extract.mjs` (nessun commit: `risorse` non è in Git). Nella stessa cartella hanno ancora il vecchio percorso del Desktop `aggiorna_sorgenti.cjs` e `join.cjs` (non toccati: da correggere se servono).
- Controlli: analyze pulito, 536 test superati (prova Lucien compresa), compendio ok, chiavi IT/EN uguali.

### IDEA DA FARE DOPO F5 (segnata il 22/12/2026, NON iniziata)
- Biblioteca visibile **in sola lettura anche a chi non ha fatto l'accesso**: solo i contenuti SRD (pacchetti pubblici), **mai quelli privati**. Da valutare prima: rotte e schermata d'ingresso, preferiti e "aperti di recente" senza account, nessun cambio alle regole di Firestore (i pacchetti SRD sono già negli asset dell'app).

### Prove da fare (v0.74.0), in aggiunta all'elenco unico qui sopra
1. Biblioteca > Regole > Furtività e Sopravvivenza: testo italiano con "Esempio d'uso." e sotto "Traduzione non ufficiale…"; in inglese niente dicitura.
2. Torre > Informazioni > Crediti: la riga sulla traduzione non ufficiale. Domande frequenti: c'è la 39.
3. Le tue icone nei pop-up: "In arrivo", Novità, nuova versione, scegli un'immagine, Ripristina impostazioni; card Domande frequenti e Ripristina i suggerimenti; riga Email nei metodi di accesso.

### v0.75.0 — Biblioteca: comandi nell'intestazione e ricerca (22/12/2026, pubblicata su Hosting con l'ok del proprietario)
- Valutazione (riuso, niente doppioni): intestazione unica `AtlasSettingsHeader`/`AtlasFixedHeaderPage` + due campi facoltativi (`trailing`, `titleReplacement`; senza, le altre pagine sono identiche); campo di ricerca `SettingsSearchField` + `autofocus`/`onClose`; filtri `EntryFiltersBar` (stessa barra, ora nel pop-up Filtri `category_filters_popup.dart` e, con `onlyActive`, nella riga dei filtri attivi); "nessun risultato" estratto in `search_empty.dart` e usato anche dalla home; ricerca in `browseEntries(query:)` con `normalize` di search_index.dart (Dart puro, offline).
- Nuovo `category_header_actions.dart`: Cerca (icona del proprietario `set_ricerca`), Filtri con il numerino, Ordina, carte/elenco. Titolo e "Ordina: …" misurati con il carattere vero: se non ci stanno, Ordina e vista nel menu ⋮ (icone sempre da 48). Sul telefono il titolo sta su una riga (si rimpicciolisce, mai spezzato) e il sottotitolo va sotto. `category_toolbar.dart` ora ha solo le schede.
- Barra comandi approvata modificata con l'ok del proprietario. Icone mancanti in `docs/audit/ICONE.md` (sezione E). FAQ 40. Test `test/compendium/category_header_test.dart` + `category_page_test.dart` aggiornato. Foto prima/dopo in `risorse/verifica_q11/biblioteca_intestazione_2212/`.

### Prove da fare (v0.75.0)
1. Telefono, Biblioteca > Incantesimi: in alto lente, Filtri e ⋮ (Ordina e carte/elenco dentro); Regole: quattro icone.
2. Tocca la lente: il campo prende il posto del titolo; scrivi "PALLA" o "fireball": restano le voci giuste; "x" chiude e torna tutto.
3. Filtri > Scuola > Invocazione > Fatto: numerino 1 sull'icona e riga "Invocazione · Togli i filtri" sotto l'intestazione; "Togli i filtri" la fa sparire.
4. Cerca "zzzz": Lucien confuso con il messaggio di sempre.
5. Computer: lente, Filtri, "Ordina: livello" scritto e carte/elenco; telefono stretto con testo al 200%: niente esce dallo schermo.

### v0.75.1 — Icone del proprietario nelle sezioni B ed E di ICONE.md (22/12/2026, pubblicata su Hosting con l'ok del proprietario)
- Valutazione: nessun componente nuovo; 24 costanti in `AtlasIcons` (15 `set_*`, 9 `dev_*`, anche in `all`), sostituite solo nei punti B ed E con `iconAsset`/`AtlasIcon`, stessa misura, stesso colore del tema, stessi nomi per il lettore di schermo. Icone non modificate (tutte 96×96).
- Non toccata: la carta "Suoni" in Torre > Gameplay (non elencata in B, resta l'altoparlante di sistema). Sezione A (4 riquadri del compendio) resta aperta.
- Foto scuro/chiaro di Biblioteca, Torre e modalità sviluppatore in `risorse/verifica_q11/icone_2212/`.

### Prove da fare (v0.75.1)
1. Torre > Profilo, Notifiche, Gameplay, Informazioni: icone nuove al posto dei simboli (Traguardi, Personaggio principale, Anteprima, Suoni, Lucien, Guida, Turno, Livello).
2. Biblioteca: Filtri, ⋮, Ordina, carte/elenco con le icone nuove, in tema scuro e chiaro.
3. Modalità sviluppatore e Revisione compendio: icone dev nuove (Copia, Approva, Annulla, Spegni, critico, fallimento).

### Passo 7 — Unione in main (22/12/2026, con l'ok del proprietario)
- Prove del proprietario sulla v0.75.1 superate (icone, ricerca in Biblioteca, cambio account); le altre prove restano aperte qui sopra.
- Controlli: nessuna modifica in sospeso, analyze pulito, 544 test passati, nessun conflitto (main era già contenuto nel branch). Commit di unione `0bc7f14`, main inviato su GitHub. Branch `tappa-fondamenta-oggetti` NON cancellato.
- Fuori da Git: percorsi corretti in `risorse/database/estrazione_srd/aggiorna_sorgenti.cjs` e `join.cjs` (da Desktop a Documents\Progetti).

### Passo 8 — F5 Inventario: proposta (22/12/2026, branch `tappa-f5-inventario`, NIENTE CODICE, attende l'ok)
- Valutazione: la scheda del personaggio NON esiste (la pagina Personaggi dice "in arrivo"); esistono le regole REG029–REG037 (monete, carico, contenitori, usi, consumabili, sintonia, non identificati, luci), 87 oggetti SRD e i pulsanti "Usa"/"Aggiungi all'inventario" che dicono "in arrivo". Il prompt F5 dice: senza scheda non crearlo, proponi come farlo.
- Proposta: uno "scheletro" di personaggio (nome, Forza, taglia) con la sola scheda Inventario, salvato in `players/{uid}/characters/{id}` (servono regole Firestore nuove: da provare sull'emulatore e pubblicare solo con ok; l'eliminazione dell'account deve cancellare anche i personaggi). Passi F5.1–F5.7 e dubbi nella risposta al proprietario del 22/12/2026.

### F5.1 — Modello dei dati del personaggio e dell'inventario (22/12/2026, solo codice Dart e test: niente interfaccia, niente Firestore, niente deploy)
- Decisioni del proprietario (22/12): scheletro di personaggio (nome, Forza, taglia), istanza per campagna prevista ma non costruita; peso delle monete con interruttore nel personaggio, spento all'inizio; "Riposo breve / Riposo lungo / È l'alba" ricaricano solo gli oggetti; sintonia e non identificati solo come dato; munizioni alla tappa delle armi; pozione: toglie, mostra 2d4+2, "Annulla"; "Oggetto personale" come passo separato dopo F5.5.
- Valutazione: niente di simile esisteva; riusati EntryInstance (riga = istanza di un oggetto della Biblioteca), le regole REG029–REG037, i dati veri degli oggetti. Nuova cartella `lib/features/characters/domain/` (11 file, tutti sotto 120 righe): `character.dart` (CharacterBase + PlayState, separati per la futura istanza di campagna), `inventory_item.dart`, `item_stats.dart` (peso per pezzo anche per le confezioni: 20 frecce = 1 lb), `inventory_actions.dart`, `inventory_uses.dart`, `inventory_weight.dart`, `purse_actions.dart`, `character_codec.dart` (lettura tollerante), `character_changes.dart` (si salvano solo i campi cambiati; monete e quantità come differenza), `character_limits.dart`, `item_ids.dart` (identificativi casuali).
- Test: `test/characters/` (27 test, anche due dispositivi con un server finto). Analyze pulito, 571 test passati.
- Offline verificato sul codice: sul sito oggi Firestore tiene i dati solo in memoria (si perdono ricaricando la pagina) e il sito non si apre senza rete (il service worker di Flutter si disattiva da solo). Su Android i dati restano sul telefono da soli. Proposta e regole per F5.2 nella risposta al proprietario del 22/12/2026.
- Versione non cambiata: niente di visibile e niente deploy (sale con il primo passo visibile).
- Da fare in F5.2 (prima del primo personaggio sul sito): regole Firestore sull'emulatore; uscita con avviso se ci sono modifiche non salvate online (con test); eliminazione dell'account che cancella anche i personaggi; esportazione dei dati con i personaggi.

### F5.2 — Regole Firestore dei personaggi (sull'emulatore), offline, uscita ed eliminazione (22/12/2026, v0.76.0+108, NON pubblicata: regole e sito attendono l'ok)
- Decisioni del proprietario: strada A (copia di Firestore sul dispositivo anche sul sito), eliminazione dei personaggi dall'app senza funzione sul server; 7 casi da provare uno per uno.
- Valutazione: esistevano prove delle regole (`test/firestore_rules`), eliminazione S13, uscita con pulizia, esportazione, pop-up comune, `reloadPage()` → tutti estesi, niente doppioni. Nuovi: `core/firebase/firestore_offline.dart`, `features/auth/domain/account_deletion.dart`, `features/characters/` (data: repository, saver, save_issue_store; domain: validation, repair, undo, save_issue; providers; presentation: save_issue_message), `settings/.../account/unsynced_logout.dart`. Interruttore `FeatureFlags.characterRulesPublished = false` (esportazione ed eliminazione non leggono i personaggi finché le regole non sono pubblicate).
- Regole `firestore.rules` (F5.2, NON pubblicate): `players/{uid}/characters/{id}` solo per il proprietario, forma controllata, massimo 300 righe, monete intere anche sotto zero, date dal server. Emulatore: **99/99 come atteso** (65 di prima con lo stesso esito di prima + 34 nuove), Storage 17/17.
- Casi: 1 eliminazione (rete → accesso → personaggi → profilo → account per ultimo; ripetibile) `test/account_deletion_test.dart`; 2 sotto zero `test/characters/below_zero_test.dart`; 3 Annulla `test/characters/undo_test.dart`; 4 salvataggio rifiutato `test/characters/save_issue_test.dart`; 5 uscita `test/logout_unsynced_test.dart` (+ `device_wipe_test.dart`); 6 più schede `test/firestore_offline_test.dart`; 7 regole sull'emulatore. Esportazione con i personaggi `test/data_export_test.dart`.
- Controlli: analyze pulito, 602 test passati, emulatore 99/99 + 17/17. Foto dei due pop-up nuovi (telefono 360 px, scuro e chiaro): `risorse/verifica_q11/f52_popup/`.
- Limiti noti: (a) se l'eliminazione si ferma DOPO il profilo e prima dell'account, rientrando l'app chiede di nuovo un username (poi si può ripetere l'eliminazione); (b) una modifica rifiutata dal server dopo aver chiuso e riaperto la pagina senza rete non viene segnalata (i controlli dell'app sono gli stessi delle regole, quindi succede solo per un errore nostro); (c) sul sito aperto in più schede l'uscita non riesce a svuotare la copia locale (i dati restano illeggibili per un altro account: percorsi per uid e regole). Sito apribile senza rete: DA-CONFERMARE n. 35.
- Con la pubblicazione delle regole partono anche quelle della lista del gruppo già scritte nel file (DA-CONFERMARE n. 10): solo lettura del proprio documento, nessuna scrittura dall'app.

### Prove da fare (v0.76.0, dopo la pubblicazione con l'ok)
1. Impostazioni > Account > Esci con il Wi-Fi spento dopo una modifica: avviso con "Resta", "Riconnettiti e riprova", "Esci comunque".
2. Esci normalmente con la rete: nessun avviso, il sito si ricarica sulla pagina di accesso; entra con un altro account: niente del primo.
3. Sito aperto in due schede: nessun errore in nessuna delle due; esci da una: anche l'altra torna all'accesso.
4. Elimina account senza rete: messaggio "Serve la connessione…", account e dati intatti.
5. Esporta i miei dati: nel file c'è la voce "characters" (vuota finché non ci sono personaggi).

### F5.2 — Pubblicazione delle regole dei personaggi (22/12/2026, ok del proprietario)
- **Confronto prima di pubblicare**: le regole Firestore online (pubblicate il 04/12/2026 alle 17:06 UTC) sono IDENTICHE a `firestore.rules` del commit `0b42c4a` (regole V2), l'ultima versione pubblicata secondo questo diario. Copia di quelle online: `risorse/regole_online/firestore-online-prima-di-F5.2_2026-12-22.rules` (fuori da Git).
- **Come tornare indietro** (se le regole nuove danno problemi):
  1. `git show 0b42c4a:firestore.rules > firestore.rules` (oppure copiare il file salvato in `risorse/regole_online/`);
  2. `firebase deploy --only firestore:rules` (solo le regole Firestore);
  3. `git checkout -- firestore.rules` per riavere il file nuovo nel progetto;
  4. rimettere `FeatureFlags.characterRulesPublished = false` e ripubblicare il sito (`flutter clean`, `flutter build web --no-web-resources-cdn`, `firebase deploy --only hosting`): senza, esportazione ed eliminazione dell'account cercherebbero i personaggi e verrebbero rifiutate.
  In alternativa: Console Firebase > Firestore > Regole > cronologia, si riattiva la versione del 04/12/2026.
- **Pulizia della copia locale non riuscita** (sito aperto in altre schede): ora si segna sul dispositivo e si riprova da sola alla prossima apertura, prima di ogni lettura (`retryPendingCacheClear` in `core/firebase/firestore_offline.dart`, chiamata in `main.dart`; il segno resta anche dopo la pulizia del dispositivo). Test in `test/firestore_offline_test.dart` (6 nuovi).
- Controlli prima della pubblicazione: analyze pulito, 608 test passati, emulatore 99/99 + Storage 17/17.

### DA SISTEMARE (segnato il 22/12/2026, NON iniziato)
- Se l'eliminazione dell'account si interrompe tra il profilo e l'account, al rientro l'app chiede di nuovo l'username: non dovrebbe (dovrebbe proporre di finire l'eliminazione).
- **Pubblicato** (22/12/2026): regole Firestore alle 16:19 UTC (solo `firestore:rules`; Storage e funzioni NON toccate), rilette online e **uguali** a `firestore.rules` del progetto; interruttore `characterRulesPublished` acceso; sito v0.76.0+108 su Hosting dopo `flutter clean` + `flutter build web --no-web-resources-cdn` (analyze pulito, 608 test). Branch `tappa-f5-inventario`, NON unito in main. Prossimo: F5.3 solo con ok.

### Prove da fare sul sito (v0.76.0)
1. Esci con il Wi-Fi spento (Impostazioni > Account > Esci): avviso con "Resta", "Riconnettiti e riprova", "Esci comunque"; "Resta" non esce.
2. Esci con la rete: nessun avviso, la pagina si ricarica sull'accesso; entra con un altro account: niente del primo.
3. Sito aperto in due schede: nessun errore; esci da una, chiudi l'altra, riapri il sito: si apre normalmente.
4. Elimina account senza rete: "Serve la connessione…", account e dati intatti (non serve eliminarlo davvero).
5. Esporta i miei dati: nel file c'è "characters": [] e tutto il resto come prima.

## MODALITÀ NOTTE (22/12/2026): F5.3 → F5.7 senza fermarsi, con l'ok del proprietario a pubblicare solo su Hosting
Regole della notte: un passo alla volta su `tappa-f5-inventario`; a fine passo analisi, test, versione, Novità, commit, push, PROGRESS e Hosting; dubbi → strada più semplice + DA-CONFERMARE; MAI main, regole Firestore/Storage o funzioni. Se la chat si interrompe: ripartire dall'ultimo passo segnato qui sotto.

### F5.3 — Taverna dei personaggi (v0.77.0+109)
- Valutazione: esistevano modello, salvataggio con avviso, regole pubblicate (F5.1–F5.2), card delle impostazioni, pop-up comune, guida di Lucien per pagina → **riusati**. Nuovi moduli condivisi: `core/widgets/inputs/atlas_number_stepper.dart` (− numero +) e `atlas_number_popup.dart` (scrivi un numero), che useranno anche borsa e quantità; `AtlasTextField` con `inputFormatters`/`onSubmitted` facoltativi (senza, identico). Tocca: Home (scheda 1 = Taverna), router (`/characters/<id>`), cornice (voce evidenziata), guide di Lucien. Test: `test/characters/characters_page_test.dart` (10) con un Firestore finto (`page_harness.dart`).
- Fatto: Taverna (`characters_page.dart`) con "Nuovo personaggio", "N di 20", carte in ordine di nome, Lucien se vuota; pop-up nome/Forza/taglia (`character_form_popup.dart`, Forza 1–30 REG001, taglie SRD); scheda (`character_sheet_page.dart`) con "Modifica", cestino con Lucien serio, avviso se il personaggio non c'è più o viene da una versione più nuova (solo lettura). Elenco dal vivo `watchAll` (pulisce gli avanzi di due dispositivi), eliminazione di un personaggio, creazione con avviso se rifiutata (`SaveIssue.isNew`, "Riprova" la ricrea). Avviso "Modifica non salvata": pop-up dalla pagina in primo piano (una volta per sessione) + riga "N modifiche non salvate online" finché restano. FAQ 41. Guide di Lucien: Taverna (2 passi) e scheda (1 passo).
- Controlli: analyze pulito, 618 test passati (Lucien compreso).
- **Pubblicato** su Hosting: v0.77.0+109 (verificato `version.json`).

### F5.4 — Borsa e Carico (v0.78.0+110)
- Valutazione: regole REG029–REG031 e azioni della borsa (F5.1) esistevano → **riusate**; numero con − e + e pop-up del numero (F5.3) riusati; nuovo riquadro unico delle sezioni `sheet/sheet_section.dart` (ora Material, così l'effetto del tocco si vede). Tocca solo la scheda. Test `test/characters/purse_load_page_test.dart` (4).
- Fatto: `sheet/purse_section.dart` (5 monete con icone MON001–005, totale in mo, "Cambia in MO" con conferma e "Già tutto in monete d'oro", interruttore del peso delle monete spento all'inizio con il conto "50 monete = 0,5 kg"); `sheet/load_section.dart` (barra del peso portato su capacità Forza × 15 lb per taglia, colore avviso e testo della regola oltre il limite, velocità in m/ft secondo le Impostazioni; solo avviso). Guida della scheda: passo 2. FAQ 42.
- Controlli: analyze pulito, 622 test passati.
- **Pubblicato** su Hosting: v0.78.0+110 (verificato `version.json`).

### F5.5 — Oggetti nell'inventario (v0.79.0+111)
- Valutazione: azioni dell'inventario, pesi e avvisi (F5.1) e il pulsante "Aggiungi all'inventario" della Biblioteca esistevano → **riusati** (il pulsante ora apre il pop-up invece di "in arrivo"; per le voci non oggetto resta "in arrivo"). Nuovo in Dart puro `domain/inventory_tree.dart` (righe ad albero, destinazioni valide). Tocca: carta aperta della Biblioteca, scheda. Test `test/characters/inventory_page_test.dart` (5); `test/compendium/item_ui_test.dart` aggiornato al comportamento nuovo (senza personaggi spiega di crearne uno, prima diceva "in arrivo").
- Fatto: `inventory/add_to_inventory_popup.dart` (personaggio, già scelto l'ultimo aperto; Addosso o contenitore; quantità di una confezione del manuale; messaggio "Aggiunto: 20 × Frecce…"), `inventory/inventory_section.dart` (albero, quantità e peso per riga, "Contenuto: X di Y", avviso "Troppo pieno", oggetti non più nella Biblioteca segnalati e senza peso, "Aggiungi dalla Biblioteca"), `inventory/item_actions_popup.dart` (quantità, Sposta, Apri nella Biblioteca, Togli con Lucien serio), `inventory/item_move_popup.dart`. Ultimo personaggio aperto in `providers/last_character_provider.dart` (solo per la sessione). Guida della scheda: passo 3. FAQ 43.
- Corretto durante le prove: la Biblioteca diceva "serve un personaggio" se la Taverna non era mai stata aperta (Riverpod 3 mette in pausa l'elenco senza ascoltatori): ora la carta dell'oggetto tiene pronto l'elenco e il pop-up lo aspetta.
- Controlli: analyze pulito, 627 test passati.
- **Pubblicato** su Hosting: v0.79.0+111 (verificato `version.json`).

### F5.5b — Oggetto personale (v0.80.0+112)
- Valutazione: la riga dell'inventario esisteva (InventoryItem) → **estesa** con `personal` (nome, peso), invece di un secondo tipo di riga: stesse azioni (quantità, sposta, togli), stesso salvataggio a campi. Nessun cambio alle regole Firestore (le righe non sono controllate campo per campo: solo il numero, massimo 300). Test `test/characters/personal_item_test.dart` (3).
- Fatto: `domain/personal_item.dart` (riferimento fisso `PERSONAL`, mai un codice della Biblioteca; aggiungi, modifica, controlli: nome 1–40, peso 0–10.000 lb), codifica (`personal: {name, weightLb}`), peso nel carico (`item_stats.dart`), controllo prima di salvare (`problemPersonal`); `inventory/personal_item_popup.dart` (peso in kg o lb secondo le Impostazioni, con la virgola), scritta dorata "Oggetto personale" e icona generica nella riga, "Modifica" nel pop-up della riga, niente "Apri nella Biblioteca". Guida della scheda: passo 4. FAQ 44. Icone mancanti di F5 in `docs/audit/ICONE.md` (sezione F). Scelte della notte in `docs/decisioni/DA-CONFERMARE.md` n. 36.
- Controlli: analyze pulito, 630 test passati.
- **Pubblicato** su Hosting: v0.80.0+112 (verificato `version.json`; il commit è arrivato subito dopo per una riga vuota in fondo a ICONE.md fermata da `git diff --check`, stesso codice).

### F5.6 — Usi degli oggetti e Riposi (v0.81.0+113)
- Valutazione: usi, consumo, ricarica e luce esistevano in Dart (F5.1 `inventory_uses.dart`, regole REG033/034/037) e "Annulla" (F5.2 `character_undo.dart`) → **riusati**; testi della luce della Biblioteca (compLight…) riusati. Nuovi: `domain/item_effects.dart` (formula della pozione, timer della luce di una riga), `inventory/item_use_actions.dart` (dentro il pop-up della riga), `sheet/rest_section.dart`. Test `test/characters/item_uses_page_test.dart` (4).
- Fatto: "Usa una carica" (usi rimasti), "Usa" per i consumabili (all'ultimo la riga sparisce; Pozione di guarigione: "Recuperi 2d4+2 punti ferita", senza tirare i dadi), luci con Accendi / Passano 10 minuti / Spegni salvate nel personaggio e "Butta via quella consumata"; pop-up con "Annulla" dopo carica e consumo; Riposi con la scritta "per ora ricaricano SOLO gli oggetti" e "Annulla". Testo di "Usa" nella Biblioteca aggiornato (prima diceva "arriverà con l'inventario"). Guida della scheda: 3 passi (regola 1–3), il terzo spiega inventario, oggetti personali, usi e Riposi. FAQ 45. Scelte in DA-CONFERMARE n. 37.
- Corretto durante le prove: dopo l'ultima pozione il pop-up della riga si chiude da solo e chiudeva quello con "Annulla" (ora toglie solo sé stesso) e "Annulla" usava un collegamento non più valido.
- Controlli: analyze pulito, 634 test passati.
- **Pubblicato** su Hosting: v0.81.0+113 (verificato `version.json`).

### F5.7 — Controllo finale (v0.81.1+114, correzioni)
- Valutazione: nessuna funzione nuova; si riusano le soglie di `atlas_layout.dart` (nuova `AtlasLayout.isCramped`: larghezza ÷ dimensione del testo sotto 300 = riga stretta) e i componenti esistenti. Tocca: `sheet/sheet_section.dart`, `sheet/purse_section.dart`, `core/widgets/inputs/atlas_number_stepper.dart`. Test nuovo `test/characters/f5_final_check_test.dart` (7).
- Controllato: Taverna e scheda "piena" (nome lungo, Forza 3, taglia Piccola, monete da 9.999.999, contenitori annidati, torcia accesa ×9999, oggetto personale, oltre il carico) in tema scuro e chiaro × telefono 320 px con testo al 200 %, telefono 412 px, computer 1280 px, scorrendo tutta la pagina fino ai Riposi; pop-up Modifica, Cambia in MO, riga della torcia, oggetto personale al 200 %. Ogni volta: niente esce dallo schermo, aree toccabili ≥ 48 px, nome per il lettore di schermo. Animazioni: le pagine nuove non ne hanno di proprie (Riduci animazioni non serve). Uniformità: stessi componenti (SheetSection, pop-up comune, AtlasNumberStepper, AtlasErrorBox). Guide di Lucien: Taverna 2 passi, scheda 3 passi. FAQ 46.
- Corretto: al 200 % su telefono stretto il titolo delle sezioni con "Modifica", le righe delle monete e i numeri lunghi uscivano dallo schermo → comando sotto il titolo, − numero + sotto il nome della moneta, numero che si rimpicciolisce.
- Controlli: analyze pulito, 641 test passati.
- **Pubblicato** su Hosting: v0.81.1+114 (verificato `version.json`). Foto delle pagine nuove (tema scuro e chiaro): `../risorse/verifica_q11/f5_pagine/`.

### Extra della notte — Eliminazione dell'account interrotta (v0.81.2+115, correzione)
- Valutazione: i passi dell'eliminazione (F5.2, `account_deletion.dart`) e il riquadro "Elimina account" delle Impostazioni esistevano → **riusati identici**; nuovo solo un segno sul dispositivo (`auth/data/deletion_marker.dart`, provider in `auth/providers/deletion_pending_provider.dart`) e il riquadro `auth/presentation/widgets/interrupted_deletion_card.dart` nella pagina "Crea username". Nessun cambio alle regole Firestore. Test `test/deletion_interrupted_test.dart` (5).
- Fatto: prima del profilo il segno con il codice dell'account; tolto appena l'account è cancellato; resta dopo "Esci" (`keepOnWipe`). Al rientro, se manca il profilo e c'è il segno di quell'account: "Eliminazione da finire" con "Elimina il mio account per sempre" e "Tengo l'account: scelgo un nuovo username". Limite noto (a) di F5.2 risolto su questo dispositivo; su un altro dispositivo resta (DA-CONFERMARE n. 38). FAQ 47.
- Controlli: analyze pulito, tutti i test passati.
- **Pubblicato** su Hosting: v0.81.2+115 (verificato `version.json`).

### Fine della notte (22/12/2026) — ci si ferma qui, nessuna tappa nuova
In attesa dell'ok del proprietario: prove sul sito, unione in `main`, DA-CONFERMARE n. 36–38, icone mancanti (`docs/audit/ICONE.md`, sezione F).

### Prove da fare sul sito (F5, v0.81.2)
1. Taverna: "Nuovo personaggio" (nome, Forza, taglia), modifica, elimina con conferma; al 20° il pulsante si ferma.
2. Biblioteca → un oggetto → "Aggiungi all'inventario": scegli personaggio e contenitore; nella scheda compare nel posto giusto.
3. Borsa: monete con − e +, "Cambia in MO" con conferma, interruttore del peso delle monete spento all'inizio; carico oltre il limite = solo avviso.
4. Usa una pozione: "Recuperi 2d4+2", poi "Annulla" la rimette. Torcia: Accendi, chiudi e riapri il sito: resta accesa.
5. Riposo breve / lungo / È l'alba: ricaricano solo gli oggetti, con la scritta che lo dice.
6. Senza rete: modifica un personaggio, chiudi e riapri con la rete: la modifica c'è (o compare l'avviso "Modifica non salvata").
7. Telefono con testo al massimo: scheda e pop-up senza pezzi fuori dallo schermo; tema chiaro e scuro.
8. Oggetto personale: nome, peso, quantità; scritta "Oggetto personale"; non compare nella Biblioteca.

## Notte 2 (22/12/2026) — scelte confermate, pozione nei dati, Biblioteca per gli ospiti
Richiesta del proprietario: confermate le scelte DA-CONFERMARE n. 36, 37 (tranne la formula della pozione) e 38; formula della pozione dal codice ai dati; nuovo branch `tappa-biblioteca-ospiti` (NON da pubblicare, NON da unire).

### Pozione nei dati (v0.81.3+116, riordino) — branch `tappa-f5-inventario`
- Valutazione: i dati degli oggetti si leggono già da `item_stats.dart` (`statsOf`, come luce e cariche) → **riusato**: nuovo campo `healingDice` letto da `data.healing`; tolta la mappa scritta a mano in `item_effects.dart`. Tocca la voce OBJ072 (solo `dati.json`, testo SRD identico), il pacchetto `objects_srd.json` (versione 8, voce versione 2, ancora approvata: 87 su 87) e il pop-up "Usa". Test: `item_uses_test.dart` (+1), `objects_test.dart` (+1 controllo).
- Controlli: analyze pulito, tutti i test passati (647), `build_compendium --check` superato.
- **Pubblicato** su Hosting: v0.81.3+116 (verificato `version.json`).

### Biblioteca per gli ospiti (v0.82.0+117, funzione nuova) — branch `tappa-biblioteca-ospiti` (da `tappa-f5-inventario`)
**NON pubblicata e NON unita** (richiesta del proprietario): solo commit e push del branch.
- Valutazione: l'accesso si decide in un solo punto (`access_rules.dart`) → **esteso** con `isGuestRoute` (`/compendium` e categorie); tutte le pagine della Biblioteca leggono da `visibleCompendiumProvider` → **un solo filtro** per l'ospite (`CompendiumData.guestVisible`: solo voci SRD approvate prese dai pacchetti SRD); pop-up comune `AtlasPopup` **riusato** per "Serve l'accesso". Nuovi: `app/guest_shell.dart` (cornice con fonte, Registrati, Entra), `auth/providers/guest_provider.dart`, `auth/presentation/widgets/sign_in_prompt.dart`. Pagina di accesso: "Sfoglia la Biblioteca senza accesso".
- Contenuti privati per l'ospite: pacchetto privato rimasto sul dispositivo cancellato e non letto (`forgetPrivatePacks`); niente nomi in più del pacchetto privato; preferiti e recenti rimasti non mostrati; Revisione, schede e account con indirizzo diretto → accesso. Regole Firestore/Storage: **nessuna nuova** (quelle già scritte chiedono accesso + lista del gruppo; prove S12–S17 sull'emulatore superate, emulatore spento).
- Test nuovi: `test/guest_private_content_test.dart` (ricerca, link diretto, dati rimasti sul dispositivo, file pubblici del sito: 5), `test/guest_library_test.dart` (pagine dell'ospite, telefono stretto al 200%: 6). I test delle pagine con l'accesso ora lo dichiarano (`isGuestProvider` = false): controlli invariati.
- Trovato e NON toccato (modulo approvato): Biblioteca al 200% su 320 px esce dallo schermo (DA-CONFERMARE n. 40). Scelte: DA-CONFERMARE n. 39. Icone: ICONE.md sezione G. FAQ 48.
- Controlli: analyze pulito, tutti i test passati (658, 5 saltati come prima), `git diff --check` ok. Foto (telefono e computer, tema scuro e chiaro): `../risorse/verifica_q11/ospiti/`.

### Prove da fare (Biblioteca per gli ospiti, solo dopo la pubblicazione che deciderai tu)
1. Esci dall'account: nella pagina di accesso tocca "Sfoglia la Biblioteca senza accesso": si apre la Biblioteca con la barra "Sei ospite…".
2. Cerca una voce e aprila: sotto la carta c'è la fonte (SRD 5.2.1, CC-BY-4.0).
3. Tocca Preferito e "Aggiungi all'inventario": compare "Serve l'accesso" con Entra, Registrati e Non ora.
4. Da ospite scrivi a mano un indirizzo come /characters/qualcosa o /settings/account: si va alla pagina di accesso.
5. Con l'accesso tutto è come prima (Biblioteca, preferiti, aperti di recente).
6. Telefono con testo grande: la barra dell'ospite diventa un solo pulsante "Entra o registrati".

### Correzione 40 — Biblioteca al 200% su telefono stretto (v0.82.1+118, correzione) — branch `tappa-biblioteca-ospiti`
Ok del proprietario (23/12/2026): scelta 39 confermata, correzione 40 autorizzata, pubblicazione su Hosting autorizzata (anche la Biblioteca per gli ospiti).
- Valutazione: l'intestazione fissa è il componente comune `AtlasFixedHeaderPage` → **esteso** con `scrollsWithBody` (spento di default: le altre pagine identiche); la Biblioteca lo accende solo con `AtlasLayout.isCramped` (stessa soglia di F5.7). Riquadri: nuovo `library_tile_layout.dart` (misura nome e numero con il carattere vero; cambia colonne e altezza solo se non ci stanno). Tocca `compendium_home_page.dart`, `library_grid.dart`.
- Test: `test/compendium/library_large_text_test.dart` (8, con i caratteri veri dell'app): 320 px al 200% tema scuro e chiaro, ricerca, categorie e carta aperta; testo normale identico a 320, 360, 412 px e computer. Il test della barra dell'ospite ora usa la Biblioteca vera al 200%.
- Controlli: analyze pulito, tutti i test passati (666, 5 saltati come prima), `git diff --check` ok.
- **Pubblicato** su Hosting: v0.82.1+118, compresa la Biblioteca per gli ospiti (verificato `version.json`). Nessuna regola Firestore/Storage, nessuna funzione, niente unione in `main`.
- **Controllo sul sito vero, senza accesso (23/12/2026)**: 14 prove con Chrome guidato da uno script (fuori dal repository), tutte superate: pulsante "Sfoglia la Biblioteca senza accesso"; Biblioteca con la barra dell'ospite e solo i conteggi SRD (339 incantesimi, 87 oggetti); un finto pacchetto privato messo nel browser prima dell'apertura viene **cancellato** e non si trova né per nome né per il nome in più; la ricerca normale funziona; 6 link diretti (Revisione, voce privata nella Revisione, lista del gruppo, scheda, Home, account) portano alla pagina di accesso; link diretto a Incantesimi senza voci private. Inoltre: 11 file JSON del sito senza contenuti privati; pacchetti SRD del sito solo `srd52`; Storage rifiuta il pacchetto privato senza accesso (HTTP 403). Nessuna ripubblicazione della versione precedente necessaria. Foto: `../risorse/verifica_q11/ospiti/live_*.png`.

## Unione in main (23/12/2026)
Ok del proprietario dopo le sue prove (ospite, inventario, modifica senza rete): `tappa-biblioteca-ospiti` (che contiene tutto `tappa-f5-inventario`) unito in `main` senza conflitti (`6d8802b`), analisi e 666 test passati prima dell'unione, `main` inviato su GitHub. Branch non cancellati. Le altre prove restano aperte qui sopra.

## Tappa Sito senza connessione — branch `tappa-sito-offline` (da `main`) — v0.83.0+119, NON pubblicata
- Valutazione: il service worker di Flutter è deprecato e si cancella da solo → **sostituito** da uno nostro (`web/atlas_sw.js`) registrato da `web/atlas_offline.js` (con l'interruttore `ATLAS_OFFLINE_ENABLED` per lo spegnimento da remoto); `web/flutter_bootstrap.js` non registra più quello di Flutter. L'elenco dei file da tenere pronti lo calcola l'app (`lib/core/offline/`, Dart puro + parte web con `dart:js_interop`, nessuna dipendenza nuova), avviata in `main.dart`. Copia di Firestore e uscita: già fatte in F5.2, **riusate** così come sono. Nessuna regola Firestore/Storage, nessuna funzione.
- Trovato con le prove in Chrome e corretto: dopo un'apertura senza rete, tornata la rete, per 60 secondi alcuni file arrivavano dalla copia (versioni mescolate): ora appena la pagina arriva dalla rete tutto torna dalla rete. Lo spegnimento da remoto lasciava la copia (il service worker ancora attivo la ricreava): ora riceve "spegniti" e smette subito.
- Test: `test/core/site_offline_test.dart` (3); `test/web_offline/sw_rules.test.mjs` (7, cosa si copia e cosa mai); `test/web_offline/chrome.test.mjs` (13, Chrome vero sul sito compilato in locale: prima visita, riapertura senza rete con Biblioteca SRD, icone e caratteri, nessun file mancante, 320 px senza rete, versione nuova con e senza rete, copia senza dati privati né dell'account, spegnimento da remoto). Spazio misurato: **28,5 MB** di copia del sito (29,4 MB in tutto sul dispositivo).
- Non provato da me: personaggi senza rete con un account vero e uscita dall'account in Chrome (servirebbe entrare con un account vero: non fatto per non toccare dati veri). Scelte: DA-CONFERMARE n. 41. FAQ 49.
- Controlli: analyze pulito, tutti i test Flutter passati (669, 5 saltati come prima), `git diff --check` ok. Foto: `../risorse/verifica_q11/ospiti/offline_*.png`.

### Prove da fare (dopo la pubblicazione che deciderai tu)
1. Apri il sito con la rete, aspetta mezzo minuto, poi metti il telefono in modalità aereo e riaprilo: si apre, con la Biblioteca.
2. Senza rete, con l'accesso già fatto: ritrovi i tuoi personaggi; una modifica parte quando torna la rete.
3. Senza rete, da ospite: Biblioteca, ricerca, icone e caratteri come con la rete.
4. Dopo una nuova pubblicazione, riapri con la rete: si apre subito la versione nuova (Impostazioni > Informazioni).
5. Esci dall'account, poi senza rete riapri: niente personaggi né dati dell'account, solo la Biblioteca SRD.

## Correzione 0.83.1+120 — dadi senza rete e scaricamento della copia (branch `tappa-sito-offline`)
- Scelta 41 confermata dal proprietario (23/12/2026).
- Valutazione: il tiro non dipende dal dado 3D (risultato a tempo, storico e traguardi solo sul dispositivo): ok già prima. Il visore 3D però legge `template.html` prima di mostrarsi; non era nella copia → senza rete la schermata dei dadi restava con la rotellina per sempre. **Corretto riusando la copia esistente**: il visore (circa 1 MB) entra nella copia (`offlineSkip` in `lib/core/offline/site_offline.dart`), i modelli .glb (11 MB) no. Test: `test/core/dice_offline_test.dart` e prova in Chrome "dadi senza rete".
- Scaricamento: misurato con una linea condivisa da 10 Mbit/s (come un 4G). Prima l'apertura passava da circa 24 a circa 30 secondi con la copia accesa: il service worker partiva subito e riscaricava i file principali. **Corretto**: il service worker si registra solo dopo l'apertura (quando l'app chiede la copia, 3 s dopo la prima schermata; riserva 30 s dopo il caricamento) e scarica 2 file alla volta. Dopo: apertura uguale con la copia accesa o spenta (21–23 s contro 23–25 s). Prova in Chrome: nessun file della copia prima dell'apertura.
- Controlli: analyze pulito, 670 test Flutter passati (5 saltati come prima), regole del service worker 7/7, Chrome 15/15 sulla build pulita, `git diff --check` ok. FAQ 50.

## Tappa Prima apertura — branch `tappa-prima-apertura` (da `main`) — v0.83.2+121
- Unione di `tappa-sito-offline` in `main` (`d95e53c`) con l'ok del proprietario dopo le sue prove dal telefono (riapertura con e senza rete, personaggi, dadi, uscita). Prova su iPhone ancora aperta.
- Misura: `test/web_offline/prima_apertura.mjs` (`npm run misura`): prima visita con linea "4G debole" (1,6 Mbit/s, 150 ms) e CPU x4, sito compilato servito in locale compresso come Firebase Hosting (stessi dati scaricati del sito vero). Tempi ±1 s tra le prove; i dati scaricati sono sempre uguali.
- Passi (un commit ciascuno, build pulita prima di ogni misura):

| Passo | Dati scaricati | Pagina di accesso |
|---|---|---|
| Partenza (v0.83.1) | 3,63 MB | 25,9 s |
| 3a Roboto dentro l'app (niente più Google per i caratteri) | 3,64 MB | 23,3 s |
| 1 Visore 3D dei dadi al primo dado | 3,43 MB | 21,5 s |
| 3b Lexend solo se acceso | 3,40 MB | 21,9 s |

- **Confronto onesto** (stesse condizioni, una dopo l'altra, 2 giri da 3 prove, `BUILD=` per la build di `main`): v0.83.1 **22,6 s** → v0.83.2 **21,45 s** (−1,2 s, −5%), 3,63 → 3,40 MB. La partenza a 25,9 s della tabella era gonfiata (computer più carico). Sul sito vero dopo la pubblicazione: 23,0 s di media (prima 23,4 s), 3,40 MB; controllo dal vivo senza accesso 16/16 (prima visita, senza rete, ritorno della rete).

- Valutazione: Roboto si aggiunge come famiglia dell'app (modo previsto dal motore di Flutter, file Apache 2.0 dei caratteri di Flutter); visore 3D e Lexend si caricano con moduli nuovi piccoli (`lib/core/dice/3d/model_viewer_script*.dart`, `lib/core/theme/dyslexia_font_loader.dart`); modulo dadi toccato solo per il momento del caricamento (ok del proprietario). Visore, Roboto e Lexend restano nella copia senza rete (test).
- **Passo 2 (pipelines di Firestore) NON fatto**: `firebase-firestore-pipelines.js` non è un file in più ma la libreria di Firestore stessa, che FlutterFire carica al posto di `firebase-firestore.js` (188 KB contro 179 KB). L'unico modo previsto (`flutterfire_ignore_scripts`) obbliga a caricare Firestore a mano: un trucco per 9 KB. La stima di −1 s nella proposta era sbagliata.
- **Passo 3c (Alegreya ridotto alle lettere usate) RIMANDATO** come deciso dal proprietario: circa −0,15 MB, serve prima un test su tutte le lettere della Biblioteca e delle traduzioni.
- Trovato durante il lavoro: una build senza `flutter clean` era uscita senza `assets/FontManifest.json` (niente caratteri): la regola "clean prima di ogni build" resta indispensabile.

## Tappa Strumenti, armi e armature — branch `tappa-equipaggiamento` (da `tappa-prima-apertura`) — v0.84.0+122
- **Valutazione** (regola 1):
  - Esisteva già la struttura degli Oggetti (cartelle per voce, schede, filtri, Cerca, "Aggiungi all'inventario"). L'ho **riusata**, senza farne una copia: un elenco unico `isInventoryItem` (`compendium/domain/item_price.dart`) e righe comuni di prezzo e peso (`priceWeightFacts`).
  - Nuove le schede `equipment_facts.dart` e i tipi nel validatore.
  - Tocca la Biblioteca (filtro Categoria con Strumento/Arma/Armatura, scheda) e la Revisione (tipi nuovi).
  - Test: `test/compendium/equipment/`, `test/rules/equipaggiamento/`.
- **Voci** (tutte SRD 5.2.1 IT+EN, tutte **da approvare**):

  | Gruppo | Voci | Conteggio con l'SRD |
  |---|---|---|
  | Strumenti | 37 | 17 da artigiano + 8 altri strumenti (Gioco = 4 varianti, Strumento musicale = 10) |
  | Armi | 38 | 10 + 4 semplici, 18 + 6 da guerra |
  | Proprietà delle armi | 10 | |
  | Padronanze delle armi | 8 | |
  | Armature e scudo | 13 | 3 leggere + 5 medie + 4 pesanti + scudo |

- **Come si costruiscono**:
  - Script fuori dal repository leggono i due PDF e controllano ogni voce tra inglese e italiano: prezzo, peso dimezzato, CD, danni, padronanza, gittata, CA, Forza, Furtività.
  - Gli script scrivono `tool/compendium/source/{tools,weapons,armor}/`; poi `dart run tool/build_compendium.dart`.
  - Nessun testo inventato. Armi e armature non hanno un testo nell'SRD: solo la tabella, quindi niente "Testo in arrivo".
- **Collegamenti**:
  - Arma → proprietà, padronanza, tipo di danno, munizioni (oggetti già esistenti, nessun doppione).
  - Strumento → cosa si fabbrica (oggetti, armi e armature).
  - La scheda mostra i nomi solo delle voci che chi guarda può vedere.
- **Regole REG038–REG050** (`lib/rules/equipaggiamento/`), pronte e provate, **non collegate alla scheda**:
  - strumenti;
  - caratteristica e danni dell'arma, arma pesante, gittata;
  - munizioni con recupero di metà (rimandato da F5), ricarica, padronanze;
  - CA, Forza richiesta, Furtività, armatura senza addestramento, tempi per indossare e togliere.
- **Dubbi e differenze dal 2014**: DA-CONFERMARE n. 42. Icone mancanti (solo proprietà e padronanze): ICONE.md sezione G.
- **Prima apertura**:
  - Confronto alla pari: 22,6 s → 21,45 s, da 3,63 a 3,40 MB.
  - Sito vero: 23,4 → 23,0 s.
  - I pacchetti nuovi pesano 96 KB (circa 14 KB compressi) e arrivano con la Biblioteca, come gli altri. Misura dopo questa tappa: vedi sotto.
- **Pubblicata su Hosting** (solo Hosting: niente regole Firestore/Storage, niente funzioni, niente unione in `main`).
  - Controlli: analyze pulito, 705 test (prova Lucien inclusa), compendio `--check`, `git diff --check`, service worker 7/7, Chrome 21/21 (nuova prova: pacchetti nella copia ma invisibili a un ospite).
  - Sito vero: 19/19, tra cui "ospite: pacchetti pubblicati ma tutti da approvare" e "Biblioteca da ospite: 339 incantesimi, 87 oggetti".
- **Prima apertura dopo la tappa** (stesse condizioni: 1,6 Mbit/s, 150 ms, CPU x4): in locale 20,2 s, sul sito vero 20,0 s, **3,40 MB** (uguale a prima: i pacchetti nuovi non si scaricano all'apertura). Il calo rispetto ai 21,45–23,0 s è carico del computer, non un guadagno di questa tappa.

### Prove da fare (v0.84.0)
1. Accesso + modalità sviluppatore > Revisione compendio: nel filtro Tipo ci sono Strumento, Arma, Proprietà delle armi, Padronanza delle armi, Armatura; le voci sono tutte "da rivedere".
2. Apri "Spada lunga": tipo, danni 1d8 (Tagliente), danni a due mani 1d10, proprietà Versatile, padronanza Fiaccare, prezzo e peso. Nessun "Testo in arrivo".
3. Apri "Strumenti da fabbro": caratteristica Forza, CD 20, Creazione con l'elenco delle armi e armature (nomi italiani).
4. Apri "Mezza armatura" e "Scudo": CA, Furtività, tempi (scudo: azione Utilizzo).
5. Apri "Colpo di striscio" e "Munizioni" (in Regole): testo italiano dell'SRD.
6. Da ospite (senza accesso): la Biblioteca conta 87 oggetti e non mostra armi, armature e strumenti.
7. Con la modalità sviluppatore nella Biblioteca > Oggetti: filtro Categoria con Strumento, Arma, Armatura; "Aggiungi all'inventario" su un pugnale.
8. Leggi DA-CONFERMARE n. 42 (differenze dal 2014, dubbi) e approva le voci in Revisione quando ti tornano.

## Approvazioni e icone — branch `tappa-equipaggiamento` — v0.85.0+123
- **Valutazione**:
  - Le approvazioni si registrano con lo script del compendio (`build_compendium.dart --reviews-in`), senza toccare testi o dati.
  - Le icone usano `AtlasIcons` e `AtlasPopup.iconAsset`, che esistevano già. Nessun componente nuovo.
  - Tocca: pacchetti del compendio, test dei conteggi, 10 file con icone, prove in Chrome.
- **Approvazioni**: registrate 119 voci del 23/12/2026 (ARM001–013, TLS001–037, WPN001–038, WPM001–008, WPP001–010, REG038–050).
  - Prima ho controllato che ognuna esistesse e fosse identica a quella pubblicata nella v0.84.0, su cui il proprietario le ha approvate: nessuna mancante, nessuna cambiata.
  - Pacchetti: armor v2, tools v4, weapons v2, rules v8, tutte le voci approvate.
  - La Biblioteca ora conta **175 oggetti** (87 + 88) e **110 regole** (79 + 31), anche per gli ospiti. Nessun contenuto privato.
- **DA-CONFERMARE 42 confermata**:
  - Le regole erano già come deciso: Spinta fino a 3 m, una munizione per attacco, Cerbottana 7,5 m dai piedi, Fiaccare, Furtività come l'SRD, Colpo di striscio 0.
  - Aggiunto un test che lo controlla. Nessun testo cambiato. Le righe sul 2014 restano da verificare.
- **Icone**:
  - Versioni chiare delle 18 WPP/WPM create con `make_light_icons.dart` (nessuna chiara esistente cambiata).
  - 10 `set_*` aggiunte in `AtlasIcons` (anche in `all`) e usate solo nei punti di ICONE.md F e G, con `nav_compendio` e `set_offline` dove indicato.
  - ICONE.md: F, G e H FATTE, A aperta.
  - Nota: le 28 icone erano già nella cartella al commit `231db26`, quindi sono entrate in quel commit.
- **Controlli**: `flutter analyze` pulito, `flutter test` 707 superati (Lucien compreso), compendio `--check` superato, Chrome locale 21/21.
- **Pubblicata su Hosting** il 23/12/2026. Controllo sul sito vero 19/19: versione 0.85.0+123, armi, armature e strumenti approvati e visibili da ospite, Biblioteca 339/175/110, sito senza rete completo (copia 29,4 MB).
- **Prove da fare**:
  1. Da ospite: Biblioteca > Oggetti, filtro Armi, apri "Spada lunga" (icona, danni 1d8, Fiaccare).
  2. Cerca "fabbro": si apre "Strumenti da fabbro".
  3. Regole: cerca "vessazione" e "versatile", icona visibile in tema chiaro e scuro.
  4. Da utente: "Aggiungi all'inventario" su un'arma, poi nella scheda prova Sposta e Modifica (icone nuove).
  5. Scheda > Borsa: icona Cambio monete; contatore con − e + nuovi.
  6. Personaggi: pulsante Nuovo personaggio con l'icona nuova.
  7. Modalità aereo: Biblioteca e Oggetti si aprono con le icone.

## Unione in main (24/12/2026)
- Con l'ok del proprietario: `tappa-equipaggiamento` (v0.85.0, che contiene tutto `tappa-prima-apertura`) unita in `main` senza conflitti e inviata su GitHub. Prima: nessuna modifica non salvata, analisi pulita e 707 test superati. Branch non cancellati.
- Foto della v0.85.0 spostate in `risorse/verifica_equipaggiamento` (fuori dal repository).

## Dotazioni e lingue — branch `tappa-dotazioni-lingue` — v0.86.0+124
- **Valutazione**:
  - Esiste già? Le dotazioni avevano già i codici OBJ029–035 e le icone; le lingue i codici LNG001–019 nel vecchio database. Nessuna era nel compendio.
  - Riuso: dotazioni come Oggetti (categoria nuova `pack`, stesse schede, filtri e Cerca); lingue come proprietà e padronanze (categoria Regole). "Aggiungi all'inventario" usa `addFromCatalog`, con una sola opzione nuova (`newRow`).
  - Tocca: sorgenti del compendio, tipi e categorie (`pack_validator`, `compendium_category`, `item_price`, `review_logic`), schede (`pack_language_facts.dart`), inventario (`pack_actions.dart`, pop-up), test.
- **Voci (SRD 5.2.1, IT ed EN ufficiali, da approvare)**: 7 dotazioni (OBJ029–035) e 19 lingue (LNG001–019: 10 standard, 9 rare), come le tabelle SRD. Nessun testo italiano mancante, nessuna voce approvata cambiata.
- **Peso**: per tutte le dotazioni la somma del contenuto è uguale al peso della tabella inglese (controllo nel generatore e nei test).
- **Inventario**: la dotazione porta il suo contenitore (zaino, o forziere per il diplomatico) con dentro gli oggetti. La dotazione non è una riga, quindi il peso si conta una volta sola.
- **Dubbi e differenze**: DA-CONFERMARE 43 (pesi della tabella italiana, acciarino mancante nell'intrattenitore, zaino oltre 30 lb in 4 dotazioni, 2014 da verificare).
- **Icone**: nessuna creata. Le dotazioni le avevano già; mancano le 19 lingue (ICONE.md, sezione I).
- **Controlli**: `flutter analyze` pulito, `flutter test` 716 superati (Lucien compreso), compendio `--check` superato, `git diff --check` pulito, Chrome locale tutto OK.
- **Pubblicata su Hosting** il 24/12/2026. Sito vero 21/21: versione 0.86.0+124; da ospite Biblioteca 339/175/110, dotazioni e lingue presenti nella copia ma da approvare e invisibili; senza rete tutto a posto.
- **Prove da fare**:
  1. Revisione: filtro tipo "Lingua" (19 voci) e "Oggetto" con le 7 dotazioni da approvare.
  2. Apri "Dotazione da scassinatore": prezzo 16 mo, peso 21 kg, Contenuto con "10 × Candela".
  3. Apri "Nanico": Lingua standard, Tiro su 1d12 3–4.
  4. Da utente (modalità sviluppatore): "Aggiungi all'inventario" sulla dotazione: arriva lo zaino con 10 righe dentro, carico +21 kg.
  5. Stessa prova con la dotazione da diplomatico: tutto nel forziere.
  6. Da ospite: Biblioteca sempre 339 / 175 / 110, nessuna dotazione né lingua.
  7. In modalità aereo: Biblioteca e Revisione si aprono.

## Approvazioni, zaino e icona delle lingue — branch `tappa-dotazioni-lingue` — v0.87.0+125
- **Valutazione**:
  - Le approvazioni si registrano con lo script del compendio, come nella v0.85.0.
  - Zaino: si modifica `pack_actions.dart` (una funzione nuova, `splitPack`) e il messaggio del pop-up. Nessun modulo nuovo; gli inventari salvati non si toccano.
  - Icona: un solo punto, `entry_icon.dart`. Tocca: pacchetti, conteggi nei test, prova in Chrome, ICONE.md, DA-CONFERMARE 43.
- **Approvazioni**: registrate le 26 voci del 23/12/2026 (OBJ029–035, LNG001–019). Prima ho controllato che nessuna fosse cambiata dopo la v0.86.0: nessun cambio, 0 voci cambiate nei pacchetti. La Biblioteca ora conta **182 oggetti** e **129 regole**, anche per gli ospiti.
- **Zaino** (DA-CONFERMARE 43, proposta B): quando si aggiunge una dotazione, il contenitore non supera la sua capacità.
  - Se il contenuto è troppo, la riga più pesante va addosso, e si ripete finché il resto ci sta. Il messaggio finale lo dice.
  - Fuori restano: le razioni per avventuriero, esploratore e scassinatore; razioni e costumi per l'intrattenitore. Il peso totale è uguale.
  - Test per tutte e 7 le dotazioni.
- **Icona delle lingue**: LNG000 (tua) e la sua versione chiara, scelta in `entry_icon.dart` per tutte le LNG001–019. Nessuna icona chiara esistente cambiata. Foto controllate in scuro e chiaro (Revisione e carta della lingua). ICONE.md sezione I: FATTO.
- **Controlli**: `flutter analyze` pulito, `flutter test` 718 superati (Lucien compreso), compendio `--check` superato, `git diff --check` pulito.
- **Pubblicata su Hosting** il 24/12/2026, dopo la prova in Chrome sul computer (30/30). Controllo sul sito vero 22/22:
  - versione 0.87.0+125;
  - da ospite Biblioteca 339/182/129, con le 26 voci approvate e visibili;
  - nei pacchetti pubblicati solo voci `srd52` (nessun contenuto privato);
  - icona LNG000 scura e chiara; senza rete tutto a posto.
- **Prove da fare**:
  1. Da ospite: Biblioteca > Regole, cerca "Nanico": icona della lingua, Tiro su 1d12 3–4.
  2. Da ospite: Oggetti, filtro Categoria "Dotazione": 7 voci.
  3. "Aggiungi all'inventario" sulla dotazione da esploratore: il messaggio dice "10 × Razioni addosso"; nello zaino restano 30 lb.
  4. Stessa prova con l'intrattenitore: razioni e costumi addosso. Con il diplomatico tutto nel forziere, nessuna frase in più.
  5. Revisione, filtro "Lingua" con "Approvate": 19 voci con l'icona, in tema scuro e chiaro.
  6. Modalità aereo: Regole e Revisione si aprono con l'icona delle lingue.

## Talenti e background — branch `tappa-talenti-background` (da `tappa-dotazioni-lingue`) — v0.88.0+126
- **Valutazione**:
  - Esiste già? Le categorie Talenti e Background c'erano già, vuote ("In arrivo"); codici e icone TLN e BCK nel vecchio database; REG023 (livelli dei talenti) c'era già e non cambia.
  - Riuso: stesse sorgenti a cartelle, stesse schede (`entry_facts`), lo stesso filtro Categoria degli oggetti (`data.category`), Cerca e Revisione. Regole di calcolo nuove in `lib/rules/origini/`, un file per regola.
  - Tocca: pacchetti nuovi `feats` e `backgrounds`, tipi (`pack_validator`, `review_logic`, `compendium_repository`), etichette e ordine, regole e test. Nessun collegamento alla scheda del personaggio.
- **Voci (SRD 5.2.1, IT ed EN ufficiali, da approvare)**:
  - 17 talenti: 4 Origini, 2 Generali, 4 Stile di combattimento, 7 Doni epici.
  - 4 background: Accolito, Criminale, Sapiente, Soldato.
  - 5 regole: REG051–055.
  - Conteggi uguali all'SRD, nessun testo italiano mancante. Ogni frase è controllata sul PDF da uno script.
- **Regole di calcolo** (solo motore, con test sui dati veri):
  - REG051 prerequisiti;
  - REG052 talenti ripetibili;
  - REG053 aumento di caratteristica (massimo 20 o 30);
  - REG054 aumento del background;
  - REG055 equipaggiamento A o B.
- **Dubbi e differenze**: DA-CONFERMARE 44 (simbolo sacro a scelta, libro, virgola mancante nel Sapiente, valore del pacchetto A, punto perso al massimo; 2014 da verificare).
- **Icone**: nessuna mancante (ICONE.md, sezione J).
- **Controlli**: `flutter analyze` pulito, `flutter test` 737 superati (Lucien compreso), compendio `--check` superato, `git diff --check` pulito.
- **Pubblicata su Hosting** il 24/12/2026, dopo la prova in Chrome sul computer (31/31). Controllo sul sito vero 24/24:
  - versione 0.88.0+126;
  - talenti, background e REG051–055 pubblicati ma da approvare;
  - da ospite Biblioteca sempre 339/182/129, con Talenti e Background "In arrivo";
  - senza rete tutto a posto.
- **Prove da fare**:
  1. Revisione: filtro tipo "Talento" (17 voci) e "Background" (4 voci), da approvare.
  2. Apri "Lottatore": Talento Generale, prerequisito 4º livello e Forza / Destrezza 13, aumento +1 fino a 20.
  3. Apri "Soldato": equipaggiamento A con "lo stesso scelto sopra", B 50 mo.
  4. Da utente (modalità sviluppatore) in Biblioteca > Talenti: filtro Categoria "Talento Dono epico" (7 voci).
  5. Regole: cerca "REG053" e "REG055" (da approvare, con esempio).
  6. Da ospite: Talenti e Background "In arrivo", Regole sempre 129.
  7. In modalità aereo: Talenti e Background si aprono in Revisione.

## Approvazioni, guida di Lucien una volta sola, Novità e barra sempre presente — branch `tappa-talenti-background` — v0.89.0+127
- **Valutazione**:
  - Esiste già? Sì: guida (`lucien_guide_gate.dart`, `page_guide_gate.dart`, `guide_session_provider.dart`), Novità (`whats_new.dart`), cornice (`main_shell.dart`, `atlas_navigation.dart`). Si modificano; un solo modulo nuovo, `core/changelog/news_rule.dart` (regola pura delle Novità).
  - Tocca: preferenze di Lucien (chiave `mascot.v1`), pulizia all'uscita (`device_wipe.dart`), router (navigatore della cornice), Novità (campo `lucien`). Nessuna regola Firestore/Storage, nessuna funzione.
  - Test: prove nuove `lucien_once_test`, `news_rule_test`, `bottom_bar_always_test`; aggiornati `main_shell_test` e `page_guide_test`.
- **Approvazioni (24/12/2026)**: registrate con lo script del compendio 17 talenti, 4 background e REG051–055. Prima ho controllato che nulla fosse cambiato dopo la v0.88.0: nessun cambio, 0 voci cambiate. Ora: Regole **134**, Talenti **17**, Background **4**, visibili anche agli ospiti.
- **Dubbi**: DA-CONFERMARE 44 confermata; zaino della 43 confermato; righe sul 2014 restano DA VERIFICARE.
  - **Da fare quando collegheremo la scheda**: prima di un aumento di caratteristica che fa perdere un punto (es. Forza 19 con +2), l'app deve **avvisare e chiedere conferma**.
- **Guida di Lucien solo al primo accesso: le cause vere del ritorno** (tre, tutte corrette):
  1. **L'uscita dall'account cancellava il "visto"**: `wipeDeviceData()` toglieva tutte le preferenze, compresa `mascot.v1`. Ora `mascot.v1` è fra le chiavi tenute (`keepOnWipe`): contiene solo codici di account (uid) e scelte di Lucien.
  2. **"Salta" valeva solo fino alla chiusura dell'app** (`guide_session_provider.dart`). Ora "Salta" segna la guida vista per sempre, sia la guida iniziale sia quelle delle pagine.
  3. **Mentre l'account si caricava, l'app usava "local"**: la guida poteva comparire per un attimo e il "visto" finire sotto "local" invece che sotto l'account. Ora finché l'account non è caricato la guida non si decide.
  - Controllato: ricarica del sito e aggiornamento di versione non toccano `mascot.v1`; "Ripristina i suggerimenti" non fa tornare la guida iniziale; "Rivedi la guida", il "?" e "Ripristina impostazioni" funzionano come prima. L'eliminazione dell'account azzera tutto (giusto).
  - **Proposta (non fatta, serve una regola Firestore)**: su un dispositivo nuovo la guida può comparire una volta. Per evitarlo: un campo `guideSeen: true` nel profilo dell'utente in Firestore, letto all'accesso. Richiede di permettere quel campo nelle regole di `users/{uid}`: si fa solo con il tuo ok e una prova sull'emulatore.
- **Novità di Lucien**: il fumetto compare una volta e solo se fra l'ultima versione vista e quella installata c'è una funzione o un contenuto nuovo (campo `lucien` nelle Novità; di base sì per le versioni `x.y.0`, no per le correzioni). Correzioni e lavori interni restano solo nell'elenco Novità. Più versioni saltate: un solo fumetto con la prima riga di ciascuna (al massimo 6).
- **Barra in basso sempre presente sul telefono** (sostituisce la vecchia scelta "solo sulla pagina principale" in `atlas_navigation.dart`):
  - in ogni pagina dopo l'accesso: Home, sottopagine, schede dei personaggi, carte aperte, scelta del dado, impostazioni;
  - voce giusta evidenziata; toccarla chiude ciò che sta sopra e porta alla pagina principale della voce; il tasto Indietro funziona come prima;
  - dalle pagine dei personaggi, con modifiche non salvate online, prima compare l'avviso "Modifica non salvata";
  - niente coperto: le pagine finiscono sopra la barra; con la tastiera aperta il contenuto resta sopra la tastiera; 320 px con testo al 200% senza errori;
  - accesso e registrazione restano senza barra; gli ospiti tengono la loro cornice; computer e tablet non cambiano.
  - **Nota per il futuro**: la modalità campagna avrà una **navigazione a parte**, da progettare con la sua tappa.
- **Foto da telefono**: 40 pagine × tema scuro e chiaro = 80 foto in `risorse\verifica_barra` (fuori dal repository). La barra c'è in tutte. Nei test il dado 3D e la lista del gruppo restano vuoti (servono il browser e Firestore): è atteso.
- **FAQ 58**: "Quando compare la guida di Lucien?". FAQ 28 corretta ("Salta" ora vale per sempre).
- **Controlli**: `flutter analyze` pulito, `flutter test` 753 superati (Lucien compresa), compendio `--check` superato, `git diff --check` pulito.
- **Pubblicata su Hosting** il 24/12/2026, dopo la prova in Chrome sul computer (26/26 + 7). Controllo sul sito vero 25/25:
  - versione 0.89.0+127;
  - da ospite Biblioteca 339/182/134, Talenti 17 e Background 4 visibili e apribili;
  - nei pacchetti pubblicati solo voci `srd52` (nessun contenuto privato); senza rete tutto a posto.
- **Prove da fare**:
  1. Accedi con il tuo account: la guida di Lucien NON compare (l'avevi già vista). Se compare una volta, tocca "Salta": non deve tornare più.
  2. Esci e rientra, poi ricarica il sito: la guida non torna.
  3. Torre > Informazioni > "Guida di Lucien": si riapre. Il "?" della Biblioteca riapre la sua guida.
  4. Sul telefono apri una carta della Biblioteca, la scheda di un personaggio e Torre > Gameplay > "Scegli il dado": la barra in basso c'è sempre, con la voce giusta accesa.
  5. Da una sottopagina tocca "Mappa" nella barra: torni alla Mappa. Il tasto Indietro funziona come prima.
  6. Apri un campo di testo (es. Cerca): la tastiera non copre il campo.
  7. Da ospite: Biblioteca con Talenti 17 e Background 4; apri "Abile" e "Soldato".
  8. Al primo avvio della v0.89.0 Lucien presenta le Novità una volta; alla prossima correzione (es. 0.89.1) nessun fumetto.

## PROPOSTA — Incantesimi funzionanti — branch `tappa-incantesimi-motore` (da `tappa-talenti-background`, 24/12/2026) — SOLO PROPOSTA, nessun codice
Obiettivo: gli incantesimi SRD della Biblioteca diventano "usabili" al tavolo (tiri, CD, danni, cure, condizioni, slot), sempre con la **conferma del giocatore** e con l'ultima parola al DM.

**1. Cosa si riusa (c'è già)**
- **Dati**: 339 incantesimi SRD approvati in `spells_srd.json`. Per ognuno ci sono già livello, scuola, classi, tempo di lancio, gittata, componenti, durata, concentrazione e rituale. Testi IT/EN approvati, compreso "Ai livelli superiori".
- **Dadi**: `dice_service.dart` e `dice_roll_result.dart` (tiro con modificatore, vantaggio/svantaggio, CD facoltativa nascosta dal DM).
- **Regole già pronte**:
  - test d20 ed esito: REG004–REG008;
  - bonus del tiro salvezza: REG010;
  - dadi di danno e critico: REG017;
  - resistenze e immunità: REG018;
  - effetti delle condizioni: REG013–REG016 (con le 15 condizioni CND e i tipi di danno DMG nel compendio);
  - punti ferita e tiri contro la morte: REG019–REG020;
  - riposi: REG021–REG022;
  - caratteristiche e competenza: REG002–REG003.
- **Calcoli già scritti ma senza codice REG** (cartella `lib/rules/incantesimi/`): attacco con incantesimo, CD del tiro salvezza, CD della concentrazione, crescita dei trucchetti. Vanno controllati sull'SRD e diventano regole REG con i loro test.
- **Interfaccia**: carta dell'incantesimo (`EntryView`), filtri e ricerca della Biblioteca, riquadro errori, istanze del compendio (l'originale non si tocca mai).

**2. Cosa manca**
- **Slot incantesimo** (quanti per livello, spesi e recuperati): servono le Classi.
- **Incantesimi del personaggio**: conosciuti/preparati e caratteristica da incantatore. Servono Classi e Specie.
- **Dati di comportamento** degli incantesimi: tipo di tiro, caratteristica del tiro salvezza, dadi e tipo di danno, area, condizioni applicate, potenziamento con slot superiore. Oggi c'è solo il testo.
- **Stato in gioco**: concentrazione attiva, durata, condizioni su sé o sugli altri.
- **Schermata "Lancia"**: riepilogo, dadi, conferma.

**3. Incantesimi SRD divisi per comportamento**
Conteggio automatico sul testo inglese (339 voci): è **approssimato** e ogni voce va confermata a mano prima del codice. I gruppi si sovrappongono: Palla di fuoco, per esempio, è tiro salvezza, area, danni e potenziamento.

| Gruppo | Voci (circa) | Note |
|---|---|---|
| Tiro per colpire (attacco con incantesimo) | 21 | es. Dardo di fuoco, Raggio rovente |
| Tiro salvezza del bersaglio | 139 | CD dell'incantatore, caratteristica nei dati |
| Danni con dadi | 102 | tipo di danno dal compendio DMG |
| Cura (recupero di punti ferita) | 11 | es. Cura ferite, Parola guaritrice |
| Punti ferita temporanei | 6 | |
| Applica una condizione | 87 | le 15 condizioni CND |
| Area (sfera, cono, cubo, linea, emanazione, cilindro) | 97 | per ora solo indicazione, niente mappa |
| Concentrazione | 133 | dato già presente |
| Rituale | 29 | dato già presente |
| Potenziamento con slot superiore o trucchetto che cresce | 124 | |
| Modifica valori (CA, bonus, vantaggio) | 38 | es. Armatura magica, Scudo |
| Evocazioni (schede di creature) | 17 | aspettano i Mostri |
| Lancio come reazione / azione bonus | 4 / 23 | |

Divisione **esclusiva** per comportamento principale:
- tiro salvezza 137;
- solo testo 136, cioè effetti narrativi o di utilità: la decisione resta al DM e l'app mostra solo il testo;
- tiro per colpire 21;
- condizione senza tiro 19;
- danni automatici 15 (es. Dardo incantato);
- cura 7;
- PF temporanei 4.

**4. Regole fisse della proposta**
- **Dati nel JSON, comportamento nel codice**. Nei `dati.json` degli incantesimi vanno solo codici, mai parole:
  - `attack: ranged|melee`;
  - `save: dex`;
  - `damage: [{dice: "8d6", type: "DMG006"}]`;
  - `area: {shape: "sphere", feet: 20}`;
  - `conditions: ["CND..."]`;
  - `upcast: {dicePerSlot: "1d6"}`.

  Il comportamento sta in `lib/rules/incantesimi/`, un file per regola. **I testi approvati restano identici**: cambiano solo i dati, quindi la voce torna "da approvare" solo per i dati e il testo non si tocca.
- **Niente si applica da solo**: l'app calcola e propone (es. "8d6 fuoco, TS Destrezza CD 15, metà se riesce"); il giocatore conferma ogni passo e il DM può correggere. Niente decisioni sugli altri personaggi.
- **Incantesimi privati** (fuori SRD): i loro dati di comportamento vanno solo nel pacchetto privato su Storage, generato dallo script, mai nel repository.

**5. Con il personaggio di oggi (nome, Forza, taglia, borsa, inventario)**
- **Si può già fare**:
  - leggere e filtrare gli incantesimi;
  - "Scelti da me";
  - tirare i dadi di danno o di cura di una voce (es. 8d6), con il risultato spiegato e il critico (REG017);
  - applicare resistenze e immunità a un numero inserito a mano (REG018);
  - calcolare la CD della concentrazione da un danno (`concentrationDc`);
  - vedere quali condizioni impone un incantesimo, con gli effetti (REG013).
- **Aspetta Specie e Classi**:
  - caratteristica da incantatore e bonus di competenza, quindi CD e bonus di attacco del personaggio;
  - slot per livello e loro recupero;
  - incantesimi conosciuti o preparati;
  - crescita dei trucchetti con il livello;
  - incantesimi innati delle specie.
- **Aspetta i Mostri**: evocazioni con scheda e tiri salvezza dei bersagli.

**6. Passi piccoli proposti** (ogni passo: analisi, test e pubblicazione, come sempre)
1. **REG per i 4 calcoli già scritti**: attacco, CD, concentrazione, trucchetti. Si verificano sull'SRD.
   - Rischio: basso.
   - Prove: test con esempi dell'SRD e prova Lucien.
2. **Schema dei dati di comportamento** e validatore del pacchetto. Prima si fanno 10 incantesimi campione, uno per gruppo.
   - Rischio: medio, perché tocca le voci approvate (solo i dati).
   - Prove: il validatore rifiuta codici sconosciuti; testi invariati (confronto automatico).
3. **"Tira dalla carta"**: sulla carta dell'incantesimo, i pulsanti "Tira danni" / "Tira cura" con lo slot scelto (potenziamento). Non serve la scheda.
   - Rischio: basso.
   - Prove: dadi giusti per ogni livello di slot; 48 px; tema chiaro e scuro.
4. **Dati per gruppo**, a lotti di circa 30 voci, ognuno da approvare: prima tiro per colpire e danni automatici, poi tiri salvezza, cure, condizioni.
   - Rischio: è lavoro lungo; per non sbagliare, uno script confronta i numeri con il testo.
   - Prove: per ogni lotto, conteggi e controllo sul testo.
5. **Dopo Classi e Specie**: slot e incantesimi del personaggio, e la schermata "Lancia" con conferma, concentrazione attiva e durata.
   - Rischio: alto, perché tocca la scheda.
   - Prove: prova Lucien, annulla, due dispositivi, senza rete.

**7. Scelte per te (massimo 5, con il mio consiglio)**
1. **Da dove partire?**
   - A) "Tira dalla carta" subito, senza scheda;
   - B) aspettare Classi e Specie.

   **Consiglio A**: è utile già al tavolo e prepara i dati.
2. **Quanti incantesimi con i dati di comportamento?**
   - A) tutti i 339;
   - B) solo quelli con numeri (circa 200), mentre i "solo testo" restano testo.

   **Consiglio B**: per gli altri decide il DM.
3. **Aree.**
   - A) solo l'indicazione (forma e misura);
   - B) un aiuto per contare le creature colpite.

   **Consiglio A**: niente mappa né tavolo virtuale (Q10).
4. **Applicare condizioni e danni agli altri.**
   - A) l'app mostra solo il risultato da dire al tavolo;
   - B) li segna sui bersagli in campagna.

   **Consiglio A** per ora; B quando ci sarà la modalità campagna con il DM.
5. **Approvazione dei dati.**
   - A) un lotto alla volta, in Revisione;
   - B) tutto insieme alla fine.

   **Consiglio A**: lotti piccoli, errori trovati presto.

## Unione della v0.89.0 e idea rimandata (24/12/2026)
- `tappa-talenti-background` unito in `main` e inviato su GitHub (merge `fced8a9`), con l'ok del proprietario: nessuna modifica in sospeso, analisi pulita, 753 test superati, nessun conflitto.
- **Idea rimandata**: guida di Lucien su un dispositivo nuovo. Resta com'è: può comparire una volta per dispositivo. Nessun campo su Firestore, decisione del proprietario. Se un giorno serve: campo `guideSeen` nel profilo, con una regola Firestore da approvare.

## Incantesimi funzionanti, passi 1–4 della proposta — branch `tappa-incantesimi-motore` — v0.90.0+128
Scelte del proprietario: 1A ("Tira dalla carta" subito), 2B (solo incantesimi con numeri), 3A (aree solo come indicazione), 4A (il risultato si legge al tavolo, non si applica), 5A (un lotto alla volta). Il passo 5 aspetta Classi e Specie.
- **Valutazione**:
  - Esiste già? Sì: 4 calcoli in `lib/rules/incantesimi/` senza REG, i dadi dell'app (`DiceService`), la scheda unica `EntryView`, la Revisione. Si riusano; i moduli nuovi sono `spell_action.dart` (schema), `spell_roll.dart` (tiro), `presentation/spell/` (sezione, risultato, dati per la Revisione) e `spell_action_providers.dart`.
  - Tocca: pacchetto nuovo `spell_actions`, controlli dei pacchetti, Revisione (tipo e filtro Lotto). Gli incantesimi non cambiano.
  - Test: regole, schema, tiro, visibilità, 320 px scuro e chiaro.
- **Approvazioni separate**: i dati di tiro sono voci SAZ### in un pacchetto a parte. I 339 incantesimi restano approvati e visibili, con i testi identici ("0 cambiate"). Finché un dato SAZ non è approvato, i pulsanti si vedono solo in modalità sviluppatore; approvato, li vedono tutti, ospiti compresi. Test: `test/compendium/spell_roll_ui_test.dart`.
- **Regole REG056–059** (da approvare), controllate sull'SRD 5.2.1 inglese:
  - REG056 attacco con incantesimo (p. 106);
  - REG057 CD del tiro salvezza (p. 106);
  - REG058 concentrazione (p. 179), con il massimo 30;
  - REG059 trucchetti (p. 25).

  Le differenze dal 2014 sono in DA-CONFERMARE 45 (da verificare).
- **Schema e validatore** (`lib/rules/incantesimi/spell_action.dart`, usato anche dal controllo dei pacchetti). Gestisce:
  - tiro per colpire o tiro salvezza, con la metà se il tiro salvezza riesce;
  - più tipi di danno;
  - modificatore da incantatore sommato;
  - dardi o raggi;
  - danni che si ripetono nei turni;
  - cura e PF temporanei;
  - slot superiore (dadi, numero fisso o raggi in più);
  - trucchetti che crescono (dadi o raggi).
- **Campione (lotto 1, 10 voci)**, uno per gruppo:
  - Dardo di fuoco, Deflagrazione occulta, Dardo incantato, Raggio rovente, Palla di fuoco;
  - Colpo infuocato, Bagliore lunare, Cura ferite, Arma spirituale, Vita falsata.
- **Tira dalla carta**: sotto la carta dell'incantesimo ci sono i pulsanti "Tira danni", "Tira cura" e "Tira PF temporanei".
  - Si sceglie lo slot, oppure il livello del personaggio per i trucchetti.
  - Il modificatore lo scrivi tu: se serve e manca, l'app avvisa e non tira.
  - Il critico c'è solo con il tiro per colpire.
  - Il risultato è spiegato riga per riga, con la metà se serve e "non si applica a nessuno". Tutto locale, quindi anche senza rete.
- **Controllo dei numeri**: uno script (fuori dal repository) confronta ogni dado, tipo, caratteristica, numero di raggi e slot con il testo italiano e quello inglese. Campione: tutto confermato.

## Lotti dei dati di tiro e filtro in Revisione — branch `tappa-incantesimi-motore` — v0.91.0+129
- **Lotti** (un commit ciascuno, tutti da approvare; ogni numero confrontato con il testo IT ed EN, 745 controlli sugli 80 dati, 0 problemi):
  - lotto 1, campione: 10 voci (v0.90.0);
  - lotto 2: 35 voci, trucchetti e livelli 1–3 (`55af3d2`);
  - lotto 3: 35 voci, livelli 3–9 (`428c5a0`).
  - Totale: **80 incantesimi con i dati di tiro**. Per uno solo, Evoca celestiale, ho corretto a mano il risultato dello script: il testo dice che crescono sia la cura sia i danni.
- **Revisione**: tipo "Dati di tiro" e filtro **Lotto** (1, 2, 3). Nella scheda di una voce SAZ ci sono i dati in parole e, sotto, il testo dell'incantesimo (approvato, invariato) con "Tira dalla carta" per provarli. Test: `test/compendium/review_batch_test.dart`.
- **Icone**: nessuna mancante. Le voci SAZ usano l'icona del loro incantesimo.
- **Rimasti solo testo** (23, hanno numeri ma non rientrano nello schema), con il motivo:
  - Coltello di ghiaccio: tiro per colpire e tiro salvezza insieme.
  - Punizione divina: dadi in più a certe condizioni.
  - Freccia acida: danni in momenti diversi.
  - Evoca animali: più tiri salvezza diversi.
  - Guardiani spirituali: tipo di danno a scelta tra due.
  - Invocare il fulmine: dadi in più a certe condizioni; danni che cambiano secondo i casi.
  - Controllare acqua: danni che cambiano secondo i casi.
  - Scudo di fuoco: tipo di danno a scelta tra due.
  - Sfera al vetriolo: danni in momenti diversi.
  - Contattare altri piani: danni che cambiano secondo i casi.
  - Ferire: danni che cambiano secondo i casi.
  - Muro di ghiaccio: danni in momenti diversi; più tiri salvezza diversi.
  - Muro di spine: danni in momenti diversi.
  - Simbolo: più tiri salvezza diversi.
  - Spruzzo prismatico: dadi in più a certe condizioni; più tiri salvezza diversi.
  - Teletrasporto: dadi in più a certe condizioni; danni che cambiano secondo i casi.
  - Terremoto: dadi in più a certe condizioni.
  - Tsunami: dadi in più a certe condizioni; danni in momenti diversi.
  - Desiderio: dadi in più a certe condizioni.
  - Fatale: danni in momenti diversi.
  - Muro prismatico: più tiri salvezza diversi.
  - Tempesta di vendetta: più tiri salvezza diversi.
  - Mano arcana: dadi in più a certe condizioni; danni che cambiano secondo i casi; più tiri salvezza diversi; tiro per colpire e tiro salvezza insieme.
  - Anche i 6 con tipo di danno a scelta (Stregoneria esplosiva, Globo cromatico, Soffio del drago, Glifo di interdizione, Proibizione, Evoca elementale) e quelli con dadi che non sono danni o cure (es. Benedizione, Intermittenza).
- **Dubbi**: DA-CONFERMARE 45 (Nube mortale IT/EN, "onSave: none", danni nei turni, critico con più raggi, Tocco del vampiro, righe in più nel testo italiano di Tocco gelido, 2014 da verificare).
- **Controlli**: `flutter analyze` pulito, `flutter test` 778 superati (Lucien compresa), compendio `--check` superato, `git diff --check` pulito.
- **Pubblicate su Hosting** il 24/12/2026 la v0.90.0 (dopo "Tira dalla carta") e la v0.91.0 (dopo i lotti), ognuna dopo la prova in Chrome (27/27 + 7). Controllo sul sito vero 25/25 per entrambe:
  - da ospite 339 incantesimi, 182 oggetti, 134 regole, 17 talenti, 4 background;
  - nei pacchetti pubblicati solo voci `srd52` (nessun contenuto privato); senza rete tutto a posto.
  - Novità senza fumetto di Lucien: le funzioni nuove per ora si vedono solo in modalità sviluppatore.
- **Prove da fare** (modalità sviluppatore accesa):
  1. Biblioteca > Incantesimi > Palla di fuoco: in fondo "Tira dalla carta" con "Dati da approvare". Slot 5 → "Tira danni": 10 dadi, la metà per il tiro salvezza riuscito, "non si applica a nessuno".
  2. Dardo di fuoco: livello del personaggio 5 → 2 dadi; con "Colpo critico" acceso → 4 dadi.
  3. Cura ferite: "Tira cura" senza modificatore → avviso; scrivi 3 → il risultato mostra "+ 3 mod.".
  4. Dardo incantato allo slot 3: 5 dardi, ognuno 1d4 + 1, e il totale.
  5. Modalità sviluppatore spenta (o da ospite): nessun pulsante di tiro; gli incantesimi ci sono tutti (339).
  6. Revisione: tipo "Dati di tiro", filtro Lotto 1 → 10 voci. Apri "Palla di fuoco": dati in parole e, sotto, il testo dell'incantesimo.
  7. Regole: cerca "REG058" (concentrazione, CD massima 30), da approvare.
  8. In modalità aereo: "Tira danni" funziona lo stesso.

## Correzioni ai dati di tiro e ai testi — branch `tappa-incantesimi-motore` — v0.91.1+130
Valutazione: esiste già tutto (schema, motore, pulsanti); si modifica, senza nuovi moduli. Lo schema è diviso in due file (`spell_action.dart` dati, `spell_action_check.dart` controllo) per restare sotto le 200 righe. Tocca 23 voci SAZ, 13 testi di incantesimi, il validatore e i test di tiro, schema e interfaccia.
- **"Si ripete nei turni"**: ricontrollato una voce per volta sul testo. Tolto a Contagio, Esplosione solare, Scagliare maledizione e Ragnatela. Aggiunto a Bagliore solare, Barriera di lame, Riscaldare il metallo, Evoca folletto, Produrre fiamma, Lama infuocata e Crescita di spine, più la cura di Evoca celestiale.
- **Critico sui danni aggiunti a un colpo**: c'è un dato nuovo, `onHit`, su Sortilegio, Marchio del cacciatore, Favore divino, Punizione incandescente, Punizione splendente e Scagliare maledizione. Per Punizione incandescente il risultato ricorda che il critico vale solo per il colpo.
- **Più raggi**: un critico per raggio (Raggio rovente, Deflagrazione occulta); il Dardo incantato resta senza critico.
- **Danni a una condizione**: c'è un dato nuovo, `trigger`, con una frase accanto al pulsante (Parola del potere uccidere, Porta dimensionale, Fondersi nella pietra).
- **Testi**: tolte le righe finite per errore in 13 incantesimi (IT ed EN), che restano approvati. Il controllo dei pacchetti ora le segnala (`test/compendium/stray_headers_test.dart`).
- **Dubbi**: DA-CONFERMARE 46. La 45 è confermata, i 23 incantesimi restano solo testo.
- **Controlli**: `flutter analyze` pulito, `flutter test` 786 superati (Lucien compresa), compendio `--check` superato, confronto dei numeri 745/0.
- **Pubblicata su Hosting** la v0.91.1 il 24/12/2026. Controllo sul sito vero 25/25 (il primo giro aveva dato un "NO" per il ritardo della rete; il secondo è passato tutto): da ospite 339 incantesimi, solo voci `srd52`.

## Specie — branch `tappa-specie` (da `tappa-incantesimi-motore`) — v0.92.0+131
Valutazione: le specie non esistevano; ho copiato la struttura di talenti e background (pacchetto a cartelle, dati + testi) e riusato le regole che ci sono già (REG003, REG031, REG033, REG057, REG059). Nuovi file: schema (`lib/rules/specie/species_data.dart` + `species_check.dart`), regole REG060–064, la scheda in parole (`species_facts.dart`) e i test.
- **9 specie SRD 5.2.1**, stesso numero del manuale: Dragonide, Elfo, Gnomo, Goliath, Halfling, Nano, Orco, Tiefling, Umano (SPC002–SPC010). Testo italiano ufficiale e inglese per tutte, controllato frase per frase con i PDF (459 su 462 uguali; le altre 3 sono spezzate dall'impaginazione e le ho controllate a mano).
- **Dati**: tipo di creatura, taglia (a scelta per Umano e Tiefling), velocità, tratti con il livello in cui arrivano, usi e recupero, scelte interne (10 discendenze draconiche, 3 lignaggi elfici, 2 lignaggi gnomeschi, 6 discendenze giganti, 3 retaggi immondi). I collegamenti agli incantesimi, condizioni, danni, abilità, talenti e regole che esistono già sono fatti senza copie.
- **Regole da approvare**: REG060 taglia, velocità e scurovisione; REG061 tratti e incantesimi per livello; REG062 usi e recupero; REG063 Soffio; REG064 Robustezza nanica. Ognuna ha il suo test in `test/rules/specie/`.
- **Visibilità**: tutte da approvare, quindi utenti e ospiti vedono "Specie: In arrivo"; la modalità sviluppatore le vede in Biblioteca e in Revisione. Non sono collegate ai personaggi (c'è un test che lo controlla).
- **Icone**: nessuna mancante (ICONE.md, sezione K).
- **Dubbi e differenze dal 2014**: DA-CONFERMARE 47.
- **FAQ 61**: "Quando potrò scegliere la specie del mio personaggio?".
- **Pubblicata su Hosting** la v0.92.0 il 24/12/2026, dopo la prova in Chrome (29 prove). Controllo sul sito vero 25/25: da ospite 339 incantesimi e "Specie: In arrivo"; 12 pacchetti, solo voci `srd52`.

## PROPOSTA — Classi — da fare su un branch `tappa-classi` (da `tappa-specie`) — SOLO PROPOSTA, nessun codice
**Cosa c'è nell'SRD 5.2.1** (EN pp. 28-82): **12 classi**, ognuna con **una sola sottoclasse**:
- Barbaro (Cammino del berserker), Bardo (Collegio della sapienza), Chierico (Dominio della vita);
- Druido (Circolo della terra), Guerriero (Campione), Monaco (Guerriero della mano aperta);
- Paladino (Giuramento di devozione), Ranger (Cacciatore), Ladro (Ladro);
- Stregone (Stregoneria draconica), Warlock (Patrono immondo), Mago (Invocatore).
I nomi italiani sono da prendere dall'SRD italiano, come per le specie. Per ogni classe ci sono:
- la tabella dei privilegi dal 1º al 20º livello, il Dado Vita e la caratteristica primaria;
- i tiri salvezza, le competenze (abilità, armi, armature, strumenti) e l'equipaggiamento iniziale (A/B/C, come i background);
- i dati del multiclasse;
- per gli incantatori: trucchetti, slot per livello e lista degli incantesimi;
- gli elenchi di scelte: suppliche del warlock, metamagia, stili di combattimento (talenti già nel compendio), padronanze delle armi.
Le icone ci sono già: CLS001–012.

**Cosa si riusa (senza copie)**:
- REG003 bonus di competenza, REG023 livelli dei talenti di classe, REG024 livello della sottoclasse;
- REG056–059 incantesimi, REG053 aumento dei punteggi, REG045 padronanze, REG046–050 armature, REG033 usi (come per le specie);
- le voci di incantesimi, armi, armature, strumenti, abilità e talenti (Stili di combattimento, Doni epici, Aumento dei punteggi);
- lo schema a "tratti con livello, usi e recupero" delle specie, che vale anche per i privilegi di classe;
- la pagina di Revisione e il pacchetto a cartelle.

**Passi piccoli** (ognuno con versione, test, Novità e pubblicazione; tutto "da approvare"):
1. Pacchetto `classes` con le 12 classi, i dati base (Dado Vita, tiri salvezza, competenze, equipaggiamento, multiclasse) e i testi IT/EN. Regole: punti ferita al 1º livello e per livello, competenze, equipaggiamento.
2. Tabelle dei privilegi 1–20 come dati (un privilegio = codice, livello, usi, recupero), più la scheda in parole. Regola: privilegi attivi a un livello.
3. Incantatori: slot per livello (incantatore pieno, a metà e Magia del patto) e numero di trucchetti e incantesimi preparati, come regole REG con test.
4. Le 12 sottoclassi (pacchetto `subclasses`) collegate alla classe, dal livello 3 (REG024).
5. Multiclasse: prerequisiti, competenze ridotte, slot combinati.
6. **Solo dopo l'approvazione dei passi 1–5**: collegamento al personaggio (vedi sotto).

**Come collegare specie, background e classi al personaggio**:
- Nel documento del personaggio si salvano **solo le scelte**, mai copie dei dati:
  - `origin: { species: "SPC003", speciesOption: "drow", size: "medium", spellAbility: "AST005", background: "BCK001", bgIncrease: {AST005: 2, AST006: 1}, skills: [...], feat: "TLN048" }`;
  - `classes: [{ id: "CLS…", level: 3, subclass: "…", choices: {...} }]`.
- Tutto il resto (velocità, scurovisione, PF in più, usi) lo calcolano le regole REG dal compendio. Se una voce viene corretta, il personaggio si aggiorna da solo (regola 6 di CLAUDE.md: originali + istanze).
- La creazione guidata è a passi: specie → background → classe → caratteristiche. Ogni passo ha un controllo che avvisa e non blocca: il DM ha l'ultima parola.

**Serve cambiare Firestore? Sì.** Oggi `validCharacter` in `firestore.rules` ammette in `base` solo `name`, `strength` e `size`, quindi un campo nuovo verrebbe rifiutato dal server.
- Servirà ammettere `origin` e `classes`, con controlli di forma: codici e numeri, liste con un massimo.
- Prima: spiegazione dell'impatto, prova sull'emulatore e **pubblicazione delle regole solo con il tuo ok**.
- Nessuna migrazione: i personaggi di oggi restano validi (campi nuovi facoltativi), e lo `schema` passa a 2 con lettura tollerante.

**Rischi**:
- è la tappa più grande, circa 12 × 20 livelli di privilegi: i passi vanno tenuti piccoli, con un lotto per gruppo di classi;
- i testi italiani di alcune classi potrebbero mancare o avere refusi (da segnalare, mai tradurre);
- le scelte interne sono tante (suppliche, metamagia, incantesimi conosciuti): rischio di complicare la creazione;
- le regole Firestore sono da cambiare (vedi sopra);
- alcuni privilegi sono fuori schema, come la Forma selvatica del druido con le bestie (che non sono nell'app) e i compagni: restano solo testo e vanno messi in un elenco, come gli incantesimi.

**Scelte per te** (massimo 5, con il mio consiglio):
1. **Ordine**: (A) tutte le 12 classi con i dati base, poi i privilegi; oppure (B) una classe completa alla volta. **Consiglio A**: si vede subito tutto in Biblioteca e i controlli restano uniformi.
2. **Sottoclassi**: (A) un pacchetto a parte `subclasses`; oppure (B) dentro la classe. **Consiglio A**: si approvano a parte, come i dati di tiro, e il pacchetto privato potrà aggiungerne altre senza toccare la classe.
3. **Privilegi senza numeri** (es. Attacco extra): (A) solo codice e livello, con il testo; oppure (B) un effetto calcolato per ognuno. **Consiglio A** per ora; i calcoli si aggiungono quando servono alla scheda.
4. **Quando collegare al personaggio**: (A) dopo classi e sottoclassi approvate; oppure (B) subito specie e background, poi le classi. **Consiglio B**: specie e background sono pronti e piccoli, la creazione guidata si prova prima, e le regole Firestore si cambiano una volta sola per `origin`.
5. **Multiclasse**: (A) nella v1; oppure (B) dopo la v1. **Consiglio B**: al tavolo si inizia quasi sempre con una classe, e si risparmia una parte delicata (slot combinati).

## Approvazioni del 24/12/2026 — branch `tappa-specie` — v0.92.1+132
Valutazione: esiste già tutto (script del compendio `--reviews-in`, campo `trigger`); si segnano solo gli stati e si aggiungono due valori di `trigger`; tocca reviews.json, i pacchetti, due `dati.json`, l'arb e i test dei numeri.
- **98 voci approvate** con lo script: SAZ001–080, SPC002–010, REG056–064. Nessuna era cambiata dopo la v0.92.0 (confronto con il commit 3a4e1af: nessuna differenza). Testi e dati non toccati.
- **Costrizione** (`against_command`) e **Sogno** (`wakes_after_failed_save`): frase "quando si tira" accanto ai pulsanti. Unica aggiunta approvata: le due voci restano approvate.
- Utenti e ospiti, anche senza rete, vedono le 9 specie, 143 regole e i pulsanti "Tira danni"/"Tira cura".
- DA-CONFERMARE 46 e 47: confermate. Refusi dell'SRD italiano e tabelle restano come sono; righe sul 2014 DA VERIFICARE.
- ~~Passo futuro: tabelle vere nel compendio~~ → fatto subito dopo, su richiesta del proprietario (v0.93.0, sezione qui sotto).
- Pubblicata su Hosting il 24/12/2026: prova in Chrome senza rete 29/29, controllo del sito vero da ospite 26 OK, 0 NO (9 specie, 80 dati di tiro, REG056–064 approvati, 143 regole).

## Unione in main (24/12/2026)
`tappa-specie` (v0.92.1) unito in `main` con l'ok del proprietario (commit 0cfa715) e inviato su GitHub. Nessun conflitto: l'unico commit di main assente nel branch era l'unione della v0.89.0, che non cambiava file. Le tabelle (v0.93.0) NON sono in main.

## Tabelle vere in tutta l'app — branch `tappa-specie` — v0.93.0+133
Valutazione: non esisteva nessun componente per le tabelle (il testo si mostrava solo in `entry_view.dart`, con il grassetto di `boldSpans`); nuovo MODULO UNICO `lib/core/widgets/tables/` + divisione del testo in `lib/compendium/domain/text_blocks.dart`, usata da scheda e controllo dei pacchetti; tocca EntryView (tutte le schede: Biblioteca, Revisione, ospiti), `pack_validator.dart`, 8 testi di incantesimi; test nuovi su componente, voci e struttura.
- **Componente unico `AtlasTable`** (`atlas_table.dart`, `atlas_table_layout.dart`, `atlas_table_cards.dart`): intestazione con l'accento, righe separate e a fasce, testo a capo, grassetto "**" rispettato, colori e angoli dal tema (scuro e chiaro). Lo useranno anche le tabelle delle classi.
- **Vista scelta dallo spazio**, misurando il testo con il carattere e la grandezza scelti: colonne intere; altrimenti scorrimento laterale con la prima colonna ferma (righe della stessa altezza nelle due parti); altrimenti riquadri "intestazione: valore".
- **Lettore di schermo**: ogni cella si legge "intestazione: valore"; le intestazioni sono segnate come tali.
- **8 tabelle ricomposte** (IT e EN, confrontate con l'SRD 5.2.1): titolo sopra la tabella, intestazioni giuste, righe intere, tabelle diverse separate. Parole e numeri invariati (controllato parola per parola); ricomposto "Visto occa - sionalmente"; tolte le intestazioni ripetute dal cambio pagina in Spruzzo prismatico (EN) e Muro prismatico (IT). Teletrasporto 5 colonne, Scrutare 2 tabelle, Controllare tempo atmosferico 3, Muro prismatico 7 strati. Restano approvate.
- **Controllo dei pacchetti**: segnala separatore mancante e righe con un numero di celle diverso dall'intestazione.
- Test: `test/core/atlas_table_test.dart`, `test/compendium/text_blocks_test.dart`, `test/compendium/entry_tables_test.dart` (le 13 voci con tabelle a 320 px con testo 100% e 200%, a 1280 px, scuro e chiaro, IT e EN). FAQ 62.
- Pubblicata su Hosting il 24/12/2026: prova in Chrome senza rete 30/30, sito vero da ospite 27 OK, 0 NO. Foto dal sito vero in `risorse/verifica_q11/tabelle/` (Tiefling: scorrimento con prima colonna ferma sul telefono; Teletrasporto: riquadri sul telefono a 390 px; tabelle intere sul computer).

## Classi, gruppo 1 (Barbaro, Bardo, Chierico, Druido) — branch `tappa-classi` — v0.94.0+134
Valutazione: il tipo `class` esisteva solo come categoria vuota (CLS001); nuovo pacchetto `classes` e regole REG065–067 in `lib/rules/classi/` e `punti_ferita/`; equipaggiamento in parole estratto in un MODULO CONDIVISO con i background (`equipment_option_text.dart`, stesso risultato di prima); tabella dei livelli con il componente unico `AtlasTable`; filtro Classe in Revisione in un modulo nuovo (`review_chip_filter.dart`, usato anche dal filtro Lotto). Test nuovi su 20 livelli, scheda a 320 px/200%.
- **Dati** (`tool/compendium/source/classes/`): Dado Vita, caratteristiche primarie, tiri salvezza, abilità, armi, armature, strumenti, equipaggiamento A/B con le voci che esistono già (senza copie), sottoclasse al 3°, privilegi 1–20 con i nomi IT/EN della tabella SRD, colonne (Ire, Dado bardico, Incanalare divinità, Forma selvatica), incantesimi (trucchetti, preparati, slot 1–9), scelte dei privilegi come dati (Colpo brutale, Ordine divino, Colpi benedetti, Ordine primordiale, Furia degli elementi).
- **Regole**: REG065 punti ferita per livello, REG066 privilegi e colonne a un livello, REG067 trucchetti, preparati e slot. Tutte da approvare.
- **Tabelle IT/EN controllate livello per livello** (privilegi, bonus di competenza, colonne, trucchetti, preparati, slot): numeri identici nelle 12 classi; unica differenza voluta il Movimento senza armatura del Monaco (piedi ↔ metri).
- **Tutto "da approvare"**: utenti e ospiti vedono "Classi: In arrivo". Niente collegato ai personaggi.
- **Solo testo** (non entrano nello schema, restano nel testo della voce): Forma selvatica (forme conosciute, regole durante il mutamento, tabella Forme bestiali), effetti dell'Ira, Difesa senza armatura, uso dell'Ispirazione bardica, Scacciare non morti e Scintilla divina, Intervento divino, Arcidruido.
- Test: `test/rules/classi/` (dati su tutti i 20 livelli, REG066, REG067), `test/rules/punti_ferita/reg065_punti_ferita_livello_test.dart`, `test/compendium/class_view_test.dart`. FAQ 63.

## Classi, gruppo 2 (Guerriero, Ladro, Mago, Monaco) — branch `tappa-classi` — v0.95.0+135
Valutazione: stessi moduli del gruppo 1 (dati, regole REG065–067, scheda, tabella), nessun modulo nuovo; le scelte dei privilegi accettano anche "un talento di una categoria" (`featCategory`); test dei 20 livelli estesi.
- **Dati**: Guerriero (Recuperare energie, Padronanza d'armi, equipaggiamento A/B/C), Ladro (Attacco furtivo, Arnesi da scasso), Mago (Libro degli incantesimi per nome, focus arcano), Monaco (Arti marziali, Punti concentrazione, Movimento senza armatura in piedi/metri con il "+").
- **Scelte come dati**: Stile di combattimento (un talento Stile di combattimento: i 4 talenti esistono già), Colpo astuto (Veleno, Inciampo, Ritirata), Colpi subdoli (Confusione, Atterramento, Rabbuio).
- **Testi ripuliti**: tolti frammenti di tabelle finiti nel testo (Guerriero IT/EN, Ladro IT, Mago EN, Monaco IT/EN); ricomposto il riquadro "Ampliare e sostituire un libro degli incantesimi" del Mago (in inglese spezzava il 3° livello). Nessuna parola SRD cambiata.
- **Scheda**: la tabella dei livelli ora sta tra i dati e il testo (prima era sotto un testo molto lungo).
- **Solo testo**: Arti marziali (benefici), Recuperare energie, Azione impetuosa, Indomabile, Gergo dei ladri, Libro degli incantesimi (copiare incantesimi), Recupero arcano, Padronanza degli incantesimi, Incantesimi personali, i benefici dei Punti concentrazione.

## Classi, gruppo 3 (Paladino, Ranger, Stregone, Warlock) — branch `tappa-classi` — v0.96.0+136
Valutazione: stessi moduli; le scelte si contano anche da una colonna (Suppliche occulte) o per livello (Metamagia 2/4/6): nuova funzione `choiceCountAt` nella regola REG066, nessun modulo nuovo. Test dei 20 livelli estesi a incantatori a metà e Magia del patto.
- **Dati**: Paladino e Ranger incantatori a metà (slot fino al 5°), Stregone (Punti stregoneria), Warlock (Magia del patto: slot e livello degli slot; Suppliche occulte).
- **Scelte come dati**: 28 Suppliche occulte con prerequisiti (livello, altra supplica, trucchetto che infligge danni) e le 4 ripetibili; 10 opzioni di Metamagia (2 dal 2°, 4 dal 10°, 6 dal 17°); Stile di combattimento di Paladino e Ranger (talento o Guerriero benedetto / Guerriero druidico).
- **Testi ripuliti**: tolti titoli e righe di tabelle (Paladino, Ranger, Stregone IT); tabella vera "Creare slot incantesimo" dello Stregone (IT e EN); riquadro "Giuramenti infranti" nello stesso punto in IT e EN; i prerequisiti delle suppliche attaccati al testo vanno su una riga a parte in grassetto, come gli altri.
- **Solo testo**: Imposizione delle mani, Punizione del paladino, Aure, Esploratore esperto, Nemico prescelto (usi in colonna), Stregoneria innata, Fonte di magia, Arcano mistico, Contattare il patrono, Maestro occulto.
- **Tabelle IT/EN**: controllate livello per livello in tutte le 12 classi (privilegi, bonus di competenza, colonne, trucchetti, preparati, slot, usi): uguali.

## Sottoclassi (12, una per classe) — branch `tappa-classi` — v0.97.0+137
Valutazione: nuovo modello `lib/rules/classi/subclass_data.dart` (privilegi e scelte con le stesse funzioni delle classi, estratte in `class_data.dart`/`class_check.dart`); scheda `subclass_facts.dart` che riusa il testo delle scelte delle classi; stesso pacchetto `classes`, cartelle `scl0xx_*`. Test nuovi in `test/rules/classi/subclass_data_test.dart` e nella scheda.
- **SCL001–012**: Cammino del berserker, Collegio della Sapienza, Dominio della Vita, Circolo della Terra, Campione, Furfante, Invocatore, Guerriero della Mano Aperta, Giuramento di devozione, Cacciatore, Stregoneria draconica, Patrono immondo. Privilegi ai livelli "Privilegio della sottoclasse" della classe (controllato nei test).
- **Incantesimi sempre preparati come dati collegati** (nessuna copia): Dominio della Vita, Giuramento di devozione, Stregoneria draconica, Patrono immondo; Circolo della Terra con 4 liste a scelta (arida, polare, temperata, tropicale). Nella scheda i nomi vengono dal compendio.
- **Tabelle vere** con le celle del PDF (IT e EN): incantesimi di sottoclasse, tipi di terra, Interdizione della Natura.
- **Scelte come dati**: Preda del cacciatore e Tattiche difensive (Cacciatore).
- **Testi ripuliti**: tolto l'inizio del capitolo "Origini dei personaggi" finito in coda al Mago (EN) e al Warlock (IT); celle di tabella sparse; motto del Furfante separato dal testo; "Attacco nascosto" su un paragrafo a parte anche in inglese.
- **Icone**: le sottoclassi usano l'icona della loro classe; mancano icone dedicate (ICONE.md, sezione L).
- **Solo testo**: Frenesia, Parole taglienti, Scoperte magiche, Preservare vita, Ausilio dalla terra, Critico migliorato, Mani veloci, Plasmare incantesimi, Tecnica della mano aperta (Disorientamento, Spinta, Rovesciamento), Arma consacrata, Affinità elementale, Scagliare all'Inferno e gli altri privilegi senza numeri da calcolare.

## PROPOSTA — Specie, background e classi nel personaggio, con creazione guidata — SOLO PROPOSTA, nessun codice
Valutazione: oggi il personaggio salva solo `base = {name, strength, size}` (schema 1) e lo stato di gioco (`play`: borsa, inventario). Esistono già: dati e regole di specie (REG060–064), background (REG054), classi (REG065–067), il codice che legge le versioni vecchie (`character_codec.dart`, `isNewerSchema`), le regole Firestore pubblicate il 22/12/2026, le prove sull'emulatore (`test/firestore_rules/`). Si **estende** il personaggio base, niente moduli rifatti.

**1. Campi nuovi (schema 2, solo in `base`; `play` non cambia)**
- `abilities`: i 6 punteggi `{AST001…AST006: numero 1–30}` **di partenza** (prima dei bonus). Prende il posto di `strength`.
- `species`: `{id: "SPC009", option: "infernal", size: "medium"}` (opzione = discendenza, lignaggio o retaggio; taglia solo se la specie la fa scegliere).
- `background`: `{id: "BCK001", increase: {AST005: 2, AST006: 1}, tool: "TLS…"}` (aumenti +2/+1 o +1/+1/+1 come REG054; strumento solo se a scelta).
- `classes`: lista `[{id: "CLS003", level: 1, subclass: "SCL003", choices: {divineOrder: ["protector"]}, skills: ["ABL010", "ABL016"], hp: [8]}]`. È una lista per il multiclasse dopo la v1 (scelta 5B); **nella v1 ha un solo elemento**. `hp` = punti ferita presi a ogni livello (REG065: massimo al 1°, poi tiro o valore fisso).
- `equipment`: `{class: "A", background: "B"}` = quale opzione è stata scelta (gli oggetti vanno nell'inventario che esiste già, come righe che puntano alle voci del compendio).
- Tutto per **codice** (SPC, BCK, CLS, SCL, AST, ABL, TLS): nessun testo del compendio copiato nel personaggio. Il livello del personaggio si calcola (somma dei livelli di classe), non si salva.
- Il DM ha l'ultima parola: ogni valore calcolato si può correggere a mano (campo `overrides`, già previsto dalla regola "istanze con campi cambiati a mano").

**2. Regole Firestore da cambiare (spiegate semplici)**
Oggi la regola `validCharacter` accetta **solo** `name`, `strength` e `size` dentro `base`: qualunque campo nuovo viene rifiutato e il salvataggio fallisce. Va allargata così:
- `schema` 1 **o** 2; con schema 2 servono i 6 punteggi, ognuno un numero da 1 a 30, e nient'altro dentro `abilities`;
- `species.id`, `background.id`, gli `id` delle classi: testi brevi (massimo 10 caratteri); `classes` con **al massimo 1 elemento** nella v1, `level` tra 1 e 20, `hp` lista di massimo 20 numeri;
- **niente ritorno indietro**: un personaggio già in schema 2 non può essere risalvato in schema 1 (protegge dai telefoni con l'app vecchia).
Chi può leggere e scrivere **non cambia**: solo il proprietario. Nessun costo in più (stesso documento, qualche campo in più). Pubblicazione **solo con il tuo ok**, dopo le prove sull'emulatore.

**3. Personaggi che esistono già**
- Si leggono come oggi; alla prima apertura l'app li porta in schema 2 da sola: Forza = il valore salvato, le altre 5 caratteristiche = 10, specie/background/classe vuoti. **Nessun dato perso**, inventario e borsa identici.
- In cima alla scheda un avviso "Personaggio da completare" che apre la creazione guidata dai passi mancanti.
- Un telefono con l'app **vecchia** che apre un personaggio in schema 2 lo vede in sola lettura (già oggi `isNewerSchema`) e la regola del "niente ritorno indietro" impedisce di rovinarlo.

**4. Prove sull'emulatore** (`test/firestore_rules/rules.test.mjs`)
Crea schema 2 valido · rifiuta un punteggio 0 o 31 · rifiuta 5 punteggi o un settimo campo · rifiuta un campo sconosciuto in `base` · rifiuta livello 0 o 21 · rifiuta 2 classi (v1) · accetta il passaggio 1 → 2 · rifiuta il passaggio 2 → 1 · un altro utente non legge né scrive · `createdAt` non cambia · un personaggio schema 1 di oggi si aggiorna ancora.

**5. Passi piccoli** (ognuno con versione, test e pubblicazione come sempre)
1. Modello e lettura/scrittura schema 2 con il passaggio automatico (nessuna schermata nuova); test.
2. Regole Firestore + prove sull'emulatore → **ti chiedo l'ok** prima di pubblicarle.
3. Scheda: le 6 caratteristiche con modificatore (REG002) al posto della sola Forza.
4. Creazione guidata, passi 1–2: specie (con opzione e taglia) e background (aumenti, strumento).
5. Passo 3: classe al 1° livello (abilità, scelte come Ordine divino, punti ferita REG065).
6. Passo 4: punteggi di partenza e riepilogo; equipaggiamento A/B messo nell'inventario.
7. Salire di livello (privilegi nuovi, punti ferita, scelte che arrivano: suppliche, metamagia).
8. Multiclasse: dopo la v1 (5B).
Roleplay: la creazione guidata fa **solo** scelte di regole. Nessun testo su storia, carattere o aspetto scritto dall'app; quei campi restano liberi e del giocatore.

**6. Scelte per te (con il mio consiglio)**
1. **Bonus del background**: (A) salvare i punteggi di partenza e gli aumenti separati, il totale si calcola; (B) salvare solo il totale. **Consiglio A**: si vede da dove viene ogni +1/+2, il DM corregge una parte senza rifare tutto.
2. **Come si scelgono i punteggi**: le tre strade dell'SRD (serie standard 15/14/13/12/10/8, acquisto a punti, tiro di 4d6). **Consiglio**: serie standard e acquisto a punti calcolati dall'app; il tiro lo fa il tavolo coi dadi veri e si scrivono i risultati (i dadi diversi dal d20 restano fermi finché non dai l'ok).
3. **Equipaggiamento iniziale**: (A) l'app mette nell'inventario gli oggetti dell'opzione scelta; (B) solo l'oro e il resto a mano. **Consiglio A**, con la scelta A/B fatta dal giocatore e tutto modificabile dopo.
4. **Personaggi vecchi**: (A) passaggio automatico + avviso "da completare"; (B) restano come sono finché il giocatore non apre la creazione. **Consiglio A**: una sola forma dei dati da mantenere.
5. **Voci da approvare nella creazione** (oggi classi e sottoclassi): (A) si scelgono solo voci approvate, le bozze solo in modalità sviluppatore; (B) tutte. **Consiglio A**: nessuno gioca con testi non controllati.

- Pubblicate su Hosting il 24/12/2026: v0.94.0, v0.95.0, v0.96.0, v0.97.0. Ogni volta prova in Chrome senza rete 31/31 e sito vero da ospite 29 OK, 0 NO ("Classi, In arrivo"; pacchetto classi con tutte le voci da approvare). Foto della scheda del Druido in `risorse/verifica_q11/tabelle/` (druido_telefono.png: tabella che scorre con "Livello" fermo; druido_computer.png: tabella intera).

## Prove da fare (v0.94.0–v0.97.0, modalità sviluppatore accesa)
1. Biblioteca da ospite o con la modalità sviluppatore spenta: "Classi: In arrivo"; Incantesimi 339, Specie 9 come prima.
2. Revisione, tipo "Classe": 12 voci con le icone; tipo "Sottoclasse": 12 voci con l'icona della loro classe.
3. Revisione, filtro "Classe" → Chierico: restano solo Chierico e Dominio della Vita.
4. Apri il Druido sul telefono: dati (Dado Vita d8, Equipaggiamento A con "Bastone ferrato (focus druidico)"), poi la tabella 1–20 che scorre di lato con "Livello" fermo, poi il testo con la tabella Forme bestiali.
5. Apri il Warlock: riga "Suppliche occulte (1° livello)" con le 28 suppliche (es. "Lama divoratrice (12°+)"); in tabella "Slot incantesimo" e "Livello degli slot" (11° livello: 3 e 5).
6. Apri il Monaco con le unità in metri: Movimento senza armatura "+3 m" dal 2° livello; in piedi "+10 ft".
7. Apri lo Stregone: tabella "Creazione degli slot incantesimo" vera; riga Metamagia "2 dal 2° livello, 4 dal 10°, 6 dal 17°".
8. Apri il Circolo della Terra: righe "Terra arida", "Terra polare"… con i nomi degli incantesimi; nel testo le 4 tabelle e "Interdizione della Natura".

## Classi approvate e scelte (v0.98.0+138) — branch `tappa-classi` — PUBBLICATA e UNITA in main (26/12/2026)
Valutazione: esistevano già dati delle scelte (`choices`), testo della scheda e icone; **esteso** il modulo delle scelte (nuovo file `class_choice.dart`, estratto da `class_data.dart` per stare sotto le 200 righe), nessuna funzione cambiata. Test: `class_choice_test.dart`, `class_view_test.dart`, `themed_icons_test.dart`.
- 27 voci approvate (CLS001–012, SCL001–012, REG065–067), nessuna cambiata dopo la v0.97.0.
- Ogni scelta dice quando si cambia (`change`); Colpo brutale/astuto, Signore delle tattiche, Tecnica della mano aperta: a ogni uso, con gli effetti insieme (2 dal 17° / dall'11°). Campione 7°: secondo Stile di combattimento. Scelte nuove come dati: vedi DA-CONFERMARE 50.
- Icone proprie delle 12 sottoclassi (scure e chiare); icona di riserva in `ThemedPictureIcon`; oggi nessuna voce pubblica la usa.
- Chrome senza rete 33/33; sito vero da ospite 31 OK, 0 NO (v0.98.0+138, "Classi, 24 voci", icone SCL e di riserva). Unione in main: `cfbb756`, senza conflitti (main identico a tappa-classi).

## Personaggio schema 2 (v0.99.0+139) — branch `tappa-personaggio` — NON pubblicato (né app né regole)
Valutazione: esistevano già il modello (`character.dart`), la lettura tollerante (`character_codec.dart`), i campi cambiati (`character_changes.dart`), i controlli (`character_validation.dart`), le regole F5.2 e le prove sull'emulatore. **Esteso** tutto questo (nessun modulo rifatto); file nuovi piccoli per la costruzione (`character_build*.dart`) e per la tabella delle caratteristiche (`abilities_table.dart`, che usa AtlasTable). Test: `schema2_test.dart`, `abilities_table_test.dart`, emulatore 131/131.
- Schema completo: `docs/decisioni/SCHEMA-PERSONAGGIO-2.md` (scelte 1A, 2 come consigliato, 3A, 4A, 5A).
- Passo 1: un personaggio schema 1 si converte solo in memoria; alla prima modifica si scrivono `schema: 2` e tutto `base` insieme.
- Passo 2: regole Firestore nuove in `firestore.rules`, provate **solo sull'emulatore**: 131/131 come atteso (le 94 di prima + 37 nuove "S2"), Storage 17/17.
- Passo 3: scheda con le 6 caratteristiche e il modificatore. 902 test, prova Lucien compresa.

### Ordine di pubblicazione (quando dai l'ok) — PRIMA le regole, POI l'app
1. **Regole** (`firebase deploy --only firestore:rules`): accettano sia lo schema 1 (app di oggi) sia lo schema 2. L'app pubblicata oggi (v0.98) continua a funzionare uguale: i suoi personaggi restano schema 1.
2. Controllo: con l'app di oggi aggiungi un oggetto a un personaggio (deve salvarsi).
3. **App** (build web + `firebase deploy --only hosting`, poi Android): da qui la prima modifica di ogni personaggio lo porta allo schema 2.
- Se si pubblica l'app PRIMA delle regole: ogni modifica dei personaggi viene rifiutata dal server (avviso "non salvato"), nessun dato perso, ma non si salva niente finché non arrivano le regole.

### Come tornare indietro
- **Solo l'app** (rimettere la v0.98): i personaggi già in schema 2 si vedono ma in **sola lettura** (la v0.98 riconosce lo schema più nuovo); quelli ancora in schema 1 funzionano come oggi. Nessun dato perso. Le regole nuove possono restare.
- **Le regole** (rimettere quelle di oggi): da fare solo se nessun personaggio è già passato allo schema 2. Se qualcuno è già passato, con le regole vecchie ogni sua modifica (anche l'inventario) verrebbe rifiutata: dati salvi ma bloccati. Prima si rimette l'app, le regole restano.

### Cosa succede ai personaggi che esistono
- Si aprono subito, uguali: nome, Forza, taglia, borsa e inventario identici; le altre 5 caratteristiche si vedono a 10.
- Sul server non cambia niente finché non li modifichi. Alla prima modifica diventano schema 2 (stessa Forza in `abilities.AST001`).
- Un telefono con l'app vecchia: li vede in sola lettura; una sua modifica fatta senza rete e arrivata dopo il passaggio passa se tocca solo inventario o monete, viene rifiutata (con avviso) se tocca la Forza. Il personaggio resta intatto.
- Caso raro (DA-CONFERMARE 51.4): due dispositivi, uno senza rete durante il passaggio.

## Prove da fare (v0.98.0 sul sito; v0.99.0 solo dopo la pubblicazione delle regole)
1. Biblioteca da ospite, anche senza rete: "Classi, 24 voci"; ogni sottoclasse con la sua icona (Cacciatore, Campione…), tema scuro e chiaro.
2. Apri il Barbaro: "Colpo brutale (9° livello)": "Si sceglie a ogni uso… Effetti insieme: 1 dal 9° livello, 2 dal 17° livello".
3. Apri il Ladro: "Colpo astuto" con "2 dall'11° livello"; "Colpi infidi" "insieme agli effetti di Colpo astuto"; "Maestria" "2 dal 1° livello, 4 dal 6° livello…; permanente".
4. Apri il Ranger, il Campione e il Circolo della Terra: scelte con "si può cambiare…" o "permanente"; Campione 7° "un Talento Stile di combattimento a scelta; permanente".
5. Revisione: tipo "Sottoclasse" con le 12 icone proprie, tutte Approvate.
6. Impostazioni > Domande frequenti: la 63 dice dove trovare classi e sottoclassi; la 64 spiega "permanente" e "a ogni uso".
7. (dopo le regole e la v0.99) Apri un personaggio che hai già: Forza, taglia, borsa e inventario uguali; tabella con le 6 caratteristiche (le altre a 10) e i modificatori.
8. (dopo le regole e la v0.99) Aggiungi una moneta a quel personaggio: si salva senza avvisi; riaprendo la pagina resta tutto uguale.

## Tappa mockup 1 (28/12/2026) — branch `tappa-mockup-1` (da `tappa-personaggio`) — NON pubblicata
Riferimento: mockup del 28/12/2026 (fuori dal repository, `risorse/mockup_2026-12-28/`), regole in `docs/decisioni/MOCKUP-2026-12-28.md`.

**Passo 0: stato trovato (29/12/2026)**
- Branch `tappa-personaggio`, nessuna modifica non salvata, v0.99.0+139.
- Sito: v0.98.0+138 (letto da `version.json` del sito), quindi la v0.99.0 **non è pubblicata**. Regole Firestore dello schema 2: **DA VERIFICARE** dalla console (nel lavoro del 26/12 non erano state pubblicate e non risultano altre pubblicazioni).
- Scheda Warlock (`risorse/prompt_scheda_warlock_2026-12-26.md`): **mai partita** (nessun branch `tappa-scheda-warlock`). **Da rivedere**: la scheda ha un disegno nuovo nei mockup; la parte "Classi e sottoclassi" è sostituita dal passo 2 qui sotto.

**Passo 1: ricerca ovunque dalla Mappa (v0.100.0+140)**
Valutazione: esisteva la ricerca sui nomi (`search_index.dart`, IT/EN/alias/ID/errori) usata da Biblioteca e Revisione; **riusata identica** (i suoi risultati vengono prima e non cambiano). Moduli nuovi piccoli: `text_search.dart` (dentro i testi), `class_text.dart` (parti del testo di una classe), `class_keys.dart` (a quale classe appartiene una voce), `global_search.dart` (gruppi e filtri); pagina in `features/search/`. Test: `test/search/global_search_test.dart`, `global_search_page_test.dart`.
- Lente accanto alla campanella (nessun numero sulla campanella). Scelta "Solo nei nomi" / "Anche nel testo" (almeno 3 lettere), filtri classe e tipo, gruppi solo se hanno risultati, ricerche recenti solo sul dispositivo con "Cancella".
- L'indice dei testi si prepara solo la prima volta che si sceglie "Anche nel testo"; tutto in memoria, anche senza rete. L'ospite non ha la Mappa; comunque le voci sono quelle di `visibleCompendiumProvider` (ospite = solo SRD approvate): test apposta.

**Passo 2: sottoclassi dentro la classe, scheda della classe a linguette (v0.101.0+141)**
Valutazione: esistevano scheda unica (`entry_view.dart`), dati (`class_facts.dart`), tabella 1–20 (`class_level_table.dart`), righe della Biblioteca (`entry_row.dart`). **Riusati identici**; il riquadro dei dati è stato **estratto** in `entry_facts_card.dart` (nessun cambiamento) per usarlo nella linguetta Tabella. Nuovi: `class_view.dart` (linguette), `class_links.dart` (sottoclassi e incantesimi), componente comune `atlas_fold_row.dart` (riga chiusa che si apre). Test: `class_tabs_test.dart`, `library_counts_test.dart` (Classi 12), prova in Chrome aggiornata (Classi, 12 voci).
- Categoria "Classi" = solo `class` (12). Sottoclassi: stesse schede, ID e approvazioni; in elenchi e ricerca "Sottoclasse · Warlock".
- Linguette: Tabella (dati + livelli), Privilegi ("Primo livello e multiclasse" + una riga per privilegio), Suppliche occulte / Metamagia (solo Warlock e Stregone), Sottoclassi, Incantesimi (solo incantatori, gruppi chiusi per livello). Testi identici: il test rimette insieme le parti e ottiene il testo originale.
- FAQ 63 aggiornata (dove sono le sottoclassi). Anche la Revisione mostra la classe a linguette (scheda unica).

**Passo 3: il dado si spezza a metà (v0.102.0+142)**
Valutazione: l'effetto del fallimento era in `dice_roll_effects.dart` (scossa), usato dall'unico riquadro del risultato (`dice_roll_result_view.dart`) in tutta l'app, prototipo 3D compreso. **Modificato lì** (un solo punto), con un modulo nuovo `dice_break.dart`; il critico non cambia. Test: `test/core/dice_break_test.dart`.
- Il contorno del dado (d4…d20) è disegnato a linee e diviso lungo una crepa: il modello 3D non si può tagliare a metà, quindi il dado spezzato è un disegno 2D leggero (2 disegni + 6 schegge).
- Un tocco salta l'animazione; "Riduci animazioni" = dado già spezzato e fermo.
- Correzione: la scritta "Fallimento critico"/"Critico!" va a capo con il testo grande (prima usciva dal riquadro a 320 px).

**Passo 4: "Tira" segue sempre Torre > Gameplay (v0.103.0+143)**
Valutazione: esisteva già il tiro unico `rollDice` (dice_roll_action.dart) con Automatico/Manuale; **esteso lì** con `rollsWithRealDice` (UNICO punto che decide) e `askRealDiceTotals` (più dadi: si scrive il totale). Regola estesa senza cambiare il comportamento di prima: `spell_roll.dart` (`spellDiceGroups`, `manualTotals`). Test: `test/dice_roll_source_test.dart` (legge tutto `lib/` e fallisce se un pulsante nuovo tira da solo), `spell_roll_ui_test.dart` (Manuale con 8d6).
Pulsanti controllati:
- Torre > Gameplay > Prova dei dadi ("Lancia d20"…): seguiva già le impostazioni (rollDice). Nessuna modifica.
- Carta di un incantesimo: "Tira danni", "Tira cura", "Tira PF temporanei": **CORRETTI** (prima tiravano sempre con i dadi dell'app). Su Manuale si scrive il totale di ogni gruppo (es. 8d6, da 8 a 48), il risultato dice "dadi veri".
- Modalità sviluppatore, prototipo dei dadi 3D ("Lancia d6/d20"): **CORRETTO** (ora passa da rollDice; su Manuale si scrive il numero, poi l'animazione).
- Modalità sviluppatore, "Prova critico/fallimento": non tirano (mostrano un risultato fisso per provare gli effetti). Scelta dei dadi: sceglie e basta.
- Non esistono ancora altri pulsanti di tiro (scheda personaggio, campagne).

**Passo 5: PROPOSTA per la creazione guidata del personaggio (solo testo, nessun codice)**
Mockup: `04_taverna\crea-metodo` (approvato), `crea-classe` … `crea-riepilogo`, `crea-4d6`, `crea-4d6-manuale`, `casuale-regole`, `casuale`, `pronti`, `pronto`.

*Cosa esiste già e si riusa (identico)*
- Dati: schema 2 del personaggio (`character_build.dart`: specie con opzione e taglia, background con aumenti, classe con abilità/PF/scelte, talenti, lingue, incantesimi, equipaggiamento A/B), lettura/scrittura e controlli (`character_build_codec.dart`, `character_build_check.dart`, `character_validation.dart`), regole Firestore schema 2 già provate sull'emulatore (non ancora pubblicate).
- Regole: REG026 serie standard, REG027 4d6, REG028 acquisto a punti, REG053/054 aumenti, REG055 equipaggiamento del background, REG060 taglia e velocità, REG051 prerequisiti dei talenti, REG065 punti ferita, REG066 scelte per livello (`class_choice.dart`, con "quando si cambia"), REG067 trucchetti e preparati, REG046 Classe Armatura.
- Interfaccia: righe chiuse (`atlas_fold_row.dart`), tabelle (`AtlasTable`), tabella delle caratteristiche (`abilities_table.dart`), carta aperta per "Scopri di più" (`entry_viewer.dart`, scheda della classe a linguette), tiro unico `rollDice` per il 4d6 (Automatico o Manuale, regola 4), inventario (aggiunta di oggetti, monete), pop-up e Lucien con testi fissi.
- Compendio SRD: 12 classi, 12 sottoclassi, 9 specie, 4 background, 17 talenti, 19 lingue, 339 incantesimi, armi, armature, strumenti, oggetti e dotazioni.

*Passi piccoli, in ordine (uno per versione, ognuno con test e prove a 320 px)*
1. "Crea personaggio" con le 4 strade del mockup approvato (Ti guido io, Scheda veloce, Casuale, Pronti: le ultime 3 "in arrivo"), barra dei 10 passi e **bozza salvata solo sul dispositivo** (niente Firestore finché non si conferma).
2. Passo 1 Classe: griglia delle 12 classi, riquadro con dati veri (caratteristica primaria, Dado Vita, armature) e "Scopri di più" = scheda della classe. Abilità della classe (scelta).
3. Passo 2 Background: i 4 SRD; aumenti +2/+1 o +1/+1/+1 (REG054), talento d'origine, strumento, equipaggiamento A/B.
4. Passo 3 Specie: le 9 SRD, con opzione (es. retaggio del Tiefling, lignaggio dell'Elfo) e taglia (REG060).
5. Passo 4 Lingue: Comune + le lingue da scegliere (regola nuova da scrivere, vedi sotto).
6. Passo 5 Caratteristiche: serie standard, acquisto a punti, 4d6 (Automatico o dado vero, mai chiesto ogni volta); poi gli aumenti del background, con "Perché questo numero?".
7. Passo 6 Equipaggiamento: A/B della classe e del background messi nell'inventario (REG055), oro nella borsa.
8. Passo 7 Incantesimi: trucchetti e preparati dal REG067 (libro del Mago compreso); solo per gli incantatori.
9. Passi 8–9 Aspetto e Dettagli: **campi liberi scritti dal giocatore** (mai testi proposti dall'app: regola del roleplay), allineamento da elenco.
10. Passo 10 Riepilogo con i controlli (es. "Manca un incantesimo nel libro" con "Vai"), PF (REG065), CA (REG046), Iniziativa e Velocità; "Conferma" = il personaggio si crea su Firestore.
11. Dopo: Personaggio casuale (solo regole, "non decide la storia"), Personaggi pronti, Scheda veloce.

*Cosa cambia nelle regole Firestore e perché*
- **Aspetto e dettagli**: oggi `base` accetta solo i campi dello schema 2 (ogni campo sconosciuto viene rifiutato). Serve un campo nuovo (es. `base.story`: aspetto, personalità, ideali, legami, difetti, storia, allineamento) con limiti di lunghezza, aggiunto a `validCharacter` e `validCharacterChange`; poi prove sull'emulatore, compreso il personaggio "al massimo di tutto" (il margine sul limite di 1000 controlli è di circa 100–300: i campi di testo costano poco, ma va misurato).
- Bozza solo sul dispositivo: **nessuna regola nuova**. Creare direttamente in schema 2 è già permesso dalle regole provate.
- Ordine: prima vanno pubblicate le regole dello schema 2 (in attesa del tuo ok), poi quelle con `story`.

*Cosa manca nei dati*
- Background: nell'SRD solo **4** (Accolito, Criminale, Sapiente, Soldato). Gli altri solo nel pacchetto privato, mai nel repository.
- Regole da scrivere (prima verificate sul testo SRD 5.2): lingue di partenza (Comune + 2 a scelta), Iniziativa (modificatore di Destrezza), competenze dalla classe e dal background messe insieme, equipaggiamento della classe nell'inventario (simile a REG055). DA VERIFICARE sul testo prima del codice.
- Frasi brevi delle classi del mockup ("Studia la magia sui libri…", "Impegno alto"): non sono testo SRD; servono testi scritti a mano o si mostrano solo i dati.
- Personaggi pronti: 12 schede da preparare a mano (solo scelte di regole SRD).
- Allineamento: elenco dei 9 allineamenti nei testi IT/EN.

*Scelte per te (con il mio consiglio)*
1. **Bozza**: (A) solo sul dispositivo finché non confermi; (B) su Firestore come bozza. **Consiglio A**: niente regole nuove e niente personaggi a metà sul server.
2. **Livello di partenza**: (A) solo il 1° finché non c'è "Sali di livello"; (B) dal 1° al 20° subito. **Consiglio A**.
3. **Frasi delle classi e "Impegno"** del passo 1: (A) le scrivi tu a mano; (B) solo dati SRD (caratteristica, Dado Vita, armature). **Consiglio B** per ora, A quando vuoi.
4. **Aspetto e dettagli**: campo nuovo `story` nelle regole Firestore. **Consiglio sì**, con limiti di lunghezza e solo testo del giocatore.
5. **Tiro 4d6**: (A) una sola serie di 6 tiri, niente ritiri; (B) ritiri permessi. **Consiglio A**: il DM decide le eccezioni (REG026, "metodi permessi dal DM").
6. **Personaggio casuale**: (A) solo "Equilibrato" e "Una parte la scelgo io" all'inizio; (B) anche "Tutto a caso". **Consiglio A**: le combinazioni strane si aggiungono dopo. Mai storia o nome scelti dall'app.
7. **Personaggi pronti**: (A) solo scelte di regole, nome e storia li scrive il giocatore; (B) con nome e storia già scritti. **Consiglio A** (regola del roleplay: l'app non scrive storie al posto dei giocatori).
8. **Scheda veloce**: (A) dopo la guidata, con gli stessi controlli; (B) prima. **Consiglio A**.

*Decisioni di Yato (29/12/2026, prompt_pubblica_0103)*
- Caratteristiche: **solo la serie standard** 15, 14, 13, 12, 10, 8 (REG026) più gli aumenti del background; nessuna scelta del metodo a schermo, una frase dice che in campagna il metodo lo sceglie il DM. **Niente** schermate crea-4d6 / crea-4d6-manuale; REG027, REG028 e `abilityMethod` restano come sono (qui `standard`).
- Bozza solo sul dispositivo, con la frase che si perde cancellando i dati del browser. Partenza dal 1° livello. Del passo Classe solo i dati del compendio (niente frasi inventate).
- Tutto dalle voci che si vedono in Biblioteca (`visibleCompendiumProvider`): niente elenchi, numeri o ID scritti a mano nelle schermate.
- Casuale, Pronti e Scheda veloce dopo la guidata. Passi 8–10 (Aspetto, Dettagli, Riepilogo) non ancora: prima la proposta del campo `story` (`docs/decisioni/PROPOSTA-STORY.md`).

*Tappe che consiglio dopo (una riga ciascuna)*
- Scheda personaggio nuova (Esplorazione, Battaglia, Abilità, "Perché questo numero?", Magia con provenienza, Privilegi): dopo la creazione guidata, riusa le linguette e le righe chiuse di questa tappa.
- PDF: dopo la scheda nuova; incantesimi in tabella con V/S/M, slot dei 9 livelli da aggiornare a matita (regola 11).
- Sprite a pezzi (figura intera e busto = ritratto): dopo il PDF; mai testi che facciano pensare a immagini generate con l'AI (regola 12).
- Campagne: dopo che i personaggi sono completi; regole Firestore nuove (membri, DM), il DM ha l'ultima parola, niente chat (regola 13).

**Fine tappa mockup 1 (29/12/2026)**: v0.100.0 → v0.103.0, 938 test superati, analyze pulito. Niente pubblicato, niente unione in `main`.
Foto: `..\risorse\verifica_mockup_1\` (tel/pc, scuro/chiaro: mappa con lente, ricerca, ricerca nel testo con Solo Warlock, Biblioteca con Classi 12, Warlock Tabella/Privilegi/Suppliche/Sottoclassi, dado spezzato).

*Prove da fare (dopo la pubblicazione, sul telefono)*
1. Mappa: tocca la lente accanto alla campanella → si apre "Ricerca ovunque".
2. Cerca "oscurità" con "Anche nel testo" e il filtro Warlock → la frase trovata è evidenziata e apre la riga giusta della classe.
3. Senza internet: la ricerca funziona lo stesso. Le ricerche recenti si cancellano con "Cancella".
4. Biblioteca → Classi: 12 voci. Dal Warlock → Sottoclassi → apri il Patrono Immondo.
5. Scheda del Warlock: le linguette Tabella, Privilegi, Suppliche occulte, Sottoclassi, Incantesimi. Le righe si aprono con un tocco.
6. Tira un d20 fino a un 1 naturale: il dado si spezza; un tocco salta l'effetto; con "Riduci animazioni" il dado è già spezzato.
7. Torre > Gameplay su Manuale: "Tira" di una carta incantesimo (es. Palla di fuoco) chiede il totale dei dadi veri e aggiunge i modificatori.
8. Leggi la proposta del Passo 5 e rispondi alle 8 scelte.

## Pubblicazione v0.103 (29/12/2026) — branch `tappa-mockup-1`
- Parte 1, ritocchi, **v0.103.1+144** (commit `e303645`): nella linguetta Tabella prima la tabella dei livelli, poi la riga chiusa "Dati della classe" (suppliche e metamagia solo contate, "vedi Suppliche occulte"); linguette in una riga che scorre; ricerca sul telefono: il pannello si chiude dopo un filtro; "Supplica · Warlock". 940 test, analyze pulito.
- Foto dall'app vera (build web locale, da ospite, in italiano) in `..\risorse\verifica_mockup_2\`: nessun codice (AST/ABL…) e nomi in italiano. I codici delle foto di prima venivano dallo strumento delle foto, che non passava i nomi delle voci: l'app invece li passa (`entry_viewer_page.dart`).
- Parte 2:
  1. Copia delle regole online in `..\risorse\regole_backup_2026-12-29\`: uguali a `main`, come atteso.
  2. Emulatore: 131/131 e Storage 17/17.
  3. **Regole Firestore dello schema 2 pubblicate** alle 09:49 UTC (ricontrollate: online = `firestore.rules`).
  4. **FERMO**: per provare con un personaggio di prova sul sito v0.98 serve un account; Claude non ne ha uno → lo chiede a Yato.
  4. Risposta di Yato: "ok, l'oggetto resta" (prova sul sito v0.98 superata).
  5. Prova fissa Lucien 8/8, **sito pubblicato** (solo Hosting): `version.json` = 0.103.1+144; controllo da ospite: Classi 12 voci, Warlock presente, nessun errore.
  6. **DA FARE (Yato)**: sul sito nuovo, personaggio di prova → aggiungi una moneta → riapri: deve essere ancora lì.

## Creazione guidata, passi 1–7 (29/12/2026) — branch `tappa-creazione-guidata` (NON pubblicato)
Valutazione: esistevano schema 2, regole REG026/053/054/055/060/065–067 e i componenti comuni → nuova cartella `lib/features/creation/` (bozza, scelte dai dati, un file per passo) che riusa tutto identico; regole nuove solo dove mancavano, verificate sull'SRD 5.2.1.
- v0.103.2: pacchetto privato, 3 difetti corretti con un test ciascuno (`validatePack` con i codici noti; `build_compendium --private` conosce i codici SRD; `versions` solo dei pacchetti pubblici).
- v0.104.0 "Crea personaggio" (4 modi, solo in modalità sviluppatore) e passo Classe · v0.105.0 Background · v0.106.0 Specie · v0.107.0 Lingue (regola nuova **REG068**, SRD p. 20) e **REG069** libro degli incantesimi (p. 78) · v0.108.0 Caratteristiche (solo serie standard) · v0.109.0 Equipaggiamento (regola nuova **REG070**, p. 20) · v0.110.0 Incantesimi + FAQ 68 · v0.110.1 nomi delle caselle interi e barra dei passi che segue il passo aperto.
- Prove con un finto pacchetto privato (classe, sottoclasse, background, specie, incantesimo): si vedono solo nel gruppo. 988 test, analyze pulito.
- Foto: `..\risorse\verifica_mockup_2\crea_*.png` (telefono e computer, scuro e chiaro, i 7 passi; fatte con lo strumento di prova, perché da ospite la creazione non si apre).
- Rimandati: scelte interne dei talenti (Iniziato alla magia, talento dell'Umano), scelte dei privilegi del 1° livello, strumenti della classe (Bardo, Monaco: lo strumento del Monaco oggi si sceglie solo nell'equipaggiamento), tiro d12 delle lingue, libro degli incantesimi per classi private (REG069 vale solo per la lista del Mago), nomi delle opzioni di specie private (testo generico).

*Prove da fare (Yato, con la modalità sviluppatore, quando il branch sarà pubblicato)*
1. Personaggi → "Crea personaggio" → "Ti guido io": barra dei 10 passi, 8–10 "in arrivo".
2. Classe Mago → riquadro con dati, sottoclassi e "Scopri di più"; scegli 2 abilità → Avanti si accende.
3. Background Soldato: scegli il gioco, poi "+2 e +1".
4. Specie Elfo: lignaggio, caratteristica degli incantesimi, abilità.
5. Lingue: Comune già segnato + 2.
6. Caratteristiche: tocca e assegna, un numero già usato si scambia; vedi "15 + 2 dal background".
7. Equipaggiamento: Chierico A → scegli il simbolo sacro.
8. Incantesimi del Mago: 3 trucchetti, 6 nel libro, 4 preparati dal libro. Chiudi e riapri: la bozza c'è ancora.

## Compendio al 100% (29/12/2026) — branch `tappa-compendio-100` (da `tappa-creazione-guidata` v0.110.1) — IN CORSO
Istruzioni: `..\risorse\prompt_compendio_100_2026-12-29.md` (parti 0–9, modalità notte). Per riprendere: "continua".
Valutazione: le regole esistono come voci `rule` + file in `lib/rules/` → stesso schema (un file per regola, catalogo, test); nuovo solo il caso "regola senza calcolo" (`calc: false` + `reason`, controllato da `pack_validator.dart`); icone per argomento (RGT001–011) in `data.icon`.
- Parte 0: fatta (file presenti, branch creato).
- Parte 1 (regole): fatte Azioni REG071–082, Combattimento REG083–096, Movimento REG097–106. Restano: Vista e sensi 107–112, Pericoli 113–117, Incantesimi 118–124, Personaggio 125–132, Mondo 133–136, extra 137–140. Icone copiate da `..\risorse\icone_compendio\` (+ chiare).
- Parte 1 **fatta** (v0.111.0, commit `0286e04`): REG071–140, 63 approvate, 7 "da approvare" (DA-CONFERMARE 52).
- Parte 2 **fatta** (v0.112.0): glossario (pacchetto `glossary`, GLO001–154, `tool/compendium/source/glossary.json`), categoria Glossario in Biblioteca, "?" unico (`compendium/presentation/glossary/glossary_help.dart`) nelle carte, nella scheda e nella creazione; test `test/compendium/glossary_test.dart` (DA-CONFERMARE 53).
- Parte 3 **fatta** (v0.113.0): equipaggiamento dall'SRD pp. 100–103. Valutazione: gli oggetti esistono già (pacchetto `objects`, una cartella per voce) → stesse cartelle, tipo `item` per ciò che si possiede (OBJ095–118: categorie `mount`, `vehicle`, `ship`, dati in `vehicle_facts.dart`) e tipo nuovo `equipment_table` (EQT001–010) per le tabelle; icona del gruppo da `data.icon` (`entry_icon.dart`); Tira sui Monili in `presentation/equipment/roll_table_section.dart` (passa da `rollDice`), righe da `domain/roll_table.dart`; regole REG141–144 (`lib/rules/equipaggiamento/`), REG141 da approvare (DA-CONFERMARE 54). Test `test/compendium/equipment/equipment_tables_test.dart`.
- Prossimo: Pubblicazione A (sito), poi Parte 4 (mostri CRE001–102).
- Pubblicazione A **fatta** (sito v0.113.0, solo Hosting): controllo del repository e di `build/web` senza frasi né immagini private; visita da ospite: Oggetti 216, Regole 212, Glossario 152, icone ok, nessun errore.
- Parte 4 **fatta** (v0.114.0): 102 creature SRD (pacchetto `monsters`, `tool/compendium/source/monsters.json`, CRE001–102) dal file di Yato + testi inglesi dell'SRD; categoria "Mostri e creature" (CAT001); scheda `presentation/monster/` (disegno "mostro", senza "Aggiungi a un incontro"); filtri in `domain/monster_filters.dart` + `browse/monster_filter_buttons.dart`; Tira in `monster/monster_roll.dart` (rollDice + REG017); cavalcature ↔ creature. Test `test/compendium/monsters_test.dart`, `monster_attack_test.dart` (DA-CONFERMARE 55).
- Pubblicazione B **fatta** (sito v0.114.0, solo Hosting): controlli puliti; da ospite Mostri e creature 102 voci, nessun errore.
- Parte 5 **fatta nel codice** (v0.115.0). Valutazione: il pacchetto privato esiste (`private_pack.dart`) → stesso scaricamento, esteso ai file (`data/private_files.dart`: impronta, copia sul dispositivo, cancellazione all'uscita); immagini in memoria in `core/widgets/icons/private_pictures.dart`, lette da `ThemedPictureIcon` (unico posto delle icone); mappa a zone GENERICA `core/widgets/maps/zone_map.dart` + `compendium/presentation/plane/` (dati dalla mappa privata, nessun nome nel codice); categoria Multiverso nascosta se vuota; creature collegate (`monster/linked_creatures.dart`); campi delle voci private (headerIt, armorTraining, forme, terzo incantatore). Test con voci finte: `private_files_test`, `multiverse_map_test`, `private_parts_test`; prova con il pacchetto vero: `private_pack_smoke_test` (solo con `ATLAS_PRIVATE_PACKS`, 204 voci aperte IT/EN senza errori). Pacchetto privato costruito in `..\risorse\compendio_privato\pacchetti\` (7 pacchetti, 73 file). DA-CONFERMARE 56.
- Prossimo: Pubblicazione C (regole Storage, funzioni, caricamento, interruttore), poi Parte 6.
- Pubblicazione C (29/12/2026): copia delle regole attive in `..\risorse\backup_regole_2026-12-29\` (Firestore attive = repository, con `groupMembers`); `storage.rules` diverso solo nel blocco `compendium/privato/`; emulatore S12–S17 ok; pubblicate SOLO le funzioni `groupMembers` (nuova) e `cleanupDeletedUser`, poi SOLO le regole Storage; dato a Storage il permesso di leggere Firestore (ruolo `firebaserules.firestoreServiceAgent` al suo account di servizio, come chiede la console); caricati 81 file in `compendium/privato/` (manifest per ultimo); senza accesso 403; regole attive provate con il servizio di prova delle regole (non in lista / senza accesso → no; in lista → sì). `groupListPublished` acceso (v0.115.1), sito pubblicato.
- Parte 6 **fatta** (v0.116.0). Valutazione: i dati di tiro esistono (pacchetto `spell_actions`, `lib/rules/incantesimi/spell_action.dart`) → stesse voci, schema esteso (bonus/penalty, `damageOptions`, solo tiro salvezza o per colpire) senza toccare gli 80 approvati; motivi degli altri in `assets/compendium/checks/spell_roll_reasons.json` (`compendium/domain/spell_roll_reasons.dart`). 339/339 (test `spell_roll_coverage_test`); 74 nuovi approvati, 17 da approvare; privati 52/52 (SAZ501–533 solo nel pacchetto privato, da approvare). SPL237 corretto. DA-CONFERMARE 57.
- Parte 7 **fatta** (v0.117.0). Valutazione: i `links` esistono in ogni voce → li riempie `tool/fill_links.dart` con lo stesso modulo della schermata (`domain/text_links.dart`); il testo resta unico in `presentation/entry_text.dart` (ora sa la sua voce da `entry_text_scope.dart`); misure in `core/format/text_units.dart`. Test: `text_links_test`, `test/core/text_units_test`. Corretto l'aggiornamento online dei pacchetti (`knownIds`). DA-CONFERMARE 58.
- Parte 8 **fatta** (v0.118.0). Valutazione: Biblioteca, classi, scheda della classe (privilegi, sottoclassi, suppliche), Preferiti per categoria, aperti di recente e NEW c'erano già → non toccati. Nuovi: pagina Preferiti di tutte le categorie (`browse/favorites_page.dart`, stesse carte), Confronta (`presentation/compare/`, pop-up comune + tabella con i dati di `entry_facts.dart`; sotto i 480 px etichetta sopra i valori), filtri Tipo di danno e Tiro salvezza dai dati di tiro (`domain/spell_roll_filters.dart`, `browse/spell_roll_filter_buttons.dart`). "Cambiato rispetto al 2014": nessuna voce ne ha una sicura. Note personali: solo la proposta (`docs/decisioni/PROPOSTA-NOTE-PERSONALI.md`). Test: `spell_roll_filters_test`, `favorites_compare_test`. Foto in `..\risorse\verifica_compendio_100\`. DA-CONFERMARE 59.
- Prossimo: Parte 9 (pagina "Cosa manca" in Modalità sviluppatore), poi Pubblicazione D.
- Parte 9 **fatta** (v0.119.0). Valutazione: nessun controllo del "100%" esisteva → nuovo modulo `domain/completeness.dart` (riusa il calcolo dei collegamenti, spostato da `tool/fill_links.dart` in `domain/link_words.dart`, e la scelta dell'icona, estratta da `entry_icon.dart` in `domain/entry_icon_ref.dart`, senza cambiarli); pagina `review/missing_page.dart` (Sviluppatore > Cosa manca); regole senza schermata da `tool/rules_usage.dart` → `assets/compendium/checks/rules_usage.json`. Test `completeness_test`. Privato: collegamenti e icone delle creature completati fuori dal repository. DA-CONFERMARE 60.
- Prossimo: Pubblicazione D (sito + pacchetto privato), poi resoconto finale.
- Pubblicazione D **fatta** (29/12/2026): analisi e 1.149 test superati, commit e push; `flutter clean` + build; controllo di `build/web` e del repository: nessuna frase né immagine privata (l'unico nome trovato, "Carica", è dentro la parola "Caricamento"). Solo Hosting: online **v0.119.0+163** (`version.json` ok). Pacchetto privato ricostruito (collegamenti, icone delle creature, dati di tiro privati da approvare) e caricato in `compendium/privato/`: 82 file, manifest per ultimo, uguale a quello locale; senza accesso 403. Da ospite: niente Multiverso, 0 richieste al privato, 0 chiavi private sul dispositivo, Confronta funziona, 339 incantesimi, 0 errori.
- **Prompt "Compendio al 100%" completato** (parti 0–9 + pubblicazioni A–D). Non unito in `main` (serve l'ok di Yato).

*Prove da fare (Yato)*
1. Biblioteca → pulsante "Preferiti": le voci con la stella di tutte le categorie e, sotto, gli aperti di recente.
2. Apri Palla di fuoco → "Confronta" → scegli Globo cromatico: tabella dei dati (sul telefono l'etichetta sta sopra i due valori).
3. Incantesimi → Filtri → "Tipo di danno" Fuoco, poi "Tiro salvezza" Destrezza: l'elenco si restringe.
4. Apri una voce con un nome sottolineato nel testo e toccalo; poi Torre > Lingua in piedi e libbre: le misure del testo cambiano.
5. Modalità sviluppatore → Sviluppatore → "Cosa manca": con il tuo account nella lista del gruppo 1.448 voci complete su 1.511; aprendo un capitolo vedi le voci da approvare.
6. Sviluppatore → Lista del gruppo: c'è il tuo account? Se sì, compare il Multiverso e le 12 creature private hanno la loro icona.
7. In Modalità sviluppatore apri un incantesimo privato: c'è "Tira dalla carta" (dati di tiro privati, da approvare).
8. Esci e apri il sito da ospite: niente Multiverso, Confronta funziona.

## Correzioni del compendio (30/12/2026) — branch `tappa-compendio-100` (v0.120.0)
- Valutazione: dati di tiro, schede e testi esistono → stesse voci; schema dei tiri esteso con campi facoltativi (`noCrit`, `noSave`, `apart`, `label`, `note`) senza cambiare chi non li usa; controllo "metà dei danni" nuovo (`domain/half_save_check.dart`, avvisi di `tool/build_compendium.dart`); schede in italiano con i campi che la carta leggeva già per le private (`headerIt`, `materialIt`, `castingTriggerIt`), misure con il modulo condiviso `presentation/unit_words.dart`. Test: `spell_roll_fields_test`, `spell_roll_apart_ui_test`, `half_save_check_test`, `spell_facts_it_test`.
- Fatto: SAZ127/508/528/529 metà; SAZ088/134/082/148/520/521 tiri separati ed etichette; 339 intestazioni dall'SRD italiano; gittate in miglia; CND006, REG105, REG112, FAQ 60 corretti; approvate le 63 voci. "Cosa manca" (pubblico + privato): **1.511 su 1.511**, 0 mancanti, 0 da approvare. DA-CONFERMARE 61.

*Prove da fare (Yato)*
1. Apri Coltello di ghiaccio → Tira danni: il colpo nel totale, l'esplosione "a parte" con il tiro salvezza su Destrezza.
2. Apri Sfera al vetriolo → Tira danni: la metà riguarda solo i 10d4; i 5d4 stanno a parte.
3. Apri Scrigno segreto: durata e materiali in italiano; poi Torre > Lingua in piedi: "3 × 2 × 2 piedi".
4. Apri Chiaroveggenza: gittata "1,5 km" (in piedi: "1 mi").
5. Sviluppatore → Cosa manca: 1.511 su 1.511.

## Contenuti privati e "Fuori dall'SRD" (30/12/2026) — branch `tappa-compendio-100` (v0.121.0)
- Valutazione: controllo privato esistente (`private_pack.dart`) corretto senza nuove funzioni Firebase; esito salvato in un modulo nuovo (`private_sync_status.dart`); card nuova (`group/private_status_card.dart`); etichetta "Fuori dall'SRD" come variante di `AtlasNewBadge` (nessuna etichetta nuova); ordine fisso dei collegamenti in `text_links.dart`. Test: `private_sync_test`, `private_status_card_test`, `link_order_test`, `link_order_real_test`, `outside_srd_badge_test`.
- Fatto: controllo affidabile (data salvata solo se arriva tutto, niente pacchetti a metà); card con "Controlla ora"; omonimi nei collegamenti (19 sostituiti, 10 aggiunti nel pubblico); inglese di REG001–067; "Cosa manca" con "Che cosa manca davvero" e "Da fare più avanti"; etichetta "Fuori dall'SRD". Cosa manca: **1.511 su 1.511**. DA-CONFERMARE 62.

*Prove da fare (Yato)*
1. Sviluppatore > Lista del gruppo > Controlla ora: che cosa dice?
2. Biblioteca > Incantesimi: le voci private hanno "Fuori dall'SRD" in basso, quelle SRD no.
3. Esci dall'account e apri la Biblioteca da ospite: nessuna etichetta "Fuori dall'SRD".
4. Sviluppatore > Cosa manca: 1.511 su 1.511 e i due titoli nuovi.

## Creazione al 100% (30/12/2026) — IN CORSO, ramo `tappa-creazione-100`

Prompt: `..\risorse\prompt_creazione_personaggio_100_2026-12-30.md` (parti 0–9 e Pubblicazioni). Sito ancora alla v0.121.0: niente è stato pubblicato.

**Parti 1–6 (v0.122.0)**
- Valutazione: passi 1–7, bozza, salvataggio dei personaggi e regole REG026–070 esistono → si modificano. Moduli unici nuovi: `creation_view.dart` (scelte e doppioni), `creation_result.dart` (bozza → personaggio per tutte le strade), `creation_save.dart` (Conferma), `character_scores.dart` (punteggi finali). Tocca `lib/features/creation`, i personaggi (campo `story`, punteggi finali), i dati di classi e REG128, le regole Firestore (non pubblicate). Test in `test/creation`, `test/characters`, `test/rules`, `test/firestore_rules`.
- Fatto 1–3: punto unico di scelte e doppioni, scelte del 1º livello dai dati, REG145–147 (da approvare), d12 delle lingue, schermate dei passi 1–7 rifatte sui disegni.
- Fatto 4: campo `base.story` (14 campi fissi, limite unico 15240). Emulatore Firestore 182/182, Storage 17/17. Limite di 1000 espressioni, margine nel caso peggiore: creazione da circa 126 a 52, passaggio schema 1→2 circa 24, modifica di tutto circa 77.
- Fatto 5–6: Aspetto, Dettagli, Riepilogo con i quattro numeri spiegati, mancanze con "Vai", Conferma (un solo salvataggio; la bozza si cancella solo quando il server accetta; senza rete aspetta). "Modifica personaggio" su un personaggio della guida cambia solo il nome.
- Dubbi: DA-CONFERMARE 63–64.

**Parti 7–8 e prove della 9 (v0.123.0)**
- Valutazione: bozza, passi, Riepilogo e salvataggio esistono → riusati identici; estratti in moduli unici la cornice ornata (`creation_ornate_frame.dart`), l'elenco dell'equipaggiamento (`creation_equipment_list.dart`), la pagina (`creation_shell.dart`), la domanda prima di sostituire la bozza (`creation_replace.dart`) e il salvataggio con errore (`CreationSaving` in `creation_confirm.dart`). Tocca Taverna (interruttore), guide di Lucien, FAQ. Test: `ways_test`, `random_test`, `end_to_end_test`, `access_test`.
- Fatto 7: Personaggi pronti (`assets/creation/ready.json`, dodici, numeri delle mosse calcolati in `creation_attacks.dart`), Personaggio casuale (REG145, 2.400 generati nei test), Scheda veloce.
- Fatto 8: `FeatureFlags.guidedCreationForAll` **spento** (lo legge `creation_open_provider.dart`; un test controlla che resti spento), guida di Lucien della pagina "Crea personaggio", FAQ 80–82. Quando si accende: aggiornare la FAQ 80 (dice "in prova").
- Fatto 9 (prove): 12 classi e casi scelti da bozza a rilettura, uscita dal gruppo, 320 px e 200%, Warlock chiaro e scuro, 48 px, tastiera, lettore. Corretto: i campi delle cornici erano alti 40 px.
- Controlli: analisi pulita, 1296 test superati (7 saltati).

**Tre incantesimi (v0.123.1)**: SPL149, SPL213 e SPL307 allineati all'SRD nelle sorgenti (`tool/compendium/source/spells.json`), pacchetto rigenerato, voci ancora approvate, test su valori e filtro Concentrazione. Confrontate concentrazione e durata di tutti i 339 incantesimi con l'SRD inglese.

**Pubblicazioni: FATTE il 30/12/2026 (ok di Yato delle 15:52Z).** Regole Firestore (unica differenza: `story`; copie di prima e dopo in `..\risorse\backup_regole_2026-12-30\`) e sito v0.123.1, ricontrollati; visita da ospite ok. `guidedCreationForAll` resta spento. Da verificare su un telefono: uso senza rete (nel browser di prova il service worker non si è registrato, il file online è giusto).

**Prove col telefono (dopo la pubblicazione, Modalità sviluppatore)**
1. Taverna > "Creazione guidata": Lucien spiega la pagina solo la prima volta.
2. "Ti guido io": Mago con Sapiente; Arcano e Storia risultano già ottenute.
3. Chiudi l'app a metà e riaprila: la bozza c'è ancora.
4. Riepilogo: "Vai" apre il passo che manca; "Conferma" apre la scheda e il personaggio è nella Taverna.
5. "Personaggi pronti" > Guerriero > "Gioca subito così": chiede solo il nome.
6. "Personaggio casuale": blocca la classe e rigenera; la classe resta.
7. "Scheda veloce": apri e chiudi le righe, poi Conferma.
8. Con la Modalità sviluppatore spenta "Nuovo personaggio" apre ancora il modulo breve.

**Per i file privati:** nome delle opzioni di specie in `name: {it, en}`; competenze dei talenti come `{"code":"proficiencies","count":N,"kinds":["artisan"|"instrument"|"gaming"|"tool"|"skill"]}`.

## Scheda delle creature sul telefono (30/12/2026) — branch `tappa-creazione-100` (v0.123.2, NON pubblicata: va online con il prossimo ok)
Valutazione: 1) esiste già? sì, tre riquadri in `monster_view.dart`; 2) estratti in un modulo condiviso `core/widgets/cards/atlas_stat_tiles.dart`; 3) tocca la scheda delle creature e le carte della Biblioteca, test a 320/360/390 px.
- **Riquadri**: si misura il testo; chi non sta in due righe senza spezzare parole va a tutta larghezza (etichetta sopra). Riquadri della fila alti uguali, margini più piccoli sul telefono.
- **"Fuori dall'SRD"** nelle carte: testo più piccolo, su due righe o sotto i componenti; la carta non si allunga.
- Riquadri affiancati così stretti non ci sono in altre schede (armi, armature, specie, classi): nessun'altra modifica.
- Test: `test/stat_tiles_test.dart` (102 creature pubbliche, IT/EN, 100% e 200%); le 12 private provate fuori dal repository. Foto in `..\risorse\verifica_mostri_2026-12-30\`.

## Arti marziali del Monaco (30/12/2026) — branch `tappa-creazione-100` (v0.124.0, NON pubblicata)
Valutazione: 1) esistono REG039, REG040, REG087 e REG146 → riusate; 2) regola nuova in un solo file `lib/rules/classi/reg148_arti_marziali.dart`, dado dalla colonna `martialArts` dei dati; 3) tocca `creation_attacks.dart` e le mosse dei Personaggi pronti, test `reg148_arti_marziali_test` e `ways_test`.
- Tolta l'eccezione "nessun numero per il Monaco"; sotto la lancia compare anche il colpo senz'armi. Nessuna classe citata nel codice.
- Da approvare: REG148 (DA-CONFERMARE 66).

## Ritratto dei personaggi (30/12/2026) — branch `tappa-creazione-100` (v0.125.0, NON pubblicata, interruttore spento)
Valutazione: 1) scelta, ritaglio e riduzione a 512 px esistono (`pick_image_flow.dart`) → riusati identici; 2) moduli unici nuovi: `portrait_repository.dart` (Storage), `portrait_outbox.dart` (ciò che aspetta di andare online), `ornate_portrait.dart` (come si vede), `creation_portrait_provider.dart` (ritratto della bozza); 3) tocca passo 8, Riepilogo, elenco, scheda, eliminazione di personaggio e account, avviso all'uscita, `storage.rules`. Test: `portrait_test`, emulatore.
- Prima di Conferma l'immagine resta sul dispositivo; parte solo dopo il sì del server; se fallisce il personaggio è salvo e la scheda dice "Riprova".
- Nessuna modifica alle regole Firestore. Emulatore: Firestore 182/182, Storage 35/35 (18 prove nuove).
- Accensione: ok del proprietario → `firebase deploy --only storage` → interruttore a true, testi di DA-CONFERMARE 67 → controlli → sito.

**Pubblicato il 30/12/2026 (ok di Yato delle 16:33Z): solo il sito, v0.125.0**, con ritratto e creazione per tutti ancora spenti. Ricontrollati `version.json` e codice online, solo voci SRD. In attesa di conferma diretta: regole Storage e ritratto acceso, creazione aperta a tutti, unione in `main`, approvazione di REG145–148 e dei testi (DA-CONFERMARE 63–67).

## v0.126.0 (30/12/2026): creazione e ritratto aperti a tutti
Ok di Yato delle 16:34Z ("Approvo tutto anche il PG. Porta su main e rendi pubblico tutto").
- **Esiste già?** Sì: due interruttori (`guidedCreationForAll`, `characterPortraitsEnabled`), ora accesi. **Come?** Nessun modulo nuovo; il modulo breve resta per Modifica. **Tocca:** testi privacy, "Cosa salviamo", FAQ 9/68/80/83, revisioni e prove.
- **Regole Storage** pubblicate e rilette (uguali al repository; dopo è cambiato solo un commento): solo il blocco dei ritratti in più. Copie prima/dopo in `risorse/backup_regole_2026-12-30`.
- **Approvate**: REG145–148 e DA-CONFERMARE 63–67. Nessuna voce SRD in bozza.
- **Da provare con il telefono**: ritaglio con una foto vera, creazione completa con l'account, un personaggio vecchio.

**Pubblicato il 30/12/2026: sito v0.126.0** (ricontrollati versione, codice online, pagina privacy, solo voci SRD) e unito in `main`; prima, etichetta `prima-di-v0.126.0` sul main precedente (v0.98.0).

## v0.126.1 (30/12/2026): creazione con l'aspetto dei disegni (ramo `tappa-creazione-aspetto`, NON pubblicata)
Valutazione:
- Esiste già? Sì, tutta la creazione: cambia solo l'aspetto; regole e dati della bozza non cambiano.
- Moduli condivisi nuovi: `creation_panorama.dart`, `creation_theme.dart` (pulsanti e riquadri solo della creazione), `creation_fold.dart`, `creation_follow.dart`, `creation_fact.dart`, `creation_method_card.dart`, `atlas_scene_colors.dart`. Nei componenti comuni solo opzioni spente altrove (`AtlasFoldRow.flagged/badge`, `AtlasFixedHeaderPage.compactOnPhone`).
- Tocca: creazione e fondo della cornice nella scheda. Test: `test/creation/look_test.dart`, aggiornati Classe e Incantesimi.

Altezze a 390x844, bozza completa, prima → dopo (px; 844 = sta in una schermata, senza la barra in basso): Classe 1165 → 910; Background 1539 → 1230; Specie 1285 → 905; Lingue 1012 → 844; Caratteristiche 944 → 844; Equipaggiamento 1532 → 844; Incantesimi 3486 → 844; Aspetto 1299 → 1091; Dettagli 1172 → 920; Riepilogo 1138 → 974; Casuale regole 911 → 844; Casuale risultato 1092 → 882; elenco Pronti 1162 → 1113; Pronto Guerriero 1589 → 1046. Con scelte ancora da fare Background sale (1539 → 1747), perché le tendine da completare restano aperte.

Restano diversi dai disegni: livello di partenza (deciso: solo 1º), frasi di presentazione di classi, background e specie (testi in attesa), freccia indietro senza riquadro (componente comune), "Modifica" completa, sprite in arrivo. Testi da approvare: DA-CONFERMARE 68. Foto accanto ai disegni: `risorse/verifica_aspetto_2026-12-30`.

## v0.126.2 (30/12/2026): frasi di presentazione
Valutazione:
- Esiste già? No: il riquadro della scelta mostrava solo i dati.
- Come? Campo `intro` nei dati della voce (stesso posto per pubblico e privato), letto da `CompendiumEntry.introIn`, mostrato da `creation_detail_card.dart`. Lo stato "approvata" delle voci non cambia.
- Tocca: 12 classi, 4 background, 9 specie; pacchetti classes, backgrounds, species. Test: `look_test.dart`.

**Pubblicato il 30/12/2026 (ok di Yato delle 17:21Z, "Pubblica tutto per tutti"): solo il sito, v0.126.2** (v0.126.1 compresa). Ricontrollati versione, codice, pacchetti e Novità online: identici alla copia locale, solo voci SRD. Unito in `main` con l'ok di Yato delle 17:51Z; prima, etichetta `prima-di-v0.126.2` sul main precedente (v0.126.0).

## Scheda del personaggio come nei disegni, Passo 1: cornice e Magia (30/12/2026, v0.127.0, ramo `tappa-scheda-personaggio`)
Valutazione:
- Esiste già? Gli incantesimi scelti sono già salvati (`build.spells`, scelte di classe, specie, talenti): mancava solo chi li mostra. Borsa, carico, inventario, riposi, ritratto ed eliminazione esistono → **spostati nelle linguette, comportamento uguale**.
- Moduli condivisi: il riquadro "Perché questo numero?" della creazione è ora unico (`characters/presentation/why/why_popup.dart`); la carta dell'incantesimo è quella della Biblioteca. Nuovi: `characters/domain/sheet/` (lettura e numeri, Dart puro) e `characters/presentation/sheet/spells/`.
- Tocca: pagina della scheda, testi IT/EN, FAQ 84. Test: `test/characters/sheet/` (12 classi dalla bozza alla scheda, provenienze, voce non visibile, modulo breve, 320/390 px, testo 200%, tema chiaro) e le prove vecchie della scheda, che ora aprono la linguetta giusta.

Non cambiati: regole Firestore, forma dei dati, pacchetto privato. **Niente pubblicato, niente unito in `main`** (richiesta della tappa: anche il sito aspetta l'ok).

## Scheda del personaggio come nei disegni, Passo 2: numeri e abilità (30/12/2026, v0.128.0)
Valutazione:
- Esiste già? I calcoli di PF, CA, Iniziativa e Velocità erano nella creazione, solo per il 1º livello → **estratti in un modulo unico** (`characters/domain/numbers/character_numbers.dart`), usato da creazione e scheda; i risultati della creazione non cambiano (stesse prove).
- Nuovi: abilità, tiri salvezza, sensi (`domain/sheet/sheet_skills.dart`), la linguetta (`presentation/sheet/overview/`). Tolti perché sostituiti: tabella delle caratteristiche, sezione "Dati del personaggio", riquadro grande del ritratto (stessi pulsanti, ora accanto ai PF).
- Tocca: scheda, riposi (solo disposizione). Test: 12 classi con gli stessi numeri della creazione, livelli dopo il primo, armatura addosso, Maestria, Taumaturgo, modulo breve, 320/360/390 px, testo 200%, stile Warlock chiaro.

## Scheda del personaggio come nei disegni, Passo 3: Privilegi, Storia e Borsa (30/12/2026, v0.129.0)
Valutazione:
- Esiste già? I testi dei privilegi sono nella Biblioteca (`splitClassText`), le cornici della storia nella creazione, borsa e inventario nella scheda → **riusati**. Cambia solo la disposizione della Borsa: un tocco in più per monete e aggiunta.
- Moduli condivisi: `creation_story_frames.dart` (caselle e cornici, estratte dai passi 8 e 9), `trait_text.dart` (paragrafo di un tratto), `inventory_row.dart` (riga, estratta dall'inventario). Nuovi: `sheet_features.dart`, `inventory_value.dart`, `story_draft.dart` (salva dopo una pausa, solo i campi cambiati) e le tre linguette.
- Tocca: scheda, passi Aspetto e Dettagli della creazione (stesso aspetto), guida della pagina, FAQ 85. Test: `features_story_bag_test.dart` e le prove vecchie della Borsa, che ora toccano prima "Monete" o "Aggiungi un oggetto".

Restano diversi dai disegni, perché il dato non esiste: Battaglia, PF attuali e temporanei, slot e usi spesi, "Usa" nei privilegi, ispirazione, condizioni, "Equipaggiato" e "Missione", Compagni, Tesoro, Le mie note, "Sali di livello". Che cosa serve per lo stato di gioco: `docs/decisioni/PROPOSTA-STATO-DI-GIOCO.md`.

**Pubblicato il 30/12/2026 (ok di Yato delle 22:16Z): solo il sito, v0.127.0** (commit `ce416fa`, costruito in una cartella separata). Ricontrollati 25 file online (versione, codice, pacchetti, Novità): identici alla copia locale, solo voci SRD. Non unito in `main`.

## Sali di livello (30/12/2026, ramo `tappa-sali-di-livello`, da `eb97860`, v0.130.0)
**Ordine concordato della tappa**: 1. Sali di livello con una classe; 2. "Aggiungi al personaggio" nella Biblioteca; 3. profilo sulla Mappa; 4. stato di gioco, con regole Firestore provate SOLO sull'emulatore; 5. multiclasse per ultima; 6. poi il caso Lucien (solo prove con dati finti, niente nel suo account).

**v0.129.0 pubblicata il 30/12/2026 (ok di Yato delle 22:27Z, "Pubblica la v0.129.0"): solo il sito** (commit `eb97860`, v0.128.0 compresa, costruita in una cartella separata). Ricontrollati 26 file online (versione, codice, pacchetti, Novità): identici alla copia locale, solo voci SRD. Non unita in `main`. Il nome corretto del Ladro (qui sotto) non c'è ancora online.

Valutazione:
- Esiste già? Le regole sì (REG023, 024, 051, 053, 065, 066, 067, 069, 147), le scelte della creazione solo per il 1º livello → **riusate** (`LevelUpView` si appoggia a `CreationView`); le voci ammesse per una scelta di classe sono ora un modulo unico (`class_choice_options.dart`).
- Nuovi: `characters/domain/level_up/` (calcolo, Dart puro), `characters/presentation/level_up/` (pagine), `class_number_bonuses.dart` (privilegi che cambiano un numero), `portrait_editor.dart` (ritratto dentro Modifica).
- Tocca: scheda, creazione (stessi risultati), dati delle classi, FAQ 53, 57, 61, 83, 86 e guida. Test: `test/characters/level_up/` (12 classi dal 1º al 20º), `class_number_bonuses_test.dart`, regole Firestore 136–140.

Fatto:
- **Sali di livello** (freccia in alto nella scheda): classe, punti ferita (media o dado, come in Torre > Gameplay), novità e scelte, prima/dopo, conferma. "Annulla la salita" solo nella pagina finale: dopo il ritorno alla scheda non si annulla, e il testo lo dice prima della conferma.
- **Numeri giusti fino al 20º**: contati i dieci privilegi che prima erano solo nominati (DA-CONFERMARE 71.2). I +4 del 20º di Barbaro e Monaco si salvano nella classe (`classAbilities`, `classAbilityMax`).
- **Ritratto dentro ingranaggio > Modifica**, con conferma prima di toglierlo; nella scheda i PF massimi stanno accanto al ritratto.
- **Immagini in grande** (richiesta di Yato, 30/12 22:55Z): componente unico `core/widgets/media/atlas_image_viewer.dart` per le immagini caricate: ritratto nella scheda, in Modifica e nella creazione, foto nel Profilo. Elenco dei personaggi e Mappa non cambiano: lì il tocco apre già altro.
- Nomi dei privilegi di 20º livello corretti dal titolo dell'SRD italiano: Ladro "Colpo di fortuna" (p. 57), Chierico "Intervento divino superiore" (p. 43). Altri nomi di tabella diversi dal titolo: nessuno.
- **Emulatore**: 228 salite vere (12 classi, dal 2º al 20º) accettate con le regole di oggi. Regole Firestore **non cambiate**.

Prove da fare (dopo la pubblicazione, che aspetta l'ok):
1. Scheda > freccia in alto: si apre "sale al 2º livello".
2. Punti ferita: prova Media e poi il dado; il totale "Da… a…" cambia.
3. Novità: senza una scelta obbligatoria il pulsante dice cosa manca.
4. Conferma: controlla la tabella prima/dopo.
5. "Annulla la salita" nella pagina finale: torna il livello di prima.
6. Risali e torna alla scheda: PF, slot, incantesimi e privilegi sono quelli nuovi.
7. Ingranaggio > Modifica: cambia il ritratto; "Togli" chiede conferma.
8. Tocca il ritratto nella scheda: si apre in grande; doppio tocco, due dita, chiudi con X, fuori e tasto indietro.

## Aggiungi al personaggio, annullare l'ultima salita, personaggio attivo (31/12/2026, ramo `tappa-sali-di-livello`, v0.131.0)
Valutazione:
- Esiste già? "Aggiungi all'inventario" sì → l'elenco dei personaggi è ora un modulo unico (`add/editable_characters.dart`); "Annulla" sì (`character_undo.dart`) → **riusato**; numeri, incantesimi e provenienza della scheda → **riusati**.
- Nuovi: `library_add.dart`, `class_spell_lists.dart`, `level_up_undo.dart` (Dart puro), `last_level_store.dart` (solo dispositivo), `presentation/add/`, `level_undo_section.dart`, `level_table.dart` (tolta dalla conferma), `active_avatar.dart`.
- Tocca: carta della Biblioteca, linguette Magia e Privilegi, Modifica, barra della Mappa, titolo della Taverna. Test: `library_add_test.dart`, `level_undo_test.dart`, `active_character_test.dart`.

Fatto:
- **Aggiungi al personaggio** per gli incantesimi e per i talenti senza scelte: personaggio (l'ultimo aperto già scelto), posto (trucchetti, preparati, libro), avvisi che non bloccano, "ce l'ha già", Annulla. "Togli" nella carta aperta dalla scheda e, per i talenti aggiunti, nella linguetta Privilegi. Dove non si può aggiungere il pulsante non c'è più (prima diceva "in arrivo").
- **Annulla l'ultima salita** da ingranaggio > Modifica, con confronto e conferma. Provato per le 12 classi dal 2º al 20º: il personaggio torna identico; ciò che è cambiato dopo resta.
- **Mappa**: in alto e nel profilo c'è il personaggio attivo. I titoli di quella pagina e della Taverna stanno su una riga a 390 px.
- Regole Firestore e schema **non cambiati**. Costi: la Mappa ascolta l'elenco dei personaggi, al massimo 20 letture per apertura (già in `COSTI.md`).
- **Pacchetto web della v0.130.0** costruito e controllato in una cartella separata, **non pubblicato**: solo voci SRD, si apre senza errori a misura telefono, immagine in grande provata in un browser (apri, ingrandisci, chiudi).

Prove da fare (dopo la pubblicazione, che aspetta l'ok):
1. Biblioteca > un incantesimo > "Aggiungi al personaggio": aggiungi, poi Annulla.
2. Uno fuori dalla lista della classe: l'app avvisa e lascia decidere.
3. Uno che hai già: lo dice.
4. Scheda > Magia > tocca un incantesimo > "Togli".
5. Sali di livello, torna alla scheda, ingranaggio > Modifica > "Annulla l'ultima salita di livello".
6. Mappa: in alto ci sono nome, livello e PF; toccali e apri la scheda.
7. Con due personaggi: scegli l'altro nel profilo e torna alla Mappa.

## Battaglia, armatura indossata, cambio dei preparati, foto più nitide (31/12/2026, ramo `tappa-sali-di-livello`, v0.132.0)
Punto 1 della proposta unica (`PROPOSTA-UNICA-STATO-E-CLASSI.md`): tutto ciò che non chiede regole nuove.
Valutazione:
- Esiste già? Il tiro degli attacchi dei mostri sì → ora è un modulo unico (`compendium/presentation/attack_roll.dart`), stesso comportamento; regole delle armi (REG011, 039, 040, 041, 087, 146, 148) e degli incantesimi → **riusate**; `creation_attacks.dart` resta per i personaggi pronti (solo 1º livello, da bozza).
- Nuovi: `worn_items.dart`, `sheet_attacks.dart`, `prepare_spells.dart`, `attack_damage.dart` (Dart puro), `sheet/battle/`, `prepare_popup.dart`, `item_wear_action.dart`.
- Tocca: calcolo della CA (uguale finché non si segna niente), testata della scheda, Borsa, Magia, carta dei mostri. Test: `battle_test.dart`, `profile_photo_test.dart`, `monsters_test.dart`.

Fatto:
- **Esplora / Battaglia** nella testata: attacchi con "Tira" (svantaggio automatico con arma pesante o armatura senza addestramento, versatile a una o due mani, un tiro per ogni raggio) e slot in tutto. PF attuali, slot spesi, condizioni e tiri contro la morte arrivano con le regole nuove: nessun pulsante finto.
- **Indossa / Impugna** dalla Borsa: campo `play.items.<id>.worn`, accettato dalle regole di oggi. Una sola armatura e un solo scudo.
- **Cambia i preparati** con conteggio, avviso oltre il massimo e Annulla.
- **Foto**: si rimpiccioliscono facendo la media dei punti vicini; lo sfondo si applica prima, senza una seconda copia in memoria. Dimensioni, qualità e regole Storage invariate. Memoria su un telefono vero: DA VERIFICARE.

Prove da fare (dopo la pubblicazione, che aspetta l'ok):
1. Scheda > Battaglia: ci sono le tue armi e i trucchetti; "Tira" su uno.
2. Un'arma versatile (spada lunga): chiede una o due mani.
3. Borsa > un'armatura > Indossa: la CA cambia; toccala per leggere perché.
4. Togli l'armatura: la CA scende.
5. Magia > Cambia i preparati: superane il massimo, leggi l'avviso, poi annulla.
6. Biblioteca > un mostro > Tira: funziona come prima.
7. Carica di nuovo un ritratto: le linee sono più pulite.

**v0.132.0 pubblicata il 31/12/2026 (ok di Yato delle 00:41Z per le versioni del sito nella notte): solo il sito** (commit `3039762`). Ricontrollati tutti i 1925 file online: identici alla copia locale.

## Stato di gioco (spento), suppliche e talenti negli attacchi, scheda e Taverna come nei disegni (31/12/2026, ramo `tappa-sali-di-livello`, v0.133.0)
Valutazione:
- Esiste già? Regole di riposi, morte, condizioni, concentrazione e slot sì (`lib/rules/`) → **riusate**; "Perché questo numero?", tiri, "Annulla" → **riusati**. Mancavano i dati salvati e le pagine.
- Nuovi: `domain/state/`, `presentation/sheet/state/`, `presentation/rest/`, `battle_traits.dart`, `binding_rows.dart`, `check_roll.dart`, `presentation/tavern/`.
- Tocca: scheda, Borsa, Taverna, salita di livello. Test: `test/characters/state/`, `battle_traits_test.dart`, `check_roll_test.dart` e le prove vecchie della scheda.

Fatto:
- **Stato di gioco**: PF attuali e temporanei, slot, usi, Dadi Vita, condizioni, concentrazione, tiri contro la morte, riposi con Annulla. **Spento sul sito** (`FeatureFlags.gameStatePublished = false`): si accende solo dopo la pubblicazione delle regole Firestore, che aspetta l'ok di Yato.
- **Suppliche e talenti SRD** negli attacchi, con la scelta del trucchetto o dell'arma.
- **Correzione**: il catalogo della salita di livello non leggeva i dati di tiro dei trucchetti, quindi alcune suppliche non comparivano (già online dalla v0.130.0).
- **Disegni**: confronto completo in `docs/DIFFERENZE-MOCKUP.md`.

Prove da fare:
1. Taverna: ritratto, classe e PF di ogni personaggio; "Nuovo" accanto al titolo.
2. Scheda > tocca un tiro salvezza > "Tira".
3. Scheda > Vedi tutte le abilità, da telefono e da computer.
4. Battaglia con un Warlock: scegli il trucchetto della supplica e controlla i danni.
5. Borsa: CA e danni a destra, "Usa" su una pozione, poi Annulla.
6. Sali di livello con un Warlock: Deflagrazione agonizzante compare tra le suppliche.
7. Apri e salva un personaggio che avevi già.

**v0.133.0 pubblicata il 31/12/2026 (ok di Yato delle 00:41Z per le versioni del sito nella notte): solo il sito** (commit `e5fe065`). Ricontrollati tutti i 1925 file online: identici alla copia locale.

**Regole Firestore nuove: pronte, NON pubblicate.** Confronto con quelle online, esito delle prove e modo di tornare indietro in `docs/decisioni/CONFRONTO-REGOLE-2026-12-31.md`. Prova delle scritture vere dell'app: `flutter test test/characters/state/app_writes_test.dart`, poi `npm run app` in `test/firestore_rules`.

## Scheda in PDF (31/12/2026, ramo `tappa-sali-di-livello`, v0.134.0)
Valutazione:
- Esiste già? Tutti i calcoli della scheda (`domain/sheet/`), le parole di attacchi e incantesimi, il visore delle immagini, il salvataggio di un file → **riusati**. Mancavano i fogli e il file PDF.
- Nuovi: `presentation/sheet/pdf/` (fogli, scelte, pagina), `domain/pdf/pdf_writer.dart`, `core/theme/atlas_paper_colors.dart`, `core/files/save_bytes_file*.dart`. Nessuna libreria in più.
- Tocca: menu della scheda; `castingFor` e `showAtlasImage` estratti senza cambiare comportamento. Test: `test/characters/pdf/`.

Regole dei disegni seguite: aspetto, carattere e storia come la scheda 2014; salvezze e abilità 2024 sotto la loro caratteristica (9); provenienza di ogni incantesimo (10); niente incantesimi tra le armi, tabella con V/S/M, tiro e danni, slot di tutti e 9 i livelli da segnare a matita (11).

Prove da fare:
1. Scheda > ingranaggio > Scheda in PDF: si vedono i fogli.
2. Tocca un foglio: si apre in grande.
3. Scarica il PDF dal telefono e aprilo.
4. Stampa dal computer.
5. Bianco e nero e "Borsa completa".
6. Il ritratto compare nella pagina 2.
7. Controlla i numeri con quelli della scheda.

**v0.134.0 pubblicata il 31/12/2026 (ok di Yato delle 00:41Z per le versioni del sito nella notte): solo il sito** (commit `8981f33`). Ricontrollati tutti i 1925 file online: identici alla copia locale. Si può tornare alla v0.133.0.

**Compagni**: dati esistenti e scelte per Yato in `docs/decisioni/PROPOSTA-COMPAGNI.md`, nessun codice.

**Fermo qui (31/12/2026)**, in attesa di Yato: 1. rilettura e ok delle regole Firestore (`docs/decisioni/CONFRONTO-REGOLE-2026-12-31.md`), poi stato di gioco acceso; 2. scelte sui Compagni; 3. multiclasse e sprite solo dopo.

**v0.134.0 pubblicata il 31/12/2026 (ok di Yato delle 00:41Z per le versioni del sito nella notte): solo il sito** (commit `8981f33`). Ricontrollati tutti i 1925 file online: identici alla copia locale. Si può tornare alla v0.133.0.

**Compagni**: dati esistenti e scelte per Yato in `docs/decisioni/PROPOSTA-COMPAGNI.md`, nessun codice.

**Fermo qui (31/12/2026)**, in attesa di Yato: 1. rilettura e ok delle regole Firestore (`docs/decisioni/CONFRONTO-REGOLE-2026-12-31.md`), poi stato di gioco acceso; 2. scelte sui Compagni; 3. multiclasse e sprite solo dopo.
