# Play Store — test interno (aggiornato il 04/12/2026, NIENTE pubblicato)

Stato: identificativo **`com.atlaslantern.app`** (scelto dal proprietario il 04/12/2026, non si cambia più
dopo il primo caricamento). App Android registrata in Firebase con questo identificativo
(`1:960894262813:android:08fd23b2c4fa318d01b0f4`), `google-services.json` aggiornato.
Il pacchetto si crea con `flutter build appbundle --release`; finché manca `android/key.properties`
è firmato con la chiave di prova e lo store non lo accetta.

Windows: rimandato (decisione del 04/12/2026). iOS: non previsto ora.

## 1. Creare la chiave di caricamento (una volta sola, ~5 minuti)
La chiave sta in una cartella **fuori dal repository**: `C:\Users\UTENTE\AtlasLantern-chiavi\`.
Git ignora già `key.properties`, `*.jks` e `*.keystore` (`android/.gitignore`), ma tenerla fuori è più sicuro.

1. Apri **PowerShell** (non serve il terminale di VS Code) e crea la cartella:
   ```
   mkdir $env:USERPROFILE\AtlasLantern-chiavi
   ```
2. Crea la chiave (il programma `keytool` è già installato):
   ```
   keytool -genkey -v -keystore $env:USERPROFILE\AtlasLantern-chiavi\atlaslantern-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
   - Ti chiede una **password** (due volte): scegline una lunga e scrivila nel tuo gestore di password.
   - Poi nome, organizzazione, città, paese: puoi scrivere "Team AtlasLantern", "IT"; il resto si può lasciare vuoto.
   - Alla domanda finale rispondi `sì` (o `yes`).
   - **Le password non vanno mai in chat, nel repository o in un file condiviso.**
3. Crea il file `C:\Users\UTENTE\Documents\Progetti\AtlasLantern_v2\app\android\key.properties` con il Blocco note
   (4 righe; al posto di `<password>` scrivi la tua, stessa password per entrambe le righe):
   ```
   storeFile=C:/Users/UTENTE/AtlasLantern-chiavi/atlaslantern-upload.jks
   storePassword=<password>
   keyAlias=upload
   keyPassword=<password>
   ```
   Controllo: in VS Code il file deve comparire **grigio** (ignorato da Git). Se non è grigio, non fare commit e dimmelo.
4. Impronta **SHA-1** (serve all'accesso con Google sul telefono; non è un segreto, puoi incollarla in chat):
   ```
   keytool -list -v -keystore $env:USERPROFILE\AtlasLantern-chiavi\atlaslantern-upload.jks -alias upload
   ```
   Copia la riga `SHA1: AA:BB:...`. Claude la aggiunge all'app in Firebase e aggiorna `google-services.json`.
   **Fatto il 07/12/2026**: chiave creata dal proprietario (alias `upload`), SHA-1 e SHA-256 registrati nell'app Android `com.atlaslantern.app` in Firebase, `google-services.json` aggiornato (client OAuth Android). Manca solo lo SHA-1 di "Firma dell'app" dopo il primo caricamento.

## 2. Copia di sicurezza della chiave
Se perdi il file `.jks` o la password, serve una procedura di Google per cambiarli (giorni di attesa).
- **Copia 1**: chiavetta USB (o disco esterno) tenuta in casa, con dentro `atlaslantern-upload.jks`.
- **Copia 2**: il tuo spazio cloud personale (es. Google Drive, cartella non condivisa) oppure come allegato
  nel gestore di password, insieme alla password.
- **Mai**: nel repository, su Discord/WhatsApp, in email, nella cartella `AtlasLantern_v2\app`.
- `key.properties` non serve copiarlo: si riscrive in un minuto con il punto 1.3.

## 3. Play Console (test interno)
1. Crea l'app (nome "AtlasLantern", gratuita) e accetta le dichiarazioni.
2. Compila: Accesso all'app (serve un account di prova per i revisori), Annunci (nessuno), Classificazione dei contenuti,
   Pubblico di destinazione, Sicurezza dei dati (come in Dati e privacy dell'app), **URL dell'informativa privacy**
   (proposta: `https://atlaslantern.web.app/privacy`, pagina pubblica in preparazione).
3. Test → Test interno → crea una release → carica `build/app/outputs/bundle/release/app-release.aab`
   (Claude lo ricrea dopo il punto 1) → aggiungi i tester (email del gruppo).
4. Play App Signing: lascia che sia Google a custodire la chiave dell'app (consigliato).
   Poi in Play Console → Configurazione → Integrità dell'app copia lo **SHA-1 della chiave di firma dell'app**:
   va aggiunto anche quello in Firebase, altrimenti l'accesso con Google non funziona nell'app scaricata dallo store.

Claude non carica nulla sullo store.

## Informativa privacy pubblica (07/12/2026)
- Indirizzo: **https://atlaslantern.web.app/privacy** (pagina statica, si legge senza account, italiano e inglese).
- Play Console → Policy e programmi → Contenuti dell'app → **Norme sulla privacy** → incolla l'indirizzo → Salva.
- Lo stesso indirizzo va in Play Console → Scheda dello Store → Dettagli (facoltativo) e nella sezione **Sicurezza dei dati**.
- Impatto: la pagina è pubblica e indicizzabile; i testi vengono dai file di traduzione (`privacyPolicyBody`) e la rigenera `test/privacy_web_page_test.dart`. Nessun costo in più (Hosting statico).
