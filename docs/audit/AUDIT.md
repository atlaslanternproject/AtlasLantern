# Audit AtlasLantern — 24/11/2026 (solo lettura)

Fonti: vecchia cartella `Desktop\AtlasLantern` (letta) + repository GitHub `atlaslanternproject/AtlasLantern` (pubblico, branch `main`, 38 commit, ultimo `d3cd794` del 09/09/2026 "feat: add 3D dice to selector").
Limiti: `flutter analyze` e `flutter test` NON ancora eseguiti → DA VERIFICARE. I file più annidati della vecchia cartella sono stati letti dalla copia su GitHub.

Legenda: COMPLETATO · PARZIALE · NON IMPLEMENTATO · DA VERIFICARE

## 1. Struttura reale
- Vecchia `Desktop\AtlasLantern\`: 00_Project (Planning, Architecture, Security vuote; 04_Source con il progetto Flutter), 01_DataBase (SQLite + 25 CSV), 02_Compendium (vuota), 03_App (DiceMaker per Windows), 04_Assets (sottocartelle vuote), 05_Docs (vuote), 06_Test (vuota), 07_Releases/v0.0 (vuota).
- Nuova `Desktop\AtlasLantern_v2\`: `app` (questo repository) + `risorse` (database, grafica, strumenti).
- Progetto Flutter organizzato per funzioni: `lib/app`, `lib/core` (dice, theme, widgets, storage, utils, constants), `lib/features` (auth, home, profile, settings), `lib/services/firebase`.
- 109 file Dart, ~4.100 righe; **22 file vuoti** (segnaposto: animazioni dadi, controller/registro 3D, tipografia, moduli aspetto/account, selettore unità di misura, impostazioni app, D100, sezione dadi duplicata).
- Vecchia cartella e GitHub coincidono (66 file confrontati, differenze solo negli a-capo di Windows). Nessun lavoro perso.

## 2. Tecnologie e dipendenze
- Flutter, Dart SDK ^3.12.2, versione 0.2.0 (ma `AppConstants.appVersion` = 0.0.0: incoerenza).
- Riverpod 3, go_router 17, firebase_core / firebase_auth / cloud_firestore, google_sign_in 6, shared_preferences, package_info_plus, flutter_launcher_icons.
- 3D: `model_viewer_plus` (usato). `flutter_3d_controller` (mai usato) tolto il 02/12/2026, v0.22.0.
- Nessuna libreria SQLite, nessuna libreria di traduzione, **nessuna libreria AI**.

## 3. Funzioni
| Funzione | Stato | Note |
|---|---|---|
| Avvio + Firebase | COMPLETATO | |
| Registrazione email + verifica email | COMPLETATO (DA VERIFICARE) | |
| Login con email o username | COMPLETATO | problema privacy, §10 |
| Login Google | PARZIALE | Android sì; web non configurato |
| Login Discord | NON IMPLEMENTATO | solo il pulsante |
| Username unico | COMPLETATO | collezioni `usernames`, `players` |
| Ricordami | COMPLETATO | |
| Home + barra in basso | PARZIALE | barra pronta; Home, Personaggi, Campagne, Compendio sono scritte segnaposto |
| Impostazioni | PARZIALE | Aspetto (solo testo), Gameplay (tiro manuale/automatico + test dadi), Account (logout), Informazioni. Mancano lingua, notifiche, privacy, dati, profilo |
| Logica del tiro | PARZIALE | casuale + modificatore; critico/fallimento solo d20; niente vantaggio, formule, cronologia |
| Dadi 3D | PARZIALE | 6 modelli .glb (d4–d20) visualizzati fermi; nessuna animazione; risultato non legato alla faccia |
| D100 / d3 | NON IMPLEMENTATO | lucchetto |
| Compendio, personaggi, campagne | NON IMPLEMENTATO | |
| Traduzioni | NON IMPLEMENTATO | ~55 testi scritti nel codice |
| Database locale nell'app | NON IMPLEMENTATO | il .db esiste ma non è usato |
| Test | NON IMPLEMENTATO | 1 test di esempio, probabilmente fallisce (DA VERIFICARE) |

## 4. Firebase
- Progetto `atlaslantern-533e8`. App registrate: Android, iOS/macOS, Web, Windows.
- `firebase.json` contiene solo la configurazione FlutterFire: **nessun Hosting, nessuna regola, nessuna Functions**. Nessun `.firebaserc`, nessun `firestore.rules`.
- Regole Firestore: DA VERIFICARE in console.
- Dati: `players/{uid}` (username, usernameLower, email, createdAt), `usernames/{username}` (uid, createdAt).
- `google-services.json` e `firebase_options.dart` sono nel repository pubblico: chiavi "client", non segrete, ma da limitare (domini autorizzati, restrizioni della chiave API, App Check).

## 5. Versione web
Cartella `web/` standard; manifest generico (nome "atlaslantern_flutter", colore #0175C2); Google Sign-In web senza ID client; Hosting non configurato; build web DA VERIFICARE. Stato: NON IMPLEMENTATO.

## 6. Autenticazione
Email+password, verifica email, Google (Android), username unico, ricordami. Mancano Discord e inviti.

## 7. Persistenza
- Online: solo profilo giocatore. Sul dispositivo: modalità dadi e ricordami.
- Catalogo `risorse/database/Atlas_db_v0.0.db`: 26 tabelle (abilità, allineamenti, armi, armature, background, talenti, lingue, oggetti, strumenti, equipaggiamenti, esperienza, modificatori…), ID stabili (es. `WPN001`), colonna MANUALI (`PHB2024`). Non collegato all'app, non in Git.
- Mancano: classi complete e privilegi, sottoclassi, specie, incantesimi, condizioni dettagliate (presenti nel foglio Google).
- Errore: in `tblArmi` le colonne sono sfalsate (VALORE contiene la valuta, CATEGORIA la maestria…). Testi solo italiani nelle stesse colonne dei dati.

## 8. Interfaccia → `INVENTARIO-UI.md`
## 9. Costi → `COSTI.md`

## 10. Problemi (per gravità)
1. **Privacy**: il login con username cerca l'email in `players` prima dell'accesso → funziona solo se `players` è leggibile da chiunque → email di tutti esposte. DA VERIFICARE regole; da correggere.
2. Creazione username in due scritture separate: due utenti possono prendere lo stesso nome insieme; manca anche il controllo lato server.
3. Il router legge Firestore a ogni cambio pagina (lento, costi) e disconnette se il profilo manca.
4. Rotta `/settings/gameplay` dichiarata due volte.
5. `applicationId` = `com.example.atlaslantern_flutter`: da cambiare prima di distribuire.
6. Doppia libreria 3D; 22 file vuoti; componenti non usati (`DiceSelectorDialog`, `GameplayPage`, `FirebaseService`, `AppConstants`); versione incoerente.
7. Nessuna traduzione; testi e colori nel codice; nessuna intestazione nei file.
8. Dadi: il numero uscito non corrisponde alla faccia mostrata.
9. Il `.db` non è in Git.
10. DiceMaker: licenza che vieta la ridistribuzione → mai nel repository (i .glb prodotti sono del proprietario).

## 11. Differenze col documento di passaggio
- Project ID Firebase noto: `atlaslantern-533e8`.
- Tutti e 6 i dadi sono già nel progetto, non solo il D20.
- Impostazioni più avanti del previsto, ma 5 categorie su 7 mancanti.
- Esiste già un primo database SQLite (non menzionato), non collegato.
- Regola "niente AI" rispettata.

## 12. Roadmap proposta → `docs/PROGRESS.md`
