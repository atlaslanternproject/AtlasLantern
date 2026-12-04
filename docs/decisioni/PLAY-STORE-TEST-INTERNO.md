# Play Store — test interno (preparato il 04/12/2026, NIENTE pubblicato)

Stato: il progetto Android compila il pacchetto per lo store (`flutter build appbundle --release`,
67 MB, verificato il 04/12/2026 dopo aver allineato firebase_auth 6.7.1 a firebase_core 4.15.2).
Oggi è firmato con la chiave di prova: lo store lo accetta solo dopo il punto 2.
Mancano 3 cose che **può fare solo il proprietario**.

Windows: il codice è pronto, ma su questo computer manca Visual Studio con il componente
"Sviluppo di applicazioni desktop con C++" (serve a `flutter build windows`). iOS: non previsto ora.

## 1. Scegliere l'identificativo definitivo (DECISIONE)
Oggi è `com.example.atlaslantern_flutter`: **il Play Store rifiuta "com.example"** e l'identificativo
non si può più cambiare dopo il primo caricamento.
Proposta: `com.atlaslantern.app` (DA DECIDERE).
Dopo la scelta, Claude:
- cambia `applicationId` e `namespace` in `android/app/build.gradle.kts` e la cartella di `MainActivity.kt`;
- ti chiede di aggiungere in Firebase (Impostazioni progetto → Le tue app → Aggiungi app Android) l'app con il nuovo identificativo
  e l'impronta SHA-1 della chiave (serve per l'accesso con Google), poi di scaricare il nuovo `google-services.json`.

## 2. Creare la chiave di caricamento (sul tuo computer, una volta sola)
Nel terminale (il programma `keytool` arriva con Android Studio / Java):
```
keytool -genkey -v -keystore %USERPROFILE%\atlaslantern-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Le password le scegli tu e **non vanno mai nel repository né in chat**.
Poi crea il file `android/key.properties` (è già escluso da Git):
```
storeFile=C:/Users/<tuo utente>/atlaslantern-upload.jks
storePassword=<la tua password>
keyAlias=upload
keyPassword=<la tua password>
```
Conserva il file `.jks` in un posto sicuro con una copia: se lo perdi serve una procedura di Google per cambiarlo.

## 3. Play Console (test interno)
1. Crea l'app (nome "AtlasLantern", gratuita) e accetta le dichiarazioni.
2. Compila: Accesso all'app (serve un account di prova per i revisori), Annunci (nessuno), Classificazione dei contenuti,
   Pubblico di destinazione, Sicurezza dei dati (come in Dati e privacy dell'app), **URL dell'informativa privacy**
   (proposta: pagina pubblica del sito, vedi il report del 04/12).
3. Test → Test interno → crea una release → carica `build/app/outputs/bundle/release/app-release.aab`
   (dopo i punti 1 e 2) → aggiungi i tester (email del gruppo).
4. Play App Signing: lascia che sia Google a custodire la chiave dell'app (consigliato).

Claude non carica nulla sullo store.
