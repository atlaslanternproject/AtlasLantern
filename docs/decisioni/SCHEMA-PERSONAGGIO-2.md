# Schema 2 del personaggio (26/12/2026, branch `tappa-personaggio`)

Completa la PROPOSTA "Specie, background e classi nel personaggio" (`docs/PROGRESS.md`) con le scelte del proprietario del 26/12/2026: **1A** (punteggi di partenza e aumenti separati), **2 come consigliato** (serie standard e acquisto a punti calcolati; il tiro di 4d6 lo fa il tavolo e si scrivono i risultati), **3A** (equipaggiamento iniziale nell'inventario), **4A** (passaggio automatico dei personaggi vecchi), **5A** (nella creazione solo voci approvate).

Percorso: `players/{uid}/characters/{id}` (come oggi). Il documento resta `{schema, base, play, createdAt, updatedAt}`: **`play` non cambia** (borsa e inventario identici). Cambia solo `base`.

## Regole generali
- Tutto per **codice** (SPC, BCK, CLS, SCL, TLN, AST, ABL, TLS, WPN, LNG, CAN, SPL, DMG): nessun testo del compendio copiato nel personaggio.
- Tutto **facoltativo** tranne `name`, `size` e i **6 punteggi**. Un campo assente = "non ancora scelto".
- Il livello del personaggio non si salva: è la somma dei livelli di classe.
- Ogni lista e ogni mappa ha un **massimo** (tabella sotto): lo controllano l'app (`character_validation.dart`) e le regole Firestore. I codici dentro le liste li controlla solo l'app (le regole non sanno scorrere una lista).
- Le scelte "a ogni uso" delle classi (Colpo brutale, Colpo astuto…, `change: perUse`) **non si salvano**.
- Il DM ha l'ultima parola: `overrides` tiene le correzioni a mano (come per gli oggetti dell'inventario).

## Forma di `base` (schema 2)
```
base: {
  name: "Lucien"                                   obbligatorio, max 40 caratteri (come oggi)
  size: "medium"                                   obbligatorio, taglia effettiva (come oggi)
  abilities: {AST001: 10, …, AST006: 18}           obbligatorio, tutti e 6, interi 1–30:
                                                   punteggi DI PARTENZA, prima dei bonus (1A)
  abilityMethod?: "standard" | "pointBuy" | "rolled" | "manual"     come sono stati scelti (2)
  species?: {id: "SPC009", option?: "abyssal", spellAbility?: "AST006", skill?: "ABL013"}
        option = discendenza, lignaggio o retaggio (max 30 caratteri); spellAbility = caratteristica
        per gli incantesimi della specie (Elfo, Gnomo, Tiefling); skill = Pluriabilità (Umano).
        Il talento di Versatile (Umano) sta in `feats` con source "species".
  background?: {id: "BCK001", increase: {AST005: 2, AST006: 1}, tool?: "TLS003"}
        increase: 2 o 3 chiavi, valori 1 o 2 (REG054); tool solo se a scelta.
        Il talento del background sta in `feats` con source "background".
  languages?: ["LNG001", "LNG003", "LNG010"]       lingue delle origini (Comune + 2), max 10.
        Le lingue date da una classe (Gergo ladresco, Esploratore esperto) stanno nelle
        scelte della classe.
  classes?: [ {                                    max 1 elemento nella v1 (multiclasse dopo, 5B)
        id: "CLS012", level: 1–20, subclass?: "SCL012",
        skills?: ["ABL003", "ABL007"]               max 4 (competenze della classe)
        hp: [8, 5, 6, …]                            un numero per livello (max 20), 1–12 (REG065)
        choices?: {"eldritchInvocations_1": ["agonizingBlast", …], "expertise_2": ["ABL009", "ABL014"], …}
                                                    max 40 chiavi, ognuna una lista di max 30 codici
  } ]
        Chiave di una scelta = privilegio_livello[_pick][_livelloIncantesimo] (es. "mysticArcanum_11_spell_6"),
        dai dati della classe (`class_choice.dart`, choiceKey). Così:
        - Maestrie = scelte con pick "expertise" (codici ABL);
        - padronanze delle armi = pick "weaponMastery" (codici WPN; si cambiano dopo un riposo lungo);
        - suppliche, metamagia, ordine divino… = codici delle opzioni.
  feats?: [ {id: "TLN048", source: "background", level: 1, choices?: {"spellList": ["wizard"], "cantrips": ["CAN005", "CAN020"], "spell": ["SPL030"]}} ]
        max 30 talenti; source = "species" | "background" | "class" | "other"; level 1–20 = livello del
        personaggio a cui arriva; choices max 10 chiavi, liste di max 10 codici.
        AUMENTI DEI PUNTEGGI salendo di livello = talento TLN009 (Aumento dei punteggi di
        caratteristica) con choices {"abilities": ["AST001", "AST001"]} (due volte = +2).
  spells?: {cantrips?: [CAN…] max 12, prepared?: [SPL…] max 40, book?: [SPL…] max 100}
        trucchetti e incantesimi scelti (book = libro degli incantesimi del Mago).
        Gli incantesimi sempre preparati (sottoclasse, specie) non si salvano: vengono dai dati.
  equipment?: {class?: "a" | "b" | "c", background?: "a" | "b"}   opzione scelta (3A); gli oggetti
        vanno nell'inventario che esiste già (righe che puntano al compendio).
  overrides?: [ {path: "classes.0.hp.3", value: 7, base: 5} ]      max 40; path max 60 caratteri;
        correzioni a mano (il DM ha l'ultima parola). Lista e non mappa: i percorsi hanno i punti.
}
```

## Limiti (unico elenco: `character_limits.dart`, stessi numeri in `firestore.rules`)
| Campo | Massimo |
| --- | --- |
| codici (id, tool, subclass, spellAbility, skill) | 10 caratteri |
| species.option | 30 caratteri |
| languages | 10 |
| classes | 1 (v1) |
| classes[].skills | 4 |
| classes[].hp | 20 numeri, 1–12 |
| classes[].choices | 40 chiavi × 30 codici |
| feats | 30 (choices: 10 chiavi × 10 codici) |
| spells.cantrips / prepared / book | 12 / 40 / 100 |
| overrides | 40 (path 60 caratteri) |

Documento più grande possibile: circa 15 KB di `base` + inventario (300 righe) ≈ 120 KB, sotto il limite di Firestore (1 MiB).

## Passaggio dallo schema 1 (4A, punto 9 del 26/12/2026)
- In **lettura** un personaggio schema 1 si converte **solo in memoria**: Forza = il valore salvato, le altre 5 caratteristiche = 10, nome, taglia, borsa e inventario identici. Sul server non si scrive niente.
- Alla **prima modifica** si scrive lo schema 2: `schema: 2` e l'intero `base` **nella stessa scrittura** (insieme ai campi cambiati di `play`). Niente scritture "a metà".
- **Niente ritorno indietro**: un documento in schema 2 non può tornare allo schema 1 (regola Firestore).
- Un'app **vecchia** (schema 1) che apre un personaggio schema 2 lo vede in sola lettura (`isNewerSchema`, già oggi). Se una sua modifica partita senza rete arriva dopo il passaggio:
  - se tocca solo l'inventario o la borsa, va bene (i campi sono gli stessi);
  - se tocca la Forza (`base.strength`), il server la rifiuta e l'app vecchia mostra l'avviso: il personaggio resta intatto.
