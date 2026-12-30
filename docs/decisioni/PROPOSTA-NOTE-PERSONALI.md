# Proposta: note personali sulle voci del compendio (29/12/2026) — SOLO PROPOSTA

Richiesta: Parte 8 del prompt "Compendio al 100%". Le note si salvano sull'account e servono
regole Firestore nuove: **niente codice e niente regole finché Yato non dice ok**.

## Cosa farebbe
- Sotto la carta aperta, un riquadro "La mia nota" (testo libero scritto dal giocatore, massimo 1.000 caratteri).
- La nota la vede solo chi l'ha scritta. Niente note condivise con il gruppo (verrebbero con le campagne).
- Ospite: niente note (come i Preferiti, chiede l'accesso).
- Offline: la nota si scrive anche senza rete e si salva appena torna (Firestore lo fa già da solo).
- È un testo del giocatore, scritto a mano: nessun testo dell'app, quindi non tocca il roleplaying.

## Dove si salva (due strade)
| Strada | Pro | Contro |
|---|---|---|
| **A. Un documento per voce**: `players/{uid}/notes/{entryId}` con `text` e `updatedAt` | Una nota cambia senza riscrivere le altre; nessun limite pratico al numero di note | Regola nuova da scrivere e provare sull'emulatore |
| B. Dentro `players/{uid}/settings/preferences` | Nessuna regola nuova | Quel documento ha un massimo di 40 voci e pochi KB: con molte note si riempie |

**Consiglio: A.**

## Regola Firestore proposta (strada A, DA PROVARE sull'emulatore prima di pubblicarla)
```
match /players/{uid}/notes/{entryId} {
  allow read, delete: if signedIn() && request.auth.uid == uid;
  allow create, update: if signedIn() && request.auth.uid == uid
    && entryId.size() <= 12
    && request.resource.data.keys().hasOnly(['text', 'updatedAt'])
    && request.resource.data.text is string
    && request.resource.data.text.size() <= 1000
    && request.resource.data.updatedAt == request.time;
}
```
Impatto: tocca solo la parte nuova `notes`; le altre regole non cambiano. Anche la funzione
`cleanupDeletedUser` dovrebbe cancellare le note quando l'account si elimina (oggi cancella le
cartelle che conosce: andrebbe aggiunta `notes`).

## Costi
Una lettura per nota aperta e una scrittura per salvataggio (con 1 secondo di attesa dopo
l'ultima lettera, non a ogni tasto). Con il gruppo resta molto sotto il limite gratuito.

## Cosa serve da Yato
1. Ok sulla strada (A o B).
2. Ok a provare e pubblicare la regola e a cambiare `cleanupDeletedUser`.
