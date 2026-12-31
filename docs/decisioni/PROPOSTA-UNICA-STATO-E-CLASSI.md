# PROPOSTA UNICA — Stato di gioco, incantesimi per classe e multiclasse (31/12/2026) — DA DECIDERE

Riunisce e **sostituisce** la parte B di `PROPOSTA-STATO-DI-GIOCO.md`, così le regole Firestore cambiano **una volta sola**. Per ora è solo un progetto: nessuna regola scritta, niente di pubblicato. I numeri segnati "stima" si misurano sull'emulatore.

## In breve
- Quattro aggiunte ai dati, tutte **facoltative**: stato di gioco, incantesimi delle altre classi, più di una classe, compagni.
- I personaggi di oggi restano validi **senza conversioni**. Chi può leggere e scrivere **non cambia**: solo il proprietario.
- La multiclasse si fa per ultima, ma il suo posto nei dati si prepara adesso.

## 1. Stato di gioco: `play.state`
Se manca, il personaggio è riposato. **Ogni campo è facoltativo** (manca = 0, no o niente): così due dispositivi senza rete scrivono ognuno solo ciò che cambia e il primo salvataggio non cancella quello dell'altro.

| Campo | Contiene | Controllo online |
|---|---|---|
| `damage` | PF persi | intero, da −999 a 999 |
| `temp` | PF temporanei | intero, 0–999 |
| `slots` | slot spesi: chiavi `1`…`9` e `pact` | al massimo 10 voci |
| `hitDice` | Dadi Vita spesi **per classe** (codice della classe) | al massimo 4 voci |
| `uses` | usi spesi di privilegi, tratti, talenti e incantesimi gratuiti | al massimo 60 voci |
| `inspiration` | ispirazione eroica | sì o no |
| `conditions` | condizioni per codice, con la durata scritta a mano (una mappa: due dispositivi ne aggiungono due diverse senza cancellarsi) | al massimo 20 voci |
| `exhaustion` | indebolimento | 0–6 |
| `concentration` | codice dell'incantesimo, vuoto = nessuna | testo, 10 caratteri |
| `deathOk`, `deathFail` | tiri contro la morte | 0–3 ciascuno |

Scelte fatte pensando a dopo:
- **Si salva ciò che è speso, non ciò che resta**: se sali di livello o il DM corregge un numero, il conto resta giusto.
- **`damage` può scendere sotto zero online**: se due dispositivi senza rete curano entrambi, le differenze si sommano e si può passare lo zero. L'app lo legge come 0; con un limite a 0 il salvataggio verrebbe rifiutato.
- **Patto separato dagli altri slot** e **Dadi Vita per classe**: un Warlock 5 / Mago 1 ha slot di due tipi e dadi d8 e d6. La proposta di prima aveva un solo numero per i Dadi Vita: con la multiclasse sarebbe servito un secondo cambio delle regole.
- **PF massimi, CA, numero di slot e di usi non si salvano**: li calcola la scheda, come oggi.

## 2. Incantesimi: di quale classe sono
Oggi c'è un elenco solo per personaggio (`base.spells`: trucchetti, preparati, libro). Con due classi non si saprebbe più di chi sono, quindi neanche la CD e il massimo.

| Strada | Pro | Contro |
|---|---|---|
| **A (consigliata)**: l'elenco di oggi resta della prima classe; le altre hanno il loro in `base.spells.more` | niente conversioni; lo stesso incantesimo può stare in due classi; costa poco nei controlli | la prima classe sta in un posto diverso dalle altre |
| B: ogni classe tiene i suoi incantesimi dentro di sé | più ordinato | conversione di tutti i personaggi; un'app vecchia ancora aperta non li vedrebbe più |

In più, `base.spells.extra`: codici **che non contano nel massimo** (per esempio un dono del DM). Oggi un incantesimo aggiunto a mano conta sempre.

## 3. Più di una classe
- Le regole oggi accettano **una** classe. Proposta: **fino a 4**. Le regole di D&D non mettono un massimo, ma ogni classe in più costa controlli online.
- Creazione e passaggio dal formato vecchio restano a **una** classe: un personaggio nasce al 1º livello. Le altre arrivano solo salendo di livello.
- Il totale di 20 livelli lo controlla l'app, che avvisa come sempre.
- I livelli di PF, le scelte e la sottoclasse sono già dentro ogni classe: qui non cambia niente.

## 4. Compagni e famigli: `play.companions`
Solo il posto: una raccolta di **al massimo 10**, facoltativa. Il contenuto si decide quando arriviamo a quel punto e lo controlla l'app. Se non lo prepariamo ora, servirà un secondo cambio delle regole.

## Che cosa si può fare senza toccare le regole
- Armatura e scudo **indossati** (`play.items.<id>.worn`): il campo passa già.
- **Cambiare i preparati**: il campo c'è già.
- Pulsanti **"Tira"** della Battaglia: non salvano niente.

## Che cosa succede quando si cambiano le regole
1. **Ordine**: prima le regole, poi il sito. Al contrario i salvataggi nuovi verrebbero rifiutati.
2. **App vecchia ancora aperta**: continua a funzionare e non cancella i campi nuovi, perché salva solo ciò che cambia. Un personaggio con due classi però lì si vedrebbe con una sola: per questo la multiclasse si accende solo dopo.
3. **Tornare indietro**: le regole di prima rifiuterebbero monete e oggetti di chi ha già `state`. Quindi: copia delle regole di oggi, e in caso di problemi si corregge in avanti invece di tornare indietro.
4. **Che cosa le regole non controllano**: i codici e i numeri dentro gli elenchi (`slots`, `uses`, `conditions`, `more`, compagni). Li controlla l'app, come già per gli incantesimi. Il rischio riguarda solo i dati di chi scrive: nessun altro li legge.

## Il limite da misurare
Ogni salvataggio può usare al massimo 1000 "espressioni" (i piccoli controlli delle regole).

| Salvataggio | Margine di oggi | Con la proposta |
|---|---|---|
| Creazione | circa 52 | `state`, `more` e compagni non ammessi, una classe: poche espressioni in più |
| Formato vecchio → nuovo | circa 24 | come sopra; è il punto più stretto |
| Modifica di tutto insieme | circa 77 | qui pesano `state` (stima 60–110) e le classi in più (stima 20–40 ciascuna) |

Se la modifica di tutto insieme non ci sta, nell'ordine: controlli più leggeri sulle classi dopo la prima; poi l'app salva scheda e stato in due scritture separate (nell'uso normale è già così). Ultima riserva: un documento a parte per lo stato.

**Prove sull'emulatore prima di proporre la pubblicazione**: le tre misure; `state` al massimo da solo, con 300 oggetti e con tutta la base; quattro classi al 20º livello totale; rifiuto di campi sconosciuti, numeri fuori limite e altri utenti; personaggi senza campi nuovi nei due formati; tutte le prove di oggi ancora verdi.

## Esito sull'emulatore (31/12/2026): regole scritte e provate, NON pubblicate
Prove: **261 su 261** (di cui 79 nuove) e, con le regole di riserva, 214 su 214. Si rilanciano con `npm test`, `npm run riserva`, `npm run misura` in `test/firestore_rules`.

Margine misurato (espressioni ancora libere su 1000, a passi di 4):

| Salvataggio al massimo di tutto | Online oggi | Regole nuove | Riserva |
|---|---|---|---|
| Creazione | 48 | **140** | 68 |
| Formato vecchio → nuovo, con la borsa | 24 | **108** | 44 |
| Modifica di tutta la base (una classe) e della borsa | 16 | **56** | 40 |
| Solo stato di gioco | non ammesso | **672** | 796 |
| Stato e 300 oggetti | non ammesso | **580** | 796 |
| Salita con quattro classi, incantesimi, talenti, punteggi e stato | non ammesso | **68** | 384 |
| Tutta la base con quattro classi in una scrittura sola | non ammesso | **non passa** | 148 |

- L'ultima riga non capita: l'app scrive solo i campi cambiati e una classe nuova arriva salendo di livello. Se un giorno servisse, si divide in due scritture.
- Il margine è cresciuto perché tre controlli sono scritti più corti: monete, "campo cambiato e presente", codice/livello/sottoclasse in un controllo solo. Unica differenza: il codice della classe non può più essere vuoto né contenere "/".
- **Una prova di prima è cambiata apposta**: la 103 rifiutava due classi in una modifica, ora le accetta. Alla creazione restano rifiutate (158e).
- **Personaggi ancora nel formato vecchio**: il passaggio e lo stato di gioco vanno in due scritture separate, in quest'ordine (prove 148m e 148n).
- **Tornare indietro**: `test/firestore_rules/riserva.rules` = regole online oggi più il minimo per accettare i campi nuovi senza guardarci dentro.

## Costi
I tocchi vicini su − e + si raggruppano in un solo salvataggio, come nella linguetta Storia. Stima, da verificare: poche centinaia di scritture per personaggio a serata.

## Ordine dei lavori
1. Senza regole: armatura indossata, cambio dei preparati, Battaglia con "Tira".
2. Regole nuove, solo sull'emulatore, con misure e confronto da rileggere.
3. PF, temporanei, slot, "Lancia", usi, ispirazione, condizioni, concentrazione, morte, riposi: provati sull'emulatore e tenuti spenti sul sito finché le regole non sono pubblicate.
4. Pubblicazione delle regole, poi del sito, ognuna con l'ok di Yato.
5. Compagni, e per ultima la multiclasse, senza altri cambi alle regole.

## Che cosa deve decidere Yato
1. **Un cambio solo** con tutte e quattro le aggiunte? *Consiglio: sì.*
2. **Incantesimi che non contano nel massimo** (doni del DM)? *Consiglio: sì.*
3. **Massimo 4 classi** per personaggio? *Consiglio: sì.*
4. I **riposi** ricaricano anche PF, slot, Dadi Vita e usi, come nei disegni? È una funzione già approvata che cambia comportamento. *Consiglio: sì, sempre con "Annulla".*

I disegni rispondono già alla domanda sui tiri contro la morte: si segnano a mano oppure si tocca "Tira il d20".
