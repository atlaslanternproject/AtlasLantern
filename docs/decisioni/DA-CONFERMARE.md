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

### 5. Contrasti (controllo accessibilità della notte) — APPLICATI il 08/12/2026 (ok del proprietario, v0.49.3)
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

### 6. Nomi italiani senza i maghi famosi (licenza) — CONFERMATO 08/12 sera, con "Disco fluttuante" e "Piccolo rifugio" (v0.49.4)
- 14 incantesimi della bozza avevano nel nome italiano un mago che **non è nell'SRD**
  (es. "Disco fluttante di Tenser"). Il pacchetto pubblico non può contenerli: ora
  sono "Disco fluttante", "Risata incontenibile", "Freccia acida", "Capanna",
  "Santuario privato", "Scrigno segreto", "Segugio fedele", "Sfera elastica",
  "Tentacoli neri", "Legame telepatico", "Danza irresistibile", "Evocazioni
  istantanee", "Sfera congelante", "Reggia meravigliosa". Lo script ora rifiuta
  questi nomi (`pack_validator.dart`).
- Da decidere: i nomi esatti (es. "Capanna" per *Tiny Hut*). Si cambiano in
  `tool/compendium/source/spells.json` e si rilancia lo script.

### 7. Sorgente dei dati = JSON nel repository (non l'Excel) — CONFERMATO 08/12 sera: l'Excel resta solo archivio
- Lo script legge `tool/compendium/source/*.json`, creati dalla bozza e confrontati
  con `incantesimi_dnd_2024_SRD.xlsx`: 336 voci SRD, stessi ID, livelli e nomi
  (tranne i 14 sopra). Le 55 voci "Solo manuale" NON sono nel repository.
- Perché: leggere l'Excel in Dart richiede una libreria nuova; il JSON si controlla
  riga per riga con Git. Reversibile: si può aggiungere un convertitore Excel → JSON.

### 8. Pacchetti scaricati salvati in SharedPreferences — CONFERMATO per ora (08/12 sera)
- Unica memoria già presente nell'app (niente librerie nuove). Va bene fino a
  qualche MB; quando il compendio crescerà (oggetti, mostri) conviene passare a file
  veri (`path_provider`): basta una classe nuova, il resto non cambia.

### 9. Testi delle condizioni vuoti — IN ATTESA del PDF SRD 5.2 in `risorse/database/` (08/12 sera: non c'è ancora)
- 08/12 notte: ancora nessun PDF. Servono quelli dell'SRD 5.2.1 in inglese e in italiano (dndbeyond.com/srd, CC-BY 4.0): testi IT dal PDF italiano, EN dall'inglese, nostro nome + nome SRD tra gli alias, Crediti con le due attribuzioni.
- Le 15 condizioni hanno codici ed effetti verificati sull'SRD 5.2 ma **testo vuoto**
  (IT ed EN): il testo SRD inglese esatto va copiato dal PDF ufficiale (la fonte letta
  stanotte non permetteva di copiarlo parola per parola). A schermo: "testo in arrivo".

### 10. Lista del gruppo e pacchetto privato — OK DEL PROPRIETARIO (08/12 sera); pubblicazione SOLO insieme
**08/12 sera**: sorgenti private generate dalle 55 righe "Solo manuale" di
`incantesimi_dnd_2024_SRD.xlsx` in `risorse/compendio_privato/sorgenti/spells.json` (fuori dal
repository; stessi campi delle sorgenti SRD; testi vuoti = "testo in arrivo"; componente
materiale in italiano, come nell'Excel). Pacchetto costruito in `risorse/compendio_privato/pacchetti/`
(`spells_privato.json` + `manifest.json`). Prossimo passo, insieme: prova sull'emulatore e
pubblicazione (punto 1 qui sotto).

**Come funziona** (scelta più semplice e sicura):
- **Firestore** `groupMembers/{uid}` = `{ username, addedAt }`: chi c'è può scaricare i
  contenuti fuori SRD. Nessuna email né altro dato.
- **Chi scrive la lista**: solo il server, con la funzione `groupMembers` (elenco,
  aggiungi per username, togli). La funzione risponde solo al proprietario, con lo
  stesso controllo della modalità sviluppatore. Dall'app nessuno può aggiungersi.
- **Storage** `compendium/privato/*`: lo scarica solo chi ha il documento nella lista.
  Nessuno carica dall'app: i file li carichi tu dalla console di Firebase.
- **App**: dopo l'accesso controlla al massimo una volta al giorno e salva i pacchetti
  sul dispositivo (offline). Chi viene tolto dalla lista perde anche la copia.
- **Eliminazione dell'account**: `cleanupDeletedUser` toglie anche il posto in lista.

**Impatto delle regole** (file `firestore.rules` e `storage.rules`):
- Firestore: si aggiunge SOLO il blocco `groupMembers`. Ognuno legge solo il proprio
  documento; elenco e scrittura sono chiusi a tutti. Nient'altro cambia.
- Storage: si aggiunge SOLO il blocco `compendium/privato/`. Il ritratto e il resto
  non cambiano. La regola legge Firestore: al primo `firebase deploy --only storage`
  Firebase chiede di dare a Storage il permesso di leggere Firestore. Rispondi sì,
  altrimenti nessuno scarica.
- Prove sull'emulatore: **Firestore 65/65, Storage 17/17** come atteso. 6 prove nuove
  per la lista (leggo il mio sì; quello di un altro, l'elenco, aggiungermi e togliermi
  no) e 6 per il pacchetto (membro sì; non membro, senza accesso, scrivere, cancellare
  e altri file no).

**Costi**:
- una lettura Firestore per controllo al giorno per persona;
- una lettura Firestore per ogni download (fatta dalla regola);
- Storage in europe-west1 per pochi MB: centesimi.
- Dettagli in COSTI.md.

**Per accenderla (insieme, con il tuo ok)**:
1. `firebase deploy --only firestore:rules,storage,functions:groupMembers,functions:cleanupDeletedUser`.
2. Genera il pacchetto privato fuori dal repository:
   `dart run tool/build_compendium.dart --private <sorgenti in risorse> --out <cartella in risorse>`.
   FATTO il 08/12 sera (vedi sopra). Per rigenerarle: `risorse/compendio_privato/xlsx_rows.mjs`
   (legge il foglio dell'Excel estratto) + `mk_private.cjs`
   → poi lo script qui sopra.
3. Carica `manifest.json` e i pacchetti in Storage, in `compendium/privato/`.
4. Metti `FeatureFlags.groupListPublished = true` e aggiungi gli username dalla
   Modalità sviluppatore > Lista del gruppo.

### 13. Colori con un significato nelle tavolozze del daltonismo: sotto 4,5 su alcune tinte (08/12/2026 sera) — APPROVATO il 08/12 notte, con errore #5E0B16 (non #8F4700: simulando la protanopia si confondeva con l'avviso)
- Il nuovo controllo (test/style_test.dart) misura successo, errore, avviso e oro su tutte le
  tinte di tutti gli stili, anche con le tavolozze di Accessibilità. Passano: normale, alto
  contrasto, tritanopia. **Non passano** (non cambiate, come chiesto: "dimmelo prima"):

| Tavolozza | Colore | Oggi | Peggior caso | Proposta (stessa tinta, scurita/schiarita) | Peggior caso dopo |
|---|---|---|---|---|---|
| Protanopia e deuteranopia, chiaro | successo | #1A5FA8 | 4,32 (Barbaro) | #195BA1 | 4,58 |
| Protanopia e deuteranopia, chiaro | errore | #B35900 | 3,22 (Barbaro) | #8F4700 | 4,55 |
| Protanopia e deuteranopia, chiaro | avviso | #7A6400 | 3,84 (Barbaro) | #6B5800 | 4,63 |
| Acromatopsia, scuro | errore (grigio) | #777777 | 3,28 (Druido) | #8F8F8F | 4,57 |

- Le tre prove sono "saltate" (non rotte) finché non decidi: `skip` in test/style_test.dart.
- Se dici sì: i valori vanno in `lib/core/theme/atlas_palette_adapt.dart` (per l'acromatopsia
  il grigio dell'errore si schiarisce solo nel tema scuro) e si tolgono gli `skip`.
- Nota: l'errore del tema scuro sul Druido vale 4,4996 (arrotondato 4,5): la prova lo accetta
  con una tolleranza di 0,005.

### 14. Icone degli elementi di gioco registrate nell'app (08/12/2026 sera) — APPROVATO il 08/12 notte
- Prima `assets/models/items/` era nel repository ma NON nell'app ("si aggiungono con il
  compendio"). Per far funzionare ItemIcon, la versione chiara e la pagina "Prova icone e
  contrasti" ora sono registrate in `pubspec.yaml` sia `items/` sia `items_light/`.
- Peso: +5,0 MB (items) +2,9 MB (items_light) +2,5 MB (spells_light) ≈ **+10,4 MB** nell'app
  Android. Sul sito ogni icona si scarica solo quando compare (il primo caricamento non
  cambia); su Hosting occupano 10,4 MB in più (gratis fino a 10 GB).
- Reversibile: togliere le due righe `assets/models/items...` da `pubspec.yaml`.
- Script delle icone chiare in Dart (`tool/make_light_icons.dart`, usa `package:image`, già
  tra le dipendenze): sul computer non c'è Python.

### 15. Daltonismo: errore e avviso poco distinti simulando la visione (08/12/2026 notte) — SERVE IL PROPRIETARIO
- Nuovo test `test/color_vision_delta_test.dart`: simulando la visione della tavolozza
  (Machado 2009; protanopia per protanopia/deuteranopia, tritanopia per tritanopia)
  successo, errore e avviso devono avere ΔE (CIEDE2000) ≥ 20 tra loro.
- Passano: protanopia/deuteranopia chiaro (con i valori del n. 13). **Non passano** (non
  cambiati, prove "saltate" finché non decidi), sempre la coppia errore–avviso:

| Tavolozza | ΔE oggi | Proposta (cambio più piccolo) | ΔE dopo | Contrasto peggiore |
|---|---|---|---|---|
| Protanopia/deuteranopia, scuro | 13,5 | errore #FF9F1C → **#DE8A18** (13 % più scuro) | 20,2 | 5,3 |
| Tritanopia, scuro | 14,0 | avviso #FF6FCF → **#FF92DB** (24 % più chiaro) | 20,1 | 7,1 |
| Tritanopia, chiaro | 12,2 | avviso #A3127A → **#630B4A** (39 % più scuro) | 20,1 | 8,3 |

- Alternative: protanopia scuro avviso #FFEFAE; tritanopia chiaro errore #460F0C (60 % più
  scuro). Nel tritanopia l'errore è quello normale (#FF5252 / #AF251D): nello scuro
  schiarirlo non basta mai, per questo la proposta cambia l'avviso.

### 16. Unione in main e pacchetto .aab (08/12/2026 notte) — SERVE IL PROPRIETARIO
- **Unione in main**: il prompt delle correzioni dava l'ok, ma il permesso del computer ha
  bloccato il comando (`git merge` + `git push origin main`). Non l'ho aggirato. Il lavoro
  continua su `feat/correzioni-prove-0812`, nato da `feat/database-motore` (che contiene
  tutto fino alla v0.55.1). Per unire: dare il permesso a Claude, oppure da VS Code
  unire `feat/database-motore` (o il branch più recente) in `main`.
- **.aab**: `flutter build appbundle --release` dà ancora "keystore password was incorrect".
  `android/key.properties` non è cambiato dal 07/12 alle 23:35: va scritta lì la password
  giusta (storePassword e keyPassword), poi "riprova l'aab".

### 17. Q11-1: acromatopsia, errore del tema scuro sotto 4,5 sulle card (08/12/2026 notte) — SERVE IL PROPRIETARIO
- Con le card piene (Q11-1) l'errore grigio dell'acromatopsia nel tema scuro (#8F8F8F)
  scende fino a 4,15 (Druido). Proposta: **#969696** (peggior caso 4,52). Non cambiato:
  la prova è "saltata" in test/style_test.dart finché non decidi.
- Tutto il resto delle tavolozze per il daltonismo e l'alto contrasto passa i minimi AAA
  (testi 7 sulle card e sugli sfondi, colori con un significato 4,5).

### 18. Q11-2: dove si ricorda "guida già vista" e testi della guida (08/12/2026 notte) — SCELTA PRUDENTE, DA CONFERMARE
- "Una volta per account": salvato **solo sul dispositivo** (chiave `mascot.v1`, con l'identificativo
  dell'account, mai l'email). Così niente dati nuovi su Firestore e nessuna regola da pubblicare.
  Effetto: su un telefono nuovo la guida ricompare una volta. Se la vuoi legata all'account
  ovunque, serve un campo nelle preferenze dell'account (e le regole: con il tuo ok).
- I testi dei passi 2-4 parlano della barra di navigazione di oggi; con la Home a mappa (Q11-4)
  si aggiornano per i luoghi del mockup.
- Palpebre e bocca sperimentali: non convincono (foto in `risorse/verifica_q11/q11-2/`), restano
  spente dietro l'interruttore sviluppatore. Si possono togliere del tutto se vuoi.
- Le immagini di Lucien sono generate con AI: prima di una pubblicazione sugli store servono
  immagini con diritti chiari (nota anche nella scaletta di STATO-DEL-PROGETTO).

### 19. Q11-3: schede, preferiti e bozze del compendio (08/12/2026 notte) — SCELTA PRUDENTE, DA CONFERMARE
- **Consigliati** = incantesimi della classe scelta con il filtro Classe (senza classe: invito a sceglierla).
  Quando ci saranno i personaggi, la classe verrà dal personaggio. Il filtro Classe vale solo lì:
  in "Tutti" e "Scelti da me" non restringe.
- **Preferiti e scelte sull'account in un solo campo** delle preferenze (`compendium`): le regole di oggi
  (massimo 40 chiavi) bastano, niente regole nuove da pubblicare. Massimo 500 preferiti.
  "NEW" e "aperti di recente" restano solo sul dispositivo.
- **Bozze**: tutte le 351 voci dei pacchetti sono bozze, quindi gli utenti normali vedono "In arrivo"
  finché non le approvi in Revisione. Non ho cambiato questa regola.
- Testi italiani: senza i PDF dell'SRD 5.2.1 in italiano resta "Testo italiano in arrivo" con il testo inglese.
- Con il testo al 200 % il titolo "Incantesimi" va a capo a metà parola: è l'intestazione comune
  (modulo approvato), non l'ho toccata. Se vuoi, si può rimpicciolire il titolo quando non sta.

### 20. Q11-4: Home a mappa (09/12/2026) — SCELTA PRUDENTE, DA CONFERMARE
- Senza personaggi la barra in alto mostra foto del profilo, nome utente e "Nessun personaggio attivo":
  niente punti ferita né livello (il riquadro PF del mockup arriverà con i personaggi).
- La riga dell'avviso del DM del mockup non c'è: c'è solo la campanella "in arrivo", per non mostrare
  un avviso finto. Prossima sessione: "In arrivo".
- "Continua" è salvato solo sul dispositivo (niente dati nuovi sull'account).
- La Fucina apre "Scegli il dado" (come Impostazioni > Gameplay): non c'è ancora una pagina Dadi.
- I simboli delle 12 classi sulla mappa sono semplici disegni a linee: in Q11-5 diventano il simbolo grande
  animato degli stili (stesso modulo, si possono rifinire lì).

### 21. Testi SRD 5.2.1 dai PDF (09/12/2026) — SCELTA PRUDENTE, DA CONFERMARE
- **Nomi con i maghi** (es. quelli inglesi con il nome del mago davanti a Mano arcana, Spada arcana, Capanna):
  NON li ho messi come alias nel repository, perché non fanno parte dell'SRD e il repository è pubblico (Q9).
  Proposta: metterli come alias nel **pacchetto privato** (solo per il gruppo). Dimmi se va bene.
- **Tutte le 354 voci SRD sono "approvate"** in `tool/compendium/reviews.json`, come hai detto: ora anche gli
  utenti normali vedono tutto il compendio SRD (non più "In arrivo").
- **3 incantesimi spostati dal privato al pubblico** (stesso ID, nomi e testi SRD): Mano arcana, Spada arcana,
  Aura magica dell'arcanista. Il pacchetto privato (ora 52 incantesimi) va ricaricato su Storage insieme al punto 10.
- **Forma animale → Forme animali**: l'ho trattato come refuso (nome SRD); "Forma animale" resta cercabile.
- Le **schede statistiche** dentro gli incantesimi (es. creature evocate) non sono state importate: arriveranno con i mostri.
- **Spruzzo prismatico**: il testo italiano dell'SRD ha una menzione di "1d8" in meno dell'inglese. È così nel PDF: non l'ho toccato.
- Tabella dei nomi: `docs/decisioni/SRD-NOMI.md`.

### 22. Correzioni Home e Biblioteca (09/12/2026) — SCELTA PRUDENTE, DA CONFERMARE
- **Novità (punto 7), solo analisi, NON ho cambiato niente.** Come funziona oggi: dopo un aggiornamento la Home
  mostra una volta il pannello "Novità della versione" (non solo in Informazioni > Versione; la decisione N2 non
  l'ha tolto). **Perché probabilmente non l'hai visto (DA VERIFICARE):** il controllo si fa una volta sola al primo
  disegno della Home; in quell'istante l'account sta ancora caricando, l'app crede che debba partire la guida di
  Lucien e spegne le Novità per quel controllo, ma segna comunque la versione come "vista". Così il pannello
  non torna più.
  **Proposta:** Lucien presenta le Novità una volta per versione con il suo fumetto (testo fisso del changelog,
  pulsanti "Salta" e "Leggi tutto"), dopo la guida iniziale e mai insieme; la versione si segna come vista solo
  quando il fumetto è stato davvero mostrato o saltato. Dimmi sì/no e lo faccio.
- **Percorsi nei testi**: nelle FAQ e negli avvisi resta "Impostazioni > Aspetto" ecc. (il titolo della pagina è
  "Torre · Impostazioni", quindi si ritrova). L'informativa privacy non l'ho toccata. Se vuoi "Torre > Aspetto"
  ovunque, lo cambio.
- **"Mappa a elenco"**: le card hanno ancora le icone di prima (funzione), non quelle dei luoghi, per non cambiare
  la card comune delle impostazioni oltre al riscontro del mouse.
- **Voci private** (52 incantesimi del gruppo): sono ancora bozze, quindi non si contano finché non le approvi in
  Revisione. Se vuoi, le segno tutte approvate.
- Sul telefono il titolo "Biblioteca · Compendio delle regole 2024" va su due righe.
- Colori delle categorie della Biblioteca: quelli del mockup per il tema scuro; per il chiaro ho scelto versioni
  più scure degli stessi colori (`atlas_category_colors.dart`).

### 23. Guide di Lucien per pagina (09/12/2026) — APPROVATO il 09/12 come proposto
- **"Salta"** chiude la guida fino alla prossima apertura dell'app; **"Non mostrare più"** la spegne per sempre (torna con "Ripristina i suggerimenti"). Vale anche per la guida iniziale: prima "Salta la guida" la segnava già vista.
- **"Rivedi la guida di questa pagina"** compare dal 2° passo (al 1° non serve) e c'è sempre il "?" accanto alla ricerca della Biblioteca. L'intestazione comune delle pagine non ha pulsanti: per le altre pagine decideremo dove mettere il "?".
- La guida iniziale resta di 4 passi (testi approvati in Q11-2), anche se le guide delle pagine ne hanno al massimo 3.
- Le guide delle pagine seguono l'interruttore "Suggerimenti di Lucien".

### 24. Stili delle classi Q11-5 (09/12/2026) — APPROVATO il 09/12: bordi fermi per ora; animati forse più avanti, uno stile alla volta
- **Bordi e texture fermi** (disegnati una volta sola): il movimento resta quello delle scene già approvate, così la fluidità non cambia (60 fotogrammi al secondo per tutti gli stili, anche col processore rallentato 4 volte). Se vuoi i bordi animati (braci che salgono, tentacoli che si muovono) si può fare dopo, uno stile alla volta.
- **Bagliore al tocco dentro il pulsante**: Flutter taglia il disegno del tocco alla forma del pulsante, quindi l'alone parte dal bordo ed entra, invece di uscire come nel modello. Sui pulsanti pieni (già del colore della classe) il bagliore usa il colore del testo, altrimenti non si vedrebbe. Solo pulsanti principali (pieni, rialzati, con contorno), non pulsanti di testo e icone.
- **Simbolo grande**: nelle pagine principali con l'intestazione comune (Biblioteca, Torre e le altre senza freccia indietro). La Home no: la mappa mostra già il simbolo della classe sulla torre.
- **Bardo**: nessuna novità (texture, bordi, simbolo e bagliore restano come approvati). Pietra, Pergamena e Nessuno invariati.
- I bordi stanno in una striscia di 12 px (telefono) o 20 px (tablet e computer), sempre fuori dal margine dove iniziano i testi.

### 25. Traguardi Q11-6 (09/12/2026) — APPROVATO il 09/12: solo sul dispositivo per ora; sull'account insieme alle prossime regole Firestore
- **Salvati solo sul dispositivo** (come le preferenze di Lucien): metterli sull'account vorrebbe dire un campo nuovo nel documento delle preferenze e quindi toccare le regole Firestore, che non pubblico senza di te. Se li vuoi su ogni dispositivo, lo facciamo insieme alle prossime regole.
- **Interruttore spento** = niente avvisi di Lucien, ma i traguardi si segnano lo stesso (così riaccendendolo non hai perso niente). La pagina resta raggiungibile da Profilo, con una nota.
- **Primo 20 naturale**: conta il tiro di prova in Gameplay (anche con il dado fisico, se scrivi 20). Con vantaggio/svantaggio conta il dado scelto. Quando ci saranno le schede, conterà anche lì.
- **Guida completata**: solo arrivando in fondo alla guida iniziale ("Iniziamo"), non con "Non mostrare più".
- **Topo di biblioteca**: 50 voci DIVERSE aperte (contano anche quelle aperte prima di oggi).
- Interruttore in Torre > Gameplay, sotto Lucien.

### 26. Domande frequenti con Lucien (09/12/2026) — APPROVATO il 09/12 come proposto
- **Frasi d'apertura**: 4 frasi fisse ("Ah, una domanda sensata.", "Te lo spiego in breve.", "Bella domanda, avventuriero.", "Lo so, lo so. Ascolta."), una per domanda a turno (sempre la stessa per la stessa domanda). Cambiale pure nei file di traduzione.
- **Battute**: al massimo ~220 caratteri, divise solo tra una frase e l'altra (mai a metà frase).
- Espressione di Lucien: "neutro" (con il set mascotte_v3 "sereno" non c'è più).
- Il pulsante dice "Avanti" tra le battute e "Ho capito" all'ultima; toccare fuori dal fumetto: prima mostra tutto, poi chiude.

### 27. Lucien fermo + set mascotte_v3 (09/12/2026) — APPROVATO il 09/12. Lucien "serio": sintonia oltre 3, carico oltre il limite, conferma prima di cancellare, errori di salvataggio/connessione (fatto in v0.69.0 dove l'avviso esiste già)
- **Nomi dei file**: `lucien_<espressione>.webp` senza "busto_" (come il set di prima), es. `lucien_serio.webp`, `lucien_grimorio_legge.webp`.
- **Espressioni tolte** (non ci sono nel set nuovo): pensieroso, sbalordito, sereno, grimorio. Dove si usavano: guida e Novità → grimorio_legge; riquadri della Biblioteca → grimorio_studia; domande frequenti → neutro.
- **Abbinamenti** in un solo posto (`LucienMoods` in lucien_mood.dart). Già usati: confuso nella ricerca della Biblioteca senza risultati; grimorio_legge/studia nella guida della Biblioteca. **Ancora da collegare** (Lucien oggi non compare lì): serio → avvisi importanti; grimorio_magia → incantesimi; grimorio_studia → regole cambiate nel 2024. Dimmi in quali avvisi vuoi Lucien serio.
- **Allineamento**: ogni immagine è spostata perché testa e corna coincidano con "neutro" (al massimo 32 px su 1024) e la base del busto tocchi il bordo in basso.
- **Guida**: quando l'elemento illuminato è in basso sale solo il fumetto; Lucien resta in basso a sinistra (può coprire un angolo dell'elemento).
- **Palpebre e bocca sperimentali** (modalità sviluppatore): spente, le misure del set vecchio non valgono più.

### 28. TAPPA 0+1 — F0 PROPOSTA TECNICA (09/12/2026) — APPROVATA il 09/12 (F1→F4; F5 no). Pozione, pergamene e munizioni entrano ora come oggetti; dotazioni alla tappa 5 con l'SRD EN convertito; forziere 12,5 kg; revisioni da reviews.json + contatore "da riportare" con test
Unisce le richieste "motore: un file per regola", "scheletro degli oggetti" e "revisione unica". Branch: `tappa-fondamenta-oggetti`.

#### A. Un file per regola (codici REG)
- Cartelle per argomento in `lib/rules/`, nomi minuscoli senza accenti: `caratteristiche/`, `tiri/`, `condizioni/`, `danni/`, `punti_ferita/`, `riposo/`, `scheda/`, `monete/`, `carico/`, `oggetti/`, più `base/` per gli strumenti comuni (il "perché" di `explain.dart`: non è una regola, niente codice REG).
- Un file per regola: `regNNN_nome.dart`. Intestazione: cosa fa, fonte "SRD 5.2.1 p. N", 1–2 esempi. Ogni file ha il suo test con lo stesso nome (`test/rules/<cartella>/regNNN_nome_test.dart`).
- `lib/rules/rules.dart` = solo raccolta (`export`), niente logica. I file di oggi (ability.dart ecc.) spariscono: gli `import` dell'app puntano ai file nuovi. **I risultati non cambiano**: i test di oggi restano e devono passare uguali, compresa la prova Lucien.
- Ogni regola ha una scheda `RuleInfo` (codice, nome e spiegazione IT/EN nei file di traduzione, formula, esempio calcolato, test collegati): serve alla revisione (punto D).

| Codice | Regola | Cartella | Da dove viene |
|---|---|---|---|
| REG001 | Limiti del punteggio (1–30) | caratteristiche | ability.dart |
| REG002 | Modificatore di caratteristica | caratteristiche | ability.dart |
| REG003 | Bonus di competenza | caratteristiche | ability.dart |
| REG004 | Vantaggio e svantaggio (si annullano) | tiri | advantage.dart |
| REG005 | Dado tenuto con vantaggio/svantaggio | tiri | advantage.dart |
| REG006 | Ispirazione eroica (ritira un dado) | tiri | advantage.dart |
| REG007 | Test d20 (prova, tiro salvezza, attacco) | tiri | d20_test.dart |
| REG008 | Esito contro CD/CA, 20 e 1 naturali | tiri | outcome.dart |
| REG009 | CD tipiche (5–30) | tiri | outcome.dart |
| REG010 | Bonus del tiro salvezza | tiri | bonuses.dart |
| REG011 | Bonus di attacco con arma | tiri | bonuses.dart |
| REG012 | Prove passive (10 + bonus; Percezione passiva in evidenza) | tiri | bonuses.dart (oggi solo Percezione) |
| REG013 | Effetti delle condizioni attive | condizioni | conditions.dart |
| REG014 | Condizioni sui tiri d20 | condizioni | conditions.dart |
| REG015 | Velocità con le condizioni | condizioni | conditions.dart |
| REG016 | Indebolimento (−2 per livello, 6 = morte) | condizioni | conditions.dart |
| REG017 | Dadi di danno (e critico) | danni | damage.dart |
| REG018 | Resistenza, vulnerabilità, immunità | danni | resistance.dart |
| REG019 | Punti ferita: danni, cure, PF temporanei | punti_ferita | hit_points.dart |
| REG020 | Tiri salvezza contro la morte | punti_ferita | death_saves.dart |
| REG021 | Riposo breve (dadi vita) | riposo | rest.dart |
| REG022 | Riposo lungo (16 ore tra due) | riposo | rest.dart |
| REG023 | Livelli dei talenti (4, 8, 12, 16) | scheda | sheet_checks.dart |
| REG024 | Livello della sottoclasse (3) | scheda | sheet_checks.dart |
| REG025 | Controlli della scheda (valori, preparati, presenti) | scheda | sheet_checks.dart |
| REG026 | Serie standard (15, 14, 13, 12, 10, 8) | caratteristiche | nuova (F2) |
| REG027 | 4d6 tenendo i 3 più alti | caratteristiche | nuova (F2) |
| REG028 | Acquisto a punti (27 punti, 8–15) | caratteristiche | nuova (F2) |
| REG029 | Cambio monete (sempre visibile, "Cambia in MO" su richiesta) | monete | nuova (F2) |
| REG030 | Peso delle monete (50 = 0,5 kg; conta solo se il DM lo attiva) | monete | nuova (F2) |
| REG031 | Carico (Forza × 7,5 kg, solo avviso) | carico | nuova (F2) |
| REG032 | Contenitori (capacità, avviso se pieno) | carico | nuova (F2) |
| REG033 | Usi e cariche (scalano, si ricaricano al riposo) | oggetti | nuova (F2) |
| REG034 | Consumabili (scendono con conferma e Annulla) | oggetti | nuova (F2) |
| REG035 | Sintonia (massimo 3, avviso al DM) | oggetti | nuova (F2) |
| REG036 | Oggetti non identificati (il DM nasconde) | oggetti | nuova (F2) |
| REG037 | Luci: durata e contatore manuale | oggetti | nuova (F2) |

**Da spostare più avanti (tappa 9, restano dove sono)**: CD del tiro salvezza degli incantesimi e bonus di attacco con incantesimo (ability.dart), progressione dei trucchetti (bonuses.dart), CD di concentrazione (hit_points.dart). Le segno nella revisione come "tappa 9".

**I codici usati davvero.** Le caratteristiche diventano voci codificate; le regole ricevono la voce, non sigle scritte a mano:
```dart
// PRIMA (ability.dart)
enum Ability { str, dex, con, int_, wis, cha }
savingThrowBonus(abilityMod: 2, proficient: true, proficiency: 3)   // quale caratteristica? non si sa
// DOPO (caratteristiche/ast.dart + tiri/reg010_bonus_tiro_salvezza.dart)
enum Ast { str('AST001'), dex('AST002'), con('AST003'), int_('AST004'), wis('AST005'), cha('AST006') }
reg010BonusTiroSalvezza(ast: Ast.dex, scores: {Ast.dex: 14}, proficient: {Ast.dex}, level: 5)
// spiegazione: "Destrezza (AST002): modificatore +2 (REG002) + competenza +3 (REG003) = +5"
```
Stesso schema per ABL (18 abilità, ognuna punta alla sua AST), DMG (13 tipi di danno, al posto di `DamageType`), CND (le 15 condizioni, testi approvati invariati: aggiungo solo il codice). **Una fonte per ogni informazione**: in Dart solo l'elenco dei codici (serve alle regole); nomi, sigle, spiegazioni, icone e colori nei file di traduzione e nei dati; un test controlla che codici e dati coincidano.

#### B. Una cartella per oggetto
```
tool/compendium/source/objects/obj003_acciarino_e_pietra_focaia/
  testi.json    nome e descrizione IT/EN (testo ufficiale SRD 5.2.1), alias
  dati.json     codice OBJ003, categoria, prezzo (in mr), peso (in libbre), proprietà,
                usi/cariche, consumabile, sintonia, rarità (null per i non magici)
lib/rules/oggetti/obj003_acciarino_e_pietra_focaia.dart   solo se l'oggetto ha un "Usa"
test/rules/oggetti/obj003_acciarino_e_pietra_focaia_test.dart
```
- Perché non tutto nella stessa cartella: Flutter usa solo il codice in `lib/` e i test in `test/`; i dati devono stare dove li legge lo script. Le tre parti hanno lo **stesso nome** (`objNNN_nome`), così si ritrovano subito.
- Pacchetto: `tool/build_compendium.dart` legge tutte le cartelle `objects/*/`, unisce testi + dati e scrive `assets/compendium/objects_srd.json` + la riga in `manifest.json` (versione e sha256), come per `spells_srd.json`. Le voci private: stessa struttura in `risorse/compendio_privato/sorgenti/objects/` (senza testo).
- Pronta anche per TLS, WPN, ARM (stesse cartelle `tls001_…`, `wpn001_…`).
- **Elenco dei due gruppi** (dai file vecchi: le 94 icone OBJ001–OBJ094 = `tblOggetti.csv`):
  - **SRD: tutti i 94.** 76 hanno lo stesso nome dell'SRD italiano; 18 sono varianti che nell'SRD stanno in tabelle interne: focus arcani (OBJ039–043), focus druidici (OBJ044–046), munizioni (OBJ058–062), simboli sacri (OBJ082–084), fuoco dell'alchimista (OBJ048: nell'SRD "Fuoco dell'alchimista", nel vecchio file "fuoco da alchimista"), veleno base (OBJ093: SRD "Veleno, base").
  - **Privati: nessuno** fra questi 94.
  - **Esclusi da questa tappa** (decisione dell'ordine): dotazioni OBJ029–OBJ035 → tappa 5. **Da decidere tu**: pozione di guarigione (OBJ072) e pergamene magiche (OBJ068–069) sono nella tabella dell'equipaggiamento SRD ma sono magiche; munizioni (OBJ058–062) sono nell'equipaggiamento ma servono alle armi (tappa 3). Proposta prudente: entrano ora come oggetti (sono nella tabella "Equipaggiamento d'avventura").
  - Un errore nel file vecchio: forziere 12,58 kg → SRD 12,5 kg.

#### C. Peso
- **Un solo valore ufficiale in libbre** (quello dell'SRD EN) e conversione fissa **1 lb = 0,5 kg**, come il manuale italiano. In libbre perché l'app converte già da lì (`formatWeight`, scelta kg/lb in Torre > Gameplay).
- **Controllo SRD IT ↔ EN fatto** su tutta la tabella dell'equipaggiamento (76 righe): coincidono tutte con la conversione ÷2, tranne 3 dotazioni (tappa 5):
  - dotazione da scassinatore: EN 42 lb (= 21 kg), IT 19 kg;
  - dotazione da sacerdote: EN 29 lb (= 14,5 kg), IT 14 kg;
  - dotazione da intrattenitore: EN 58,5 lb (= 29,25 kg), IT 29 kg (arrotondato).
  Proposta: vale l'EN convertito (21 / 14,5 / 29,25 kg), segnalato in revisione.
- Altre differenze di nome nell'SRD IT: "Veleno, base" (tabella) / "Veleno base" (descrizione); "Dungeoneer's Pack" = "Dotazione da avventuriero".

#### D. Scheda di revisione unica
- Un solo componente per tutti i tipi: la scheda di oggi diventa generica (una "voce da rivedere" con codice, tipo, titolo e contenuto). Spell, condizioni, oggetti mostrano la carta; **le regole** mostrano codice, nome, spiegazione in italiano, formula, un esempio calcolato e i test collegati; **AST/ABL/DMG/monete** i loro dati.
- Stessi filtri (stato e **tipo**), approvazione multipla con conferma, nota per "Da correggere". **Un solo `reviews.json`** (i codici REG/AST/OBJ… non si sovrappongono a SPL/CND).
- Salvataggio: oggi le revisioni restano sul dispositivo finché non le copi con "Copia le revisioni" e lo script le unisce. Per non perderle più: all'apertura la scheda **parte da quelle già in reviews.json** (dentro il pacchetto) e mostra quante sono "da riportare". DA VERIFICARE: se il bug che ricordi era un altro, descrivimelo in una riga.

#### E. Cosa c'è già nella scheda personaggio
- **Non c'è ancora una scheda personaggio**: niente inventario, monete né carico nel codice di oggi (c'è solo lo storico dei tiri). Quindi **F5 non si fa ora**: nel rapporto finale proporrò come costruirla quando arriverà la scheda. Le regole di F2 (carico, contenitori, usi, monete…) si fanno comunque come regole pure con i loro test, pronte da collegare.

#### F. Già controllato per F2
- Le 3 tabelle `tblPunteggi*.csv` coincidono con l'SRD 5.2.1: serie standard per classe (12 classi, tutte uguali), costi dell'acquisto a punti (8 = 0 … 15 = 9, 27 punti), metodi (standard, a punti, casuale).

### 29. F1 Fondamenta (09/12/2026, v0.69.0) — SCELTA PRUDENTE, DA CONFERMARE
- **Dove stanno**: caratteristiche, abilità, tipi di danno e monete sono **voci del compendio** (pacchetto `rules_srd.json`, categoria "Regole" della Biblioteca), come incantesimi e condizioni: così riusano carte, ricerca, preferiti e la scheda di revisione. Sono **bozze**: compaiono a tutti dopo la tua approvazione in Revisione compendio.
- **Testi ufficiali invece di testi nostri**: l'SRD 5.2.1 ha già una riga per ognuna (abilità: "Esempio d'uso"; danni: "Esempi"; caratteristiche: "Il punteggio misura…"; monete: valore in mo). Ho usato quelle, niente testi scritti da noi.
- **Furtività e Sopravvivenza**: nella tabella delle abilità dell'**SRD italiano mancano** (c'è solo nell'inglese). Per ora mostrano il testo inglese con "Testo italiano in arrivo". Se vuoi, scrivo io la traduzione segnata come "testo nostro".
- **Codici delle monete**: MON001–MON005 (mr, ma, me, mo, mp), perché tutti i codici hanno 3 lettere + 3 cifre; le icone MR/MA/ME/MO/MP sono state **rinominate** (non copiate) in MON001–MON005.
- **Nomi e sigle**: nomi IT/EN nel compendio; sigle (FOR/STR, mr/cp…) e nomi delle caratteristiche anche nei file di traduzione, perché servono all'interfaccia; un test controlla che coincidano.
- **Tipi di danno**: colore + simbolo (goccia acido, martello contundente, fiocco freddo, fiamma fuoco, scintille forza, fulmine, cuore spezzato necrotico, freccia perforante, provetta veleno, testa psichico, sole radioso, forbici tagliente, onde sonore tuono). Contrasto minimo 5,1 (richiesto 4,5) in tutti gli stili, tavolozze e alto contrasto.
- **Nomi delle funzioni del motore**: restano quelli di oggi (abilityModifier…), per non toccare il resto dell'app; il codice REG sta nel nome del file e nella scheda della regola (F2).
- **Lucien serio**: compare nei pop-up che chiedono conferma per cancellare (tutti quelli segnati come "distruttivi") e nei riquadri di errore di caricamento del compendio, della revisione, del salvataggio della biografia e quando il codice d'errore parla di rete. Sintonia e carico: quando ci sarà la scheda.

### 30. F2 Regole un file per regola (09/12/2026, v0.70.0) — APPROVATA il 09/12/2026
- **Decisione del proprietario**: approvate le 4 scelte (prove passive, carico per taglia, ricarica "riposo breve", contenitori solo a peso); il carico per taglia segue il 2024 (Minuscola ×0,5, Grande ×2, Enorme ×4, Mastodontica ×8), come già nel codice.
- **Cartelle e codici come approvati** (#28 A): 37 file `lib/rules/<cartella>/regNNN_nome.dart`, ognuno con il suo test `test/rules/<cartella>/regNNN_nome_test.dart`; `lib/rules/rules.dart` contiene solo `export`; elenco in `lib/rules/base/rule_catalog.dart`. I 12 file vecchi sono stati tolti; i loro test sono rimasti uguali e passano.
- **Incantesimi (tappa 9)**: CD del TS, attacco con incantesimo, trucchetti e concentrazione sono in `lib/rules/incantesimi/`, **senza codice REG**, con la nota "da rivedere alla tappa 9". Codice invariato.
- **Riposo lungo** (REG022) è un'estensione dello stato del riposo breve (REG021), così ogni regola ha il suo file senza cambiare come si usa.
- **Prove passive**: l'SRD 2024 definisce solo la **Percezione passiva** (con +5 vantaggio / −5 svantaggio, novità 2024 rispetto al 2014). Per le altre abilità uso la stessa formula ("prova passiva" del 2014): segnato nel testo della regola.
- **Carico (REG031)**: la regola 2024 per le altre taglie è **diversa** da Piccola/Media: Minuscola ×0,5, Grande ×2, Enorme ×4, Mastodontica ×8; trascinare/sollevare/spingere = il doppio. Oltre il carico: Velocità al massimo 1,5 m (5 piedi). Solo avviso, nessuna penalità automatica.
- **Cambio monete (REG029)**: "Cambia in MO" trasforma tutto (anche mp e me) in mo, e il resto in ma e mr: il valore totale non cambia mai.
- **Usi e cariche (REG033)**: una ricarica "riposo breve" vale anche con il riposo lungo; "alba" solo all'alba. Il tiro di 1d6 dei maghi (Charges, privilegio di classe) non c'entra.
- **Contenitori (REG032)**: controllo solo il **peso**; la capacità in volume (es. "1 piede cubo") resta scritta nella descrizione.
- **Luci (REG037)**: promemoria a 10 minuti dalla fine (si cambia in un punto solo).
- **Testi inglesi delle 37 regole**: per ora solo il nome; la spiegazione inglese arriva dopo (regola "IT ora, EN dopo"). In inglese la scheda dice "testo in arrivo".
- **Le regole non hanno ancora un'interfaccia** (manca la scheda personaggio, F5): sono pronte e provate.

### 31. F3 Revisione unica (09/12/2026, v0.71.0) — SCELTA PRUDENTE, DA CONFERMARE
- **Un solo componente**: la Revisione compendio di prima, con in più il filtro **Tipo** (Incantesimo, Condizione, Caratteristica, Abilità, Tipo di danno, Moneta, Regola; Oggetto quando arriva). Le regole mostrano fonte (pagina SRD), cartella, test collegato, regola ed esempio.
- **Salvataggio**: lo script copia `tool/compendium/reviews.json` in `assets/compendium/reviews.json` (stesso contenuto, già pubblico nel repository, oggi senza note); la revisione parte da lì e il dispositivo aggiunge solo le decisioni nuove, segnate "(da riportare)" e contate in "Copia le revisioni". Una decisione uguale a quella già riportata non conta.
- **Il bug che hai descritto**: le approvazioni stavano solo nella memoria del browser. Se il browser la perdeva (dati del sito cancellati, finestra anonima, altro dispositivo o altro indirizzo del sito) tutto tornava "da rivedere". Ora quelle già riportate non possono più sparire; quelle nuove restano sul dispositivo finché non le copi e le riporto io. Test: `test/compendium/review_saved_test.dart`.
- Le regole Firestore non sono toccate (salvare le revisioni sull'account richiederebbe regole nuove: si può fare insieme alle prossime).

### 32. F4 Oggetti SRD (09/12/2026, v0.72.0 e seguenti) — SCELTA PRUDENTE, DA CONFERMARE
- **Una cartella per oggetto**: `tool/compendium/source/objects/objNNN_nome/` con `testi.json` (nomi, alias, testo ufficiale IT/EN) e `dati.json` (codice, categoria, prezzo in mr, peso in libbre, dati di gioco). Lo script le unisce nel pacchetto `objects_srd.json`. Gli oggetti sono **bozze**: compaiono a tutti dopo la tua approvazione in Revisione (filtro Tipo = Oggetto).
- **87 oggetti in 6 categorie**, una pubblicazione per categoria: Contenitori 16, Luce e fuoco 7, Consumabili 14 (con pozione di guarigione, 2 pergamene magiche e 5 munizioni), Focus da incantatore 12, Attrezzatura 24, Vestiti e campo 14. **Esclusi**: le 7 dotazioni OBJ029–035 (tappa 5), strumenti (tappa 2), armi (3), armature (4), oggetti magici veri e propri, cavalcature, veicoli e servizi.
- **Fuori SRD**: tutti gli 87 oggetti sono nell'SRD 5.2.1 (anche focus, simboli sacri, munizioni, fuoco dell'alchimista e veleno base, che il vecchio elenco segnava "non SRD" solo perché il nome non coincideva). Nel pacchetto privato per ora non serve nulla.
- **Pesi e prezzi**: dalla tabella SRD inglese (libbre), mostrati in kg o lb secondo Impostazioni > Lingua (1 lb = 0,5 kg). Forziere 25 lb = 12,5 kg come hai chiesto.
- **Colori**: 6 per categoria e 6 per rarità (comune … artefatto, già pronti), contrasto **AAA (≥ 7)** su tutte le card, stili, tavolozze e alto contrasto; distanza ≥ 10 tra i colori della stessa serie anche con protanopia, deuteranopia e tritanopia. Per riuscirci i colori sono **chiari/pastello nel tema scuro e scuri nel chiaro**, non i classici verde/blu/viola delle rarità. Il nome della categoria o della rarità è sempre scritto sulla carta.
- **Prezzo**: nella moneta del manuale (25 mo, 5 ma, 2 mr) + "Cambio" nelle altre (mp, mo, ma, mr; l'electrum si salta, come nelle tabelle SRD).
- **Fasce dei filtri**: Prezzo fino a 1 mo / fino a 25 mo / oltre; Peso senza peso / fino a 1 kg / fino a 5 kg / oltre (soglie in `compendium/domain/item_price.dart`).
- **Pulsante Usa**: solo per gli oggetti che hanno un uso. Luci: "Accendi" apre un contatore (regola REG037) che si scala a mano ("Passano 10 minuti", il DM decide) e **non si salva**; gli altri ("Usa", "Usa una carica") e "Aggiungi all'inventario" dicono "in arrivo con la scheda del personaggio".
- **Varianti**: focus arcani (5), druidici (3), simboli sacri (3), munizioni (5) e pergamene (2) sono oggetti separati con il testo del gruppo; la forma (es. "Anche bastone ferrato", "Indossato o tenuto in mano") è aggiunta in fondo dalla tabella SRD.
- **Ordinamento**: con "livello" gli oggetti stanno in gruppi per categoria; la scritta resta "ordinate per livello" (è la stessa scelta per tutte le categorie). Se preferisci, la rinomino "livello o tipo".

### 33. Correzioni dalle prove del 09/12 — parte 1 (v0.72.2) — DECISA il 09/12/2026
- **Decisione del proprietario**: la via di mezzo. Dalla v0.73.0 Lucien chiede UNA volta sola se ridurre le animazioni quando il sistema lo chiede e l'interruttore è spento (`mascot/presentation/lucien_motion_ask.dart`, dopo guida e Novità, mai insieme). Poi comanda solo l'interruttore. "Ripristina i suggerimenti" fa tornare anche questa domanda.
- **Uscita ed eliminazione dell'account**: l'app cancella tutto ciò che ha salvato sul dispositivo e riparte pulita senza chiudersi (anche lo stato in memoria). **Unica eccezione**: le revisioni del compendio ancora "da riportare" (modalità sviluppatore). Sono uno strumento tuo, non dati personali, e cancellarle le perderebbe per sempre. Se vuoi cancellare anche quelle, basta togliere una riga in `core/storage/device_wipe.dart`. La lingua torna all'italiano finché non si entra di nuovo.
- **"Riduci animazioni"**: ora comanda **solo l'interruttore dell'app**. Prima contava anche l'impostazione di Windows o del browser: è per questo che su un PC gli sfondi erano fermi. È sparita anche la scritta "Già attivo nelle impostazioni del dispositivo".
- **Proposta (NON attivata)**: seguire anche il sistema.
  - Pro: chi ha attivato "riduci movimento" in Windows, Android o iPhone per motivi di salute (nausea, vertigini) lo trova già rispettato senza cercare l'interruttore.
  - Contro: è proprio quello che è successo sul tuo PC. Molti computer hanno le animazioni di sistema spente senza saperlo (risparmio energetico, Desktop remoto, impostazioni aziendali) e l'app sembra rotta.
  - Via di mezzo possibile: al primo avvio, se il sistema chiede meno animazioni, Lucien chiede una volta sola "Vuoi ridurre le animazioni anche qui?"; poi comanda solo l'interruttore.
  - Consiglio: la via di mezzo. Dimmi tu.

### 34. Correzioni dalle prove del 09/12 — parte 2 (v0.72.3) — DECISA il 09/12/2026
- **Decisione del proprietario**: Lucien **trasparente** (non nascosto) quando coprirebbe un elemento illuminato, come nel passo 2 sul telefono (v0.73.0, opacità in `lucien_scene.dart`).
- **Card uniformi**: in Biblioteca e nelle categorie (anche Regole) le card hanno sempre la misura predefinita. Con il testo grande il testo dentro la card cresce al massimo del 130% (`AtlasLayout.cardMaxTextScale`); oltre va a capo o si accorcia con "…", la card non cambia misura. Il testo completo resta nella scheda aperta.
- **Novità**: a pezzi. Il primo ha titolo e presentazione, poi una riga per volta (le righe lunghe divise in battute), con "Avanti" e "Salta". Il fumetto non è mai più alto dello schermo: se serve il testo scorre dentro, dall'inizio. Ora le Novità stanno sopra anche la barra di navigazione, come la guida.
- **Guida della Mappa**: passo 2 illumina Taverna e Tavolo (sulla mappa e nella barra), passo 3 Biblioteca, Torre e "Continua". Il fumetto va nella striscia libera della sua colonna (la barra laterale del computer non conta, il fumetto non ci arriva).
- **Lucien non si sposta** (come avevi chiesto): se in un passo coprirebbe una parte illuminata (sul telefono la voce Taverna della barra in basso), per quel passo **non si vede**; resta il fumetto con il suo nome. Alternativa: farlo diventare trasparente. Dimmi se preferisci.

### 35. Sito apribile senza connessione per i contenuti ufficiali (22/12/2026) — FATTO sul branch `tappa-sito-offline` (23/12/2026, v0.83.0, NON pubblicato): vedi n. 41
- **Cosa sarebbe**: aprire il sito anche senza rete (es. al tavolo senza Wi-Fi) e consultare la Biblioteca con i contenuti **SRD ufficiali**. I personaggi offline ci sono già da F5.2 (copia di Firestore sul dispositivo), ma solo se il sito era già aperto: oggi senza rete la pagina non si apre perché il "service worker" di Flutter si disattiva da solo.
- **Come**: un nostro service worker (piccolo file JavaScript nel sito) che tiene sul dispositivo i file dell'app (motore grafico, codice, caratteri, icone) e i pacchetti SRD del compendio, con il numero di versione per buttare via i file vecchi a ogni pubblicazione. **Mai** il pacchetto privato del gruppo (resta solo online, per i diritti d'autore).
- **Pro**: il sito funziona al tavolo anche senza rete; dopo la prima visita si apre più in fretta; nessun costo (anzi meno download da Hosting).
- **Contro**: rischio di restare su una versione vecchia se il controllo della versione sbaglia (si risolve con il "Nuova versione disponibile" che c'è già, ma va provato bene); spazio sul dispositivo fino a circa 75 MB (misurato il 22/12/2026: il sito intero pesa 74 MB, di cui 37 MB di motore grafico in più versioni e 30 MB di immagini e modelli; tenendo solo il necessario si scende); su iPhone (Safari) lo spazio è limitato e il browser può cancellare tutto dopo qualche settimana senza visite; più cose da provare a ogni pubblicazione. Alternativa senza lavoro: l'app Android, che offline funziona già.
- **Stima**: 2-3 sotto-passi (service worker + versioni, Biblioteca SRD senza rete, prove su telefono e computer), nessuna regola Firestore, nessuna dipendenza nuova, costo 0 €. Da fare solo dopo F5 e con il tuo ok.

### 36. Scelte fatte di notte in F5.3–F5.7 (22/12/2026) — CONFERMATA dal proprietario (22/12/2026)
Scelte prese al posto tuo durante la "modalità notte", tutte facili da cambiare:
- **Ordine dei personaggi**: per nome (senza maiuscole e accenti). Alternativa: per data di creazione o ultimo usato.
- **Dopo "Crea"** si apre subito la scheda del personaggio nuovo. Alternativa: restare nella Taverna.
- **Forza** di partenza 10, taglia di partenza Media.
- **Personaggio salvato da una versione più nuova dell'app**: si vede ma non si modifica, per non rovinare campi che questa versione non conosce.
- **Avviso "Modifica non salvata"**: il pop-up compare da solo una volta per sessione dalla pagina in primo piano; poi resta la riga "N modifiche non salvate online: tocca per decidere" nella Taverna e nella scheda.
- **Avatar della Home** (anteprima del personaggio "in arrivo"): non toccato. Diventerà il "personaggio principale" quando decideremo come sceglierlo.
- **"Aggiungi all'inventario"**: propone l'ultimo personaggio aperto nella sessione (o il primo per nome); la quantità di partenza è una confezione del manuale (20 frecce); a fine aggiunta un messaggio con "Ho capito" (niente barre dal basso, come da regola dei pop-up).
- **Oggetto personale**: non può essere un contenitore e non ha usi (cariche, consumo, luce); si può mettere dentro un contenitore. Peso massimo di un pezzo 10.000 lb. Icona generica finché non c'è la tua (ICONE.md, sezione F).
- **Togliere un oggetto**: chiede conferma con Lucien serio (anche se è solo un oggetto, non un personaggio). Alternativa: senza conferma ma con "Annulla".

### 37. Usi degli oggetti (F5.6, 22/12/2026) — CONFERMATA dal proprietario (22/12/2026), tranne la formula della pozione (spostata nei dati)
- **Pozione di guarigione — CAMBIATA (22/12/2026, su richiesta del proprietario)**: la formula "2d4+2" ora sta nei dati della voce OBJ072 (`data.healing` in `tool/compendium/source/objects/obj072_pozione_di_guarigione/dati.json`), letta da `ItemStats.healingDice`. Il testo SRD non è cambiato e la voce resta approvata (confermato dal proprietario: cambia solo quel dato). Testo di prima, per memoria: la formula era scritta nel codice (`lib/features/characters/domain/item_effects.dart`), verificata sul testo SRD della voce OBJ072. Non l'ho messa nei dati del compendio perché cambiare la voce la farebbe tornare "da rivedere" nella Revisione (e sparirebbe dalla Biblioteca finché non la riapprovi). Proposta: spostarla nei dati (`data.healing`) alla prossima revisione degli oggetti. L'app mostra solo la formula: **non tira i dadi e non cambia i punti ferita** (non ci sono ancora).
- **Borsa del guaritore e altri oggetti con usi senza ricarica**: gli usi non tornano con i Riposi (il manuale non lo prevede). Per "ricomprarla" si toglie e si aggiunge di nuovo. Alternativa: un pulsante "Riempi" a mano.
- **Torce in pila** (es. 3 torce in una riga): una sola torcia accesa per riga, con un solo tempo; quando si spegne, "Butta via quella consumata" toglie un pezzo e spegne la riga.
- **"Annulla"** c'è dopo una carica, un consumo e un Riposo, in un pop-up (niente barre dal basso). Accendere, spegnere e far passare il tempo della luce non hanno "Annulla": si correggono con gli stessi pulsanti.

### 38. Eliminazione dell'account interrotta (22/12/2026) — CONFERMATA dal proprietario (22/12/2026)
- **Come se ne accorge l'app**: prima di cancellare il profilo scrive sul dispositivo un segno con il codice dell'account (`lib/features/auth/data/deletion_marker.dart`); lo toglie appena l'account è cancellato. Il segno resta anche dopo "Esci" (è solo un codice tecnico). Niente cambi alle regole Firestore e niente funzioni sul server.
- **Cosa si vede al rientro**: al posto di "Crea username" il riquadro "Eliminazione da finire" con lo stesso "Elimina il mio account per sempre" delle Impostazioni (password o Google, conferma) e, sotto, "Tengo l'account: scelgo un nuovo username" (profilo e personaggi sono già cancellati: si riparte da capo). "Esci" resta.
- **Limite**: su un altro dispositivo il segno non c'è e l'app chiede di nuovo l'username (poi si può ripetere l'eliminazione dalle Impostazioni). Per coprire anche quel caso servirebbe un segno sul server (regole Firestore nuove): da decidere.

### 39. Biblioteca per gli ospiti (22/12/2026, branch `tappa-biblioteca-ospiti`) — CONFERMATA dal proprietario (23/12/2026)
- **Ingresso**: un pulsante "Sfoglia la Biblioteca senza accesso" sotto il riquadro di accesso; apre `/compendium` (nuovo indirizzo della Biblioteca, vale anche per chi ha l'accesso). Alternativa: anche dalla pagina di registrazione.
- **Cornice**: al posto della barra di navigazione una barra in basso con "Sei ospite: vedi solo i contenuti SRD 5.2.1 (CC-BY-4.0)…", "Registrati" ed "Entra" (`lib/app/guest_shell.dart`). Con telefono stretto o testo grande resta solo "Entra o registrati", che apre il pop-up con le due scelte.
- **Fonte citata**: sotto ogni carta aperta dall'ospite "Fonte: System Reference Document 5.2.1 di Wizards of the Coast LLC, licenza CC-BY-4.0." (solo per l'ospite: per chi ha l'accesso la carta non cambia, la fonte resta nei Crediti).
- **Cosa chiede l'accesso** (pop-up "Serve l'accesso" con Entra / Registrati / Non ora): Preferito, "Aggiungi all'inventario", "Aggiungi al personaggio". Personaggi, dadi, impostazioni, Revisione: con un indirizzo diretto si va alla pagina di accesso.
- **Cosa NON si salva per l'ospite**: aperti di recente, voci già viste (niente NEW), traguardi. Preferiti e aperti di recente rimasti sul dispositivo (di un account uscito) non si mostrano.
- **Cosa resta permesso** (sono scelte di visualizzazione, come il tema): ordine, filtri, carte/elenco e "Usa" delle luci (non salva). Restano sul dispositivo. Alternativa: non salvarli per l'ospite.
- **Contenuti privati**: per l'ospite il pacchetto privato rimasto sul dispositivo si cancella e non si legge; le voci arrivano solo dai pacchetti SRD (anche i nomi in più del pacchetto privato restano fuori). Nessuna regola Firestore/Storage nuova: quelle già scritte chiedono accesso e lista del gruppo (prove S12–S17 sull'emulatore superate il 22/12/2026).

### 40. Biblioteca con testo al 200% su telefono stretto (trovato il 22/12/2026) — AUTORIZZATA dal proprietario (23/12/2026): correzione fatta, vedi sotto
- Provando la barra dell'ospite: la pagina della Biblioteca (modulo approvato Q11-3), con testo al 200% su un telefono largo 320 px, **esce dallo schermo** già da sola: l'intestazione (titolo + ricerca) è alta circa 750 px e i riquadri delle categorie escono di 72 px. Succede anche con l'accesso, non dipende da questa tappa.
- **Non l'ho toccata** (regola dei moduli approvati). Proposta: stessa soluzione di F5.7 (titolo e ricerca su più righe compatte, riquadri che crescono con il testo), in un sotto-passo di correzione con il tuo ok.
- **Correzione fatta (23/12/2026, v0.82.1)**: con spazio stretto (`AtlasLayout.isCramped`, la stessa soglia di F5.7: larghezza diviso testo sotto 300) titolo e ricerca scorrono insieme ai riquadri (`AtlasFixedHeaderPage.scrollsWithBody`, spento di default: le altre pagine non cambiano). I riquadri crescono e scendono a 2 o 1 colonna **solo** se nome e numero, misurati con il carattere vero, non ci stanno (`library_tile_layout.dart`). Con il testo normale (320, 360, 412 px e computer) l'aspetto è identico: lo controlla `test/compendium/library_large_text_test.dart` con i caratteri veri dell'app.

### 41. Sito senza connessione (23/12/2026, branch `tappa-sito-offline`) — CONFERMATA dal proprietario (23/12/2026)
- **Sempre prima la rete**: con la connessione ogni file arriva dal sito e la copia si aggiorna; la copia si usa solo senza rete (o se la pagina non risponde entro 6 secondi). Così nessuno resta su una versione vecchia, ma il sito non si apre più in fretta di oggi. Alternativa: prima la copia (più veloce), con il rischio di vedere la versione nuova solo alla seconda apertura.
- **Versione nuova**: l'app manda al service worker la sua build; se è cambiata la copia si rifà tutta e i file non più usati si tolgono. Una scheda rimasta aperta sulla versione vecchia riceve il solito avviso "Nuova versione disponibile".
- **Cosa si tiene pronto (circa 28,5 MB misurati in Chrome)**: codice e motore grafico usati da quel browser, Biblioteca SRD, icone (anche quelle del tema chiaro), Lucien, caratteri, immagini, Novità. **Non** i modelli dei dadi 3D (circa 11 MB, servono solo con l'accesso): si copiano se li usi con la rete. Il loro visore (circa 1 MB) invece sì (v0.83.1): senza, la schermata dei dadi restava in attesa per sempre; senza rete il dado 3D non compare ma il tiro dà il risultato.
- **Librerie di Firebase**: si copiano anche quelle (`www.gstatic.com/firebasejs/<versione>/`, codice pubblico di Google, senza dati): senza, l'app non parte senza rete. Nessun altro indirizzo esterno.
- **Privacy**: nella copia del sito vanno solo file pubblici da un elenco di percorsi permessi; mai dati di Firestore, accesso, Storage (pacchetto privato) o `/__/`. All'uscita la copia del sito non contiene niente dell'account; i dati dell'account (copia di Firestore e dati del dispositivo) si cancellano come prima (F5.2).
- **Spegnimento da remoto**: `ATLAS_OFFLINE_ENABLED = false` in `web/atlas_offline.js` e pubblicare: alla prima apertura con la rete la pagina toglie il service worker e la copia.
- **Quando si scarica (v0.83.1)**: il service worker parte solo dopo l'apertura del sito (3 secondi dopo la prima schermata) e scarica due file alla volta. Prima partiva subito e riscaricava i file principali mentre il sito si apriva: su una linea da 10 Mbit/s l'apertura passava da circa 24 a circa 30 secondi.
- **Service worker di Flutter**: non si registra più (è deprecato e si cancellava da solo): `web/flutter_bootstrap.js`.
- **Limiti**: su iPhone (Safari) il browser può cancellare la copia dopo qualche settimana senza visite; i personaggi senza rete per chi ha già fatto l'accesso **non li ho provati in Chrome** (servirebbe entrare con un account vero: non l'ho fatto per non toccare dati veri): da provare tu.

### 42. Strumenti, armi e armature (23/12/2026, branch `tappa-equipaggiamento`) — CONFERMATA dal proprietario (23/12/2026), tranne le righe sul 2014 (restano DA VERIFICARE)
- **Decisione del 23/12/2026**: testi SRD identici; nei calcoli Spinta "fino a 3 m", una munizione per attacco, Cerbottana 7,5 m; Fiaccare e Furtività come l'SRD; confermati Colpo di striscio senza danni con modificatore 0 o negativo, varianti come voci a sé, nessun colore della cornice. Le regole erano già così: nessuna correzione, aggiunto il test `test/compendium/equipment/weapons_test.dart` ("scelte confermate"). Le 119 voci (ARM, TLS, WPN, WPM, WPP, REG038–050) sono approvate.
Fonte: SRD 5.2.1 inglese pp. 89–94 e italiano pp. 101–107 (`risorse/database/*_SRD_CC_v5.2.1.pdf`). Tutte le 106 voci nuove sono **da approvare** (solo in Revisione, divise per tipo). Nel dubbio ho seguito l'SRD alla lettera.

**Differenze dal 2014.** Lato 2024: SRD 5.2.1, pagina indicata. Lato 2014: SRD 5.1. **Il PDF del 2014 non è in `risorse/database`**, quindi le righe sul 2014 sono DA VERIFICARE sul testo.
- **Padronanze delle armi** (p. 90): sono nuove. Ogni arma ne ha una e si usa solo con un privilegio (es. Padronanza d'armi). Nel 2014 non esistevano.
- **Pesante** (p. 89):
  - 2024: svantaggio con Forza (mischia) o Destrezza (distanza) sotto 13.
  - 2014: svantaggio per le creature Piccole.
- **Leggera** (p. 89):
  - 2024: l'attacco extra è un'azione bonus con un'altra arma leggera, ed è descritto nella proprietà.
  - 2014: era nel combattimento a due armi.
  - Graffio (padronanza) lo porta dentro l'azione di Attacco.
- **Armi cambiate nella tabella** (p. 91):
  - Tridente: 1d8, versatile 1d10. Nel 2014: 1d6 e 1d8.
  - Piccone da guerra: ora versatile 1d10.
  - Lancia da cavaliere: 1d10, pesante, portata, a due mani tranne in sella. Nel 2014: 1d12 con regola speciale.
  - Moschetto e Pistola: entrano nell'SRD. Nel 2014 non c'erano.
  - Rete: non è più nella tabella delle armi.
- **Scudo** (p. 92): si indossa e si toglie con l'azione di **Utilizzo**. Nel 2014 serviva "un'azione".
- **"Addestramento"** (p. 92): nel 2024 per le armature si dice addestramento, non competenza. Gli effetti senza addestramento sono gli stessi: svantaggio a Forza e Destrezza, niente incantesimi.
- **Strumenti** (pp. 93–94): ogni strumento ha caratteristica, usi con CD (Utilizzo), cosa si fabbrica e varianti. Novità del 2024: competenza nello strumento e nell'abilità insieme danno vantaggio. Nel SRD 2014 gli strumenti non avevano queste voci.
- **Munizioni** (p. 89): il recupero di metà dopo 1 minuto c'era anche nel 2014. Non è una differenza, ma ora la regola è nel motore (REG043, rimandata da F5).

**Testo italiano diverso dall'inglese.** Ho seguito l'inglese, che è l'originale. Il testo italiano dell'SRD resta com'è.
- **Spinta** (IT p. 103):
  - IT: "di almeno 3 metri".
  - EN p. 90: "up to 10 feet", cioè **fino a** 3 m.
  - Il motore usa "fino a 10 piedi" (REG045).
- **Munizioni** (IT p. 102):
  - IT: "ogni attacco consuma una certa quantità di munizioni".
  - EN p. 89: "one piece".
  - Il motore ne toglie **una** (REG043).
- **Cerbottana** (IT p. 104):
  - IT: gittata 7/30 m.
  - EN: 25/100 piedi, cioè 7,5/30 m.
  - L'app calcola i metri dai piedi e mostra **7,5 m**.
- La tabella italiana di p. 104 ripete le righe Stocco e Tridente: le ho contate una volta sola.
- La tabella italiana scrive "Colpo di Striscio", il testo "Colpo di striscio": uso la minuscola.

**Vecchio database diverso dall'SRD.** Ho seguito l'SRD.
- La padronanza Sap si chiama "**Fiaccare**" nell'SRD italiano. Il vecchio database scriveva "Prosciugamento" per 6 armi: Lancia, Mazza, Mazza chiodata, Mazzafrusto, Spada lunga, Piccone da guerra.
- Svantaggio a Furtività: il vecchio database lo dava all'Armatura di cuoio e non all'Armatura imbottita. L'SRD dice il contrario.

**Regole ambigue e scelte mie** (cambiano solo con il tuo ok):
1. **Gittata come proprietà**: la tabella la scrive dentro "Munizioni (gittata …)" e "Lancio (gittata …)". Io ho collegato la voce *Gittata* a ogni arma con munizioni o lancio.
2. **Colpo di striscio** con modificatore 0 o negativo: **nessun danno**. Il testo dice "pari al modificatore", e non esistono danni negativi.
3. **Arma accurata**: l'app consiglia la caratteristica più alta. Decide chi gioca: REG039 le restituisce entrambe.
4. **Varianti**:
   - Gioco e Strumento musicale non hanno una voce "madre": ogni variante è una voce a sé, con il suo prezzo e il suo peso.
   - I nomi sono nello stile dei focus: "Gioco, dadi" e "Strumento musicale, liuto", con il nome breve come alias.
5. **Gioco**: l'SRD non indica il peso ("—"), quindi vale 0. Anche Fionda e Randello hanno peso "—" in tabella. Sono a 0 come nell'SRD.
6. **"Cosa si fabbrica"** collega tutte le voci di un gruppo:
   - "Focus arcano" → i 5 focus arcani;
   - "Simbolo sacro" → 3 voci;
   - "Focus druidico" → 3 voci;
   - "Pergamena magica" → trucchetto e 1° livello;
   - "Arma da mischia (eccetto …)" → le armi calcolate dai dati.
7. **Senza armatura**: CA 10 + Destrezza (SRD pp. 22 e 177), dentro REG046.
8. **Scudo senza addestramento**: solo niente bonus alla CA, come dice l'SRD. Nessun altro svantaggio.
9. **Cornice colorata**: strumenti, armi e armature restano **senza colore di cornice**. I colori degli oggetti hanno già 6 categorie con contrasto controllato. Se li vuoi, va aggiunta una riga alla tabella di coerenza.
10. **Proprietà e padronanze** stanno nella categoria **Regole** della Biblioteca, accanto ai tipi di danno. Armi, armature e strumenti stanno in **Oggetti**, con un filtro per categoria.
11. **Scheda del personaggio**: non è cambiata (solo nome, Forza e taglia). Le regole REG038–REG050 sono pronte e provate, ma non sono collegate alla scheda.

### 43. Dotazioni e lingue (24/12/2026, branch `tappa-dotazioni-lingue`) — CONFERMATA dal proprietario (23/12/2026), tranne le righe sul 2014 (restano DA VERIFICARE)
**Decisioni del 23/12/2026.** Le 26 voci sono approvate. Pesi inglesi convertiti, acciarino incluso, testo italiano identico, niente origine delle lingue, d12 dell'SRD: confermati. Dubbio 1: scelta la **proposta B** (fatta nella v0.87.0, vedi sotto "Zaino: come funziona ora"). Icona: una sola per tutte le lingue (LNG000).

**Zaino: come funziona ora (v0.87.0).** Quando si aggiunge una dotazione, il contenitore non supera la sua capacità: se il contenuto è troppo, la riga più pesante va addosso al personaggio, e si ripete finché il resto ci sta. Il peso totale non cambia, gli inventari già salvati non cambiano e il messaggio finale dice cosa è rimasto addosso. Risultato con i dati SRD:
- avventuriero ed esploratore: 10 razioni addosso (nello zaino 30 lb);
- intrattenitore: 9 razioni e 3 costumi addosso (nello zaino 23,5 lb);
- scassinatore: 5 razioni addosso (nello zaino 27 lb);
- sacerdote e studioso: tutto nello zaino;
- diplomatico: tutto nel forziere. Per l'SRD il forziere porta "12 piedi cubi", senza un limite in libbre, quindi non c'è un peso da superare.

**Scelte fatte di notte (23/12/2026), facili da cambiare** (`lib/features/characters/domain/pack_actions.dart`).
- A pari peso esce la prima riga nell'ordine dell'SRD.
- "Addosso" vuol dire proprio addosso al personaggio, anche se lo zaino è stato messo dentro un altro contenitore (es. un barile). L'alternativa è lasciare il resto accanto allo zaino, nello stesso contenitore.
- Le righe che vanno addosso si sommano a righe uguali già addosso (es. altre razioni), come ogni oggetto aggiunto dalla Biblioteca.

Fonte: SRD 5.2.1 inglese pp. 20, 95–97 e italiano pp. 22–23, 108–110 (`risorse/database/*_SRD_CC_v5.2.1.pdf`). Le 26 voci nuove sono **da approvare**: si vedono solo in Revisione, mai agli ospiti. Nel dubbio ho seguito l'SRD alla lettera.

**Conteggi con le tabelle SRD.**
- Dotazioni: **7** (tabella "Equipaggiamento d'avventura"). Avevano già i codici OBJ029–035 nel vecchio elenco e le icone, quindi le ho messe tra gli Oggetti con la categoria nuova **Dotazione**. Nessun doppione: nessuna dotazione c'era già.
- Lingue: **10 standard + 9 rare = 19** (tabelle "Lingue standard" e "Lingue rare"). Codici LNG001–019 del vecchio database, nella categoria **Regole** come proprietà e padronanze. Non sono collegate al personaggio.
- Testi italiani: presenti per tutte le 26 voci. Nessuno è tradotto da me.

**Dati usati.**
- Dotazione: prezzo e peso della tabella, più il **contenuto** collegato agli oggetti già approvati (`data.contents`, con le quantità). Per tutte e 7 il peso della tabella inglese è **esattamente la somma** del contenuto: il controllo è nel generatore e nel test.
- Lingua: standard o rara; per le standard il risultato del **d12** della tabella (il Comune ha "—"). Testo della carta: il paragrafo dell'SRD sopra la tabella (l'SRD non descrive le singole lingue). Il Primordiale ha anche la nota sui dialetti.
- **Non presi dal vecchio database**: l'"origine" delle lingue (es. "Nani") e l'ordine del d12. L'origine non è nell'SRD 5.2.1. Il d12 del vecchio file era in ordine alfabetico ed era diverso dall'SRD (es. Nanico 10–11 invece di 3–4).

**Testo italiano diverso dall'inglese.** Ho seguito l'inglese e ho lasciato il testo italiano com'è.
1. **Pesi della tabella italiana** (IT p. 108):
   - scassinatore: IT 19 kg, EN 42 lb (= 21 kg);
   - sacerdote: IT 14 kg, EN 29 lb (= 14,5 kg);
   - intrattenitore: IT 29 kg, EN 58,5 lb (= 29,25 kg).
   Uso l'inglese convertito (1 lb = 0,5 kg), come già deciso al punto 28 C. La somma degli oggetti dà l'inglese.
2. **Intrattenitore senza acciarino** (IT p. 109): l'elenco italiano non ha "acciarino con pietra focaia", quello inglese (p. 96) sì ("Tinderbox"). Il contenuto segue l'inglese, così il peso torna a 58,5 lb. Nel testo italiano c'è anche un refuso dell'SRD ("i seguenti i oggetti"), lasciato com'è.
3. **Nome**: "Dungeoneer's Pack" in italiano è "Dotazione da avventuriero" (già notato al punto 28 C).

**Dubbi (decidi tu).**
1. **Zaino troppo pieno.** Per l'SRD lo zaino porta 30 lb. In 4 dotazioni il contenuto pesa di più: avventuriero 50 lb, esploratore 50, intrattenitore 53,5, scassinatore 37. Così com'è, dopo "Aggiungi all'inventario" la scheda mostra l'avviso "contenitore troppo pieno" (solo un avviso, mai un blocco).
   - Proposta A (fatta ora): tutto nello zaino, avviso visibile, il DM decide.
   - Proposta B: nello zaino fino a 30 lb, il resto **addosso** (es. giaciglio e corda).
2. **"Aggiungi all'inventario" su una dotazione.** Prima non c'era nessuna dotazione, quindi non funzionava in nessun altro modo. Ora arriva il contenitore (zaino, o il forziere per il diplomatico) come riga nuova con dentro i singoli oggetti. La dotazione non diventa una riga, così il peso si conta una volta sola. Con 2 dotazioni arrivano 2 zaini.
3. **Sfere metalliche e candele.** Ho usato gli oggetti già approvati così come sono: 1 sacchetto di sfere metalliche, 10 candele.
4. **Cornice**: le dotazioni restano senza colore di cornice, come strumenti, armi e armature (punto 42).

**Differenze dal 2014.** Lato 2024: SRD 5.2.1, pagina indicata. Lato 2014: SRD 5.1. **Il PDF del 2014 non è in `risorse/database`**, quindi le righe sul 2014 sono DA VERIFICARE sul testo.
- **Lingue** (p. 20):
  - 2024: il Draconico è standard; c'è la Lingua dei segni comune; Druidico e Gergo ladresco sono lingue rare; c'è il tiro sul d12.
  - 2014: il Draconico era "esotico"; non c'era la lingua dei segni; Druidico e Gergo ladresco erano solo privilegi di classe; le tabelle avevano "parlanti tipici" e "alfabeto" e non c'era il d12.
- **Dotazioni** (p. 96):
  - 2024: il contenuto cambia (es. avventuriero con triboli, piede di porco e olio; scassinatore con zaino, sfere metalliche e lanterna schermabile).
  - 2014: c'erano chiodi da rocciatore e martello, che nell'SRD 5.2.1 non esistono più come oggetti.
  - Prezzo del sacerdote: 2024 33 mo; 2014 19 mo.

### 44. Talenti e background (24/12/2026, branch `tappa-talenti-background`) — CONFERMATA dal proprietario (24/12/2026), tranne le righe sul 2014 (restano DA VERIFICARE). Voci approvate nella v0.89.0. Da fare quando si collega la scheda: prima di un aumento che fa perdere un punto (dubbio 1), l'app avvisa e chiede conferma.
Fonte: SRD 5.2.1 inglese pp. 83, 87–88 e italiano pp. 93, 98–100 (`risorse/database/*_SRD_CC_v5.2.1.pdf`). Le voci nuove sono **da approvare**: si vedono solo in Revisione, mai agli ospiti. Nel dubbio ho seguito l'SRD alla lettera. Non sono collegate alla scheda del personaggio: per ora ci sono solo le regole di calcolo, con i loro test.

**Talenti: conteggi con l'SRD.** 17 talenti: 4 Origini (Abile, Aggressore selvaggio, Allerta, Iniziato alla magia), 2 Generali (Aumento dei punteggi di caratteristica, Lottatore), 4 Stile di combattimento (Combattere con armi possenti, Combattere con due armi, Difesa, Tiro), 7 Doni epici.
- Codici TLN del vecchio database, che ha 75 talenti: gli altri 58 non sono nell'SRD e non ci sono.
- Testi italiani presenti per tutti e 17, nessuno tradotto da me. Uno script ha controllato che ogni frase, IT ed EN, sia nell'SRD parola per parola. Ho aggiunto solo il grassetto sui nomi dei benefici ("**Competenza in iniziativa.**"), come negli altri testi.

**Dati dei talenti.** Categoria, prerequisito (livello, caratteristica minima, privilegio), ripetibile, aumento di caratteristica (quali, in che modo, fino a quanto), effetti. Gli effetti sono solo codici (es. `truesight` con 60 piedi), senza parole: le parole stanno nel testo.

**Regole di calcolo nuove (da approvare, voci REG in Biblioteca > Regole).**
- REG051 prerequisiti di un talento: l'app dice cosa manca, il DM decide.
- REG052 talenti ripetibili, con Iniziato alla magia ripetibile solo con un'altra lista di incantesimi.
- REG053 aumento di caratteristica, usato anche dai background: un punteggio non supera il massimo (20, o 30 per i doni epici).

**Dubbi sui talenti (decidi tu).**
1. **Punto perso al massimo.** Con l'Aumento dei punteggi, Forza 19 e +2 a Forza dà 20: un punto si perde. È l'SRD alla lettera ("non può incrementare un punteggio oltre il 20"). L'app lo segnala (`capped`), senza spostare il punto altrove.
2. **Prerequisiti "salvo privilegio".** L'SRD permette a un privilegio di saltare i prerequisiti. L'app quindi avvisa e non blocca mai.
3. **Categoria nelle carte.** Al posto del livello le carte mostrano la categoria ("Talento Origini"), con il nome dell'SRD italiano. C'è anche il filtro Categoria, lo stesso degli oggetti.

**Background: conteggi con l'SRD.** 4 background: Accolito, Criminale, Sapiente, Soldato. Codici BCK del vecchio database, che ne ha 16: gli altri 12 non sono nell'SRD e non ci sono. I testi italiani ci sono per tutti e 4, e uno script li ha controllati parola per parola, IT ed EN.

**Dati dei background, collegati alle voci esistenti.**
- Le tre caratteristiche e il talento: Iniziato alla magia con la lista del chierico o del mago.
- Le due abilità e lo strumento: per il Soldato, uno dei 4 giochi a scelta.
- L'equipaggiamento A (oggetti, armi e strumenti già approvati, con le quantità, più le monete) oppure B (50 mo).

**Regole di calcolo nuove (da approvare).**
- REG054 aumento del background: +2 e +1, oppure +1 a tutte e tre, mai oltre 20. Usa il calcolo di REG053.
- REG055 equipaggiamento A o B, con le scelte (simbolo sacro, gioco del Soldato). Dice solo cosa arriva: non tocca l'inventario finché il background non è collegato al personaggio.

**Dubbi sui background (decidi tu).**
1. **Simbolo sacro dell'Accolito.** L'SRD dice solo "simbolo sacro". Nel catalogo ce ne sono 3 (amuleto, emblema, reliquiario): è a scelta tra i 3.
2. **Libro (preghiere) e libro (storia).** Ho collegato il Libro normale: l'argomento resta nel testo, non nei dati.
3. **Sapiente, testo italiano.** Manca una virgola dopo "libro (storia)". L'ho lasciato com'è, perché il testo dell'SRD non si cambia.
4. **Valore del pacchetto A.** Non sempre fa 50 mo: Accolito e Criminale arrivano a 50, il Sapiente a 45, il Soldato a 49 più il gioco scelto. È l'SRD così com'è: nessun controllo né correzione.
5. **Strumenti nel testo introduttivo.** L'italiano dice "descritti nel capitolo Strumenti", l'inglese "Equipment". Solo nel testo generale dei background, che non è nelle voci.

**Differenze dal 2014.** Lato 2024: SRD 5.2.1, pagina indicata. Lato 2014: SRD 5.1. **Il PDF del 2014 non è in `risorse/database`**, quindi le righe sul 2014 sono DA VERIFICARE sul testo.
- **Talenti** (pp. 87–88):
  - 2024: 17 talenti divisi in 4 categorie con prerequisiti di livello; l'Aumento dei punteggi è un talento; gli stili di combattimento sono talenti; i doni epici arrivano al 19º livello.
  - 2014: l'SRD aveva un solo talento (Lottatore, prerequisito Forza 13, senza livello); l'aumento dei punteggi era un privilegio di classe; gli stili di combattimento erano privilegi di classe; niente categorie, niente talenti delle origini, niente doni epici nell'SRD.
- **Background** (p. 83):
  - 2024: tre caratteristiche da aumentare (+2/+1 o +1/+1/+1), un talento Origini, due abilità, uno strumento, equipaggiamento A o 50 mo.
  - 2014: l'SRD aveva solo l'Accolito; gli aumenti di caratteristica venivano dalla razza, non c'era il talento; il background dava abilità, lingue o strumenti, equipaggiamento fisso, un privilegio (es. "Rifugio dei fedeli") e i tratti di personalità.

### 45. Incantesimi: regole REG056–059 e dati di tiro (24/12/2026, branch `tappa-incantesimi-motore`) — CONFERMATA dal proprietario (24/12/2026), tranne le righe sul 2014 (restano DA VERIFICARE). I dubbi 3, 4 e 6 sono stati corretti nella v0.91.1 (vedi 46); i 23 incantesimi restano solo testo.
Scelte confermate dal proprietario: 1A, 2B, 3A, 4A, 5A. Nel dubbio ho seguito l'SRD 5.2.1 alla lettera e ho scelto la strada più semplice da annullare.

**Approvazioni separate.** I dati di tiro stanno in un pacchetto a parte, `spell_actions`, con una voce SAZ### per incantesimo.
- I 339 incantesimi non cambiano: lo script del compendio dà "0 cambiate".
- Per annullare tutto basta togliere il pacchetto.
- Le voci SAZ non compaiono in Biblioteca né nella ricerca: solo in Revisione, con il tipo "Dati di tiro" e il filtro Lotto.

**Regole (da approvare).** I quattro calcoli già scritti diventano REG056–059, con gli stessi nomi di funzione: la prova Lucien non cambia.
- REG056 attacco con incantesimo e REG057 CD: p. 106. Nei file vecchi c'era "p. 104": corretto.
- REG058 concentrazione: p. 179, CD 10 o metà dei danni, **massimo 30** (controllato con 60, 61 e 100 danni). Nei file vecchi c'era "p. 180": corretto.
- REG059 trucchetti: livelli 5, 11 e 17 del personaggio (p. 25 e "Cantrip Upgrade" di ogni trucchetto).

**Differenze dal 2014.** Il PDF del 2014 non è in `risorse/database`: tutte queste righe sono **DA VERIFICARE** sul testo.
- CD e attacco: stessa formula (8 + modificatore + competenza; modificatore + competenza).
- Concentrazione: nel 2014 la CD era 10 o metà dei danni, **senza il massimo di 30**.
- Trucchetti: anche nel 2014 crescevano ai livelli 5, 11 e 17 del personaggio. Nel 2024 la crescita è scritta in ogni incantesimo ("Cantrip Upgrade").

**Quanti incantesimi.**
- Nella proposta avevo stimato "circa 200 con numeri": era troppo. Con dadi di danno, cura o PF temporanei sono **103**.
- **80 rientrano nello schema**: campione 10, lotto 2 35, lotto 3 35.
- Gli altri restano solo testo. Hanno dadi, ma non sono danni o cure da tirare: per esempio Benedizione (+1d4) e Intermittenza (1d6 per sparire).

**Rimasti solo testo (23, con numeri ma fuori schema).** Per ognuno il motivo è in `PROGRESS.md`.
- Coltello di ghiaccio, Punizione divina, Freccia acida, Evoca animali, Guardiani spirituali, Invocare il fulmine.
- Controllare acqua, Scudo di fuoco, Sfera al vetriolo, Contattare altri piani, Ferire, Muro di ghiaccio.
- Muro di spine, Simbolo, Spruzzo prismatico, Teletrasporto, Terremoto, Tsunami.
- Desiderio, Fatale, Muro prismatico, Tempesta di vendetta, Mano arcana.
- Anche gli incantesimi con tipo di danno a scelta restano solo testo, perché lo schema vuole un tipo fisso: Stregoneria esplosiva, Globo cromatico, Soffio del drago, Glifo di interdizione, Proibizione, Evoca elementale.

**Dubbi (decidi tu).**
1. **Nube mortale (Cloudkill)**: l'SRD inglese dice "above 5", quello italiano "superiore al 4º". L'incantesimo è di 5º livello: ho seguito l'inglese, cioè i dadi crescono dal 6º.
2. **"onSave: none"** vuol dire "il tiro salvezza c'è, cosa succede lo dice il testo" (es. Riscaldare il metallo: il tiro salvezza serve a non lasciar cadere l'oggetto). L'app non scrive mai "nessun danno se riesce": dice solo "metà" quando il testo lo dice.
3. **"Si ripete nei turni"** è riconosciuto dal testo ("all'inizio di ogni suo turno", "entra nell'area"…). È un promemoria, non un conto: il tiro è sempre uno.
4. **Critico con più raggi** (Raggio rovente, Deflagrazione occulta): un solo interruttore vale per tutti i raggi tirati insieme.
5. **Tocco del vampiro** e **Evoca celestiale**: la cura (metà dei danni, oppure 4d12 + mod.) ha un pulsante solo dove il testo la dà come tiro a sé (Evoca celestiale). Per il Tocco del vampiro la cura resta nel testo.
6. **Tocco gelido, testo italiano approvato**: contiene per errore le righe "Tempo di lancio / Gittata / Componenti / Durata". Non l'ho toccato (testo approvato): se vuoi lo correggo in una tappa a parte.

### 46. Correzioni ai dati di tiro e ai testi (24/12/2026, branch `tappa-incantesimi-motore`, v0.91.1) — CONFERMATA il 24/12/2026
**Esito (24/12/2026, v0.92.1)**: confermate tutte le scelte qui sotto. Aggiunta, come chiesto, la frase "quando si tira" (`trigger`) a Costrizione (`against_command`: se agisce contro il comando, al massimo una volta al giorno) e a Sogno (`wakes_after_failed_save`: al risveglio, se ha fallito il tiro salvezza). Le due voci restano approvate.

Fatte come chiesto. Dove il testo lasciava un dubbio ho seguito l'SRD 5.2.1 alla lettera e ho scelto la strada più semplice da annullare: basta cambiare un campo nel file `dati.json` della voce.

**"Si ripete nei turni"** vuol dire che lo stesso tiro di danni (o di cura) si rifà nei turni dopo, non solo il tiro salvezza. Ho riletto le 80 voci una per una sul testo inglese.
- Tolto, come chiesto: Contagio, Esplosione solare, Scagliare maledizione.
- Aggiunto, come chiesto (il testo lo conferma): Bagliore solare ("una nuova Linea" con un'azione Magia), Barriera di lame (chi entra o finisce il turno nel muro), Riscaldare il metallo (Azione bonus nei turni dopo), Evoca folletto (Azione bonus nei turni dopo).
- **Aggiunto anche, trovato rileggendo** (decidi tu):
  1. Produrre fiamma: con un'azione Magia si scaglia di nuovo la fiamma finché dura.
  2. Lama infuocata: con un'azione Magia si attacca di nuovo con la lama.
  3. Crescita di spine: i danni arrivano ogni volta che la creatura si muove nell'area.
  4. Evoca celestiale: anche la **cura** si rifà nei turni dopo, non solo i danni.
- **Tolto anche**: Ragnatela. Il fuoco brucia la ragnatela in 1 round, quindi i danni arrivano una volta sola.
- Lasciati senza: Sortilegio, Marchio del cacciatore, Favore divino. Il danno si aggiunge a ogni colpo, come per Scagliare maledizione, per cui l'hai fatto togliere.

**Critico sui danni aggiunti a un colpo.** C'è un dato nuovo nello schema, `onHit: true` su un tiro di danni: con un critico i dadi si tirano due volte. Nel codice non c'è nessun elenco di nomi.
- Messo su Sortilegio, Marchio del cacciatore, Favore divino, Punizione incandescente e Punizione splendente.
- **Trovato anche**: Scagliare maledizione. Il danno in più vale "con un tiro per colpire o un incantesimo": il critico lo scegli tu solo se è un tiro per colpire.
- **Punizione incandescente**: il critico vale solo per i danni del colpo. Il risultato lo ricorda: "non quelli dei turni successivi".
- Aggiungono danni a un colpo anche Punizione divina, Ingrandire/Ridurre ed Evoca elementali minori. Restano solo testo: la prima per la decisione di oggi, le altre due perché il tipo di danno cambia.

**Più raggi.** C'è un critico per ogni raggio: Raggio rovente, e Deflagrazione occulta dal 5º livello. Si toccano i raggi che hanno fatto critico. Il Dardo incantato resta senza critico.

**Danni a una condizione.** C'è un dato nuovo, `trigger`, con una frase breve accanto al pulsante:
- Parola del potere uccidere: "più di 100 punti ferita";
- Porta dimensionale: "spazio d'arrivo occupato";
- Fondersi nella pietra: "pietra distrutta in parte o che cambia forma; distrutta del tutto: 50 danni, senza tiro".
- Una frase simile servirebbe anche a Costrizione (agire contro il comando) e Sogno (al risveglio): non l'ho aggiunta perché non era chiesta. Dimmi se la vuoi.

**Testi.** Ho tolto solo le righe finite per errore, in italiano e in inglese. Nessun'altra parola è cambiata e le voci restano approvate:
- Tocco gelido: le righe "Tempo di lancio / Gittata / Componenti / Durata";
- la tabellina "Componente" in CAN011, CAN024, CAN031, SPL044, SPL045, SPL052, SPL100, SPL105, SPL122, SPL230, SPL349 e SPL350.

I dati stanno già nei campi giusti (componenti, materiale, tempo di lancio, gittata, durata). Il controllo dei pacchetti ora segnala queste righe se tornano (`strayHeaders` in `pack_validator.dart`); le tabelle vere degli incantesimi, come quella di Presagio, restano.

### 47. Specie (24/12/2026, branch `tappa-specie`, v0.92.0) — CONFERMATA il 24/12/2026
**Esito (24/12/2026, v0.92.1)**: confermate. I refusi del testo italiano ufficiale restano come sono. Le tabelle: sostituito dall'aggiunta del 24/12/2026, tabelle vere in tutta l'app (v0.93.0, voce 48). Le righe sul 2014 restano DA VERIFICARE. Specie SPC002–010 e regole REG056–064 approvate dal proprietario.

Nel dubbio ho seguito l'SRD 5.2.1 alla lettera e scelto la strada più semplice da annullare.

**Quante sono.** L'SRD 5.2.1 ha **9 specie** (EN pp. 84-86, IT pp. 94-97): Dragonide, Elfo, Gnomo, Goliath, Halfling, Nano, Orco, Tiefling, Umano. Sono tutte nel pacchetto `species`, con il testo italiano ufficiale e quello inglese: non manca nessun testo italiano.
- Gli ID seguono le icone già disegnate (ordine alfabetico italiano), da SPC002 a SPC010. SPC001 è l'Aasimar, che non è nell'SRD.
- Stessa struttura di talenti e background: una cartella per specie con `dati.json` e `testi.json`.
- Sono tutte "da approvare": utenti e ospiti vedono "Specie: In arrivo". Non sono collegate ai personaggi.

**Dati e regole.**
- I dati di ogni specie (tipo di creatura, taglia anche a scelta, velocità, tratti con il livello, usi e recupero, scelte interne) stanno nel JSON. Lo schema è in `lib/rules/specie/species_data.dart`.
- Il comportamento è nelle regole da approvare: REG060 taglia, velocità e scurovisione; REG061 tratti e incantesimi per livello; REG062 usi e recupero; REG063 Soffio; REG064 Robustezza nanica.
- Le regole riusano quelle che ci sono già: competenza (REG003), CD (REG057), crescita ai livelli 5/11/17 (REG059), usi e ricarica (REG033), taglie (REG031).
- Collegamenti senza copie: ogni codice citato (21 incantesimi, condizioni, danni, abilità, caratteristiche, talento Abile, regola Ispirazione eroica REG006) sta anche in `links`, e il controllo dei pacchetti lo verifica.

**Dubbi (decidi tu).**
1. **Testo italiano dell'Orco**: nel PDF la frase "Il personaggio può usare questo tratto un numero di volte pari…" viene prima di Resistenza implacabile. Dal senso, e dall'inglese, appartiene a Scarica di adrenalina: l'ho messa dopo quel tratto. Nessuna parola cambiata.
2. **Refusi del testo italiano ufficiale lasciati com'erano**: "vantaggio a i tiri salvezza" (Gnomo), "120-150centimetri" (Nano), "il tipo soffio" (Dragonide). Dimmi se vuoi correggerli.
3. **Tabelle** (Antenati draconici, Lignaggi elfici, Retaggi immondi): sono scritte a righe con "|", come le tabelle degli incantesimi, e oggi si vedono così, come testo. Un vero disegno di tabella servirebbe a tutto il compendio: lo propongo come passo a parte.
4. **Usi del lignaggio**: "1 uso, riposo lungo" vale per ciascun incantesimo dal 3º livello. I trucchetti si lanciano senza limite (REG062).
5. **Forma Grande**: la regola dà solo taglia Grande e Velocità +10 piedi. Il vantaggio alle prove di Forza resta nel testo.

**Differenze dal 2014.** Il PDF del 2014 non è in `risorse/database`: tutte queste righe sono **DA VERIFICARE** sul testo.
- Il nome passa da "razza" a "specie".
- **Gli aumenti di caratteristica** venivano dalla razza (es. Nano +2 Costituzione); nel 2024 stanno nel **background** (REG054).
- **Le lingue** venivano dalla razza (es. Nanico); nel 2024 si scelgono quando si crea il personaggio, non dalla specie.
- Le **competenze in armi, armature e strumenti** date dalla razza (es. addestramento nanico, armi elfiche) non ci sono più.
- Le **sottorazze** (es. Nano delle colline, Elfo alto) diventano **lignaggi e retaggi**, con incantesimi al 3º e 5º livello.
- Nel 2014 l'SRD aveva anche **Mezzelfo e Mezzorco**; nel 2024 ci sono **Goliath e Orco** e non ci sono più i "mezzi".
- Soffio e Robustezza nanica cambiano. Il Soffio ora sostituisce un attacco, si usa un numero di volte pari al bonus di competenza, e dà il volo al 5º livello. La Robustezza nanica ora vale per ogni Nano, non solo per quello delle colline.
- L'Umano nel 2014 aveva +1 a tutte le caratteristiche; nel 2024 ha Ispirazione eroica, un'abilità e un talento Origini.

### 48. Tabelle vere (24/12/2026, branch `tappa-specie`, v0.93.0) — CONFERMATA dal proprietario (26/12/2026)
Fatte come chiesto. Nel dubbio ho seguito l'SRD 5.2.1 alla lettera e scelto la strada più semplice da annullare.
1. **Ordine**: ho prima chiuso il passo in corso (v0.92.1) e fatto l'unione in main che avevi autorizzato; poi le tabelle, su `tappa-specie`, **non** unite in main. Il branch `tappa-classi` parte da `tappa-specie`, perché le classi devono usare lo stesso componente.
2. **Intestazioni ripetute** dal cambio pagina (Spruzzo prismatico EN, Muro prismatico IT: una seconda riga "1d8 | Ray" e "Ordine | Effetti" in mezzo alla tabella): tolte, perché in una tabella unica sono la stessa intestazione. Nessuna altra parola cambiata.
3. **Scrutare**: le due tabelle non hanno un titolo nell'SRD: restano senza, con le loro intestazioni.
4. **Scelta della vista**: scorrimento laterale solo con almeno 3 colonne e se la prima colonna occupa al massimo il 45% dello spazio; colonne che scorrono larghe al massimo 220 px (×grandezza del testo). Se vuoi altre soglie: `lib/core/widgets/tables/atlas_table_layout.dart`.
5. **Spazi prima della punteggiatura** nei testi dell'SRD (es. "ristorare superiore ." e "Additional Effects :"): lasciati come sono, perché non sono struttura della tabella.

### 49. Classi (24/12/2026, branch `tappa-classi`, dalla v0.94.0) — CONFERMATA dal proprietario (26/12/2026), tranne le righe sul 2014 (restano DA VERIFICARE). Il punto 17 è superato dalla 50 (v0.98.0).
Nel dubbio ho seguito l'SRD 5.2.1 alla lettera e scelto la strada più semplice da annullare.
1. **Codici**: CLS001–012 in ordine alfabetico italiano (come le icone che esistono già); sottoclassi con il prefisso **SCL**.
2. **Nomi di privilegi, colonne e opzioni** stanno nei dati della voce (testo delle tabelle SRD IT/EN), non nei file di traduzione: sono testo SRD come i nomi delle voci. Le etichette della scheda (Dado Vita, Competenza nelle armi…) sono nei file di traduzione, con le parole dell'SRD italiano.
3. **Due celle della tabella italiana diverse dal titolo del privilegio**: Chierico 20° "Intervento divino" (titolo: "Intervento divino superiore"), Ladro 20° "Pietra della buona fortuna" (titolo: "Colpo di fortuna"). Nella tabella avevo lasciato la cella com'è; **dalla v0.130.0 la tabella usa il nome del titolo per tutti e due** (ok di Yato alle correzioni, 30/12/2026).
4. **Libro degli incantesimi** (equipaggiamento del Mago) non è una voce del compendio: è scritto per nome IT/EN nei dati, senza codice.
5. **Bastone ferrato come focus** (Druido, Mago): è l'arma WPN002 con l'indicazione "focus druidico/arcano", nessuna voce nuova.
6. **Lista degli incantesimi della classe**: non copiata; viene dai dati degli incantesimi (classi di ogni incantesimo).
7. **Grassetti del testo italiano**: dove il PDF italiano non mette il titoletto in grassetto (es. "Niente incantesimi" e "Oggetti" nella Forma selvatica) l'ho lasciato normale.
8. **Numeri nelle scelte**: la scheda scrive "2 a scelta tra: …" con la cifra; il PDF scrive "Due a scelta tra: …". Il testo della voce resta quello del PDF.
9. **Gruppo 2, testi**: il riquadro del Mago "Ampliare e sostituire un libro degli incantesimi" sta dopo il 5° livello (Memorizzare incantesimi), dove lo mette il PDF italiano; in inglese l'ho spostato nello stesso punto perché spezzava a metà il testo del 3° livello. "Copiare un incantesimo nel libro." in grassetto anche in italiano, come in inglese.
10. **Costo dei Colpi astuti e subdoli** (1d6, 2d6…): resta nel testo, non nei dati.
11. **Movimento senza armatura**: nella tabella si legge "+3 m" / "+10 ft", come nell'SRD, con le unità scelte nelle impostazioni.
12. **Gruppo 3, testi**: "Breaking Your Oath" (EN) spostato dopo la Punizione del paladino come nel PDF italiano (in inglese spezzava Incanalare divinità). Prerequisiti delle suppliche in grassetto su una riga a parte anche dove il PDF li attacca al testo.
13. **Metamagia**: l'ordine delle opzioni nel testo è quello alfabetico di ogni lingua (diverso tra IT e EN, come nel PDF); nei dati sono abbinate per contenuto (es. Careful Spell = Incantesimo preciso, Seeking Spell = Incantesimo mirato, Subtle Spell = Incantesimo celato).
14. **Costi in punti stregoneria** e **"Ripetibile"**: il costo resta nel testo; "ripetibile" è anche nei dati delle suppliche.
15. **Sottoclassi nello stesso pacchetto delle classi** (cartelle `scl0xx_*`), non in un pacchetto a parte: è la strada più semplice; si può separare dopo senza cambiare gli ID.
16. **Tabelle degli incantesimi di sottoclasse**: celle copiate dal PDF di ogni lingua (in italiano l'ordine e le "e" sono quelli del PDF, es. "Aiuto, benedizione, cura ferite e ristorare inferiore"); i dati collegano gli incantesimi per ID.
17. **Tecnica della mano aperta** (Disorientamento, Spinta, Rovesciamento) e **Affinità elementale** (tipo di danno): restano testo, perché si scelgono a ogni uso e non una volta per tutte.

### 50. Scelte delle classi: quando si cambiano, effetti a ogni uso, icone (26/12/2026, branch `tappa-classi`, v0.98.0) — DA CONFERMARE
Fatte come chiesto; nel dubbio ho seguito l'SRD 5.2.1 alla lettera e scelto la strada più semplice da annullare. Le 27 voci approvate restano approvate (cambiano solo i dati, non i testi).
1. **Campo `change` su ogni scelta** (obbligatorio): `never` permanente, `levelUp` si cambia salendo di livello nella classe, `longRest` dopo un riposo lungo, `shortRest` dopo un riposo breve o lungo, `perUse` si sceglie a ogni uso (non si salva sul personaggio: la creazione guidata non la chiederà). Valori presi dal testo SRD di ogni privilegio.
2. **Effetti insieme** (a ogni uso): Colpo brutale 1, dal 17° 2 (Colpo brutale migliorato, "two different Brutal Strike effects"); Colpo astuto 1, dall'11° 2 (Colpo astuto migliorato). Colpo brutale migliorato (13°) e Colpi infidi (14°) aggiungono opzioni e **condividono** il limite (campo `pool`).
3. **Stile di combattimento**: Guerriero `levelUp` (l'SRD lo dice); Paladino e Ranger `never` (il loro testo non lo dice). **Campione 7°** (Stile aggiuntivo): `never`, perché la regola del Guerriero parla di "the feat you chose" con il privilegio del 1° livello. Se al tavolo lo cambiate anche voi salendo di livello, basta cambiare `never` in `levelUp`.
4. **Circolo della Terra**: il tipo di terra è ora una scelta (`longRest`) con le 4 terre; le liste di incantesimi restano dove erano.
5. **Affinità elementale** (Stregone draconico, 6°) è **permanente** ("Choose one of those types"): il punto 17 della 49 diceva "a ogni uso", era sbagliato. **Resilienza immonda** (Warlock immondo, 10°): `shortRest`. **Tecnica della mano aperta** e **Signore delle tattiche**: a ogni uso, 1 effetto.
6. **Scelte che erano solo testo, ora dati** (campo `pick`): Maestria (Bardo 2°/9°, Ladro 1°/6°, Ranger 2° e 9°, Studioso del Mago tra 6 abilità), Padronanza d'armi (Barbaro e Guerriero dalla colonna, Ladro/Paladino/Ranger 2; `longRest`), Conoscenza primordiale (1 abilità della lista del Barbaro), Gergo ladresco (1 lingua), Esploratore esperto (1 Maestria + 2 lingue), Competenze bonus del Collegio della Sapienza (3 abilità), Scoperte magiche (2 incantesimi da Chierico/Druido/Mago, `levelUp`), forme bestiali conosciute del Druido (4/6/8, `longRest`), Arcanum mistico (una scelta per 11°/13°/15°/17°, `levelUp`), Maestria negli incantesimi (`longRest`) e Incantesimi personali del Mago (`never`).
7. **Non messi come dati** (sono incantesimi del personaggio, arriveranno con la scheda): trucchetti e incantesimi preparati, libro degli incantesimi, Invocatore sapiente, Segreti magici del Bardo, trucchetti di Guerriero benedetto/druidico e Taumaturgo, Intervento divino (si sceglie l'incantesimo al momento).
8. **Codice**: le scelte sono passate da `class_data.dart` a un file loro, `class_choice.dart` (class_data.dart avrebbe superato le 200 righe); nessuna funzione cambiata. In italiano "dall'8°" e "dall'11°" invece di "dal 8°/11°".
9. **FAQ 63** ("Perché le Classi sono In arrivo?") non era più vera: ora dice dove trovare classi e sottoclassi. FAQ 64 nuova sulle scelte.
10. **Icone**: ogni sottoclasse usa la sua icona SCL; icona di riserva in `ThemedPictureIcon` (chiara → scura → riserva). Oggi nessuna voce dei pacchetti pubblici la usa.

### 51. Personaggio schema 2 (26/12/2026, branch `tappa-personaggio`, v0.99.0, NON pubblicato) — DA CONFERMARE
Nel dubbio ho seguito l'SRD 5.2.1 alla lettera e scelto la strada più semplice da annullare. Schema: `docs/decisioni/SCHEMA-PERSONAGGIO-2.md`.
1. **Aumenti dei punteggi salendo di livello**: nel 2024 sono il talento "Aumento dei punteggi di caratteristica" (TLN009); si salvano come talento con le sue scelte (`{"abilities": ["AST006", "AST006"]}` = +2), non come campo a parte.
2. **Maestrie, padronanze delle armi, lingue delle classi**: stanno nelle scelte della classe (chiave privilegio_livello…), non in campi separati; le lingue delle origini in `languages`.
3. **Taglia**: resta in `base.size` (taglia effettiva, come oggi); la specie salva solo l'opzione scelta.
4. **Due dispositivi durante il passaggio**: se un dispositivo senza rete ha ancora il personaggio in schema 1 e lo modifica, al ritorno della rete riscrive tutto `base` (Forza + le altre a 10) e può annullare punteggi cambiati nel frattempo sull'altro dispositivo. Caso raro (oggi gli altri punteggi non si cambiano ancora dall'app); nessun dato dell'inventario si perde.
5. **Limite di Firestore (1000 espressioni per richiesta)**: per starci dentro, in una modifica le regole ricontrollano solo le parti cambiate; alla creazione controllano tutto. Il personaggio "al massimo di tutto" (20° livello, 30 talenti, 300 righe d'inventario) passa con un margine stimato di 100–300 espressioni. Ogni campo nuovo futuro va controllato allo stesso modo.
6. **Cosa le regole non controllano** (lo fa l'app prima di salvare): i codici dentro le liste (talenti, lingue, incantesimi…), un codice vuoto, una lista scritta come testo breve. Le regole controllano chiavi, tipi principali, lunghezze massime, punteggi 1–30, livello 1–20, aumenti +1/+2.
7. **Scheda**: le 6 caratteristiche sono i punteggi di partenza; i bonus di background e talenti si sommeranno quando arriva la creazione guidata. Dal pulsante "Modifica" si cambia ancora solo la Forza (modulo approvato, non toccato).
8. **Test vecchio aggiornato**: "le specie non sono collegate ai personaggi" ora dice "sono nel personaggio solo come dati"; tre test della scheda ora scorrono fino al carico e ai riposi, che stanno più in basso.
9. **FAQ 65** nuova (perché le altre caratteristiche sono 10).

### 52. Compendio al 100%, Parte 1: regole nuove REG071–REG140 (29/12/2026, branch `tappa-compendio-100`) — DA CONFERMARE
Testi scritti dall'SRD 5.2.1 (inglese) con l'italiano del glossario SRD; misure in metri in italiano, in piedi in inglese.
1. **Regole senza calcolo** (`calc: false` + motivo, niente file né test): 071, 073–075, 078–082, 084, 089, 102, 104, 109–112, 122, 124, 128, 129, 131–133, 135, 139. Il controllo del pacchetto chiede il motivo in IT ed EN.
2. **Trovate fuori dall'elenco, restano "da approvare"**: REG106 Velocità speciali (p. 188), REG124 Combinare gli effetti degli incantesimi (p. 106), REG137 Interagire con gli oggetti (p. 11), REG138 Attaccanti e bersagli non visti (p. 14), REG139 Al giorno (p. 186), REG140 Identificare un incantesimo in corso (p. 106).
3. **REG127 Multiclasse resta "da approvare"**: l'SRD 5.2.1 conta solo incantatori pieni (Bardo, Chierico, Druido, Mago, Stregone) e mezzi (Paladino, Ranger). Le sottoclassi a un terzo (private) non sono contate: serve una tua decisione.
4. **REG133 Interazioni sociali**: solo testo; il calcolo della prova resta nell'azione Influenza (REG077), per non avere due regole uguali. Il testo dice che l'app non suggerisce mai cosa dire.
5. **REG126**: il testo riporta anche gli oggetti magici della tabella "Starting Equipment at Higher Levels" (guida del DM); gli oggetti magici non sono nel compendio.
6. **REG136 temperature**: 0 °F e 100 °F scritti come −18 °C e 38 °C (arrotondati); 10.000 piedi = 3.000 m; ghiaccio sottile "3d10 × 4,5 kg circa".
7. **Differenze dal 2014** notate (solo dove sicuro): un solo slot per turno (prima: regola dell'azione bonus), Influenza con CD minima 15 o Intelligenza, Nascondersi CD 15 fissa, Sanguinante come termine di regola, Colpo senz'armi con afferrare/spingere.

### 53. Compendio al 100%, Parte 2: glossario e "?" (29/12/2026, v0.112.0) — DA CONFERMARE
1. **154 termini** (i 155 del glossario SRD 5.2.1; "Save" è un altro nome di "Saving Throw"): 116 richiamano una voce che c'è già (regola o condizione) e mostrano il suo testo (per le regole solo la parte "Regola."); 38 hanno un testo breve preso dal glossario SRD italiano/inglese, con DM al posto di GM.
2. **Restano "da approvare"**: GLO042 "Test d20" (l'SRD italiano dice "Prova con D20"; ho usato il nome di REG007 già approvato, "Prova con d20" è un altro nome cercabile) e GLO135 "Blocco delle statistiche" (l'SRD italiano dice "Scheda delle statistiche", che si confonde con la scheda del personaggio; quello SRD è un altro nome cercabile).
3. **Velocità**: non richiama REG106 (ancora da approvare), ha il suo testo, preso dal glossario SRD. **Al giorno**: stessa cosa con REG139.
4. **Differenza dal disegno**: il pop-up non ha la riga "Per Lucien: 1d20 + 2 su Destrezza" (in Biblioteca non c'è un personaggio scelto); al suo posto, se il termine ha una voce, "Apri la voce".
5. **Dove c'è il "?"**: dati delle carte (Concentrazione, Rituale, Classe Armatura, Sintonia, Dado Vita, Tiri salvezza, Armature, Tipo di creatura, Velocità, Abilità, CD), scheda (Taglia, Caratteristiche), creazione guidata (Abilità della classe, Taglia, Caratteristiche).

### 54. Compendio al 100%, Parte 3: equipaggiamento (29/12/2026, v0.113.0) — DA CONFERMARE
1. **34 voci nuove dall'SRD 5.2.1** (pp. 100–103; italiano pp. 113–117): 24 oggetti (8 cavalcature, 9 finimenti e veicoli da tiro, 7 navi, OBJ095–118) e 10 tabelle (EQT001–010) con l'icona del loro gruppo (EQG001–010). Lo **stallaggio** è solo una riga della tabella (non si possiede); pane, formaggio, birra e vino sono solo righe di Vitto e alloggio (l'SRD non dà il peso).
2. **REG141 resta "da approvare"**: "materie prime pari alla metà del costo, arrotondato per difetto". Ho arrotondato nella moneta del prezzo (25 mo → 12 mo; 5 ma → 2 ma). Se preferisci al rame (25 mo → 12 mo e 5 ma), si cambia una riga in `reg141_creare_oggetti.dart`.
3. **Monili, riga 83**: l'SRD inglese dice "cap" (berretto), quello italiano "mantello". Ho tenuto i due testi SRD come sono.
4. **Nutrimento (al giorno)**: l'SRD non ha un testo per questa voce; ho scritto una frase breve ("Cibo per una cavalcatura o un animale da soma per un giorno").
5. **Cavalcature → Mostri**: il collegamento alla scheda della creatura arriva con la Parte 4 (CRE).
6. **Navi**: la velocità si mostra in km/h (1 miglio = 1,5 km, come nell'SRD italiano) o in mph secondo Torre > Lingua.

### 55. Compendio al 100%, Parte 4: mostri e creature (29/12/2026, v0.114.0) — DA CONFERMARE
1. **102 creature SRD** (CRE001–102) dal file `risorse/animali_srd/animali_srd.json` (italiano, già confrontato da Yato con il manuale); i testi inglesi presi dall'SRD 5.2.1 inglese (pp. 254–365). Confronto fatto da uno script: per tutte le 102 coincidono CA, PF, le sei caratteristiche, il GS e il numero di tratti e azioni; i bonus per colpire coincidono in italiano e in inglese (test). Approvate tutte.
2. **Sciami** (Banco di piranha, Colonie, Sciami, Stormo di corvi): nessuna Forma selvatica né Metamorfosi segnata, come nel file di Yato. Regola da confermare.
3. **Correzioni del file di Yato** già nei dati (CRE024 dadi scambiati, CRE039 impaginazione, CRE067 Percezione passiva 13, CRE095 spazio): il campo `correzioni` non va nel pacchetto.
4. **Differenza dal disegno**: niente "Aggiungi a un incontro" (gli incontri sono esclusi da questa tappa) e niente riga "Solo il DM vede questa scheda durante la partita" (in Biblioteca la scheda la vedono tutti).
5. **Tira**: tira per colpire (d20 + bonus) e poi i dadi del colpo; con il 20 naturale i dadi si raddoppiano (REG017). Se il colpo ha un'alternativa ("…, o 6 (1d4 + 4) se…") si tira solo la prima e il pop-up lo dice. Danni fissi (es. "1 danno perforante"): niente dadi.
6. **Cavalcature** (OBJ095–102) ora collegate alla loro scheda (CRE).

### 56. Compendio al 100%, Parte 5: pacchetto privato con immagini e Multiverso (29/12/2026, v0.115.0) — DA CONFERMARE
Nel repository solo funzioni generiche e voci finte nei test; voci, nomi, mappe e icone vere solo in `risorse/compendio_privato/` e nel pacchetto privato.
1. **Spazio sul web**: i file privati (icone e mappe, ~2,2 MB, ~2,9 MB salvati) stanno insieme ai pacchetti nella memoria del browser (localStorage, ~5 MB in tutto). Oggi ci stanno; se le mappe crescono, proposta: passare a IndexedDB. Limite di un file: 2 MB (`private_files.dart`).
2. **Colori delle scritte della mappa**: presi dai dati della mappa approvata (scuro/chiaro), non dai token del tema, perché fanno parte del disegno. Eccezione anche nel test dei caratteri (`lib/core/widgets/maps/`: misure del disegno).
3. **Nomi ed allineamenti inglesi dei piani**: restano "da approvare" (LEGGIMI della mappa); nella scheda in inglese si usano quelli dei dati.
4. **Etichette dei gruppi di piani** (Panoramica, Piani interni, esterni, di transizione, paraelementali, Piano Materiale e riflessi): scritte nel file di traduzione come etichette generiche dell'interfaccia. Da confermare le parole.
5. **Incantesimi privati**: in italiano la scheda usa l'intestazione già tradotta (`headerIt`) e i materiali (`materialIt`); in inglese i campi di sempre.
6. **Talenti, specie, sottoclassi private**: aggiunte le righe "addestramento nelle armature", "solo una caratteristica senza competenza nei tiri salvezza", resistenze in elenco, "una forma a scelta tra N", "un terzo di incantatore". La tabella dentro gli effetti di un talento si legge dal testo: nessuna riga in più.
7. **Dati di tiro (SAZ501+) dei 52 incantesimi privati**: rimandati alla Parte 6, insieme agli altri incantesimi; arrivano con il pacchetto della pubblicazione D.
8. **Note già presenti** (prima di questa tappa): il nome della specie SPC001 compare in `docs/audit/ICONE.md`, in questo file e in un commento di `pack_validator.dart`. Non toccati: da decidere se toglierlo.

### 57. Compendio al 100%, Parte 6: incantesimi che si tirano (29/12/2026, v0.116.0) — DA CONFERMARE
Conto: **339 su 339** (171 incantesimi con dati di tiro SAZ001–171, 168 con il motivo in `assets/compendium/checks/spell_roll_reasons.json`: noRoll 150, table 5, weapon 3, creature 3, flat 3, special 3, choice 1). Privati: **52 su 52** (SAZ501–533 e 19 motivi, solo nel pacchetto privato; tutti **da approvare**, i dubbi sono in `risorse/compendio_privato/spell_roll_reasons_privati.json`).
1. **Schema esteso** senza cambiare gli 80 già approvati: tiri "bonus"/"penalty" (dado da sommare o sottrarre: Benedizione, Anatema, Guida, Resistenza, Raggio di indebolimento); `damageOptions` (tipo di danno a scelta); `rolls` vuoto se c'è il tiro per colpire o il tiro salvezza (es. Blocca persone: la carta dice il tiro salvezza e "niente dadi da tirare").
2. **74 dati nuovi approvati** dopo il confronto con il testo SRD (lotto 4). **17 da approvare**, perché il pulsante non copre tutto il testo:
   - SAZ082 (CAN024): Resistenza: 1d4 da togliere ai danni subiti, segnato come "da sottrarre al tiro".
   - SAZ088 (SPL013): Coltello di ghiaccio: con un critico l'app raddoppia anche i 2d6 da freddo (che invece vengono dal tiro salvezza di Destrezza).
   - SAZ105 (SPL086): Freccia acida: i 2d4 arrivano alla fine del turno dopo; con un critico l'app raddoppia anche quelli.
   - SAZ107 (SPL089): Ingrandire/Ridurre: il +1d4 / −1d4 ai danni delle armi non ha un pulsante (si aggiunge al tiro dell'arma).
   - SAZ118 (SPL154): Invocare il fulmine: con la tempesta già in corso i danni aumentano di 1d10 (nel testo, non nel pulsante).
   - SAZ126 (SPL185): Confusione: la tabella 1d10 del comportamento resta nel testo.
   - SAZ131 (SPL194): Guardiano della fede: 20 danni radiosi fissi (niente dadi): il pulsante non c'è.
   - SAZ134 (SPL216): Sfera vetriolica: i 5d4 della fine del turno dopo valgono solo con il tiro salvezza fallito; l'app li tira insieme.
   - SAZ137 (SPL231): Contattare un altro piano: il tiro salvezza è di chi lancia, con CD 15 fissa.
   - SAZ140 (SPL237): Evoca elementale: 8d8 al primo tiro fallito, 4d8 nei turni dopo (nel testo); con il testo italiano corretto "superiore al 5º".
   - SAZ142 (SPL244): Mano arcana: solo il Pugno serrato ha il pulsante; la Mano stritolatrice (4d6 + modificatore) resta nel testo.
   - SAZ148 (SPL271): Banchetto degli eroi: 2d10 aumentano anche i punti ferita massimi; l'app lo chiama "cura".
   - SAZ153 (SPL290): Muro di ghiaccio: i 5d6 dell'aria gelida (Costituzione) restano nel testo.
   - SAZ154 (SPL291): Muro di spine: i 7d8 taglienti di chi entra nel muro restano nel testo.
   - SAZ160 (SPL311): Palla di fuoco ritardata: +1d6 per ogni turno di attesa (nel testo).
   - SAZ166 (SPL339): Terremoto: i 12d6 contundenti dei crolli restano nel testo.
   - SAZ171 (SPL356): Tempesta di vendetta: solo il primo round ha il pulsante; gli altri round restano nel testo.
3. **SPL237 Evoca elementale**: corretto "superiore al 4º" → "superiore al 5º" negli slot superiori (correzione approvata da Yato; la voce resta approvata).
4. **Errata italiana** (Comprensione dei linguaggi, Confusione, Crescita di spine, Evoca elementale, Evoca elementali minori, Evoca folletto, Carne in pietra, Parola del potere stordire): confronto automatico con l'SRD 5.2.1 inglese: **dadi uguali in tutti e 8**, numeri uguali a parte la conversione piedi → metri. Il confronto parola per parola con l'errata richiede il testo dell'errata, che non è nel repository: **DA VERIFICARE** da Yato. Nessun testo cambiato.
5. **Critico**: con un tiro per colpire l'app raddoppia i dadi di tutti i tiri di danno dell'incantesimo (anche quelli che non vengono dal colpo: Coltello di ghiaccio, Freccia acida). Da decidere se separarli.
6. **FAQ 60** dice che un incantesimo con "un tipo di danno a scelta" resta solo testo: da oggi non è più così. Non l'ho cambiata (testo approvato); proposta: togliere l'esempio.

### 58. Compendio al 100%, Parte 7: nomi che si toccano e misure (29/12/2026, v0.117.0) — DA CONFERMARE
1. **Collegamenti riempiti con uno strumento** (`tool/fill_links.dart`, stesso confronto della schermata: `lib/compendium/domain/text_links.dart`): 429 voci pubbliche, 1.097 collegamenti nuovi. Testi, dati e approvazioni invariati: cambia solo `links`. Si collegano incantesimi, condizioni, regole, oggetti, armi, armature, strumenti, talenti e creature.
2. **Parole comuni mai collegate da sole** (elenco `commonWords` nello strumento), per esempio: tiro, lancia, luce, scudo, resistenza, guida, messaggio, comando, paura, sonno, silenzio, portale, volare, salto, oscurità, simbolo, acido, fulmine, lottatore, allerta (e in inglese light, shield, command, fear, sleep, wish, grappler…). Se una voce le deve collegare, si mettono a mano nei suoi `links`. Da ricontrollare l'elenco.
3. **Errore in un testo approvato**: CND006 Incapacitato, testo italiano: "Quando il tuo personaggio ha la condizione \"paralizzato\"…" (dovrebbe dire "incapacitato"). Non cambiato; tolto il collegamento a Paralizzato che ne veniva (`excludedLinks` nello strumento).
4. **Nei titoli in grassetto** non c'è nessun collegamento; un collegamento per voce in ogni paragrafo; colore azzurro **e** sottolineatura.
5. **Area toccabile**: i nomi dentro il testo sono alti quanto la riga (meno di 48 px): eccezione alla regola delle aree toccabili, come in ogni testo con collegamenti. Da confermare.
6. **Misure**: con piedi/libbre in Torre > Lingua, metri, centimetri, chilometri, metri quadrati e chili dei testi italiani si convertono a schermo (`lib/core/format/text_units.dart`, un test per forma). I testi inglesi sono già in piedi e non cambiano. Restano in metri, per ora, le 8 voci dove il numero cambia significato (SPL244, SPL306, CND007, WPP006, SCL043, SCL047, SPL139, SPL293): la versione in piedi scritta a mano dall'SRD inglese è **in arrivo**.
7. **Aggiornamento online dei pacchetti** (solo app Android): scartava in silenzio un pacchetto con collegamenti verso un altro pacchetto pubblico; corretto (`pack_updater.dart`, `knownIds`).

### 59. Compendio al 100%, Parte 8: Biblioteca come nei disegni (29/12/2026, v0.118.0) — DA CONFERMARE
Controllato prima che cosa c'era già: Biblioteca, classi, scheda della classe (privilegi, sottoclassi, suppliche), Preferiti per categoria (linguetta "Miei"), aperti di recente nella Biblioteca e segno NEW fino alla prima apertura (`CompendiumHistory.isNew`) **c'erano già**: non toccati.
1. **Preferiti** (nuovo, `browse/favorites_page.dart`): una pagina con le voci con la stella di **tutte** le categorie e, sotto, gli aperti di recente, con le stesse carte della Biblioteca. Si apre dal pulsante "Preferiti" sotto i riquadri della Biblioteca (non per gli ospiti). Come nel disegno "preferiti": un'unica griglia, in ordine di nome; gli aperti di recente sotto (nel disegno non ci sono, li chiede il prompt). Da confermare.
2. **Confronta** (nuovo, `compare/`): pulsante sotto la carta aperta → pop-up con le voci **dello stesso tipo** (con ricerca) → pagina come il disegno "confronto": nomi in alto, riga "Icona", una riga per ogni dato (gli stessi del riquadro DATI), "—" dove un dato manca. Le righe del disegno per le classi (es. "Slot al 5º livello", "Quando tornano") non ci sono: escono solo i dati che la carta ha già. Nessun giudizio su quale sia "meglio". C'è anche per gli ospiti (non salva niente).
3. **Filtri degli incantesimi** "Tipo di danno" e "Tiro salvezza": i valori vengono **solo dai dati di tiro** (SAZ). Un incantesimo che fa danni ma ha solo il motivo "niente da tirare" non compare. Il filtro non si salva tra un avvio e l'altro (gli altri sì).
4. **"Cambiato rispetto al 2014"**: la riga esiste già nella carta (`data.changed2014`), ma **nessuna voce** la ha. Non ne ho aggiunte: il testo del 2014 non è nel repository, quindi nessuna differenza è "sicura". DA VERIFICARE con Yato quali voci (es. condizioni e incantesimi cambiati nel 2024).
5. **Note personali**: solo la proposta (`docs/decisioni/PROPOSTA-NOTE-PERSONALI.md`), servono regole Firestore nuove.
6. **Dati degli incantesimi in inglese**: nel riquadro DATI (e quindi anche nel Confronto) la Durata e i materiali delle Componenti degli incantesimi pubblici escono in inglese ("Instantaneous", "a ball of bat guano and sulfur"). Era già così nella carta: non l'ho cambiato. Proposta: usare l'intestazione italiana anche per le voci pubbliche, come per le private (`headerIt`, `materialIt`).

### 60. Compendio al 100%, Parte 9: pagina "Cosa manca" (29/12/2026, v0.119.0) — DA CONFERMARE
1. **Pagina** in Impostazioni > Sviluppatore > Cosa manca: per ogni capitolo (riquadri della Biblioteca + Sottoclassi + Tira dalla carta) il numero di voci complete, quante mancano per ciascuna delle sei condizioni e l'elenco delle voci. Sotto: regole che nessuna schermata usa e, a parte, le regole senza inglese.
2. **Come conta** (`lib/compendium/domain/completeness.dart`), scelte da confermare:
   - *Testo*: armi, armature, mostri e dati di tiro sono schede fatte solo di dati (niente paragrafo); un termine del glossario con il rimando (`data.ref`) usa il testo della voce richiamata.
   - *Dati*: almeno un campo oltre all'icona; i termini del glossario non ne hanno bisogno (sono definizioni).
   - *Icona*: file scuro **e** chiaro (o immagine privata), mai la riserva.
   - *Collegamenti*: ogni nome che il testo cita, con lo stesso calcolo dello strumento (`link_words.dart`, spostato senza cambiarlo); una voce pubblica conta solo i nomi pubblici.
   - *Ricerca e filtri*: nome italiano e una categoria della Biblioteca (le sottoclassi si trovano con la ricerca).
3. **Regole senza schermata**: `tool/rules_usage.dart` legge i nomi pubblici di ogni file `regNNN_*.dart` e li cerca nel resto di `lib/` (fuori da regole e traduzioni, senza i commenti); file `assets/compendium/checks/rules_usage.json`, controllato da un test. Oggi **84 su 118** non hanno ancora una schermata: si collegano con la scheda, non ora.
4. **Privato** (fuori dal repository): con lo stesso strumento (`fill_links.dart --private`) aggiunti **158 collegamenti a 87 voci private** (solo il campo `links`, copia dei sorgenti in `risorse/backup_sorgenti_privati_2026-12-29/`); collegate le icone di gruppo CRT alle **12 creature private** dalla `mappa_icone.json`. Pacchetto privato ricostruito e provato (474 aperture senza errori).
5. **Numeri di oggi** (pubblico + privato): testo, dati, icone, collegamenti e ricerca al 100% in ogni capitolo. Restano solo le approvazioni: 11 regole, 2 termini del glossario, 17 dati di tiro pubblici e 33 privati (motivi nei punti 52, 53, 57).

### 61. Correzioni del compendio (30/12/2026, v0.120.0) — approvate da Yato con il prompt, tranne i dubbi in fondo
1. **Metà dei danni**: SAZ127 e le private SAZ508, SAZ528, SAZ529 ora hanno `onSave: "half"`. Controllo automatico in `lib/compendium/domain/half_save_check.dart` (avvisi di `tool/build_compendium.dart`, test per il pubblico): oggi **0 avvisi** pubblici e privati. Eccezioni con il motivo in `tool/compendium/half_save_exceptions.json` (SAZ171); per il privato lo stesso nome accanto alle sorgenti.
2. **Campi nuovi dei tiri** (`spell_action.dart`): `noCrit`, `noSave`, `apart`, `label`, `note`. Usati da SAZ082 (da sottrarre ai danni subiti), SAZ088 (tiro salvezza su Destrezza; esplosione a parte, senza critico), SAZ134 (5d4 a parte, solo con tiro salvezza fallito), SAZ148 (punti ferita massimi e attuali in più) e dalle private SAZ520, SAZ521. Per SAZ521 anche il secondo tiro (le creature vicine) è a parte e senza critico, perché riguarda altre creature: **da confermare**.
3. **Decisioni** (prompt del 30/12/2026): REG127 vale come nell'SRD (le sottoclassi con un terzo del livello si contano nel Multiclasse della scheda, nel pacchetto privato); REG141 arrotonda nella moneta del prezzo, com'è oggi; SAZ105 Freccia acida: il critico raddoppia anche i 2d4 successivi (l'SRD raddoppia tutti i dadi di danno dell'attacco); le parti che il pulsante non copre restano nel testo dell'incantesimo.
4. **Schede degli incantesimi in italiano**: durata, tempo di lancio lungo, materiali e condizione della reazione presi dall'SRD italiano (339 intestazioni lette dal PDF; `headerIt`, `materialIt`, `castingTriggerIt`); campi inglesi invariati. "Capanna" (SRD) è la nostra "Piccolo rifugio" (SPL133), "Salto" è "Saltare" (SPL052): nomi già approvati, non cambiati. Gittate in miglia: i km dell'SRD italiano (SPL308: **800 km** per 500 miglia; con la regola 1 miglio = 1,5 km sarebbero 750). Tolto " o rituale" dal tempo di lancio (c'è la riga Rituale), lettere a capo con il trattino unite ("caval- letta").
5. **Differenze tra i nostri dati e l'SRD** (SRD italiano e inglese uguali, dati già approvati non cambiati):
   - SPL149 Glifo di interdizione: nei dati concentrazione = sì; l'SRD non la indica.
   - SPL213 Scrigno segreto: nei dati inglesi durata "Instantaneous"; l'SRD dice "Until dispelled" (in italiano mostriamo "finché non viene dissolto").
   - SPL307 Gabbia di forza: nei dati concentrazione = no e durata "1 hour"; l'SRD dice "Concentration, up to 1 hour". In italiano la durata resta "concentrazione, fino a 1 ora" finché la riga Concentrazione dice "No".
   - **Corretti il 30/12/2026 (v0.123.1)** con l'approvazione di Yato riportata nel prompt: valori come nell'SRD, voci ancora approvate, test `srd_three_spells_test.dart`.
6. **Refusi dell'SRD italiano corretti**: CND006 Incapacitato diceva "ha la condizione "paralizzato"" → "incapacitato" (l'inglese dice Incapacitated). Altri: REG105 passo veloce 45 km al giorno (era 48), REG112 esempio con una creatura telepatica generica, FAQ 60 senza l'esempio del tipo di danno a scelta.
7. **Approvate**: REG068–070, 106, 124, 127, 137–141; GLO042, GLO135; i 17 dati di tiro del punto 57; i 33 privati SAZ501–533.
8. **Private non toccate**: le intestazioni italiane delle 52 private hanno ancora "concentrazione, " nella durata e la gittata scritta (`headerIt.range`); ora le misure seguono Torre > Lingua anche lì. Se vuoi, tolgo "concentrazione, " anche alle private.

### 62. Contenuti privati che compaiono solo dopo più ricariche (30/12/2026, v0.121.0) — DA CONFERMARE
1. **Controllo dei contenuti privati** (`lib/compendium/data/private_pack.dart`): la data dell'ultimo controllo si salva solo se è arrivato tutto (pacchetti e file); un pacchetto rovinato o non valido non si scrive (nessuno, finché non passano tutti); se lo spazio del dispositivo finisce si torna ai pacchetti di prima. Chi esce dalla lista perde i pacchetti privati subito. L'esito dell'ultimo controllo si salva sul dispositivo (`status.privato`: esito, ora, numeri; niente uid, nomi o email).
2. **Card "Contenuti privati su questo dispositivo"** in Sviluppatore > Lista del gruppo, con "Controlla ora" (salta il limite di un giorno). Quando Yato aggiunge o toglie **sé stesso** dalla lista, il controllo parte da solo.
3. **Omonimi nei collegamenti** (`text_links.dart`, ordine fisso uguale su telefono e sito): a parità di nome vince condizione > regola > incantesimo > mostro > talento > oggetto > arma > armatura > strumento; nelle voci di equipaggiamento l'oggetto viene prima. Scelte da confermare: EQT001 (cavalcature) collega gli oggetti e non le creature; CLS004 (Druido) e SPL122 collegano le creature. "Cosa manca" non conta più come mancante un nome già collegato al suo omonimo.
4. **Inglese delle regole REG001–REG067**: aggiunto il testo dall'SRD 5.2 inglese (prima c'era solo l'italiano). Da rileggere quando capita: REG001–REG067.
5. **"Fuori dall'SRD"**: piccola etichetta (stessa forma di NEW, colori neutri del tema) sulle voci con fonte privata: carte, righe, ricerca, voce aperta, scheda del Multiverso. Lo dice anche la frase per i lettori di schermo.
6. **Prova nel browser**: `flutter test --platform chrome` su questo PC non parte ("Connection closed before test suite loaded"). Ho provato l'ordine dei collegamenti compilando in JavaScript (`dart compile js`) con le voci in ordine diverso: stesso risultato del telefono.

### 63. Creazione al 100%, scelte e doppioni (30/12/2026, v0.122.0) — APPROVATO il 30/12/2026
1. **Due competenze uguali che arrivano da sole**: l'SRD 5.2.1 non dice come sostituirle. Caso reale: Ladro + Criminale, arnesi da scasso. L'app avvisa e non blocca; un doppione fra una scelta e una competenza fissa invece va cambiato.
2. **Regole nuove da approvare**: REG145, REG146, REG147.
3. **Allineamenti**: i nove nomi sono ora anche nei dati di REG128 (`data.alignments`), per la griglia del passo Dettagli. Il testo della regola non è cambiato.
4. **Libro degli incantesimi**: peso 3 libbre nei dati del Mago (SRD); entra nell'inventario come oggetto personale, perché non ha una voce sua, e nei pacchetti ha l'icona di riserva.
5. **CA mostrata**: la più alta fra armatura e scudo dei pacchetti e difesa senza armatura. Non conta gli incantesimi (es. Armatura magica).

### 64. Creazione al 100%, testi del giocatore e salvataggio (30/12/2026, v0.122.0) — APPROVATO il 30/12/2026
1. **Campo `story`** (aspetto, carattere, storia, allineamento): regole pronte e provate, dettagli in `PROPOSTA-STORY.md`. Le regole controllano la lunghezza **totale** (15240 caratteri), l'app quella di ogni campo.
2. **Privacy**: l'informativa di oggi non nomina i personaggi né i testi liberi. Non l'ho cambiata. Frase proposta: "Se crei un personaggio salviamo anche i testi che scrivi tu (nome, aspetto, carattere e storia). Li puoi esportare e si cancellano con il personaggio o con l'account."
3. **"Modifica personaggio"** su un personaggio nato con la guida cambia solo il nome: Forza e taglia vengono dalle scelte fatte. Il resto si potrà cambiare dalla scheda nuova.
4. **Punteggi finali** (serie + background + talenti, massimo 20): ora li usano la tabella, il carico, gli avvisi dell'inventario e l'elenco. I personaggi fatti con il modulo breve hanno gli stessi numeri di prima.
5. **Allineamenti in italiano** e i testi dei passi 8–10: da rileggere.

## 65. Pronti, Casuale e Scheda veloce (30/12/2026) — APPROVATO il 30/12/2026
1. **Mosse dei dodici personaggi pronti** e frasi brevi: testi fissi IT/EN **da approvare** (`creationReadyMove`, `creationReadyLine`).
2. **Monaco pronto**: risolto con la v0.124.0 (REG148, vedi n. 66): lancia e colpo senz'armi mostrano +5 per colpire e 1d6 + 3.
3. **Casuale, blocchi**: bloccare i Punteggi blocca anche il background, bloccare le Abilità blocca classe, specie e background, perché dipendono da quelli. La pagina lo dice.
4. **Scheda veloce**: non c'era un disegno; riusa le righe e i passi già fatti.
5. **Interruttore** `guidedCreationForAll`: spento. Per aprire la creazione a tutti serve il tuo ok.

## 66. Arti marziali del Monaco (30/12/2026) — APPROVATO il 30/12/2026
1. **REG148 da approvare** (testo IT/EN in Biblioteca), dall'SRD 5.2.1 p. 50.
2. **Scelta proposta dall'app**: tra Forza e Destrezza, e tra dado dell'arma e dado di Arti marziali, mostra il valore più alto. Al tavolo si può usare l'altro.
3. **Nella creazione** i benefici valgono se la CA mostrata non usa armatura né scudo; un Monaco con un'armatura addosso torna ai numeri normali.
4. **2014 → 2024**: il dado parte da 1d6 (era 1d4) e il colpo bonus non richiede più di aver attaccato prima.

## 67. Ritratto dei personaggi (30/12/2026) — APPROVATO il 30/12/2026
1. **Regole Storage nuove**: un blocco in più, `users/{uid}/characters/{characterId}`. Legge, scrive e cancella solo il proprietario; meno di 1 MB; JPEG, PNG o WebP. Niente altro cambia. **Da pubblicare solo con il tuo ok**, poi `FeatureFlags.characterPortraitsEnabled = true`.
2. **Informativa privacy, frase da approvare** (si aggiunge quando si accende l'interruttore). IT: «I ritratti dei tuoi personaggi, se li carichi: un'immagine per personaggio, che vedi solo tu. Si cancellano quando togli il ritratto, elimini il personaggio o elimini l'account.» EN: «Your characters' portraits, if you upload them: one image per character, visible only to you. They are deleted when you remove the portrait, delete the character or delete your account.»
3. Insieme all'interruttore vanno aggiornati anche "Cosa salviamo" (`dataWhatWeStoreBody`) e la risposta su "Elimina account" (`faqA9`), più una FAQ nuova sul ritratto.
4. **Solo tu vedi i ritratti**: quando ci saranno le campagne servirà una regola nuova per mostrarli al gruppo e al DM.
5. **Senza rete** un ritratto già online può non vedersi: al suo posto c'è l'icona. Quello appena scelto si vede sempre.
6. **Esportazione dei dati**: il ritratto non c'è, come quello del profilo.
7. **Senza ritratto** l'elenco dei personaggi mostra l'icona di oggi (quella dei personaggi, non della classe): non l'ho cambiata. La scheda mostra l'icona della classe nella cornice.
8. **Sprite a pezzi**: resta "in arrivo".

## 68. Creazione con l'aspetto dei disegni (30/12/2026, v0.126.1) — APPROVATO il 30/12/2026
1. **Righe nuove sotto le mosse dei Personaggi pronti** (dove non ci sono numeri), verificate sul testo SRD 5.2:

| Mossa | Riga IT | Riga EN |
|---|---|---|
| Vai in ira prima di colpire | Azione bonus: più danni e resistenza ai danni fisici | Bonus Action: more damage and Resistance to physical damage |
| Resta davanti: sopporti più colpi dei compagni | Il tuo Dado Vita è il d12, il più alto di tutti | Your Hit Point Die is the d12, the highest of all |
| Dai Ispirazione bardica a un compagno | Azione bonus: se fallisce una prova con il d20, aggiunge 1d6 | Bonus Action: if they fail a D20 Test, they add 1d6 |
| Apri con Benedizione su chi attacca di più | Fino a tre creature: +1d4 a tiri per colpire e tiri salvezza | Up to three creatures: +1d4 to attack rolls and saving throws |
| Quando sei ferito, usa Recuperare energie | Azione bonus: recuperi 1d10 + 1 PF | Bonus Action: regain 1d10 + 1 HP |
| Resta vicino a chi ha pochi punti ferita | I nemici dovranno passare da te | Enemies will have to get past you |
| Colpisci un nemico già impegnato con un compagno: fai Attacco furtivo | Una volta per turno: 1d6 danni in più | Once per turn: 1d6 extra damage |
| Se ti raggiungono, allontanati e nasconditi di nuovo | Nasconderti usa la tua azione: cerca un buon riparo | Hiding takes your action: look for good cover |
| A inizio giornata lancia Armatura magica su di te | Senza armatura la tua CA diventa 13 + Destrezza | Without armor your AC becomes 13 + Dexterity |
| Agisci presto: Allerta ti aiuta nell'iniziativa | Aggiungi il bonus di competenza all'iniziativa | Add your Proficiency Bonus to Initiative |
| Non indossare armature: la tua difesa viene da Destrezza e Saggezza | Senza armatura né scudo la CA è 10 + Destrezza + Saggezza | With no armor or shield your AC is 10 + Dexterity + Wisdom |
| Usa Imposizione delle mani su chi sta per cadere | Azione bonus: 5 PF da distribuire, tornano con un riposo lungo | Bonus Action: 5 HP to share out, back after a Long Rest |
| Contro più nemici vicini usa il Soffio | Al posto di un attacco: 1d10 danni in un cono o in una linea | Instead of one attack: 1d10 damage in a cone or a line |
| Segna un nemico con Marchio del cacciatore | Azione bonus: 1d6 danni in più ogni volta che lo colpisci | Bonus Action: 1d6 extra damage each time you hit it |
| Attiva Stregoneria innata prima degli incantesimi importanti | Azione bonus, 1 minuto: CD +1 e vantaggio per colpire con gli incantesimi | Bonus Action, 1 minute: DC +1 and Advantage on spell attacks |
| Lancia Armatura magica su di te con la supplica | Senza usare uno slot: la CA diventa 13 + Destrezza | Without a spell slot: your AC becomes 13 + Dexterity |
| Metti Sortilegio sul nemico più forte | Azione bonus: 1d6 danni in più ogni volta che lo colpisci | Bonus Action: 1d6 extra damage each time you hit it |

2. **Aree da toccare**: tenute a 48 px (regola fissa), non 44.
3. **Fondo viola della cornice**: la cornice è la stessa della scheda del personaggio, quindi cambia anche lì.
4. **Incantesimi sul telefono**: si parte da sei voci (prima i consigliati); "Mostra tutti e cerca" apre l'elenco intero.

## 69. Frasi di presentazione (30/12/2026, v0.126.2)
1. Le 25 frasi italiane di classi, background e specie SRD arrivano dal progetto, con l'ok a pubblicare del 30/12/2026. Stanno nei dati della voce (`data.intro`), visibili sotto il nome nel riquadro della scelta.
2. **Da rileggere**: la traduzione inglese delle 25 frasi.

## 70. Scheda del personaggio come nei disegni (30/12/2026, dalla v0.127.0) — DA CONFERMARE
1. **Testi della Magia**: il riquadro "Cosa vuol dire?" (stati e provenienze), le frasi per chi non lancia incantesimi e per un incantesimo che non è nella Biblioteca (chiavi `sheet…` in `lib/l10n/app_it.arb` e `app_en.arb`).
2. **Slot**: si vede il totale del livello, non quelli già usati (non si possono salvare oggi). La Magia del patto ha la sua riga e torna anche con un riposo breve.
3. **Lo stesso incantesimo da due parti** (es. classe e talento) è una riga sola con due etichette; se una delle due lo dà sempre preparato, sta fra i "sempre preparati".
4. **CD e attacco**: una riga per ogni caratteristica usata (es. Carisma per il Warlock, Saggezza per Iniziato alla magia).

## 71. Numeri della scheda (30/12/2026, v0.128.0) — DA CONFERMARE
1. **CA e armatura**: l'inventario non dice che cosa è indossato. La scheda conta l'armatura e lo scudo che si hanno addosso (non dentro un contenitore), con l'addestramento della classe, e sceglie la combinazione con la CA più alta: come nella creazione. Il "Perché questo numero?" lo dice. Si risolve con "indossato" (PROPOSTA-STATO-DI-GIOCO.md).
2. **Non contati**: oggetti magici, incantesimi e i privilegi dei livelli alti che cambiano un numero (Resilienza draconica, Movimento veloce, Movimento senza armatura, Girovago, Esperto di sopravvivenza disciplinato, Mente sfuggente, Aura di protezione, Factotum, Campione primordiale, Corpo e mente). **Dalla v0.130.0 questi privilegi sono contati**; restano fuori oggetti magici e incantesimi.
3. **PF dei livelli dopo il primo**: i valori salvati; se mancano, il valore fisso dell'SRD, con la sua riga nel "Perché?".
4. **Due classi**: competenze nelle armature e nei tiri salvezza solo dalla prima classe (REG127); quelle in più della seconda arriveranno con "Sali di livello".
5. **Personaggi del modulo breve**: senza classe o specie PF, CA e velocità restano "—", con una frase che dice cosa manca.
6. **Caratteristica in oro**: la primaria della classe; se la classe ne ammette due a scelta (Guerriero), la più alta.

## 72. Privilegi, Storia e Borsa (30/12/2026, v0.129.0) — DA CONFERMARE
1. **Filtri della Borsa**: "Tutto, Addosso, Consumabili, Contenitori". Nei disegni erano "Equipaggiato, Consumabili, Zaino, Missione", ma oggi nessun dato dice che cosa è equipaggiato o di missione.
2. **Valore**: monete più oggetti al prezzo del manuale; gli oggetti personali non hanno prezzo e non contano.
3. **Monete e Peso** si aprono toccando il loro riquadro. Oltre il carico l'avviso resta sempre in vista.
4. **Storia**: si salva da sola circa un secondo e mezzo dopo l'ultima lettera, e quando si cambia linguetta o si lascia l'app.
5. **Righe segnaposto** ("Privilegio della sottoclasse") tolte dai Privilegi: al loro posto ci sono i privilegi veri della sottoclasse.
6. **Testi nuovi**: chiavi `sheet…`, `bag…` e `inventory…` in `lib/l10n/app_it.arb` e `app_en.arb`, FAQ 85 e le tre frasi della guida.

## 73. Sali di livello e ritratto (30/12/2026, v0.130.0) — DA CONFERMARE
1. **Stregone, incantesimi preparati**: il testo italiano dice che se ne cambia uno a ogni riposo lungo, l'inglese (p. 66) a ogni livello da stregone. Seguo l'inglese.
2. **Annullare una salita**: si può solo nella pagina finale. Dopo il ritorno alla scheda il livello resta, perché le scelte di prima non sono più salvate.
3. **Minimo 1 punto ferita per livello**, anche con Costituzione negativa (REG065).
4. **Privilegi contati nei numeri**: Movimento veloce, Girovago e Movimento senza armatura valgono con l'armatura usata per la CA mostrata. L'Aura di protezione è sommata ai propri tiri salvezza: non vale se si è incapacitati. Factotum si somma alle abilità senza competenza.
5. **+4 del 20º livello** (Barbaro e Monaco, massimo 25): si applicano salendo al 20º.
6. **Testi nuovi**: chiavi `level…` e `portrait…` in `lib/l10n/app_it.arb` e `app_en.arb`, FAQ 53, 57, 61, 83, 86.

## 74. Aggiungi al personaggio, annullare l'ultima salita, personaggio attivo (31/12/2026, v0.131.0) — DA CONFERMARE
1. **Talenti dalla Biblioteca**: solo quelli senza scelte (nell'SRD: Allerta, Attaccante selvaggio e i quattro stili di combattimento). Gli altri chiedono caratteristiche, incantesimi o competenze: si prendono salendo di livello. Per loro il pulsante non compare.
2. **Fuori lista** = incantesimo aggiunto a mano: etichetta "Aggiunto a mano" e conta nel massimo. Se è un dono del DM che non deve contare, oggi non si può segnare: servirebbe un campo in più (da valutare con lo stato di gioco).
3. **Limiti che l'app non supera**: 12 trucchetti, 40 preparati, 100 nel libro, i massimi delle regole Firestore. Oltre, lo dice e non salva.
4. **Annulla l'ultima salita**: nel personaggio salvato non c'è com'era prima (quali incantesimi o opzioni sono usciti con una sostituzione). La copia sta sul dispositivo dove si è saliti, fino all'uscita dall'account: niente campi nuovi e regole invariate. Per farlo da ogni dispositivo servirebbe salvarla online.
5. **Personaggio attivo**: l'ultimo aperto o scelto, ricordato sul dispositivo. All'inizio, il primo in ordine di nome.

## 75. Battaglia, armatura indossata, preparati (31/12/2026, v0.132.0) — DA CONFERMARE
1. **Armatura mai segnata**: la CA si calcola come prima (la più alta che hai addosso). Appena ne segni una, o la togli, conta solo ciò che è segnato. Armatura e scudo sono indipendenti.
2. **Armi**: in Battaglia ci sono tutte quelle addosso, prima le impugnate. L'app non limita quante ne impugni.
3. **Non contati negli attacchi** (lo dice la pagina): suppliche come Deflagrazione agonizzante, altri talenti, padronanze, oggetti magici, vantaggio dato dal tavolo.
4. **Trucchetti con tiro salvezza** nell'elenco degli attacchi: sì, con la CD. Gli incantesimi che costano uno slot arrivano con "Lancia".
5. **Paladino e Ranger** cambiano un preparato alla volta (SRD). L'app lo deduce dal tipo di incantatore: per una classe privata dello stesso tipo la frase può non essere esatta.

## 76. Stato di gioco, suppliche e talenti, Taverna (31/12/2026, v0.133.0) — DA CONFERMARE
1. **Supplica per un solo trucchetto o una sola arma** (es. Deflagrazione agonizzante): la scegli in Battaglia; finché manca, l'app lo ricorda e non aggiunge niente. La scelta si salva nel personaggio, con le regole di oggi.
2. **Tocco su un'abilità**: apre "Perché questo numero?" con "Tira" dentro. Il disegno prevede tocco = tira e tocco lungo = perché: un tocco solo è più facile da scoprire, soprattutto sul computer.
3. **Taverna senza stato di gioco**: solo i PF massimi, senza barra. Con le regole nuove arrivano i PF attuali e la barra.
4. **Tiri con lo stato di gioco** (spento sul sito): condizioni e Indebolimento cambiano da soli il tiro e la pagina dice perché. L'app non conosce le eccezioni del tavolo.
5. **Sottoclassi private**: i privilegi con usi non hanno il contatore, perché il pacchetto non dice quanti sono.
