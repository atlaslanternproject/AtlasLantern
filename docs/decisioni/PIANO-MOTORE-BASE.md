# Piano del Motore di base (08/12/2026) — SOLO REPORT, nessun codice

Il "motore" sono le regole di D&D 2024 scritte come codice tradizionale (niente AI):
tiri, vantaggio e svantaggio, successo e fallimento, danni e resistenze, condizioni,
riposi. Un file per concetto, ognuno con il suo test.

**Regola del tavolo**: il motore **calcola e spiega**, non decide al posto del DM.
Ogni risultato mostra il perché ("14 + 5 = 19 contro CD 15: successo") e il DM può
sempre correggerlo. Nessun testo narrativo generato.

Fonte: SRD 5.2 (CC-BY 4.0). Dove c'è scritto **DA VERIFICARE** il dettaglio va
controllato sul testo dell'SRD prima di scrivere il codice.

## Come è fatto
- Cartella `lib/rules/`: **solo Dart puro** (nessun widget, nessun Firebase), così si
  prova tutto con test veloci e si usa uguale su sito, Android, Windows.
- Il caso (dadi) entra da fuori: `DiceService` di oggi, con un generatore fissabile
  nei test.
- Ogni calcolo restituisce un **risultato spiegato**: valore finale + passaggi
  (per `DiceRollResultView`: "14 + 5 = 19").
- Nessuna frase nel motore: solo codici (`advantage`, `resistance.fire`); le parole
  nei file di traduzione.
- Dati (voci, condizioni) dal compendio con gli id della PROPOSTA-DATABASE
  (`condition.prone`).

## File, uno per concetto

### 1. `ability.dart` — caratteristiche e modificatori
- Modificatore = (punteggio − 10) / 2 arrotondato per difetto (8 → −1, 15 → +2).
- Bonus di competenza per livello: 1–4 +2 · 5–8 +3 · 9–12 +4 · 13–16 +5 · 17–20 +6.
- Test: tutti i punteggi 1–30, tutti i livelli 1–20.

### 2. `d20_test.dart` — prova con il d20 (prove di caratteristica, tiri salvezza, attacchi)
- Totale = d20 + modificatore + competenza (se competente) + bonus/malus.
- Tipo: `check`, `save`, `attack` (cambia solo come si leggono 1 e 20, file 4).
- Test: totale e passaggi spiegati.

### 3. `advantage.dart` — vantaggio e svantaggio
- Vantaggio: due d20, si tiene il più alto; svantaggio: il più basso.
- Più fonti di vantaggio non si sommano; vantaggio + svantaggio insieme = nessuno dei due
  (anche se le fonti sono di più da una parte).
- Ispirazione eroica (2024): ritira un dado e tieni il nuovo risultato — DA VERIFICARE
  il testo esatto.
- Test: tutte le combinazioni, mostra entrambi i dadi.

### 4. `outcome.dart` — successo e fallimento
- Successo se totale ≥ CD (prove, salvezza) o ≥ CA (attacchi).
- Attacco: 20 naturale = colpo critico e colpisce sempre; 1 naturale = manca sempre.
- Prove di caratteristica e tiri salvezza: 1 e 20 **senza** effetti speciali nelle
  regole 2024 — DA VERIFICARE.
- Tabella CD indicative: 5 molto facile · 10 facile · 15 media · 20 difficile ·
  25 molto difficile · 30 quasi impossibile (il DM sceglie, l'app non decide la CD).
- Test: soglie (uguale = successo), critico, 1 naturale.

### 5. `damage.dart` — danni
- Espressione: `2d6 + 3 fuoco` (dadi + modificatore + tipo).
- Critico: si tirano due volte **i dadi** dei danni, il modificatore una volta sola.
- Più tipi nello stesso attacco: calcolati separatamente.
- Test: critico, minimo 0, tipi diversi.

### 6. `resistance.dart` — resistenze, vulnerabilità, immunità
- Ordine: prima le altre modifiche (bonus, riduzioni), poi resistenza (metà, per
  difetto), poi vulnerabilità (doppio); immunità = 0.
- Più resistenze allo stesso tipo contano una volta sola (lo stesso per le vulnerabilità).
- Test: 7 danni con resistenza = 3; resistenza + vulnerabilità; immunità.

### 7. `hit_points.dart` — punti ferita
- Danni prima ai PF temporanei, poi ai PF; i PF temporanei non si sommano (si tiene il
  valore più alto, a scelta del giocatore — DA VERIFICARE).
- 0 PF: privo di sensi e tiri salvezza contro la morte (CD 10; 3 successi = stabile,
  3 fallimenti = morte; 20 naturale = torna a 1 PF; 1 naturale = due fallimenti).
- Morte istantanea se il danno rimanente ≥ PF massimi.
- Cure: mai oltre il massimo.
- Concentrazione: tiro salvezza su Costituzione, CD = 10 o metà danno se più alta
  (massimo 30 — DA VERIFICARE).

### 8. `conditions.dart` — condizioni (2024)
- Le 15 condizioni come codici: accecato, affascinato, assordato, indebolimento
  (exhaustion), spaventato, afferrato, incapacitato, invisibile, paralizzato,
  pietrificato, avvelenato, prono, trattenuto, stordito, privo di sensi.
- Ogni condizione = elenco di **effetti meccanici** (es. "svantaggio ai tiri per
  colpire", "velocità 0", "i colpi entro 1,5 m sono critici") che gli altri file
  leggono; nessun testo.
- Indebolimento 2024: livelli 1–6; −2 × livello ai d20; −1,5 m (5 ft) × livello alla
  velocità; al livello 6 si muore — DA VERIFICARE i numeri sull'SRD.
- Condizioni che ne includono altre (es. paralizzato → incapacitato).
- Test: un caso per ogni condizione.

### 9. `rest.dart` — riposi
- Riposo breve (1 ora): si spendono Dadi Vita, ognuno cura dado + mod. Costituzione.
- Riposo lungo (8 ore): PF al massimo, Dadi Vita recuperati (2024: tutti — DA
  VERIFICARE), indebolimento −1, risorse "per riposo lungo" ricaricate.
- Interruzioni e limiti (un riposo lungo ogni 24 ore) — DA VERIFICARE.
- Test: PF e Dadi Vita prima/dopo.

### 10. `explain.dart` — spiegazione comune
- Un solo formato per i passaggi di tutti i file (valore, parte, motivo), così la
  schermata dei risultati è sempre uguale (regola dell'uniformità).

## Ordine di lavoro proposto
1. `ability` + `d20_test` + `advantage` + `outcome` → collegati al tiro di oggi
   (`rollDice`), che guadagna vantaggio/svantaggio e la CD facoltativa.
2. `damage` + `resistance` + `hit_points`.
3. `conditions` (serve il primo pacchetto del compendio: PROPOSTA-DATABASE punto 5).
4. `rest`.
Ogni passo: test per ogni regola, poi un'interfaccia minima di prova in modalità
sviluppatore, poi l'ok del proprietario prima di mostrarlo a tutti.

## Cosa NON fa il motore
- Non sceglie azioni, CD o bersagli: lo fa il DM / il giocatore.
- Non scrive descrizioni o esiti narrativi.
- Le regole opzionali e la "casa del DM" passano dalle impostazioni della campagna.

## Da decidere
1. Cartella `lib/rules/` di solo Dart puro, un file per concetto? **Consiglio: sì.**
2. Primo passo = vantaggio/svantaggio + CD nel tiro di oggi? **Consiglio: sì**, è ciò che
   serve subito al tavolo.
3. I punti DA VERIFICARE li controllo sul testo SRD 5.2 prima di scrivere ciascun file.
