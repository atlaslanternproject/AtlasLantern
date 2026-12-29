# Icone mancanti o imprecise (controllo del 22/12/2026, v0.73.3)

Solo elenco: nessuna icona creata o cambiata. Controllo fatto con uno script fuori dal repository
(ogni voce del compendio → file atteso; ogni icona dell'interfaccia → file esistente; immagini
uguali tra loro; codici confrontati con il vecchio elenco `risorse/database/csv`).

## Formati usati oggi
- **Compendio** (incantesimi, oggetti, condizioni, caratteristiche, abilità, monete): PNG 256×256,
  nome del file = codice in MAIUSCOLO. Incantesimi in `assets/icons/spells/`, il resto in
  `assets/models/items/`. La versione per il tema chiaro (`spells_light/`, `items_light/`) si crea
  con `dart run tool/make_light_icons.dart`, non si disegna.
- **Interfaccia**: PNG bianco a un colore, 96×96, in `assets/icons/ui/` (`nav_*` navigazione,
  `set_*` impostazioni) + una costante in `lib/core/widgets/icons/atlas_icon.dart`.
- Se un file del compendio manca, l'app mostra uno spazio vuoto (niente errore).

## Risultato in breve
- **Compendio: nessuna icona mancante.** 520 voci SRD e i 52 incantesimi privati hanno tutti il file,
  scuro e chiaro. Nessuna immagine duplicata. I codici coincidono con il vecchio elenco da cui sono
  nate le icone (cambiano solo piccole differenze di nome, vedi C).
- Le icone dell'interfaccia (B) e dei comandi della Biblioteca (E) sono FATTE il 22/12/2026; personaggi, inventario, ospiti ed equipaggiamento (F, G, H) il 23/12/2026. Le **19 lingue** (I) hanno l'icona unica LNG000 dal 23/12/2026 (FATTO). Talenti e background (J, 24/12/2026): nessuna icona mancante. Restano aperti i **4 riquadri o gruppi del compendio** (A).
- In 14 punti c'era **già una tua icona pronta** ma l'app usava un simbolo di sistema (D, ora usate).

## A. Compendio: icone generiche o imprecise
| Codice | Nome | Dove si usa | Formato | Problema |
|---|---|---|---|---|
| ICO-A1 | Regole REG001–REG037 | Biblioteca > Regole, carte, righe e carta aperta (`compendium/presentation/entry_icon.dart`) | PNG 256×256 compendio | Tutte e 37 hanno lo stesso libro di sistema. Basta un'icona "regola" unica (es. `REG000.png`) oppure una per argomento |
| ICO-A2 | Riquadro Mostri | Biblioteca, riquadro della categoria (`category_tile.dart`, `compendium_category.dart`) | PNG 256×256 compendio | Manca: c'è la zampa di sistema (`Icons.pets`). Non esistono icone MST |
| ICO-A3 | Riquadro Regole | Biblioteca, riquadro della categoria | PNG 256×256 compendio | Imprecisa: usa l'icona di AST002 Destrezza |
| ICO-A4 | Riquadro Oggetti | Biblioteca, riquadro della categoria | PNG 256×256 compendio | Da confermare: usa OBJ001 Abiti da viaggiatore come simbolo di tutti gli oggetti |
| — | Tipi di danno DMG001–DMG013 | Biblioteca > Regole | disegnati dal codice | Non mancano: simboli colorati per scelta (F1, `damage_symbol.dart`). Serve un PNG solo se vuoi cambiarli |

## B. Interfaccia: icone che mancavano — FATTO il 22/12/2026 (tue icone set_* e dev_*, in AtlasIcons)
| Codice | Nome (file proposto) | Dove si usa | Formato | Problema |
|---|---|---|---|---|
| ICO-B1 | Suoni (`set_suoni`) | Torre > Notifiche > Suoni | PNG 96×96 bianco | Manca (segnato anche nel codice) |
| ICO-B2 | Traguardi (`set_traguardi`) | Torre > Profilo > Traguardi; Torre > Gameplay > Avvisi dei traguardi | PNG 96×96 bianco | Manca (coppa di sistema, 2 punti) |
| ICO-B3 | Suggerimenti di Lucien (`set_lucien`) | Torre > Gameplay > Suggerimenti di Lucien | PNG 96×96 bianco | Manca |
| ICO-B4 | Guida di Lucien (`set_guida`) | Torre > Informazioni > Guida di Lucien | PNG 96×96 bianco | Manca |
| ICO-B5 | Personaggio principale (`set_personaggio_principale`) | Torre > Profilo | PNG 96×96 bianco | Manca |
| ICO-B6 | Anteprima del profilo (`set_anteprima`) | Torre > Profilo | PNG 96×96 bianco | Manca |
| ICO-B7 | Il tuo turno (`set_turno`) | Torre > Notifiche (in arrivo) | PNG 96×96 bianco | Manca |
| ICO-B8 | Livello su (`set_livello`) | Torre > Notifiche (in arrivo) | PNG 96×96 bianco | Manca |
| ICO-B9 | Conferma prima di applicare (`set_conferma`) | Torre > Gameplay, finestra "Applicare?" | PNG 96×96 bianco | Manca (punto di domanda di sistema) |
| ICO-B10 | Risultato di ricerca (`set_sottovoce`) | Torre, ricerca nelle impostazioni | PNG 96×96 bianco | Manca (freccia di sistema). Bassa priorità |
| ICO-B11 | Prova Lucien (`dev_lucien`) | Modalità sviluppatore (e pagina Prova Lucien) | PNG 96×96 bianco | Manca. Solo per te |
| ICO-B12 | Revisione compendio (`dev_revisione`) | Modalità sviluppatore | PNG 96×96 bianco | Manca. Solo per te |
| ICO-B13 | Lista del gruppo (`dev_gruppo`) | Modalità sviluppatore | PNG 96×96 bianco | Manca. Solo per te |
| ICO-B14 | Prova tiro critico / fallimento critico (`dev_critico`, `dev_fallimento`) | Modalità sviluppatore | PNG 96×96 bianco | Mancano. Solo per te |
| ICO-B15 | Spegni modalità sviluppatore (`dev_spegni`) | Modalità sviluppatore | PNG 96×96 bianco | Manca. Solo per te |
| ICO-B16 | Copia revisioni, Approva tutti, Annulla (`dev_copia`, `dev_approva`, `dev_annulla`) | Revisione compendio | PNG 96×96 bianco | Mancano. Solo per te |

## C. Nomi diversi tra il vecchio elenco (icona) e oggi: da guardare a occhio
| Codice | Nome di oggi | Nome nel vecchio elenco | Problema |
|---|---|---|---|
| ICO-C1 | OBJ017 Campana | campanella | Controlla che il disegno vada bene per una campana |
| ICO-C2 | OBJ040 Focus arcano, bastone · OBJ045 Focus druidico, bastone di legno | "... (anche bastone ferrato)" | Nessuno probabile: stesso oggetto |
| — | OBJ048, OBJ084, ABL002, ABL005, ABL015 | solo grafia diversa | Nessun problema |

## D. Hai già l'icona, ma qui l'app usava un simbolo di sistema — FATTO il 22/12/2026
Con l'ok del proprietario: il pop-up comune accetta `iconAsset` (stessa misura e colore; gli altri
pop-up identici) e anche la riga dei metodi di accesso. Nei 4 pop-up "distruttivi" (Esci, Esci da
tutti i dispositivi, Elimina account, Cancella storico) si vede Lucien serio, come deciso il 09/12.
| Codice | Dove | Simbolo di oggi | Tua icona già pronta |
|---|---|---|---|
| ICO-D1 | Domande frequenti, ogni domanda | punto di domanda | `set_faq` |
| ICO-D2 | Ripristina impostazioni predefinite; Ripristina i suggerimenti | freccia circolare | `set_ripristina` |
| ICO-D3 | Finestra "In arrivo" | clessidra | `set_in_arrivo` |
| ICO-D4 | Torre > Account > Esci da tutti i dispositivi | dispositivi | `set_esci_ovunque` |
| ICO-D5 | Torre > Account > Metodi di accesso, riga Email | busta | `set_email` |
| ICO-D6 | Torre > Gameplay > Cancella storico | cestino | `set_cestino` |
| ICO-D7 | Messaggio "cache svuotata" | spazzola | `set_cache` |
| ICO-D8 | Finestra Novità della versione | sigillo | `set_novita` |
| ICO-D9 | Avviso "Nuova versione disponibile" | freccia verso il basso | `set_nuova_versione` |
| ICO-D10 | Finestra "Scegli un'immagine" | foto | `set_galleria` |
| ICO-D11 | Finestra "Lasciare il regno per sempre?" | triangolo di avviso | `set_elimina_account` |
| ICO-D12 | Finestra "Uscire da AtlasLantern?" | porta con freccia | `set_logout` |
| ICO-D13 | Modalità sviluppatore, prima riga; messaggio "accesso negato" | chip / lucchetto | `set_sviluppatore` / `set_sicurezza` |
| ICO-D14 | Permessi, messaggio "riattiva dalle impostazioni" | ingranaggio | `set_permessi` |

Non elencati: i comandi standard (frecce, chiudi, stella dei preferiti, ordina, carte/elenco,
avanti/indietro). Restano simboli di sistema per scelta: tutti li riconoscono.

## E. Comandi nell'intestazione della Biblioteca (aggiunti il 22/12/2026) — FATTO il 22/12/2026 (tue icone)
Ogni sottopagina della Biblioteca (Regole compresa) ha in alto Cerca, Filtri, Ordina e carte/elenco
(`lib/compendium/presentation/browse/category_header_actions.dart`). Cerca usa già la tua `set_ricerca`.
| Codice | Nome (file proposto) | Dove si usa | Formato | Problema |
|---|---|---|---|---|
| ICO-E1 | Filtri (`set_filtri`) | Intestazione delle sottopagine della Biblioteca (con il numerino) | PNG 96×96 bianco | Manca: c'è il simbolo di sistema "filtro" |
| ICO-E2 | Ordina (`set_ordina`) | Intestazione; sul computer accanto a "Ordina: nome" | PNG 96×96 bianco | Manca: simbolo di sistema "ordina" |
| ICO-E3 | Vista a carte (`set_carte`) | Intestazione, quando l'elenco è a righe | PNG 96×96 bianco | Manca: simbolo di sistema "griglia" |
| ICO-E4 | Vista a elenco (`set_elenco`) | Intestazione, quando l'elenco è a carte | PNG 96×96 bianco | Manca: simbolo di sistema "elenco" |
| ICO-E5 | Altre azioni (`set_altro`) | Intestazione, menu ⋮ sul telefono stretto o con il testo grande | PNG 96×96 bianco | Manca: tre puntini di sistema. Bassa priorità: è un comando standard |

### Nota del 22/12/2026 (fuori da B ed E, NON toccato)
- Torre > Gameplay, card "Suoni" (`feedback_settings_page.dart`): usa ancora il simbolo di sistema dell'altoparlante. Non era tra i punti di B (B1 è Torre > Notifiche > Suoni). Se vuoi, si può usare anche lì `set_suoni`.

## F. Personaggi e inventario (F5, 22/12/2026) — FATTO il 23/12/2026 (tue icone, in AtlasIcons)
Dove c'è già una tua icona l'ho usata (Taverna `nav_personaggi`, cestino `set_cestino`, Carico `set_pesi`, monete MON001–MON005, oggetti OBJ…). Mancano queste (stessa misura e colore delle altre `set_*`, 96×96):
| Dove | Simbolo di sistema di oggi | Nome proposto |
|---|---|---|
| Taverna, pulsante "Nuovo personaggio" | person_add_alt | set_nuovo_personaggio |
| Scheda, "Modifica" (personaggio e oggetto personale) | edit_outlined | set_modifica |
| Scheda, titolo della sezione Inventario | backpack_outlined | set_inventario |
| Riga "Oggetto personale" nell'inventario | inventory_2_outlined | set_oggetto_personale |
| "Aggiungi oggetto personale" | edit_note | set_aggiungi_oggetto |
| "Aggiungi dalla Biblioteca" e "Apri nella Biblioteca" | local_library_outlined | (si può usare nav_compendio) |
| "Sposta" un oggetto | drive_file_move_outline | set_sposta |
| "Cambia in MO" | currency_exchange | set_cambio_monete |
| Avviso "Modifica non salvata" | cloud_off_outlined | (si può usare set_offline) |
| − e + dei numeri (Forza, monete, quantità) | remove / add | set_meno, set_piu |
| Avviso carico superato / contenitore pieno | warning_amber_rounded | (lo stesso dei riquadri di errore) |

Fatto (23/12/2026): `set_nuovo_personaggio`, `set_modifica` (personaggio e oggetto personale), `set_inventario`, `set_oggetto_personale`, `set_aggiungi_oggetto`, `set_sposta`, `set_cambio_monete`, `set_meno` e `set_piu` (contatore unico `atlas_number_stepper.dart`); `nav_compendio` per "Aggiungi dalla Biblioteca" e "Apri nella Biblioteca"; `set_offline` per "Modifica non salvata" (pop-up e avviso). Carico superato: era già lo stesso simbolo dei riquadri di errore, non cambiato. Stessa misura, colore dal tema, stessi nomi per i lettori di schermo. Controllo: `test/atlas_icons_test.dart`.

## G. Biblioteca per gli ospiti (22/12/2026) — FATTO il 23/12/2026 (tue icone, in AtlasIcons)
| Dove | Simbolo di sistema di oggi | Nome proposto |
|---|---|---|
| Pagina di accesso, "Sfoglia la Biblioteca senza accesso" | menu_book_outlined | (si può usare nav_compendio) |
| Pop-up "Serve l'accesso" | lock_open_outlined | set_accesso |

Fatto (23/12/2026): `nav_compendio` su "Sfoglia la Biblioteca senza accesso", `set_accesso` nel pop-up.

## H. Equipaggiamento (23/12/2026, branch `tappa-equipaggiamento`) — FATTO il 23/12/2026 (tue 18 icone WPP/WPM, versioni chiare create)
Strumenti (TLS001–037), armi (WPN001–038) e armature (ARM001–013) **hanno già la loro icona**, scura e chiara. Nessuna icona è stata creata. Mancavano le voci nuove di **proprietà** e **padronanze** delle armi: le 18 icone sono arrivate il 23/12/2026 (versioni chiare con `dart run tool/make_light_icons.dart assets/models/items assets/models/items_light`, nessuna icona chiara già esistente cambiata).

Dove servono: Biblioteca > Regole (carta, riga, carta aperta: `compendium/presentation/entry_icon.dart`) e Revisione. Formato: PNG 256×256 in `assets/models/items/` (poi `dart run tool/make_light_icons.dart`).

| Codice | Nome italiano | Nome inglese |
|---|---|---|
| WPP001 | Munizioni | Ammunition |
| WPP002 | Accurata | Finesse |
| WPP003 | Pesante | Heavy |
| WPP004 | Leggera | Light |
| WPP005 | Ricarica | Loading |
| WPP006 | Gittata | Range |
| WPP007 | Portata | Reach |
| WPP008 | Lancio | Thrown |
| WPP009 | A due mani | Two-Handed |
| WPP010 | Versatile | Versatile |
| WPM001 | Doppio fendente | Cleave |
| WPM002 | Colpo di striscio | Graze |
| WPM003 | Graffio | Nick |
| WPM004 | Spinta | Push |
| WPM005 | Fiaccare | Sap |
| WPM006 | Lentezza | Slow |
| WPM007 | Rovesciamento | Topple |
| WPM008 | Vessazione | Vex |

Le regole nuove REG038–REG050 usano il libro di sistema, come tutte le altre (vedi ICO-A1).

## I. Dotazioni e lingue (24/12/2026, branch `tappa-dotazioni-lingue`) — FATTO il 23/12/2026 (tua icona unica LNG000, versione chiara creata)
**Fatto (v0.87.0).** Un'icona sola per tutte e 19 le lingue: `assets/models/items/LNG000.png` (tua, 256×256) e `assets/models/items_light/LNG000.png` (creata con `make_light_icons.dart`; nessun'altra icona chiara è cambiata). La sceglie un solo punto del codice, `lib/compendium/presentation/entry_icon.dart` (`languageIconId`): nessuna copia del file, LNG000 non è una voce del compendio. Controllata in Biblioteca > Regole e in Revisione, tema scuro e chiaro, senza rete.

Storico della richiesta:
Le 7 **dotazioni** (OBJ029–035) **hanno già la loro icona**, scura e chiara (dal vecchio elenco). Nessuna icona è stata creata.
Mancavano le icone delle 19 **lingue** (nessun file `LNG*` in `assets/models/`): al loro posto c'era lo spazio vuoto.

Dove servono: Biblioteca > Regole (carta, riga, carta aperta: `compendium/presentation/entry_icon.dart`) e Revisione. Formato: PNG 256×256 in `assets/models/items/` (poi `dart run tool/make_light_icons.dart assets/models/items assets/models/items_light`).

| Codice | Nome italiano | Nome inglese |
|---|---|---|
| LNG001 | Comune | Common |
| LNG002 | Draconico | Draconic |
| LNG003 | Elfico | Elvish |
| LNG004 | Gigante | Giant |
| LNG005 | Gnomesco | Gnomish |
| LNG006 | Goblin | Goblin |
| LNG007 | Halfling | Halfling |
| LNG008 | Lingua dei segni comune | Common Sign Language |
| LNG009 | Nanico | Dwarvish |
| LNG010 | Orchesco | Orc |
| LNG011 | Abissale | Abyssal |
| LNG012 | Celestiale | Celestial |
| LNG013 | Druidico | Druidic |
| LNG014 | Gergo delle profondità | Deep Speech |
| LNG015 | Gergo ladresco | Thieves’ Cant |
| LNG016 | Infernale | Infernal |
| LNG017 | Primordiale | Primordial |
| LNG018 | Silvano | Sylvan |
| LNG019 | Sottocomune | Undercommon |

In alternativa: un'**unica icona** "lingua" per tutte e 19 (basta dirlo e la uso per tutti i codici).

## J. Talenti e background (24/12/2026, branch `tappa-talenti-background`) — NIENTE DA FARE
Controllo fatto con i test (`test/compendium/origini/`): i 17 **talenti** (TLN001, 004, 005, 009, 017, 018, 028, 029, 031, 032, 034, 038, 039, 040, 048, 052, 075) e i 4 **background** (BCK001, 005, 013, 015) hanno già la loro icona, scura e chiara (dal vecchio elenco). Nessuna icona creata.
Le 5 regole nuove (REG051–055, Biblioteca > Regole) usano il libro di sistema come tutte le REG: è il punto ICO-A1 qui sopra, ancora aperto.

## K. Specie (24/12/2026, branch `tappa-specie`) — NIENTE DA FARE
Le 9 specie dell'SRD 5.2.1 usano le icone SPC che esistono già, scure e chiare (`items/` e `items_light/`), nell'ordine alfabetico italiano: SPC002 Dragonide, SPC003 Elfo, SPC004 Gnomo, SPC005 Goliath, SPC006 Halfling, SPC007 Nano, SPC008 Orco, SPC009 Tiefling, SPC010 Umano. Controllo nei test (`test/rules/specie/species_data_test.dart`).
- **SPC001 (Aasimar)** non è nell'SRD: l'icona resta, ma nessuna voce pubblica la usa.
- Le scelte interne (discendenze draconiche, lignaggi, retaggi, discendenze giganti) non sono voci a sé, quindi non servono icone. Nessuna icona creata.

## L. Classi e sottoclassi (24/12/2026, branch `tappa-classi`) — FATTO il 26/12/2026 (tue 12 icone SCL, versioni chiare create)
Le 12 classi dell'SRD 5.2.1 usano le icone CLS che esistono già, scure e chiare (`items/` e `items_light/`), nell'ordine alfabetico italiano: CLS001 Barbaro, CLS002 Bardo, CLS003 Chierico, CLS004 Druido, CLS005 Guerriero, CLS006 Ladro, CLS007 Mago, CLS008 Monaco, CLS009 Paladino, CLS010 Ranger, CLS011 Stregone, CLS012 Warlock. Controllo nei test (`test/compendium/class_view_test.dart`).
- Sottoclassi: dal 26/12/2026 ognuna ha la **sua** icona SCL001–SCL012 (tue, approvate; 256×256), scura in `items/` e chiara in `items_light/` creata con `tool/make_light_icons.dart` (le altre icone chiare non sono cambiate). `entry_icon.dart` usa l'ID della sottoclasse, non più quello della classe. Test: `class_view_test.dart`.
- **Icona di riserva** (26/12/2026, approvata): una voce senza icona propria mostra `fallback.png` (`items_light/fallback.png` nel tema chiaro), mai uno spazio vuoto né l'icona di un'altra voce. Unico posto: `ThemedPictureIcon` (ordine: chiara → scura → riserva), vale anche offline. Oggi nessuna voce dei pacchetti pubblici la usa. Test: `test/themed_icons_test.dart`.

## M. Compendio al 100% (29/12/2026, branch `tappa-compendio-100`) — NIENTE DA FARE
Controllo automatico della pagina "Cosa manca" (Modalità sviluppatore) e del test `test/compendium/completeness_test.dart`: **nessuna voce usa l'icona di riserva**, né pubblica né privata. Icona scura e chiara presenti per tutte le 1.274 voci pubbliche e per le 237 private.
- Interfaccia: usate le icone già approvate `set_confronta` (Confronta), `set_preferiti` (Preferiti), `set_recenti` (Aperti di recente) e `dev_cosa_manca` (Cosa manca).
- Creature private: le 12 voci (solo codici CRE501–512) prendono l'icona del loro gruppo CRT dalla `mappa_icone.json` di Yato (collegata nel sorgente privato, fuori dal repository).
- Nessuna icona creata, nessuna mancante.
