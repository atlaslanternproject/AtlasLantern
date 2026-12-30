# PROPOSTA — Stato di gioco del personaggio (30/12/2026) — DA DECIDERE

> **31/12/2026**: la parte B è sostituita da `PROPOSTA-UNICA-STATO-E-CLASSI.md` (un solo cambio delle regole, pronto anche per la multiclasse). La parte A resta valida.

Solo una proposta: **nessun codice scritto, nessuna regola cambiata**. Spiega che cosa chiedono i disegni della scheda e oggi non si può salvare, come lo salverei e che effetto ha.
Le regole di gioco citate vanno riverificate sul testo SRD 5.2 prima del codice, come sempre.

## In breve
- **Parte A, senza toccare le regole Firestore**: armatura indossata e cambio degli incantesimi preparati.
- **Parte B, con una modifica alle regole Firestore**: punti ferita, slot usati, usi dei privilegi, dadi vita, ispirazione, condizioni, concentrazione, tiri contro la morte.
- **Consiglio**: prima la A, poi la B, in due versioni separate.
- Finché non decidi, nella scheda non ci sono pulsanti finti per queste cose.

## Che cosa manca, disegno per disegno
| Nei disegni | Oggi | Parte |
|---|---|---|
| PF attuali con − e + | si vedono solo i PF massimi | B |
| PF temporanei | non ci sono | B |
| Slot pieni e vuoti | si vede solo il totale | B |
| "Usa" su un privilegio | si legge solo il testo | B |
| Ispirazione eroica | non c'è | B |
| Condizioni e concentrazione | non ci sono | B |
| Tiri contro la morte | non ci sono | B |
| "Equipaggiato" nella Borsa | la CA usa l'armatura migliore che hai addosso | A |
| Cambiare i preparati | si vedono, non si cambiano | A |

"Tira" (Battaglia), "Sali di livello", Compagni, Tesoro, Le mie note e oggetti di Missione sono lavori a parte: qui non ci sono.

## Parte A — senza modifiche alle regole
**1. Indossato o impugnato.** Un segno `worn` nella riga dell'oggetto (`play.items.<id>.worn`).
- Le regole online controllano solo quante righe ha l'inventario (300 al massimo), non che cosa c'è dentro: il campo passa già oggi.
- Una sola armatura e un solo scudo alla volta; l'app avvisa, il DM decide.
- Personaggi già salvati: finché nessuna armatura è segnata, la CA si calcola come adesso.

**2. Cambiare gli incantesimi preparati.** Il campo c'è già (`base.spells.prepared`) e le regole lo accettano fino a 40.
- Serve una regola nuova nel motore: quando si può cambiare e quanti. Cambia da classe a classe (alcune dopo un riposo lungo, altre solo salendo di livello).
- L'app propone il cambio al momento giusto, ma non lo impedisce negli altri: decide il DM.

## Parte B — con modifica alle regole
Un solo blocco nuovo e facoltativo, `play.state`. Se non c'è, il personaggio è riposato: PF pieni, niente speso. I personaggi già salvati restano validi così come sono.

| Campo | Che cosa contiene | Limite |
|---|---|---|
| `damage` | PF persi (non i PF attuali) | 0–999 |
| `temp` | PF temporanei | 0–999 |
| `slots` | slot usati per livello, più quelli del patto | 10 voci |
| `uses` | usi spesi per privilegio, tratto o talento | 60 voci |
| `hitDice` | dadi vita spesi | 0–20 |
| `inspiration` | ispirazione eroica, sì o no | — |
| `conditions` | codici delle condizioni | 20 voci |
| `exhaustion` | livelli di indebolimento | 0–6 |
| `concentration` | codice dell'incantesimo, vuoto = nessuna | 10 caratteri |
| `deathOk`, `deathFail` | tiri contro la morte | 0–3 ciascuno |

**Perché salvare ciò che è speso e non ciò che resta.** Se il massimo cambia (sali di livello, il DM corregge un numero) il conto resta giusto da solo. E se due dispositivi tolgono PF senza rete, le differenze si sommano, come già succede per le monete.

**Che cosa farebbero i riposi.** Oggi ricaricano solo gli oggetti. I calcoli dei riposi esistono già nel motore delle regole (REG021 breve, REG022 lungo): manca solo dove salvare il risultato. Con questo blocco ricaricherebbero anche PF, slot, dadi vita e usi, con "Annulla" come adesso. È una funzione già approvata: si cambia solo con il tuo ok.

## Che cosa cambia nelle regole Firestore
Oggi le regole accettano in `play` esattamente tre campi: monete, oggetti e l'interruttore del peso. Tutto il resto viene rifiutato.
1. Accettare un quarto campo facoltativo, `state`.
2. Controllare che dentro ci siano solo i campi della tabella, con quei limiti.

**Impatto in parole semplici**
- **Chi può leggere e scrivere non cambia**: solo il proprietario del personaggio.
- **I dati esistenti restano validi**, senza conversioni.
- **Ordine obbligatorio**: prima le regole, poi il sito. Al contrario, i salvataggi della versione nuova verrebbero rifiutati.
- **Versione vecchia aperta su un altro dispositivo**: continua a funzionare. Salva solo i campi cambiati, quindi non cancella `state`.
- **Tornare indietro**: con le regole di oggi, un personaggio che ha già `state` non potrebbe più salvare monete e oggetti finché il campo non viene tolto. Prima di pubblicare si fa una copia delle regole, come le altre volte.
- **Che cosa le regole non controllano**: i codici dentro `conditions` e i numeri dentro `slots` e `uses`. Le regole non sanno scorrere gli elenchi; li controlla l'app, come già per gli incantesimi.

## Limite di Firestore da misurare
Ogni salvataggio può usare al massimo 1000 "espressioni" (i piccoli controlli delle regole). Le ultime misure sull'emulatore, nel caso peggiore, lasciano libere:

| Salvataggio | Margine misurato oggi |
|---|---|
| Creazione | circa 52 |
| Passaggio dal formato vecchio al nuovo | circa 24 |
| Modifica di tutto insieme | circa 77 |

**Stima, da verificare**: controllare `state` per intero costa fra 60 e 110 espressioni, cioè più del margine. Per questo:
- alla **creazione** e nel **passaggio di formato** `state` non è ammesso: lì costa solo poche espressioni, e un personaggio appena creato è comunque riposato;
- in una **modifica** si controlla solo se `state` è cambiato;
- i campi ci sono sempre tutti, come per la storia: un conteggio al posto di tanti "se c'è".

**Prove da fare sull'emulatore prima di decidere**
1. Le tre misure della tabella, rifatte con le regole nuove.
2. Solo `state` al massimo; `state` insieme a monete e 300 oggetti; `state` insieme a tutto `base`.
3. Rifiuti: campo sconosciuto, numeri fuori limite, testo al posto di un numero, un altro utente.
4. Personaggi senza `state`, nel formato vecchio e in quello nuovo.
5. Le prove esistenti (182 l'ultima volta) devono restare tutte verdi.

Se il margine non basta: un documento separato per lo stato di gioco. Più spazio, ma una lettura e una scrittura in più e "Annulla" più complicato. Lo terrei come riserva.

## Costi
Ogni tocco su − o + sarebbe una scrittura. Raggruppando i tocchi vicini in un solo salvataggio (come già fa la linguetta Storia) una serata resta nell'ordine di qualche centinaio di scritture per personaggio: **stima da verificare**, non misurata.

## Che cosa devi decidere
1. Va bene partire dalla **parte A**?
2. Per la **parte B**, va bene il blocco unico `play.state`, da provare prima solo sull'emulatore?
3. I **riposi** devono ricaricare anche PF, slot, dadi vita e usi?
4. A 0 PF, i **tiri contro la morte** li segni a mano (consigliato: si tira al tavolo) oppure con il D20 dell'app?
