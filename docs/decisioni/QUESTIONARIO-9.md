# Questionario 9 — Contenuti, database del compendio, motore di base (08/12/2026)

Decisioni del proprietario. Sostituiscono le domande aperte di `PROPOSTA-DATABASE.md`
e `PIANO-MOTORE-BASE.md`.

## 1. Contenuti e licenze (IMPORTANTE)
- Il repository resta **pubblico**: nel repository e nel sito/app pubblici va **solo
  contenuto SRD 5.2** (CC-BY-4.0), con l'attribuzione nei Crediti.
- Contenuti fuori SRD ("solo manuale") → **pacchetto privato** su Firebase Storage:
  - si scarica solo dopo l'accesso e solo dagli account nella **lista del gruppo**;
  - resta salvato sul dispositivo, quindi funziona offline (per l'utente è "dentro
    l'app");
  - **mai** nel repository, negli asset dell'app o su Hosting;
  - nomi originali Atlas e descrizioni con parole nostre.
- Lista del gruppo: la gestisce il proprietario dalla modalità sviluppatore. Serve una
  modifica alle regole: va preparata, provata sull'emulatore e spiegata in
  DA-CONFERMARE.md, e **non si pubblica senza ok**.
- Niente registrazione su invito: il proprietario manda il link.
- Ogni voce ha `source` (`srd52` / `privato` / `homebrew`). Lo script rifiuta nel
  pacchetto pubblico le voci senza `srd52`. Un test impedisce che i file del pacchetto
  privato entrino nel repository (`.gitignore` + test).

## 2. Database del compendio
- **Catalogo = pacchetti di dati** (JSON con versione) dentro l'app, più aggiornamenti
  da Hosting:
  - un manifest con versione e sha256;
  - controllo al massimo una volta al giorno;
  - se qualcosa va storto resta il pacchetto di prima.
  - Niente SQLite per ora.
- **ID** = i nostri codici (`SPL162`, `CAN005`, `OBJ001`, `CND001`…):
  - fissi per sempre e uguali al nome dell'icona;
  - in più uno slug tecnico (`spell.fireball`), mai mostrato.
- **Ricerca**: sempre in italiano E inglese, con alias scritti a mano, per ID, e
  tollerante agli errori di battitura.
- **Istanze** = `ref` + `overrides`:
  - le correzioni del catalogo arrivano da sole;
  - se toccano un campo cambiato a mano, l'app chiede quale tenere; mai sovrascritto
    in silenzio.
- **Compendio della campagna** (v2): su Firestore solo le voci aggiunte o cambiate dal
  DM. Per ora solo predisposto nei dati, niente interfaccia.
- **Unità**: nei dati piedi e libbre; a schermo come il manuale italiano (5 ft = 1,5 m;
  1 lb = 0,5 kg) tramite `AtlasFormats`.
- **Incantesimi**:
  - tutti i 336 SRD entrano nel pacchetto come `bozza`;
  - diventano visibili a tutti uno alla volta, dopo la revisione del proprietario
    (`status: bozza / approvata`); l'app normale mostra solo le approvate;
  - in modalità sviluppatore c'è la schermata **"Revisione compendio"**: elenco delle
    bozze, scheda della voce, pulsanti Approva / Da correggere (con nota).
- **Testo italiano**: vuoto finché non lo scriviamo; nella scheda compare "testo italiano
  in arrivo" + il testo inglese SRD.
- **Condizioni**: le 15 condizioni 2024, con gli ID CND001–015 allineati alle icone già
  disegnate (ordine alfabetico italiano, come il database originale `tblCondizioni`).
  "Indebolimento" = nome provvisorio di Exhaustion (termine ufficiale italiano da
  verificare con l'errata IT).
- **Script** `tool/build_compendium.dart`:
  - fa tutti i controlli;
  - i pacchetti JSON non si scrivono mai a mano;
  - un test controlla che i pacchetti nell'app siano validi.
- **Costi** in `docs/audit/COSTI.md`.

## 3. Motore di base
- `lib/rules/` in **Dart puro**, un file per concetto, ognuno con i suoi test.
- Ogni punto DA VERIFICARE si controlla sul testo SRD 5.2 prima del codice definitivo
  (annotato in PROGRESS).
- Ogni calcolo restituisce un **risultato spiegato** ("14 + 5 = 19 contro CD 15:
  successo"). Il DM può sempre correggerlo.
- **CD nascosta**: il DM può nasconderla (impostazione della campagna, v2). Il motore e
  la schermata del risultato sono pronti a mostrare solo "Successo/Fallimento", senza
  numeri.
- **Ordine**:
  1. caratteristiche + prova d20 + vantaggio/svantaggio + successo/fallimento → nel tiro
     di oggi (`rollDice` guadagna vantaggio/svantaggio e la CD facoltativa);
  2. danni + resistenze + PF;
  3. condizioni;
  4. riposi.
- Ogni passo arriva prima in modalità sviluppatore, poi lo prova il proprietario, poi lo
  vedono tutti.
