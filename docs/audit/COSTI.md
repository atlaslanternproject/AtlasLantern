# Costi e servizi esterni — 24/11/2026

Limite deciso: piano Blaze, uso dell'app entro **5 €/mese**, con avviso di spesa da impostare nella console Google Cloud (DA FARE quando si attiva Blaze).

## Servizi esterni usati oggi
| Servizio | Uso | Costo previsto |
|---|---|---|
| Firebase Authentication (email, Google) | accesso | gratuito ai volumi previsti (DA VERIFICARE se si aggiunge l'SMS: a pagamento) |
| Cloud Firestore | profilo giocatore, username | quota gratuita giornaliera ampia per un gruppo di amici |
| Google Sign-In | accesso con Google | gratuito |
| Nessun altro servizio (niente AI, niente API a pagamento) | | |

## Letture/scritture Firestore per utente
| Momento | Operazioni |
|---|---|
| Avvio app / ogni cambio pagina | **1 lettura** di `players/{uid}` (router) ← da ridurre |
| Login con username | 1 lettura (ricerca email) |
| Login Google | 1 lettura (profilo esiste?) |
| Creazione username | 1 lettura + 2 scritture |
| Ascoltatori in tempo reale su Firestore | nessuno (solo lo stato di accesso di Firebase Auth, gratuito) |

Stima oggi: poche decine di letture per utente al giorno → **≈ 0 €**.

## Servizi previsti (da dichiarare qui prima di usarli)
| Servizio | Per cosa | Note costi |
|---|---|---|
| Firebase Hosting | sito web | quota gratuita: 10 GB spazio, 360 MB/giorno di traffico (DA VERIFICARE i valori attuali) |
| Cloud Storage | ritratti, immagini profilo, mappe | richiede Blaze; da limitare dimensione e formato delle immagini |
| Cloud Functions | login Discord, inviti | richiede Blaze; poche chiamate, quota gratuita |
| Firestore (personaggi, campagne) | dati personali | attenzione agli ascoltatori in tempo reale nelle campagne (v2) |
| Login Apple | rimandato | abbonamento Apple Developer annuale |

## Regole
- Nessuna chiamata esterna dentro cicli o per ogni elemento di una lista.
- Il catalogo (compendio) è locale nell'app: zero letture online per consultarlo.
- Ogni nuovo servizio va aggiunto a questa tabella con limiti e termini d'uso prima di essere usato.
