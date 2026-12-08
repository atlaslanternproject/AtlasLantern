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

### 5. Contrasti (controllo accessibilità della notte) — PREPARATO, NON APPLICATO
Misurati con la formula WCAG (minimo 4,5 per il testo normale). Cambiano l'aspetto di
moduli approvati, quindi serve il tuo ok su questa tabella (regola 4). Sono una riga
ciascuno in `atlas_palette.dart`, reversibili.

| Tema | Token | Oggi | Proposta | Contrasto oggi → dopo |
|---|---|---|---|---|
| scuro | `onPrimary` (testo dei pulsanti blu) | #FFFFFF | #071321 (blu notte dello sfondo) | 2,78 → 6,73 |
| chiaro | `textMuted` | #5D6F82 | #596A7C | 4,23 → 4,55 |
| chiaro | `primary` (link, pulsanti) | #1E6FB8 | #1D6BB1 | 4,27 → 4,53 |
| chiaro | `success` | #2E7D4F | #2B764A | 4,13 → 4,53 |
| chiaro | `warning` | #A86B00 | #915C00 | 3,60 → 4,60 |
| chiaro | `gold` | #8C6A10 | #83630F | 4,10 → 4,57 |

- Il problema vero è il primo: nel tema scuro il testo bianco sui pulsanti azzurri
  ("Accedi", "Conferma") si legge poco. Alternativa: blu del pulsante più scuro
  (#1478D3) con testo bianco (4,51), ma allora serve un token a parte solo per i
  pulsanti. **Consiglio: testo blu notte** (stesso pulsante, contrasto 6,73).
- Le altre del tema chiaro sono ritocchi quasi invisibili (valori misurati sul punto
  più scuro della sfumatura dello sfondo).
- Già a posto: tutti i testi principali e secondari (8–18), errori, tema scuro.
  `textFaint` è basso (1,6–2,1) ma serve solo per la griglia di ritaglio (decorativa).
- Nel frattempo chi ne ha bisogno ha già **Alto contrasto** in Accessibilità.

## 08/12/2026 — Tappa Database + Motore

### 6. Nomi italiani senza i maghi famosi (licenza)
- 14 incantesimi della bozza avevano nel nome italiano un mago che **non è nell'SRD**
  (es. "Disco fluttante di Tenser"). Il pacchetto pubblico non può contenerli: ora
  sono "Disco fluttante", "Risata incontenibile", "Freccia acida", "Capanna",
  "Santuario privato", "Scrigno segreto", "Segugio fedele", "Sfera elastica",
  "Tentacoli neri", "Legame telepatico", "Danza irresistibile", "Evocazioni
  istantanee", "Sfera congelante", "Reggia meravigliosa". Lo script ora rifiuta
  questi nomi (`pack_validator.dart`).
- Da decidere: i nomi esatti (es. "Capanna" per *Tiny Hut*). Si cambiano in
  `tool/compendium/source/spells.json` e si rilancia lo script.

### 7. Sorgente dei dati = JSON nel repository (non l'Excel)
- Lo script legge `tool/compendium/source/*.json`, creati dalla bozza e confrontati
  con `incantesimi_dnd_2024_SRD.xlsx`: 336 voci SRD, stessi ID, livelli e nomi
  (tranne i 14 sopra). Le 55 voci "Solo manuale" NON sono nel repository.
- Perché: leggere l'Excel in Dart richiede una libreria nuova; il JSON si controlla
  riga per riga con Git. Reversibile: si può aggiungere un convertitore Excel → JSON.

### 8. Pacchetti scaricati salvati in SharedPreferences
- Unica memoria già presente nell'app (niente librerie nuove). Va bene fino a
  qualche MB; quando il compendio crescerà (oggetti, mostri) conviene passare a file
  veri (`path_provider`): basta una classe nuova, il resto non cambia.

### 9. Testi delle condizioni vuoti
- Le 15 condizioni hanno codici ed effetti verificati sull'SRD 5.2 ma **testo vuoto**
  (IT ed EN): il testo SRD inglese esatto va copiato dal PDF ufficiale (la fonte letta
  stanotte non permetteva di copiarlo parola per parola). A schermo: "testo in arrivo".
