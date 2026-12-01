# Impostazioni + Localizzazione — report da approvare voce per voce (01/12/2026)

> **DECISO (01/12/2026): le risposte del proprietario sono in `docs/decisioni/QUESTIONARIO-4.md` e prevalgono su questo report.** In particolare: struttura **come Amaterasu** (menu a card con sottopagine, non lista unica), pagina Lingua a parte, tema chiaro ora, cancellazione e cambio username dall'app (S13), foto del profilo ora, sessioni e account collegati ora, componente unico "Funzionalità in arrivo", inglese come lingua di riferimento dei file. Le proposte qui sotto restano come analisi.

Solo lettura: nessun file di codice modificato. AmaterasuTrip letto e basta (niente copie di chiavi o configurazioni Firebase).
Branch: `feat/impostazioni-localizzazione` (da `main` `276836a`).
Fonti: `docs/decisioni/PASSAGGIO-2026-12-01.md` §3, `QUESTIONARIO-1.md` §2, §9, §10, §14, `QUESTIONARIO-2.md` §8–§9, `DA-AMATERASU.md`, codice di AtlasLantern e di AmaterasuTrip.

Legenda proposta: **PRENDERE** = studiare Amaterasu e riscriverlo qui · **NUOVO** = da fare da zero · **DOPO** = serve più avanti (dipende da altro) · **NON SERVE**.
Ogni riga ha una casella "Ok?" da compilare: ✅ approvato · ❌ no · ✏️ cambia (scrivere come).

---

## 1. Impostazioni, voce per voce

### 1.1 Aspetto
| Voce | In Atlas oggi | In Amaterasu (file → come funziona) | Proposta | Librerie / servizi / costi | Ok? |
|---|---|---|---|---|---|
| Tema | Solo una riga di testo "Tema scuro", senza azione (`settings_page.dart:46`). `theme_selector.dart` e `appearance_module.dart` vuoti | Nessun selettore del tema | **NUOVO**, solo come riga informativa "Scuro" finché non esiste un tema chiaro (chiaro e contrasto alto sono "utili" nel Questionario 1 §9, non essenziali) | nessuna | |
| Font per dislessia (Lexend) | No | No | **NUOVO**: interruttore; se acceso, tutta l'app usa Lexend | font Lexend come file nell'app (licenza libera OFL: va citato in Licenze), **nessuna libreria** | |
| Dimensione del testo | No | `core/appearance/amaterasu_appearance.dart` + `amaterasu_appearance_provider.dart` → scelte 100/110/120/130 %; `app/app.dart` applica `MediaQuery.textScaler` a tutta l'app | **PRENDERE** (stesso meccanismo, stesse 4 scelte) | nessuna | |
| Animazioni sì/no ("riduci animazioni") | No | No | **NUOVO**: interruttore salvato; lo useranno i dadi (Questionario 1 §5 "opzione riduci animazioni") e le transizioni | nessuna | |

### 1.2 Lingua
| Voce | In Atlas oggi | In Amaterasu | Proposta | Librerie / costi | Ok? |
|---|---|---|---|---|---|
| Lingua dell'app (IT/EN) | No (testi scritti nel codice, ~111 — audit 01/12 §4) | `features/settings/providers/language_provider.dart` → `Notifier<Locale>`, predefinito `it`, salvato sul dispositivo (`app_language`); `pages/language/language_page.dart` → elenco delle lingue supportate con conferma. Nota: l'intestazione dice "italiano, inglese, sistema" ma il codice mostra solo IT ed EN | **PRENDERE**, con due migliorie: (1) lingua letta **prima** di aprire l'app (Amaterasu parte in italiano e cambia un attimo dopo: si vede uno scatto); (2) scelta **dentro la lista**, senza pagina a parte | `flutter_localizations` (parte di Flutter) + `intl` (ufficiale Dart, richiesto dalla generazione dei testi): **2 dipendenze nuove, necessarie**; nessun costo | |
| Termini inglesi accanto all'italiano | No | No | **NUOVO**: interruttore salvato ora; lo userà il compendio (Questionario 1 §3 "nome inglese accanto all'italiano") | nessuna | |

### 1.3 Gameplay
| Voce | In Atlas oggi | In Amaterasu | Proposta | Librerie / costi | Ok? |
|---|---|---|---|---|---|
| Modalità lancio dadi (manuale/automatico) | **Sì**: `widgets/gameplay/dice_mode_selector.dart`, salvata sul dispositivo (`settings_controller.dart`), ma dentro la **sottopagina** "Lancio dei dadi" | — | **Esiste: spostarla nella lista** (stesso componente, stesso funzionamento) | nessuna | |
| Test dadi | **Sì**: `widgets/gameplay/dice_test_section.dart` (227 righe, regola dei dadi dentro il widget → "Riordino dadi") | — | Tenerla, **dentro la lista** come riga espandibile; nessuna modifica alla logica (modulo dadi approvato) | nessuna | |
| Scegli il dado (carosello) | **Sì**: pagina a tutto schermo `dice_selector_page.dart` | — | Resta una pagina a parte (è un selettore a tutto schermo, non una sottopagina di impostazioni): **da confermare** (domanda D6) | nessuna | |
| Unità di misura metri/piedi | No: `measurement_selector.dart` **vuoto** | `amaterasu_appearance.dart` → `units` km/mi tra le scelte di Aspetto, salvate come le altre | **PRENDERE** il modo di salvarla; valori `metri` / `piedi` (1,5 m = 5 ft, regola di conversione in un modulo delle regole, non nel widget) | nessuna | |
| Suoni | No | No | **NUOVO**: interruttore salvato ora; i suoni veri arrivano con i dadi | per suonare servirà una libreria audio (es. `audioplayers`): **DOPO**, da approvare allora | |
| Vibrazione | No | No | **NUOVO**: interruttore salvato ora; vibrazione con `HapticFeedback` di Flutter (solo telefono; nel browser quasi sempre non funziona) | nessuna | |
| Modalità principiante (Questionario 2 §8) | No | No | Non è nella sez. 3 del passaggio: **da decidere** se aggiungerla ora come interruttore (domanda D3) | nessuna | |

### 1.4 Notifiche
| Voce | In Atlas oggi | In Amaterasu | Proposta | Librerie / costi | Ok? |
|---|---|---|---|---|---|
| Tipi di notifica attivabili | No | **No** (decisione di Amaterasu: "nessuna notifica"); solo testo che spiega il permesso in `privacy/privacy_permissions_page.dart` | **DOPO**: oggi non c'è nulla da notificare (servono campagne, inviti, sessioni). Proposta: sezione presente con la scritta "Arriveranno con le campagne", oppure nascosta (domanda D4) | invio notifiche = `firebase_messaging` (gratuito) + configurazione web: **DOPO**, da approvare allora | |
| Modalità silenziosa in sessione | No | No | **DOPO**, con le sessioni di campagna | nessuna ora | |

### 1.5 Account
| Voce | In Atlas oggi | In Amaterasu | Proposta | Librerie / costi | Ok? |
|---|---|---|---|---|---|
| Profilo e username | Username creato alla registrazione; **non modificabile** (regole: `players` update/delete vietati) | `pages/profile/profile_page.dart` (599 righe, pagina a parte: nome, cognome, bio, username, foto) + `profile_username_dialog.dart` (cambio username con controllo disponibilità) | Mostrare username ed email nella lista: **NUOVO, semplice**. Cambio username: **PRENDERE** il dialogo, ma serve S13 (nuove regole Firestore + operazione atomica che libera il vecchio nome) → domanda D7 | nessuna libreria; modifica alle regole (con spiegazione dell'impatto e prova sull'emulatore) | |
| Immagine profilo (Questionario 1 §2: essenziale) | No | `profile_photo_source_sheet.dart` + Firebase Storage | **DOPO** (tappa dedicata): servono `firebase_storage` + `image_picker` e regole di Storage | 2 librerie nuove + Cloud Storage (Blaze, pochi centesimi ai volumi previsti; da dichiarare in COSTI.md) | |
| Cambio password | No (c'è solo "Password dimenticata?" al login) | `pages/account/account_password_page.dart` (475 righe) → nuovo accesso con la password attuale (`reauthenticateWithCredential`) poi `updatePassword`; per gli account solo-Google mostra un avviso invece del modulo (`providers/account_provider_access.dart`) | **PRENDERE** (stesso flusso), dentro una riga espandibile della lista; file diviso sotto le 200 righe | nessuna | |
| Logout | **Sì**: `widgets/account/logout_button.dart` (con conferma). Nota: chiama `FirebaseAuth.signOut()` diretto, non il controller (Google non viene "pulito" sul telefono) | `account_logout.dart` | **Esiste**: tenerlo, facendolo passare da `authControllerProvider.logout()` (una riga) | nessuna | |
| Cancellazione account | No | **Dall'app**, non via email: `account_delete_page.dart` + `account_delete_reauthentication.dart` (nuovo accesso) + `data/services/account_deletion_service.dart` (528 righe: batch che cancella username e profilo, poi `user.delete()`). Pulizia lato server (Cloud Function) scritta ma **non collegata** | Due strade (domanda D1): **A** "Richiedi cancellazione" = email precompilata al proprietario, che cancella dalla console (come deciso nel Questionario 1 §2); **B** cancellazione dall'app come Amaterasu | A: `url_launcher` (vedi Informazioni), nessun costo. B: modifica regole (permettere al proprietario di cancellare profilo e nome) + più codice; nessun costo | |
| Sessioni / account collegati | No | Card "Account collegati" e "Sessione" in `account_page.dart` | **NON SERVE** ora (un solo metodo per utente nella maggior parte dei casi); eventualmente DOPO | — | |

### 1.6 Dati e privacy
| Voce | In Atlas oggi | In Amaterasu | Proposta | Librerie / costi | Ok? |
|---|---|---|---|---|---|
| Backup / export | No | `privacy/privacy_export_page.dart`: **solo testo** che spiega l'esportazione (nessuna esportazione vera) | **DOPO**: oggi l'unico dato è il profilo; ha senso con i personaggi (Questionario 1 §10: backup export/import essenziale). Ora solo una riga "Arriverà con i personaggi" o nascosta (domanda D4) | export vero: file JSON scaricabile (nessuna libreria sul web; sul telefono probabilmente `share_plus`): DOPO | |
| Import | No | No | **DOPO**, insieme all'export | — | |
| Informativa privacy | No | `privacy/privacy_page.dart` → apre una pagina web esterna (`launchUrl`); `privacy_consent_page.dart` e `privacy_permissions_page.dart` = solo testi | **NUOVO**: informativa come testo dentro l'app (si legge anche offline), scritto dal proprietario (non è consulenza legale). Consensi/permessi: **NON SERVE** ora (nessun dato facoltativo raccolto, nessun permesso del dispositivo usato) | nessuna | |

### 1.7 Informazioni
| Voce | In Atlas oggi | In Amaterasu | Proposta | Librerie / costi | Ok? |
|---|---|---|---|---|---|
| Versione | **Sì**: `widgets/about/version_title.dart` (da `package_info_plus`) | `information/information_app_page.dart`: versione + build; toccandola si apre l'elenco delle versioni con le novità | **Esiste**: tenerla; aggiungere il tocco → Novità (sotto) | nessuna | |
| Crediti | Riga presente (`credits_title.dart`) ma **non fa niente** (nessun tocco) | `information_credits_page.dart`: team e tecnologie | **NUOVO** (semplice): riga espandibile con testo fisso | nessuna | |
| Licenze | Riga presente (`licenses_title.dart`) ma **non fa niente** | `information_licenses_page.dart`: elenco costruito da `LicenseRegistry` | Usare la pagina delle licenze già pronta in Flutter (`showLicensePage`), con aggiunta della licenza di Lexend e dei modelli dei dadi | nessuna | |
| Novità dell'app | No | `core/changelog/amaterasu_changelog.dart` legge `assets/changelog/changelog.json` (IT/EN, più recente in alto); `amaterasu_whats_new.dart` + `_gate.dart`: dopo un aggiornamento mostra **una volta** le novità; elenco di tutte le versioni nelle Impostazioni | **PRENDERE** (file JSON scritto a mano + elenco nelle Impostazioni). Il pannello automatico "una volta dopo l'aggiornamento": domanda D5 | nessuna | |
| Segnala un problema / Suggerisci un'idea | No | `features/support/data/amaterasu_support_email.dart`: apre l'app di posta con email **precompilata** (oggetto, versione, build, lingua); niente dati su Firebase | **PRENDERE** | `url_launcher` (ufficiale Flutter, gratuito): **1 dipendenza nuova**. **Attenzione**: l'indirizzo email finirebbe nel repository pubblico (domanda D2) | |

Riepilogo dipendenze nuove proposte **ora**: `flutter_localizations` (SDK), `intl`, `url_launcher`. Più il file del font Lexend (non è una libreria). Nessun servizio esterno nuovo, nessun costo.
**Dopo** (non ora): `firebase_messaging` (notifiche), `firebase_storage` + `image_picker` (foto profilo), libreria audio (suoni), eventualmente `share_plus` (export sul telefono).

---

## 2. Localizzazione

### 2.1 Come la fa Amaterasu
- **File di configurazione** `l10n.yaml`: testi in `lib/l10n/`, classe generata `AppLocalizations` nello stesso posto, `nullable-getter: true` (quindi ovunque si scrive `AppLocalizations.of(context)!`), modello di generazione = **inglese** (`app_en.arb`), ma il controllo usa l'**italiano** come riferimento.
- **Testi**: `lib/l10n/app_it.arb` (2.226 righe) e `app_en.arb` (2.373). Le parti generate (`app_localizations*.dart`) sono nel repository.
- **Nomi dei testi**: `camelCase` con il **prefisso dell'area** davanti: `settingsLanguage`, `settingsLanguageSubtitle`, `accountPassword`, `accountPasswordChange`, `authLogin…`. Usa anche le scelte ICU (es. `settingsLanguageName`: `{languageCode, select, it {Italiano} en {Inglese} other {Lingua}}`) e 194 descrizioni `@…` nel file inglese.
- **Selettore**: `language_page.dart`, pagina a parte con l'elenco delle lingue supportate e conferma.
- **Salvataggio**: `language_provider.dart`, `SharedPreferences` chiave `app_language`, predefinito `it`, letto **dopo** l'avvio (scatto iniziale possibile).
- **Collegamento**: `app/app.dart` → `locale: ref.watch(languageProvider)`, `localizationsDelegates`, `supportedLocales`.
- **Controllo**: `tool/check_l10n.dart` verifica che tutte le lingue abbiano le stesse chiavi dell'italiano; lanciato da `tool/check_all.sh`.

### 2.2 Cosa conviene riprendere (e cosa cambiare)
| Punto | Proposta per Atlas | Ok? |
|---|---|---|
| Libreria ufficiale `flutter_localizations` + `intl`, file `.arb` in `lib/l10n/` | **Riprendere** (già deciso nel passaggio §1) | |
| Modello di generazione | **Italiano** (`app_it.arb`), che è la lingua principale: un solo riferimento invece di due | |
| `nullable-getter` | **false**: si scrive `context.l10n.settingsTitle` (piccola estensione in `lib/core/l10n/`) senza `!` dappertutto | |
| Nomi dei testi | **Riprendere** il prefisso dell'area: `auth…`, `settings…`, `account…`, `dice…`, `common…` (per Annulla, Conferma, Continua, Esci… usati in più punti: audit §4 "doppioni") | |
| Testi con valori (`{dado}`, `{max}`) | Segnaposto ICU con descrizione `@` (come Amaterasu) | |
| Controllo delle chiavi | **Riprendere** `tool/check_l10n.dart` (IT = riferimento) e aggiungerlo ai controlli di ogni passo | |
| Salvataggio della lingua | **Riprendere** il salvataggio sul dispositivo, ma letto **prima** di aprire l'app (come "Rimani connesso" in `main.dart`): niente scatto | |
| Selettore | **Dentro la lista** delle Impostazioni (riga espandibile Italiano/English), non pagina a parte | |
| Contenuti di gioco | **Non** nei `.arb`: stanno nel database (passaggio §1 e §5) | |
| Ordine di lavoro | (1) struttura + 1 testo di prova; (2) Impostazioni scritte già con l10n; (3) spostamento dei ~111 testi esistenti, una schermata alla volta | |

---

## 3. Struttura proposta della pagina Impostazioni (a lista, senza sottopagine)

Una sola pagina che scorre, divisa in sezioni (stesse 7 della sez. 3 del passaggio). Le voci semplici sono righe con interruttore o scelta; quelle con più campi (cambio password, test dadi, crediti) sono **righe espandibili** che si aprono sul posto. Le azioni delicate (logout, cancellazione, cambio username) usano **un unico dialogo di conferma** comune.

```
lib/features/settings/
  domain/
    app_settings.dart            ← modello: tutte le scelte (lingua, testo, Lexend, animazioni, unità, termini EN, suoni, vibrazione, modo dadi); file oggi vuoto
    settings_options.dart        ← valori ammessi (es. testo 100/110/120/130, unità metri/piedi)
  data/
    settings_storage.dart        ← salvataggio sul dispositivo (oggi local_settings_storage.dart: da unificare)
  providers/
    settings_controller.dart     ← UN solo controller per tutte le scelte (oggi solo il modo dadi)
  presentation/
    pages/settings_page.dart     ← solo l'elenco delle sezioni (corto)
    sections/
      appearance_section.dart
      language_section.dart
      gameplay_section.dart      ← modo dadi + test dadi (componenti esistenti) + unità + suoni + vibrazione
      notifications_section.dart ← (vedi D4)
      account_section.dart       ← username/email, password, logout, cancellazione
      data_privacy_section.dart  ← informativa (+ export DOPO)
      information_section.dart   ← versione, novità, crediti, licenze, segnala/suggerisci
    widgets/
      settings_section.dart      ← esiste: titolo della sezione
      settings_tile.dart         ← esiste (classe SettingsTitle): riga semplice
      settings_expandable_tile.dart ← NUOVO (idea di AmaterasuSettingsCard)
      settings_switch_tile.dart  ← NUOVO: riga con interruttore
      settings_choice_tile.dart  ← NUOVO: riga con scelte a chip (testo, unità, lingua)
    account/
      change_password_form.dart  ← dentro la riga espandibile
      (change_username_dialog.dart, delete_account_*.dart secondo D1/D7)
lib/core/widgets/dialogs/atlas_confirm_dialog.dart ← NUOVO: unico dialogo di conferma (audit U3)
lib/l10n/ app_it.arb, app_en.arb (+ file generati)   lib/core/l10n/l10n_extension.dart
assets/changelog/changelog.json   assets/fonts/Lexend-*.ttf   tool/check_l10n.dart
```

Cosa sparisce o si unifica (solo dopo ok, regola 2): pagina `gameplay_settings_page.dart` e il doppione `gameplay_page.dart`; `about/credits_title.dart`, `licenses_title.dart`, `version_title.dart` rifatti con `SettingsTitle`; file vuoti `account_module.dart`, `appearance_module.dart`, `theme_selector.dart`, `measurement_selector.dart`, `gameplay/dice/*` (sostituiti dalle sezioni); rotta `/settings/gameplay`.

### 3.1 Dove Amaterasu fa diversamente
| Punto | Amaterasu | Proposta per Atlas | Ok? |
|---|---|---|---|
| Pagina principale | Menu di 8 card che **aprono sottopagine** (`/settings/account`, `/profile`, `/language`, …) | **Lista unica**, sezioni sul posto (tua preferenza, passaggio §3) | |
| Account e password | Pagina Account a parte; Email, Password, Sessione, Cancellazione come card espandibili **dentro** quella pagina | Le stesse card espandibili, ma **direttamente nella sezione Account** della lista | |
| Profilo | Pagina Profilo a parte (599 righe, modifica di nome/bio/foto) | Nessuna pagina profilo ora: username ed email in Account; profilo completo con foto **DOPO** (domanda D7) | |
| Lingua | Pagina a parte | Riga espandibile nella sezione Lingua | |
| Assistenza / Privacy e legale | Due voci separate del menu, con la pagina "Conformità e normative" | Segnala/Suggerisci dentro Informazioni; informativa dentro Dati e privacy; niente pagina conformità ora | |
| Salvataggio Aspetto | Dispositivo **e** profilo Firestore (`viaggiatori/{uid}.appearance`), così vale su tutti i dispositivi | Domanda D8 | |

Rischio da sapere: una lista unica con molte righe espandibili può diventare lunga sul telefono. Proposta: sezioni chiuse tranne la prima? Oppure tutte aperte con titoli ben visibili (domanda D9).

---

## 4. Domande per decidere
- **D1 Cancellazione account**: A "Richiedi cancellazione" via email al proprietario (come il Questionario, zero regole nuove) oppure B cancellazione dall'app con nuovo accesso (come Amaterasu, richiede regole nuove)? Consiglio: **A ora**, B quando ci saranno personaggi e campagne da gestire.
- **D2 Email di assistenza**: quale indirizzo usare per "Segnala un problema", "Suggerisci un'idea" e "Richiedi cancellazione"? Va **scritto nel codice e quindi diventa pubblico su GitHub**. Consiglio: un indirizzo dedicato solo al supporto.
- **D3 Modalità principiante**: aggiungerla ora come interruttore (senza effetti finché non ci sono le spiegazioni) o più avanti?
- **D4 Voci non ancora disponibili** (Notifiche, Backup/Import): mostrarle con "Arriverà con …" oppure nasconderle finché non funzionano? Consiglio: **nasconderle** (niente pulsanti che non fanno nulla, come oggi Discord).
- **D5 Novità**: solo l'elenco nelle Impostazioni, o anche il pannello che si apre da solo una volta dopo ogni aggiornamento?
- **D6 Scegli il dado**: il carosello resta una pagina a tutto schermo aperta da una riga della sezione Gameplay? (Unica eccezione alla regola "senza sottopagine".)
- **D7 Username**: in questo passo solo mostrarlo, o anche permettere di cambiarlo (serve S13: regole nuove + prova sull'emulatore)? Consiglio: **solo mostrarlo ora**, cambio in un passo dedicato.
- **D8 Dove salvare le scelte**: solo sul dispositivo (semplice, nessuna regola nuova) o anche nel profilo online, così valgono su tutti i dispositivi (Questionario 2 §9: "più dispositivi insieme: sì"; serve permettere di aggiornare un campo del profilo nelle regole)? Consiglio: **dispositivo ora**, profilo online insieme a S13.
- **D9 Aspetto della lista**: sezioni tutte aperte, oppure chiuse e apribili? E le righe espandibili: una sola aperta alla volta?
- **D10 Lingua "come il dispositivo"**: oltre a Italiano ed English, vuoi la scelta "Lingua del dispositivo"? (Amaterasu la cita ma non l'ha fatta.)
- **D11 Tema**: va bene una riga solo informativa "Scuro" finché non c'è un tema chiaro, o la togliamo?
- **D12 Testi esistenti**: lo spostamento dei ~111 testi nei file di traduzione lo facciamo **in questo passo** (dopo la struttura) o in un passo subito dopo le Impostazioni?
