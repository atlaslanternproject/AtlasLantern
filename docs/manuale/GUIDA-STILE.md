# Guida di stile di AtlasLantern (03/12/2026, aggiornata l'08/12/2026)

Serve a **non inventare stili nuovi**: prima di scrivere un widget si cerca qui il componente o il token giusto.
Regola d'oro: colori, misure, caratteri e testi **mai scritti a mano** nei widget.

## 1. Colori — `lib/core/theme/atlas_palette.dart`
Si usano con `context.atlas.<ruolo>`. Due tavolozze: **scura** (predefinita) e **chiara** (approvata il 02/12/2026).

| Ruolo | Per cosa |
|---|---|
| `background`, `backgroundSecondary` | sfondo a sfumatura delle pagine |
| `surface`, `raisedSurface` | card; barra di navigazione, pop-up, riquadri |
| `border` | bordi di card e campi |
| `primary`, `onPrimary` | azzurro Atlas: pulsanti, selezione; testo sopra |
| `textPrimary`, `textSecondary`, `textMuted`, `textFaint` | testi dal più forte al più leggero |
| `gold` | oro: **solo cose rare** (critico, leggendario, livello su) |
| `error`, `errorBase`, `errorStrong` | errori (solo `AtlasErrorBox` e pulsanti distruttivi) |
| `success`, `warning` | esito positivo, avviso |
| `navActive`, `diceStage`, `scrim`, `shadow` | voce di navigazione attiva, palco dei dadi, veli, ombre |
| `emblemLine`, `emblemFlame` | logo e AtlasLoader |
| `textureInk` | segni della texture (molto trasparenti) |

Accessibilità (`atlas_palette_adapt.dart`): le tavolozze per il daltonismo e l'alto contrasto cambiano **solo** i ruoli con un significato. **Un colore con significato ha sempre accanto un simbolo** (icona o scritta).
- I componenti Material (campi, interruttori, pulsanti, focus) prendono i colori da `adaptScheme` (07/12/2026): **mai** creare un `ColorScheme` a parte, altrimenti daltonismo e contrasto non arrivano.
- Pagine fuori dall'app (es. `/privacy`): colori presi dagli stessi token (`AtlasPalette.dark` e `.light` con `prefers-color-scheme`).

## 2. Caratteri — `atlas_typography.dart`
- **Alegreya**: tutti i testi. **Cinzel**: titoli (`withTitleFont`). **Lexend**: tutto, se attivo il carattere per la dislessia.
- Numeri con cifre allineate (impostate nel tema).
- Stili: `pageTitle` 28, `cardTitle` 26, `sectionTitle` 20, `optionTitle` 18, `rollResult` 42, `button` 18, `lead` 18, `body` 16, `subtitle` 14, `caption` 11.

## 3. Misure — `atlas_spacing.dart`, `atlas_radius.dart`, `atlas_layout.dart`
- Spazi: `xs` 4 · `sm` 8 · `sm2` 12 · `md` 16 · `lg` 24 · `xl` 32 · `xxl` 48.
- Angoli: `sm` 8 · `md` 14 (campi, pulsanti, voci) · `lg` 24 (riquadri grandi).
- Formati: telefono < 600 ≤ tablet < 1100 ≤ computer. Larghezze massime: moduli 480, pop-up 420.
- **Aree toccabili almeno 48×48** (`AtlasLayout.minTouchTarget`).
- Telefono e computer: stesse card, righe e icone; cambiano solo larghezze e margini.

## 4. Componenti (usare questi, mai varianti nuove)
| Serve | Componente |
|---|---|
| Pagina delle impostazioni | `SettingsSubpage` |
| Voce/riga delle impostazioni | `AtlasSettingsCard` (freccia **giù** = si espande sul posto; freccia **destra** = apre una sottopagina; nessuna freccia = solo informazione; clessidra = in arrivo) |
| Scelta tra opzioni | `SettingsOptionTile` (spunta sulla scelta attiva) |
| Pop-up | `AtlasPopup` + `showAtlasMessage` / `showAtlasConfirm` |
| Errore | `AtlasErrorBox` (perché, cosa fare, codice) |
| Funzione non pronta | `comingSoon: true` / `showComingSoon` |
| Attesa | `AtlasLoader` |
| Sfondo | `AtlasBackground` (con la texture scelta) |
| Pulsante principale | `AtlasPrimaryButton` |
| Campi | `AtlasTextField`, `AtlasPasswordField` |
| Risultato di un tiro | `DiceRollResultView` (dettaglio "14 + 5 = 19" sempre visibile) |
| Tiro di dado | `rollDice` (unico per tutta l'app) |
| Logo | `AtlasBrand` |
| Anteprima con Conferma/Annulla | `AppearanceDraftMixin` + `AppearanceDraftPreview` + `AppearanceDraftActions` |
| Interruttore per tipo con "Prova" | `FeedbackSettingsPage` (Vibrazione e Suoni) |
| Loghi di Google e Discord | `AtlasBrandLogo` + `AtlasBrandLogos` (mai ricolorati) |
| Testo grande sopra un disegno | `AtlasText.<stile>` + `TextScaler` (mai `fontSize:` a mano, c'è un test) |

## 5. Icone
- Icone del proprietario: `AtlasIcons` (`lib/core/widgets/icons/atlas_icon.dart`), file in `assets/icons/`. Se una manca si usa l'icona Material più vicina e la si segnala nel report.
- Ogni riga ha la sua icona. Icone dei 391 incantesimi: `SpellIcon`.
- Ogni `IconButton` ha un `tooltip` (etichetta per i lettori di schermo; c'è un test che lo controlla).
- **Loghi di altri servizi** (Google, Discord): solo i file ufficiali dei loro kit del marchio, in `AtlasBrandLogos`, mai ricolorati né deformati; la G di Google sta sul suo quadrato chiaro.
- Le PNG nuove del proprietario vanno in `assets/icons/ui/` (96×96, bianche) + una costante in `AtlasIcons`.

## 6. Animazioni
- Tutte rispettano **Riduci animazioni** (`MediaQuery.disableAnimationsOf(context)`: scelta in Aspetto **o** del dispositivo).
- Brevi (≤ 1–2 s) e saltabili. Tiro: 0,7 s; critico = bagliore oro, fallimento = scossa.

## 7. Testi
- Sempre in `lib/l10n/app_it.arb` e `app_en.arb` (l'inglese è il file di riferimento). Tono fantasy leggero, errori chiari.
- Le FAQ si aggiornano a ogni tappa.
- Testi che servono anche fuori dall'app (informativa su `/privacy`): restano nei file di traduzione; la pagina si **genera** (`PRIVACY_UPDATE=1 flutter test test/privacy_web_page_test.dart`), mai a mano.

## 8. Dati delle scelte
- Preferenze **sull'account** (lingua, aspetto, accessibilità, gameplay, avvisi, modalità di tiro): `account_preferences_sync.dart`, 1 lettura all'accesso e 1 scrittura dopo 2 s.
- Solo **sul dispositivo**: navigazione, vibrazione, suoni, cache, storico dei tiri.
- Una preferenza nuova: decidere prima dove va e aggiungerla in `AccountPreferences` se va sull'account.

## 9. Prototipi
- Vanno solo in **Modalità sviluppatore**, in una cartella `prototype/`, senza cambiare le funzioni approvate; ogni prototipo ha un documento in `docs/decisioni/` con opzioni, pro e contro.
