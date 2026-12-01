# Cosa riusare da Amaterasu Trip (24/11/2026)

Amaterasu Trip è SOLO IN LETTURA: si studiano le soluzioni e si riscrivono in AtlasLantern. Mai modificare, copiare chiavi o configurazioni Firebase di Amaterasu. Ogni riuso passa dalla regola 1 di CLAUDE.md (valutazione in 3 righe).

Amaterasu è nato dalla stessa struttura di AtlasLantern (stessi componenti con prefisso Amaterasu…), quindi le soluzioni si adattano quasi uno a uno.

## 1. Login (Passo 1 e 3)
| Soluzione Amaterasu | Problema AtlasLantern che risolve |
|---|---|
| `auth_repository.dart`: sul web `signInWithPopup(GoogleAuthProvider())`, su Android il plugin GoogleSignIn | Google non funziona sul web. Nessun ID client da configurare; serve solo che il dominio sia tra i "domini autorizzati" di Firebase Auth (DA VERIFICARE per il canale di prova) |
| Login solo con email (`login_card_login.dart`), errori tradotti da codice | Decisione A: togliere il login con username |
| `AuthRouteGuard`: decide i reindirizzamenti solo da login + email verificata, senza leggere Firestore, ed è testabile | Router che legge Firestore a ogni pagina |
| `InviteAuthReturn` + rotta `/trip-invite/...` | Base per la registrazione con invito |
| Logout: Firebase Auth come fonte di verità, pulizia Google solo su Android | Logout coerente su web |
| Riautenticazione e cambio email (`reauthenticateWith…`, `verifyBeforeUpdateEmail`) | Pagine account future |

## 2. Traduzioni (Passo 2)
- `flutter_localizations` + `intl`, `generate: true`, file `l10n.yaml`.
- Testi in `lib/l10n/app_it.arb` e `app_en.arb`, classe generata `AppLocalizations`; chiavi con prefisso dell'area (es. `authLoginErrorWrongPassword`).
- `languageProvider`: lingua scelta salvata sul dispositivo (predefinita italiano) + pagina Lingua nelle impostazioni.
- Script di controllo che verifica che IT ed EN abbiano le stesse chiavi (`tool/check_l10n.dart`).

## 3. Altre idee
- Impostazioni complete già approvate: account (email, password, recupero, eliminazione account con riautenticazione), dati, lingua, privacy (consenso, export dati, permessi), profilo (foto, username), informazioni (app, crediti, legale, licenze, supporto).
- `AmaterasuSettingsCard` (card espandibile, impostazioni senza sottopagine inutili), `AmaterasuConfirm` (un solo dialogo di conferma), dialogo "modifiche non salvate".
- Sicurezza: App Check (reCAPTCHA sul web), regole Firestore scritte con funzioni riutilizzabili (`signedIn()`, controllo dell'username) e **test automatici delle regole** (`rules-tests/`), `storage.rules`.
- Cancellazione account tramite Cloud Function (già pronta, utile per la richiesta via email).
- Metodo: `tool/check_all.sh` che esegue tutti i controlli; file `part` con `extension` per dividere le schermate senza cambiarne la logica; `// TODO(audit)` per i punti da migliorare; token aggiunti solo per colori usati almeno 3 volte.

## Da NON riprendere
- Decisioni di Amaterasu che non valgono qui: "nessun offline", "nessuna notifica", "solo web, Android deprecato".
- Tutto ciò che è specifico dei viaggi (mappe Google, Drive, budget).
