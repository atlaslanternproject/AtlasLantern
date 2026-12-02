# Passaggio di consegne — 01/12/2026

Da: chat su claude.ai (progetto "AtlasLantern"), 27/11 – 01/12/2026.
A: Claude Code nell'estensione di VS Code, che da ora fa il lavoro sul codice.
Leggere prima `CLAUDE.md` e `docs/PROGRESS.md`, poi questo file.

## 1. Nuovo ordine di lavoro (deciso dal proprietario, prevale sulla roadmap di PROGRESS.md)
0. **Audit completo** (lo fa Claude Code in VS Code): tutti i file, `flutter analyze`, `flutter test`, testi scritti a mano, colori fuori dal tema, file vuoti, doppioni, componenti simili rifatti, regole Firestore, asset. Solo lettura + rapporto; nessuna correzione senza ok.
0b. **Localizzazione IT/EN — testi dell'interfaccia**: DECISO l10n ufficiale di Flutter (`flutter_localizations` + file `app_it.arb` / `app_en.arb`). Prima la struttura, poi lo spostamento dei testi esistenti. I contenuti di gioco (nomi/descrizioni del compendio) NON vanno in l10n: staranno nel database (vedi sez. 5).
0c. **Uniformità**: blocchi e componenti condivisi, solo token del tema, tipografia, intestazioni dei file.
1. **Impostazioni, complete al 100%.**
2. **Compendio**, per ogni elemento in quest'ordine:
   - regola e motore della regola nel codice, **con lo stesso ID dell'elemento**;
   - collegamento alla riga corrispondente del database;
   - inserimento della voce nel compendio.
3. **Il resto**: home, ecc. La **creazione del personaggio RICHIAMA SOLO** le regole già scritte, senza riscriverle.

Attenzione: il Passo 1 di PROGRESS.md (sicurezza: login con username che espone le email, username non atomico, router che legge Firestore a ogni pagina) resta APERTO. Va risolto prima di far provare l'app a chiunque. Chiedere al proprietario quando inserirlo.

## 2. Architettura del motore delle regole (principio del proprietario)
Modello di riferimento: i dadi (`lib/core/dice/`). Ogni dado ha la sua cartella (`d20/d20_rules.dart`) che estende uno stampo comune (`rules/dice_rules.dart`); il motore (`engine/dice_engine.dart`) usa solo lo stampo.

Stessa cosa per le regole:
- **Un file per concetto.** Esempio del proprietario: la scurovisione NON ha 80.000 riferimenti, ha il file `darkvision.dart`. Elfo, Nano, Orco dicono solo "ho Darkvision, 18 m".
- **Uno stampo comune per categoria** (tratto, specie, condizione, arma, talento, classe…), come `DiceRules`.
- **Stesso ID ovunque**: classe nel codice = riga del database = icona (`CND005` → `CND005.png`).
- **Registro unico** (ID → regola). Compendio e creazione del personaggio leggono SOLO il registro: nessuna regola nei widget (CLAUDE.md, regola 6).
- **Testi fuori dal codice**: nomi e descrizioni dei contenuti nel database (chiave = ID); testi dell'interfaccia nei file l10n.

Struttura proposta (BOZZA, da approvare prima di scrivere codice):
```
lib/rules/
  traits/trait.dart              ← stampo
  traits/darkvision/darkvision.dart
  species/species.dart           ← stampo
  species/elf/elf.dart           ← SPC003, usa Darkvision(18 m)
  conditions/poisoned/poisoned.dart   ← CND005
  weapons/ … feats/ … classes/ …
  rules_registry.dart            ← ID → regola
```
DA DECIDERE con il proprietario: CLAUDE.md chiede "identificativi stabili indipendenti dalla lingua (es. `fireball`)". Le icone e il database usano codici (`OBJ001`, `CND005`). Proposta: nome del file/classe = concetto in inglese (`darkvision.dart`), ID = codice del database. Confermare.

## 3. Impostazioni: elenco proposto (dai questionari, da confermare voce per voce)
- **Aspetto**: tema; font per dislessia (Lexend); dimensione testo; animazioni sì/no.
- **Lingua**: lingua dell'app; termini inglesi accanto all'italiano.
- **Gameplay**: modalità lancio dadi (esiste) + test dadi; unità di misura metri/piedi (`measurement_selector.dart` è vuoto); suoni e vibrazione.
- **Notifiche**: ogni tipo attivabile/disattivabile; modalità silenziosa in sessione.
- **Account**: profilo e username; cambio password; logout (esiste); cancellazione account via email.
- **Dati e privacy**: backup/export, import; informativa privacy.
- **Informazioni**: versione, crediti, licenze (esistono); novità dell'app; "Segnala un problema" / "Suggerisci un'idea".
~~Il proprietario preferisce le impostazioni a lista inline, senza sottopagine (oggi "Lancio dei dadi" apre una sottopagina).~~ **Superato il 01/12/2026**: struttura come Amaterasu, menu a card con sottopagine (vedi `QUESTIONARIO-4.md`).

## 4. Icone create (PNG 256×256, sfondo trasparente, stile line-art Atlas)
Cartella: `assets/models/items/`. Nome file = ID. Bianco `#F5F8FB` + azzurro `#8FCBFF`.
- `OBJ001–094` oggetti · `WPN001–038` armi · `ARM001–013` armature
- `CLS001–012` classi · `SMG001–008` scuole di magia · `SPC001–010` specie · `BCK001–016` background
- `CND001–015` condizioni: badge "stato" stile Pokémon, **un colore per condizione** (fuori palette: scelta da confermare)
- `TLS001–037` strumenti · `ABL001–018` abilità · `AST001–006` caratteristiche (Forza, Destrezza, Costituzione, Intelligenza, Saggezza, Carisma, in quest'ordine; rinominate dal proprietario il 02/12/2026, prima `FOR DES COS INT SAG CAR`)
- `TLN001–075` talenti, con cornice per categoria: cerchio = Origini, esagono = Generale, scudo = Stile di combattimento, stella a raggi = Dono epico
- `MR MA ME MO MP` monete · `fallback.png` icona di riserva

Da fare / verificare:
- `pubspec.yaml` NON elenca ancora `assets/models/items/`: aggiungerlo quando le icone vengono usate.
- Nella cartella c'erano 23 SVG scaricati da game-icons.net (OBJ001.svg…): da cancellare se ci sono ancora (Claude dalla chat non poteva cancellare).
- La cartella `items` contiene anche classi, specie, condizioni…: valutare sottocartelle prima di collegarle.
- Nomi da verificare nel database: TLN010 "Bisturi da battaglia", TLN060 "Mantello vivente" (non riconosciuti come nomi del Manuale 2024).
- Le 348 icone (conteggio verificato il 01/12) sono file nuovi non ancora committati: il commit solo con l'ok del proprietario.

Icone ancora da fare (quando esisteranno gli ID): tipi di danno (13), proprietà delle armi (10), maestrie (8), componenti e tipi di azione degli incantesimi, dadi 2D, ritratto di riserva, schermate vuote.

## 5. Database (da progettare insieme, NON ancora deciso)
- Oggi: SQLite (`Atlas_db_v0.0.db`, in `AtlasLantern_v2\risorse`, fuori dal repository), non collegato all'app.
- Il proprietario vuole prima capire **come configurarlo**: va fatta una fase di progetto dedicata, con opzioni, pro/contro e consiglio, PRIMA di scrivere tabelle o codice. Punti da chiarire: dove vive il catalogo (file nell'app, scaricato, Firestore), funzionamento offline, **compatibilità con la versione web** (SQLite sul web richiede soluzioni apposite: DA VERIFICARE), aggiornamenti del catalogo senza toccare i dati personali (CLAUDE.md regola 6), costi.
- Traduzione dei contenuti di gioco: proposta **colonne per lingua** (`NOME_IT`, `NOME_EN`). Da confermare insieme al resto del progetto del database.
- ID nuovi proposti: `DMG001…` tipi di danno, `PRP001…` proprietà armi, `MST001…` maestrie.

## 6. Ambiente e note
- **VS Code: il percorso di Flutter è sbagliato.** `dart.flutterSdkPath` punta a `C:\Users\UTENTE\Desktop\AtlasLantern\03_App\flutter` (cartella cancellata). Flutter è in `C:\Users\UTENTE\flutter`: correggere prima di tutto.
- `.vscode/tasks.json` aggiunto dal proprietario: attività fisse (git status, flutter analyze, flutter test, git diff --check, pub get, crea branch `feat/impostazioni-complete`).
- Branch attuale: `setup/base-lavoro`, con molte modifiche non committate (soprattutto le icone).
- Incidente 01/12: aprendo AtlasLantern con il controllo del computer, VS Code l'ha aperto nella finestra di AmaterasuTrip, interrompendo una sessione Claude Code in corso lì. Nessun file di Amaterasu modificato.

## 7. Primi passi suggeriti
1. Correggere il percorso di Flutter in VS Code; poi `flutter analyze` e `flutter test` come base di partenza.
2. `git status`: riepilogo al proprietario; con il suo ok, commit delle icone sul branch attuale.
3. **Audit completo** (sez. 1, punto 0) → rapporto in `docs/audit/` + riepilogo breve al proprietario.
4. Con l'ok: branch dedicato per la **localizzazione** (struttura l10n, poi spostamento testi), poi **uniformità**.
5. Solo dopo: branch `feat/impostazioni-complete`, confermando l'elenco della sez. 3 voce per voce.
