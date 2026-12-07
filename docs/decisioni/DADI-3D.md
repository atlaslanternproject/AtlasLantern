# Dadi 3D su tutto lo schermo: scelta della strada (07/12/2026)

Richiesta del 04/12: dadi 3D che rotolano su tutto lo schermo, rispettando "Riduci
animazioni". Due strade possibili. Il prototipo della (b) è in **Impostazioni >
Informazioni > Modalità sviluppatore > Prototipo: dadi 3D disegnati** (d6 e d20).
Il lancio normale dell'app NON è cambiato.

## (a) File .glb (quelli di oggi) + motore fisico
Come oggi: `model_viewer_plus` mostra i modelli `assets/models/dice/*.glb`.
- Pro: modelli già pronti e belli (materiali, luci realistiche); stessi file su tutte
  le piattaforme.
- Contro:
  - `model_viewer` è una pagina web dentro l'app: non può far "fermare" il dado su una
    faccia scelta né farlo rimbalzare sullo schermo; servirebbe un motore 3D vero
    (es. three.js + cannon.js sul web, un altro su Android) = due tecnologie diverse;
  - bisogna sapere, per ogni modello, quale faccia porta quale numero (dati da
    ricavare a mano dai .glb);
  - più pesante: caricamento dei modelli, memoria, batteria sui telefoni modesti;
  - nuove librerie (regola: "nessuna dipendenza senza motivo").

## (b) Dadi disegnati nel codice (prototipo)
`lib/core/dice/prototype/`: forme calcolate (cubo, icosaedro), fisica semplice
(lancio da un lato, rimbalzi sui bordi, attrito), poi il dado si posa con la faccia del
risultato verso chi guarda. Il risultato lo decide sempre `DiceService` (le regole).
- Pro:
  - nessuna libreria nuova, stesso codice su sito, Android, Windows;
  - il dado si ferma SEMPRE sul numero giusto (provato con 40 lanci per dado nei test);
  - leggero e veloce; colori dai token del tema (scuro, chiaro, daltonismo);
  - "Riduci animazioni": dado subito fermo; lettori di schermo: "d20: 17";
  - facile da estendere: d4, d8, d10, d12 sono altre forme da calcolare.
- Contro:
  - aspetto più semplice dei .glb (facce piatte, niente materiali realistici);
  - la fisica è "finta" (non c'è un tavolo 3D vero, né urti fra più dadi): per ora
    un dado alla volta;
  - i numeri sulle facce sono dritti (non ruotano con la faccia).

## Consiglio
**(b)**, perché fa esattamente ciò che serve al tavolo (vedere chiaramente il numero,
in modo veloce, uguale ovunque) senza librerie nuove, ed è già provato dai test. I
.glb restano per la scelta del dado (Gameplay), dove servono solo a girare.

Prossimi passi, SOLO dopo l'ok del proprietario sul prototipo:
1. altre forme (d4, d8, d10, d12) e più dadi insieme (es. 2d6, vantaggio = 2d20);
2. numeri orientati sulle facce, bordo più chiaro nel tema chiaro;
3. collegarlo al lancio vero come terza scelta di "Animazione dei dadi" (3D, 2D veloce,
   3D disegnato), senza togliere quelle di oggi.
