# Differenze dai disegni

Confronto tra le pagine dell'app e i disegni della cartella `mockup_2026-12-28/04_taverna` (fuori dal repository), fatto il 31/12/2026 sulla v0.133.0, foto accanto al disegno. **T** = telefono, **PC** = computer.
Stato: **corretta** · **aperta** (si può fare) · **scelta** (diversa di proposito: va bene così?) · **manca la funzione** · **spenta** (pronta, aspetta le regole Firestore).

## Tutte le pagine
| Dove | Che cosa cambia rispetto al disegno | Stato e perché |
|---|---|---|
| T e PC | Freccia indietro senza riquadro | aperta: è la testata comune, cambia ovunque |
| T e PC | Titoli delle finestre in Alegreya e pulsanti a pillola in fila; nel disegno Cinzel e pulsanti larghi | aperta: è la finestra comune, già approvata; serve un ok perché cambia in tutta l'app |
| T e PC | Icona "?" (guida di Lucien) in più | scelta: funzione approvata dopo i disegni |
| T e PC | Pulsante principale con testo più piccolo e oro/azzurro poco diversi | aperta: colori dei temi |

## Taverna
| Pagina | Dove | Differenza | Stato e perché |
|---|---|---|---|
| Elenco | T e PC | Righe con "Forza 10 · Media"; nel disegno ritratto, specie, classe, PF | corretta |
| Elenco | T e PC | "Nuovo" accanto al titolo, conteggio sotto; due colonne sul PC | corretta |
| Elenco | T e PC | Barra dei PF e "13/31" | spenta: per ora solo i PF massimi |
| Elenco | T e PC | "Hai un personaggio salvato in un file?", Cestino | manca la funzione |
| Vuota | T e PC | Lucien grande, frase, due pulsanti | corretta (Lucien saluta, nel disegno è serio) |

## Scheda
| Pagina | Dove | Differenza | Stato e perché |
|---|---|---|---|
| Testata | T e PC | Pillola unica Esplora/Battaglia, ingranaggio nel riquadro, freccia dorata | corretta |
| Testata | PC | Ritratto più grande, "Sali di livello" scritto | corretta |
| Testata | T e PC | PF attuali e temporanei con − e +, ispirazione | spenta |
| Scheda | T e PC | Modificatori azzurri con il segno, "+0" | corretta |
| Scheda | T e PC | "È l'alba" in più accanto ai riposi | scelta: serve agli oggetti che tornano all'alba |
| Scheda | T e PC | Riposi che ridanno PF, slot e usi | spenta |
| Linguette | T e PC | "Compagni" | manca la funzione: scelte in `decisioni/PROPOSTA-COMPAGNI.md` |
| Abilità | PC | Elenco su due colonne con linee | corretta |
| Abilità | T e PC | Tocco = tira, tocco lungo = perché; nell'app il tocco apre il perché, con "Tira" dentro | scelta: più facile da scoprire |
| Abilità | T e PC | Riga "Torna alla scheda" | scelta: senza, si esce solo toccando la linguetta |
| Battaglia | PC | Attacchi in riquadri, dado in alto a destra | corretta |
| Battaglia | T | Attacchi su una riga compatta | corretta |
| Battaglia | T e PC | Condizioni, concentrazione, tiri contro la morte | spenta |
| Magia | T e PC | Slot del patto viola, "Cambia" accanto a "Preparati" | corretta |
| Magia | T | Riquadro "CD / attacco" in più | scelta: nel disegno c'è solo sul PC |
| Magia | T e PC | "Lancia" sulla riga; nell'app è nella carta aperta | aperta (e spenta) |
| Prepara | T e PC | Incantesimi per livello; nel disegno elenco unico | scelta: con molti incantesimi si trova prima |
| Provenienza | T | Etichette sopra al testo; nel disegno due colonne | aperta, piccola |
| Borsa | T e PC | CA e danni a destra, "Usa" sulle pozioni | corretta |
| Borsa | T e PC | Filtri "Equipaggiato, Consumabili, Zaino, Missione"; nell'app "Tutto, Addosso, Consumabili, Contenitori" | aperta: "Missione" non esiste nei dati |
| Borsa | T e PC | Rarità e sintonia dell'oggetto sulla riga | aperta: la sintonia non si salva ancora |
| Borsa | T e PC | Monete arrotondate ("96 mo") | scelta: l'app mostra il totale vero |
| Privilegi | T e PC | Una colonna, riquadri del disegno | corretta |
| Privilegi | T e PC | Usi rimasti e "Usa" | spenta |
| Storia | T e PC | Suggerimenti "[scrivi]" nelle caselle vuote; caselle più basse | aperta |
| Storia | T e PC | "Tesoro" e "Le mie note" | manca il dato: servono campi e regole nuove |
| Menu | T e PC | "Scheda in PDF" | corretto (v0.134.0) |
| Scheda in PDF | T e PC | I nomi delle scelte non hanno "Pagina 1, 2…" | voluto: il numero cambia se togli un foglio, sta sotto l'anteprima |
| Scheda in PDF | T e PC | "Dadi Vita", punti ferita attuali e slot sono da segnare a mano | voluto: è carta, e lo stato di gioco è ancora spento |
| Scheda in PDF | T e PC | Il testo del PDF non si può selezionare | aperto: ogni foglio è un'immagine, così è uguale ovunque e senza librerie in più |
| Scheda in PDF | T | Nell'app Android il file non si salva: si scarica dal sito | aperto: serve un componente in più |
| Scheda in PDF | T e PC | Testi lunghissimi: carattere più piccolo, poi "…" | voluto: il riquadro sulla carta non cresce |
| Menu | T e PC | Condividi, Versioni precedenti, Porta in una campagna | manca la funzione |
| Menu | T e PC | "Rivedi la guida" in più; voci in riquadri invece che con linee | scelta |
| Perché | T | Scudo con il numero disegnato | aperta, piccola |

## Finestre
| Pagina | Dove | Differenza | Stato e perché |
|---|---|---|---|
| Usa | T e PC | Dadi disegnati nel risultato; l'app scrive il totale | aperta |
| Monete | T e PC | Finestra; nell'app si apre sotto i tre riquadri, con mp/mo/me/ma/mr | scelta: borsa già approvata |
| Sposta | T e PC | Elenco con il peso di ogni posto; nell'app etichette | aperta |
| Sposta | T e PC | "Borsa del gruppo", "A un compagno" | manca la funzione (campagne) |
| Aggiungi alla borsa | T e PC | Pagina con ricerca; nell'app si va in Biblioteca | aperta: i prezzi ci sono già |
| Oggetto personale | T e PC | Descrizione, valore, cariche; l'app chiede nome, peso, quantità, posto | aperta: servono campi nuovi |
| Elimina | T e PC | Cestino di 30 giorni | manca la funzione: l'app avvisa che è definitivo |
| Condividi, Versioni, Conflitto | T e PC | Pagine intere | manca la funzione |

## Salire di livello
| Pagina | Dove | Differenza | Stato e perché |
|---|---|---|---|
| Titolo | T | Andava su due righe | corretta |
| Classe | T e PC | "Una classe nuova" | manca la funzione: multiclasse, per ultima |
| Classe | T e PC | "Il DM ha dato il traguardo" | manca la funzione (campagne) |
| Punti ferita | T | Media / Tira in due riquadri invece che in un selettore; barra verde | aperta, piccola |
| Novità | T e PC | Carte colorate per scuola; nell'app carte uguali alla creazione, con ricerca | scelta: stesso componente |
| Fine | T e PC | "Annulla la salita" in più | scelta |

## Creazione (già approvata: non toccata)
| Pagina | Dove | Differenza | Stato e perché |
|---|---|---|---|
| Background, Specie | T e PC | Più lunghe: tutte le scelte vere (talento, abilità, trucchetti) | scelta: servono per un personaggio completo |
| Equipaggiamento | T e PC | Due scelte, classe e background; nel disegno una | scelta: è la regola 2024 |
| Incantesimi | T e PC | "Mostra tutti e cerca" | scelta: gli incantesimi sono molti |
| Aspetto | T e PC | "Componi lo sprite a pezzi (in arrivo)" | manca la funzione: prima si valuta con Yato |
| Classe | T e PC | "Impegno alto" | aperta: manca il dato |
| Personaggio casuale | T e PC | Livello di partenza da 1 a 5 e "Nome" | aperta: oggi solo 1º livello, nome nel riepilogo |
| Personaggio pronto | T e PC | "Cosa porta con sé" completo invece di tre righe | scelta |
