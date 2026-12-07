# Da confermare (modalità notte)

Scelte prese da Claude senza il proprietario: sempre l'opzione più prudente e
reversibile. Il proprietario conferma o cambia; poi la riga si sposta nelle decisioni.

## 07/12/2026

### 1. Pacchetto Android (.aab): firma non riuscita — SERVE IL PROPRIETARIO
- `flutter build appbundle --release` fallisce due volte: *"keystore password was
  incorrect"*. Il file `android/key.properties` è scritto bene (controllato SENZA
  leggere le password: nessuno spazio, nessuna barra `\`, nessuna virgoletta, le due
  password coincidono, percorso con `/`). Quindi la password nel file non è quella
  con cui è stata creata la chiave.
- Cosa fare (solo tu, le password non passano mai in chat):
  1. Prova la password: `keytool -list -keystore C:\Users\UTENTE\AtlasLantern-chiavi\atlaslantern-upload.jks`
     (chiede la password; se la accetta mostra l'alias `upload`).
  2. Scrivi in `android/key.properties` la stessa password in `storePassword` e
     `keyPassword` (con le chiavi PKCS12 di Java recenti devono essere uguali).
  3. Dimmi "riprova l'aab": rifaccio il pacchetto e controllo che sia firmato con il
     tuo SHA-1 (`00:87:74:…:89:FE`).
- Se la password è persa: la chiave è nuova e mai caricata, quindi si può rifare
  (nuova chiave → nuovo SHA-1 da registrare). Non l'ho cancellata.

### 2. App Check solo sul sito (non ancora su Android)
- Scelta prudente: Android si accende quando l'app è registrata in App Check con
  Play Integrity (serve Play Console). `FeatureFlags.appCheckAndroidRegistered = false`.
- Enforcement: SPENTO (lo accendiamo insieme dopo le metriche).

### 3. Informativa privacy aggiornata (testo legale)
- Aggiunti, perché ora sono veri: accesso con Discord (salviamo solo il collegamento
  identificativo Discord ↔ account), reCAPTCHA Enterprise sul sito (App Check: Google
  riceve dati tecnici del browser), funzioni del server in europe-west1, preferenze e
  collegamento Discord cancellati con l'account. Data: "aggiornata il 7 dicembre 2026".
- Scelta prudente: un'informativa incompleta è il rischio maggiore. Rileggila
  (Impostazioni > Dati e privacy, o atlaslantern.web.app/privacy) e dimmi se cambiare
  qualcosa: basta cambiare `privacyPolicyBody` e rigenerare la pagina.

### 4. Pagina /privacy statica (non dentro l'app Flutter)
- Pro: si legge senza account e senza scaricare l'app, va bene per Play Console e per
  i motori di ricerca. Contro: è un file in più (generato, mai scritto a mano).
- Reversibile: basta togliere `web/privacy/` e la riga in `firebase.json`.
