# Report — Tappa Impostazioni + Localizzazione (01–02/12/2026)

Branch `feat/impostazioni-localizzazione` (su GitHub, **non** unito in `main`). Sito: https://atlaslantern.web.app — versione **0.11.0+10**.
Ogni sotto-passo: analyze ✓, test ✓, controllo IT/EN ✓, versione + Novità, commit, push del branch, pubblicazione del solo sito. Nessuna regola (Firestore/Storage) pubblicata.

## 1. Cosa è stato fatto
| # | Sotto-passo | Versione | Commit | In breve |
|---|---|---|---|---|
| 1 | Struttura l10n + Lingua | 0.3.0+2 | `eb97abf` | `flutter_localizations`+`intl`, file `.arb` (riferimento EN), pagina Lingua (IT/EN) letta prima dell'avvio, versione unica in pubspec, Novità in `changelog.json` |
| — | Regola di fine sotto-passo | — | `cb9a557` | CLAUDE.md: commit, push del branch, pubblicazione del sito automatici |
| 2 | Scheletro come Amaterasu | 0.4.0+3 | `a413861` | menu a card + 7 sottopagine, componente unico "Funzionalità in arrivo" (anche Discord), tolti doppione Gameplay e 8 file vuoti, cache del sito in `firebase.json` |
| 3 | Informazioni | 0.5.0+4 | `bd2622b` | Versione → Novità, pannello "Cosa c'è di nuovo" una volta per aggiornamento, crediti, licenze (Flutter + dadi), Segnala/Suggerisci via email, informativa pronta (in attesa) |
| 4 | Aspetto: Lexend + testo | 0.6.0+5 | `b030562` | Lexend (OFL) con interruttore, testo 100/110/120/130 %, scelte lette all'avvio |
| 5 | Palette + tema chiaro | 0.7.0+6 | `85649ee` | `AtlasPalette` nel tema (scuro identico a prima), ~80 colori a mano portati nella palette (28 file), Tema Scuro / Chiaro (anteprima) |
| 6 | Account senza regole nuove | 0.8.0+7 | `96dfcae` | Email + verifica, cambio password (avviso per solo-Google), account collegati, sessione, username visibile, logout dal controller |
| 7 | Account con regole S13 | 0.9.0+8 | `dda986f` | cambio username ed eliminazione dall'app pronti; regole provate sull'emulatore; voci "in arrivo" |
| 8 | Ritratto del profilo | 0.10.0+9 | `9e58bf2` | `firebase_storage` + `image_picker`, 512 px / max 1 MB, `storage.rules` provate; voce "in arrivo" |
| 9 | Spostamento dei testi | 0.11.0+10 | `6c5d4dc` | 77 chiavi nuove: tutta l'app in IT/EN; test che impedisce testi scritti a mano |

Test Flutter: **50/50**. Prove delle regole sull'emulatore: **Firestore 45/45, Storage 11/11** (`test/firestore_rules`, `npm test`).

## 2. Decisioni che servono al proprietario
### D1 — Palette chiara (DA APPROVARE)
Ricavata dalla palette Atlas (ghiaccio + blu + oro), contrasto controllato da un test (≥ 4,5:1). Foto: `risorse\anteprima-tema-2026-12-01\` (`t_light_*.png`, confronto con `t_dark_*.png`).
| Ruolo | Scuro (invariato) | Chiaro (proposto) |
|---|---|---|
| Sfondo / sfumatura | #071321 / #092551 | #F3F7FB / #DDEAF6 |
| Card / bordo | bianco 3 % / bianco 13 % | #FFFFFF / #C7D5E3 |
| Azzurro Atlas | #4BA0EE | #1E6FB8 |
| Testo / secondario / tenue | bianco / 70 % / 54 % | #0B1B2E / #34475C / #5D6F82 |
| Oro | #D4AF37 | #8C6A10 |
| Errore | #FF5252 | #B3261E |
Opzioni: ✅ approvare così · ✏️ cambiare singoli colori · ❌ togliere il tema chiaro. Proposta collegata (tabella di coerenza, tappa Uniformità): unificare le 5 superfici scure quasi uguali (barra in basso, dialoghi, carosello, verifica email).

### D2 — Regole Firestore S13 (cambio username ed eliminazione account)
Impatto se pubblicate:
- un utente può **cambiare il proprio username** (nome nuovo prenotato e vecchio liberato nella stessa operazione; resta "uno per utente"; nessuno può cambiare l'email o altri campi del profilo);
- può **eliminare il proprio account**: profilo e username cancellati insieme (nessun nome "orfano");
- nessuno può toccare profili o nomi di altri;
- i dati esistenti non cambiano; con le regole nuove la versione attuale dell'app continua a funzionare (registrazione e accesso invariati).
Prove: 14 casi nuovi sull'emulatore, tutti come atteso. Dopo l'ok: `firebase deploy --only firestore:rules`, poi accendo `FeatureFlags.accountRulesPublished` (nuovo sotto-passo con versione).

### D3 — Attivare Cloud Storage (ritratto)
Passi in console: `docs/decisioni/ATTIVARE-STORAGE.md` (attivazione in modalità produzione, **scelta della zona**: consiglio la stessa di Firestore, CORS con `storage-cors.json` da Cloud Shell). Poi, con l'ok: `firebase deploy --only storage` e accensione di `FeatureFlags.profilePhotoEnabled`. Costi: ≈ 0 € (COSTI.md).

### D4 — Informativa privacy
Bozza: `docs/decisioni/INFORMATIVA-PRIVACY-BOZZA.md` (testo anche in `privacyPolicyBody`). Da completare: **titolare**, **zona dei dati**, eventuale **età minima**. Dopo l'ok: accendo `FeatureFlags.privacyPolicyApproved`.

### D5 — Testi inglesi da rileggere
Tutti in `lib/l10n/app_en.arb` (sul branch su GitHub). In particolare i messaggi con tono fantasy (es. "The secret word does not open the tavern door.", "Onward!", "Leave the realm for good?", "the heralds now call you by your new name"). L'italiano è rimasto **identico** a prima.

### D6 — Piccole conferme
- Crediti: testo in `infoCreditsBody` ("forgiata da una piccola compagnia di giocatori…") — ok?
- Licenza dei modelli 3D dei dadi ("creati dal proprietario, tutti i diritti riservati") — ok?

## 3. Prove sul sito (tutte insieme) — https://atlaslantern.web.app
Prima volta: Ctrl+F5 o finestra in incognito.
1. **Lingua**: Impostazioni → Lingua → English → Confirm: tutta l'app (accesso, barra in basso, impostazioni, dadi) in inglese; chiudi e riapri: resta in inglese; torna a Italiano.
2. **Menu e "in arrivo"**: 8 card; Notifiche → "arriveranno con le campagne"; le voci con la clessidra mostrano "Funzionalità in arrivo"; Discord idem.
3. **Informazioni**: Versione → elenco Novità; Crediti si apre; Licenze (cerca "Lexend" e "AtlasLantern — modelli 3D"); Segnala un problema / Suggerisci un'idea aprono la posta già compilata.
4. **Aspetto**: Dimensione del testo 130 % (tutto più grande), Lexend acceso (carattere diverso), Tema Chiaro (anteprima) e ritorno a Scuro; riaprendo il sito le scelte restano.
5. **Account**: Email con "verificata"; Password → cambio (prova anche la password attuale sbagliata); Account collegati e Sessione si aprono; Elimina account = "in arrivo".
6. **Profilo**: vedi "@tuonome"; Username e Ritratto = "in arrivo".
7. **Gameplay e dadi**: modalità, scelta del dado (carosello) e test funzionano come prima, anche in inglese.
8. **Novità**: dopo la prossima pubblicazione, aprendo il sito compare **una volta** il pannello "Novità della versione…".

## 4. Cosa resta aperto
- Le 3 attivazioni in attesa: regole S13 (D2), Storage + regole (D3), informativa (D4).
- **Unione in `main`** del branch (solo con ok, dopo le prove).
- File sopra le 200 righe (Uniformità U5): `register_card.dart` (227), `dice_test_section.dart` (228), `dice_mode_selector.dart` (221), `dice_selector_page.dart` (203) — gli ultimi tre sono del modulo dadi ("Riordino dadi").
- Modulo dadi ("Riordino dadi"): 2 file mai usati ancora con testi/colori scritti a mano (`dice_selector_dialog.dart`, `dice_mode_extension.dart`) + `dice_colors/theme/shadow` mai usati; regole dei dadi in tre copie.
- `create_username_page` ancora con componenti standard (U9); tono e emoji dei messaggi d'errore (L5) da decidere nella tappa Uniformità.
- Prove con l'**APK** Android (strada "non web": Google, dadi, foto).
- S10 (Discord: ora "in arrivo"), S12 (`applicationId`), App Check e Inviti prima di dare il link fuori dal gruppo.
- Voci "in arrivo" stabili: Riduci animazioni, Unità, Suoni, Vibrazione, Modalità principiante, Notifiche, Backup/Importa.
