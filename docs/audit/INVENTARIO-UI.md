# Inventario interfaccia — 24/11/2026

Base: codice del branch `main` (`d3cd794`). Valori presi dal codice. Solo lettura, nulla è stato modificato.

## Token del tema esistenti (`lib/core/theme`)
| Token | Valore | Note |
|---|---|---|
| AtlasColors.background | #071321 | = palette mockup "Background primary" |
| AtlasColors.backgroundSecondary | #092551 | mockup dice #092E51: leggera differenza |
| AtlasColors.primary | #4BA0EE | = mockup "Primary 500" |
| AtlasColors.card | bianco 3% (#08FFFFFF) | |
| AtlasColors.border | bianco 13% (#22FFFFFF) | |
| AtlasColors.success / error | #3DBE6C / #E25555 | mockup: #22C55E / #EF4444 |
| AtlasSpacing | 4 · 8 · 16 · 24 · 32 · 48 | usato in pochi file |
| AtlasRadius | 8 · 14 · 24 | |
| Tipografia | — | file vuoto: nessuno stile di testo comune |
| Oro | — | non esiste come token |
Tema Material 3 scuro generato dal colore primario (`ColorScheme.fromSeed`).

## Componenti condivisi esistenti (da riusare)
| Componente | File | Usato in |
|---|---|---|
| AtlasPrimaryButton | core/widgets/buttons | login, registrazione, verifica email, pulsanti Google/Discord |
| AtlasGoogleButton / AtlasDiscordButton | core/widgets/buttons | login, registrazione |
| AtlasCard | core/widgets/cards | login, registrazione, sezioni impostazioni |
| AtlasDivider | core/widgets/common | login, registrazione |
| AtlasTextField / AtlasPasswordField | core/widgets/inputs | login, registrazione |
| AtlasBackground | core/widgets/layout | 7 pagine |
| AtlasHero (logo/intestazione) | core/widgets/layout | accesso, registrazione, verifica email |
| AtlasBottomBar + AtlasNavItem | core/widgets/navigation | Home |
| AtlasSettingsHeader | core/widgets/navigation | pagine gameplay |
| SettingsSection / SettingsTitle | features/settings/presentation/widgets | impostazioni (nota: la classe `SettingsTitle` sta nel file `settings_tile.dart`) |

## Pulsanti e controlli
- Pulsanti: AtlasPrimaryButton + 7 file con `ElevatedButton` diretto (username, selettore dadi, test dadi, gameplay, Google, logout) + `TextButton` in 4 file + `OutlinedButton` nel logout → **3 stili di pulsante diversi**.
- Campi di testo: componenti Atlas in login/registrazione, ma `TextField` diretto in creazione username e test dadi.
- Selettori: modalità dadi (manuale/automatico) fatta a mano; nessun interruttore (Switch) né selettore standard.
- Filtri, editor, schede: nessuno ancora.

## Popup
| Dove | Tipo |
|---|---|
| Login: recupero password | `AlertDialog` + `SnackBar` |
| Logout | dialogo personalizzato (colori propri) |
| Test dadi | dialogo per inserimento manuale |
| `DiceSelectorDialog` | esiste ma NON è usato (sostituito da `DiceSelectorPage`) |
→ **3 stili di popup diversi**, nessun componente comune.

## Navigazione
- Barra in basso: Home · Personaggi · Campagne · Compendio · Impostazioni (decisione: "Altro" = Impostazioni).
- Due sistemi misti: `go_router` (`context.push`) e `Navigator.push` (selettore dadi).
- Pagine doppie: `GameplayPage` (non usata) e `GameplaySettingsPage`.

## Colori scritti a mano (fuori dal tema): 29 valori in 9 file
Più usati: oro #D4AF37 (6 volte, dadi), #4BA0EE (2, = primario già nel tema). Altri: barra in basso #1B1F2A, sfondi dialoghi #1C1E26 / #1B1A28 / #111827 / #14233C / #08111F, azzurri #61B8FF / #6E9FC4 / #B9DDF2 / #DDE8F4 / #F4FCFF, oro chiaro #FFE8A3 / scuro #8A6418, grigio #8A909A, ombre nere semitrasparenti.
File: `atlas_bottom_bar`, `verify_email_page`, `logout_button`, `dice_test_section`, `dice_shadow`, `dice_colors`, `dice_selector_page`, `dice_selector_dialog`, `dice_visual`.
In più 71 usi di colori standard (`Colors.white`, `white54`…).

## Dimensioni scritte a mano
- Testo: 10 grandezze diverse (11, 14, 16, 18, 20, 22, 26, 28, 30, 32), nessuno stile comune.
- Raggi degli angoli: 12, 16, 18, 20, 24, 28 (i token sono 8/14/24).
- Spazi verticali: soprattutto 12, 16, 20, 24, 40 scritti a mano; i token spaziatura sono usati in pochi file.

## Testi scritti nel codice
~55 frasi in italiano direttamente nei widget (es. "Impostazioni", "Lancio dei dadi", "Accedi con Discord"). Nessun file di traduzione.

## Confronto app attuale / mockup / proposta
| Elemento | App attuale | Mockup | Proposta |
|---|---|---|---|
| Sfondo | #071321 | #071321 | invariato |
| Colore primario | #4BA0EE | #4BA0EE | invariato |
| Oro | solo sui dadi, a mano | assente | token `gold` per accenti, rarità, critici |
| Tipografia | nessuna | serif nei titoli | da provare, poi token |
| Barra in basso | 5 voci, sfondo #1B1F2A | varie versioni | 5 voci attuali, colori dal tema |
| Impostazioni | lista a sezioni + 1 sottopagina | sottopagine con frecce | lista unica inline (tua preferenza) |
| Popup | 3 stili | — | un solo componente popup |
| Pulsanti | 3 stili | primario pieno blu | AtlasPrimaryButton + 1 secondario |

## Componenti condivisi che servirebbero (15 righe)
1. `AtlasTypography`: stili di testo unici (titolo, sottotitolo, corpo, etichetta).
2. Token `gold`, `surface`, `surfaceHover`, `textSecondary`, `textDisabled` in AtlasColors (dalla palette).
3. `AtlasSecondaryButton` e `AtlasTextButton` per sostituire ElevatedButton/TextButton/OutlinedButton sparsi.
4. `AtlasDialog`: un solo popup per conferme, inserimenti e avvisi (logout, recupero password, tiro manuale).
5. `AtlasSnackbar`/avviso breve unico.
6. `AtlasSwitchTile` e `AtlasChoiceTile` per impostazioni inline (niente sottopagine).
7. `AtlasSectionHeader` comune (oggi SettingsSection + AtlasSettingsHeader).
8. `AtlasPageScaffold`: sfondo + area sicura + titolo, per tutte le pagine.
9. `AtlasEntryCard`: card "stile carta da gioco" per le voci del compendio.
10. `AtlasFilterPanel`: filtri del compendio (riferimento Duel Links/mockup Filtri).
11. `AtlasStatTile`: riquadro caratteristica/valore (FOR 8 −1).
12. `AtlasProgressBar`: PF, esperienza.
13. `AtlasChip`/tag: condizioni, scuole, rarità.
14. `AtlasEmptyState` e segnaposto immagine (illustrazioni mancanti).
15. Un unico sistema di navigazione (go_router) per tutte le pagine.
