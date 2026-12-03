# Tabella di coerenza — tappa Uniformità (02/12/2026)

Sotto-passo 1 della tappa Uniformità (branch `feat/uniformita`). **Solo documento**: nessun cambiamento all'app.
Base: codice della v0.15.0 (144 file Dart, esclusi i file generati delle traduzioni). Valori presi dal codice.
Dopo l'ok del proprietario si fanno i sotto-passi 2–7 di fila, con un report unico alla fine.

**Come leggere le tabelle**
- **Oggi**: cosa c'è nel codice adesso.
- **Proposta**: il valore unico che si userà ovunque.
- **Cambia a vista?**: "no" vuol dire identico al pixel; altrimenti c'è la differenza.
- 🔒 = **modulo approvato** (dadi, Gameplay): non si tocca senza un ok esplicito, riga per riga.

---

## A. Nuova regola: telefono, tablet e computer con le stesse misure

Regola aggiunta in CLAUDE.md: *ogni pagina si adatta a telefono, tablet e computer con le stesse misure; le misure stanno in un solo file* (`lib/core/theme/atlas_layout.dart`, da creare nel sotto-passo 4).

**Oggi**
- Le uniche soglie di larghezza sono nel carosello dei dadi (`dice_carousel_layout.dart`): 600 e 1100 px.
- Il pop-up ha la sua larghezza massima (420 px). Nessun'altra pagina ha misure per tablet o computer.
- **Problema trovato** sulla pagina di accesso del sito, già pubblicata:
  - **computer** (1440 px): l'immagine d'ingresso riempie tutto lo schermo e il riquadro di accesso finisce **sotto**, fuori vista. Bisogna scorrere per vederlo;
  - **tablet** (820 px): l'immagine prende metà schermo e il riquadro è largo quanto tutto lo schermo (campi lunghi 770 px);
  - **telefono**: va bene.

  La causa è `atlas_hero.dart`: l'immagine è larga 1,5 volte lo schermo, senza un limite in altezza.
- Le pagine delle impostazioni su computer si allargano a tutto lo schermo. Le righe diventano molto lunghe da leggere.

**Proposta di misure** (un solo file, usato da tutte le pagine)

| Misura | Telefono (< 600 px) | Tablet (600–1099 px) | Computer (≥ 1100 px) | Note |
|---|---|---|---|---|
| Soglie | — | 600 | 1100 | le stesse del carosello dei dadi, che le leggerà da qui |
| Margine laterale della pagina | 16 | 24 | 32 | |
| Larghezza massima dei moduli (accesso, registrazione, verifica email, username) | tutta | 480 | 480 | centrati |
| Larghezza massima delle pagine a elenco (impostazioni, novità, informativa, permessi) | tutta | 720 | 840 | centrate. Il testo **dentro** le card resta a tutta larghezza della card (decisione del Questionario 5) |
| Pop-up | 420 | 420 | 420 | come oggi |
| Immagine d'ingresso (accesso, registrazione) | come oggi | al massimo 40% dell'altezza | al massimo 40% dell'altezza | il riquadro di accesso si vede subito |
| Barra in basso (Home) | come oggi | come oggi | come oggi | da rivedere quando ci saranno più sezioni |

**Cambia a vista?** Sì, ma solo su tablet e computer (il telefono resta identico): moduli più stretti e centrati, immagine d'ingresso più bassa, elenchi non più larghi di 840 px.

---

## B. Superfici scure (sotto-passo 2)

Oggi ci sono 5 colori "scuri" quasi uguali (tema scuro); nel tema chiaro sono già quasi tutti bianchi.

| Ruolo oggi | Scuro | Chiaro | Dove si usa |
|---|---|---|---|
| navBar | #1B1F2A | #FFFFFF | barra in basso |
| dialogSurface | #1B1A28 | #FFFFFF | tutti i pop-up |
| panelSurface | #1C1E26 | #FFFFFF | riquadro "verifica email" |
| diceStage | #08111F | #E8F0F8 | sfondo di "Scegli il dado" |
| diceDialog | #111827 | #FFFFFF | **mai usato** |

**Proposta**: due ruoli soli.

| Nuovo ruolo | Scuro | Chiaro | Prende il posto di | Cambia a vista? |
|---|---|---|---|---|
| `raisedSurface` (superficie in rilievo) | #1B1F2A | #FFFFFF | navBar, dialogSurface, panelSurface | differenza minima (1–2 punti di colore): a occhio non si vede |
| `stage` (palco) | #08111F | #E8F0F8 | diceStage | no |
| — | — | — | diceDialog | si cancella, perché non è usato |

---

## C. Tipografia (sotto-passo 3)

Oggi `atlas_typography.dart` è **vuoto**: ci sono 17 dimensioni dei testi scritte a mano (11 valori diversi) e nessuno stile comune.

| Stile proposto | Misura | Peso | Oggi in | Cambia a vista? |
|---|---|---|---|---|
| `pageTitle` (titolo di pagina) | 28 | grassetto | intestazione fissa (impostazioni, dadi) | no |
| `cardTitle` (titolo del riquadro) | 26 | grassetto | accesso, registrazione, verifica email, "Scegli il dado" | no |
| `cardTitle` | 26 | grassetto | "Crea username" (**oggi 22**) | sì: titolo un po' più grande, come gli altri |
| `button` (pulsante) | 18 | grassetto | pulsante principale, pagina Google | no |
| `body` (testo normale) | 16 | normale | verifica email e testi | no |
| `subtitle` (sottotitolo) | 14 | normale | sottotitolo dell'intestazione | no |
| `caption` (didascalia) | 11 | normale | voci della barra in basso | no |
| 🔒 dadi | calcolati | — | `dice_theme`, selettore e prova dei dadi | non si toccano |

Il carattere Lexend (per la dislessia) continua a valere su tutti gli stili.

---

## D. Spaziature e angoli (sotto-passo 4)

**Spaziature.** I token esistono (4 · 8 · 16 · 24 · 32 · 48) e sono usati 50 volte. In 15 file ci sono però 58 numeri scritti a mano.

| Valore a mano | Volte | Proposta | Cambia a vista? |
|---|---|---|---|
| 8, 16, 24 | 26 | token sm / md / lg | no |
| 12 | 10 | **nuovo token `sm2` = 12** | no |
| 20 | 9 | lg (24) | sì: +4 px di spazio |
| 40 | 4 | xl (32) | sì: −8 px sotto i riquadri di accesso |
| 2 · 4 · 10 · 18 · 30 | 6 | xs (4) · xs · sm (8) · md (16) · xl (32) | ±2 px, non si nota |

**Angoli.** I token sono sm 8 · md 14 · lg 24.

| Valore a mano | Dove | Proposta | Cambia a vista? |
|---|---|---|---|
| 12 | riquadri di errore (accesso, registrazione) | md (14) | appena più tondi |
| 16 | voce della barra in basso | md (14) | appena meno tondi |
| 20 | riquadro "verifica email" | lg (24) | appena più tondi |
| 28 | 🔒 "Scegli il dado" | lg (24) | **da approvare a parte** (modulo dadi) |
| 18 · 24 | 🔒 `dice_selector_dialog.dart` | — | file non usato: vedi G |

---

## E. Componenti unici (sotto-passo 5)

| Cosa | Oggi | Proposta | Cambia a vista? |
|---|---|---|---|
| Riquadro di errore | rifatto a mano in 4 file (accesso, registrazione, Google, verifica email) con piccole differenze | un solo `AtlasErrorBox` | piccole differenze di angoli e spazi si allineano |
| Pagina "Crea username" | sfondo, campo e pulsante propri | sfondo Atlas, `AtlasTextField`, `AtlasPrimaryButton`, `AtlasCard` come l'accesso | sì: diventa uguale all'accesso |
| Pop-up, intestazioni fisse, card delle impostazioni, ritaglio delle immagini | già unici | restano così | no |

---

## F. File e intestazioni (sotto-passo 6)

| Cosa | Oggi | Proposta |
|---|---|---|
| File senza intestazione in italiano | 53 (di cui 29 nei dadi 🔒) | intestazione in tutti i 53. Nei dadi **solo commenti**, nessuna riga di codice cambiata |
| `register_card.dart` | 228 righe | diviso in due file (riquadro + parte dei pulsanti esterni), con lo stesso funzionamento |
| 🔒 `dice_mode_selector.dart` (222), `dice_test_section.dart` (212) | sopra 200 righe | **lasciati come sono** (modulo Gameplay approvato): da dividere nel "Riordino dadi" |

---

## G. Pulizia (sotto-passo 7)

| Cosa | Oggi | Proposta |
|---|---|---|
| File mai usati, fuori dai dadi | `app_constants.dart`, `remember_me_provider.dart`, `firebase_service.dart` | cancellati (sono nella storia di Git, si possono recuperare) |
| File vuoti o mai usati **nei dadi** 🔒 | 13 vuoti, più 9 mai usati (regole d4–d20, `dice_engine`, `dice_type_controller`, `dice_selector_dialog`) | **non si toccano ora**: si decidono nel "Riordino dadi" |
| Libreria `flutter_3d_controller` | nel `pubspec.yaml`, ma nessun file la usa | tolta |
| Descrizione nel `pubspec.yaml` | "A new Flutter project." | "AtlasLantern: personaggi e campagne di D&D 2024." |
| `image_processing.dart` | colore di sfondo del JPEG scritto come numeri | preso da `AtlasColors.background` |

---

## Da approvare (una riga di risposta basta)
1. Misure per telefono, tablet e computer (sezione A), compresi la larghezza massima degli elenchi (720/840) e l'immagine d'ingresso al 40%.
2. Superfici: 3 colori diventano uno (sezione B).
3. "Crea username": titolo da 22 a 26, e pagina uguale all'accesso (sezioni C ed E).
4. Spaziature 20→24 e 40→32; angoli 12/16→14 e 20→24 (sezione D).
5. 🔒 Angolo di "Scegli il dado" da 28 a 24: sì o no?
6. Pulizia (sezione G): cancellare i 3 file non usati e togliere `flutter_3d_controller`.

Se non arriva un ok su una riga, quella parte resta com'è oggi.
