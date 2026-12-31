# Regole Firestore: confronto tra online e nuove (31/12/2026)
Preparato per la rilettura. **Niente è stato pubblicato**: serve l'ok di Yato.

## In parole semplici
Le regole decidono che cosa il server accetta quando l'app salva. Quelle nuove accettano in più, **solo nei personaggi già creati e solo dal loro proprietario**: lo stato di gioco (punti ferita persi, slot spesi, condizioni…), gli incantesimi per classe, fino a 4 classi e i compagni. Chi può leggere e scrivere non cambia.

## Controlli fatti
- Regole online scaricate il 31/12/2026 (versione `83895e6f`): identiche a quelle usate nelle prove. Copia: `test/firestore_rules/online-2026-12-31.rules`.
- Prove delle regole: 261 su 261.
- **Scritture vere dell'app** (`npm run app`): 25 personaggi, le 12 classi ai livelli 5 e 20 e uno nel formato vecchio, 588 scritture. Tutte accettate e, alla fine, il personaggio sul server è identico a quello atteso.
- Con le regole online di oggi: gli stessi 25 personaggi si creano, si rileggono e si salvano; lo stato di gioco è rifiutato, per questo sul sito è spento.
- Con le regole di riserva: le stesse 588 scritture accettate.

## Se qualcosa va storto
- Prima di accendere lo stato di gioco sul sito: si ripubblicano le regole di oggi (`online-2026-12-31.rules`).
- Dopo, quando i personaggi hanno già i campi nuovi: si pubblica `riserva.rules`. Con le regole di oggi quei personaggi non si salverebbero più.

## Ordine
1. Ok di Yato. 2. Si scaricano di nuovo le regole online e si ricontrolla che siano queste. 3. Solo le regole. 4. Prova con il sito di oggi. 5. Versione del sito con lo stato di gioco acceso.

## Differenze esatte
`<` = online oggi, `>` = nuove.
```diff
12a13,15
> // Stato di gioco, incantesimi per classe, fino a 4 classi, compagni (31/12/2026, DA PUBBLICARE solo
> // con ok, PRIMA del sito che li usa): docs/decisioni/PROPOSTA-UNICA-STATO-E-CLASSI.md. Se dopo la
> // pubblicazione qualcosa non va NON tornare alle regole di prima: usare test/firestore_rules/riserva.rules.
39c42
<       return !(code in purse) || purse[code] is int;
---
>       return purse.get(code, 0) is int;
57c60
<         && (d.schema == 1 ? validBase1(d.base) : validBase2(d.base, d.base.keys()))
---
>         && (d.schema == 1 ? validBase1(d.base) : validBase2(d.base, d.base.keys(), 1))
70,71c73,76
<                 : validBase2(d.base, old.schema == 1 ? d.base.keys() : d.base.diff(old.base).affectedKeys())))
<         && (!('play' in top) || validPlay(d.play));
---
>                 : (old.schema == 1 ? validBase2(d.base, d.base.keys(), 1)
>                   : validBase2(d.base, d.base.diff(old.base).affectedKeys().intersection(d.base.keys().toSet()), 4))))
>         && (!('play' in top)
>             || (old.schema == 1 ? validPlay(d.play) : validPlayChange(d.play, d.play.diff(old.play).affectedKeys().intersection(d.play.keys().toSet()))));
88c93
<     // [ch] = campi di "base" da controllare (tutti, o solo quelli cambiati). Stessi limiti di
---
>     // [on] = campi di "base" da controllare: tutti, o solo quelli cambiati e ancora presenti. Stessi limiti di
91c96,97
<     function validBase2(b, ch) {
---
>     // [most] = quante classi: 1 alla creazione e nel passaggio dallo schema 1, 4 dopo (31/12/2026).
>     function validBase2(b, on, most) {
95,106c101,112
<         && (!ch.hasAny(['name', 'size']) || nameAndSize(b))
<         && (!('abilities' in ch) || validAbilities(b.abilities))
<         && (!('abilityMethod' in ch) || !('abilityMethod' in b) || b.abilityMethod in ['standard', 'pointBuy', 'rolled', 'manual'])
<         && (!('species' in ch) || !('species' in b) || validSpecies(b.species))
<         && (!('background' in ch) || !('background' in b) || validBackground(b.background))
<         && (!('languages' in ch) || !('languages' in b) || b.languages.size() <= 10)
<         && (!('classes' in ch) || !('classes' in b) || validClasses(b.classes))
<         && (!('feats' in ch) || !('feats' in b) || b.feats.size() <= 30)
<         && (!('spells' in ch) || !('spells' in b) || validSpells(b.spells))
<         && (!('equipment' in ch) || !('equipment' in b) || validEquipment(b.equipment))
<         && (!('overrides' in ch) || !('overrides' in b) || b.overrides.size() <= 40)
<         && (!('story' in ch) || !('story' in b) || validStory(b.story));
---
>         && (!on.hasAny(['name', 'size']) || nameAndSize(b))
>         && (!('abilities' in on) || validAbilities(b.abilities))
>         && (!('abilityMethod' in on) || b.abilityMethod in ['standard', 'pointBuy', 'rolled', 'manual'])
>         && (!('species' in on) || validSpecies(b.species))
>         && (!('background' in on) || validBackground(b.background))
>         && (!('languages' in on) || b.languages.size() <= 10)
>         && (!('classes' in on) || validClasses(b.classes, most))
>         && (!('feats' in on) || b.feats.size() <= 30)
>         && (!('spells' in on) || validSpells(b.spells))
>         && (!('equipment' in on) || validEquipment(b.equipment))
>         && (!('overrides' in on) || b.overrides.size() <= 40)
>         && (!('story' in on) || validStory(b.story));
154,156c160,167
<     // Classi: una sola nella v1; livello 1-20, un numero di punti ferita per livello.
<     function validClasses(l) {
<       return l is list && l.size() <= 1 && (l.size() == 0 || validClass(l[0]));
---
>     // Classi: livello 1-20, un numero di punti ferita per livello. La multiclasse (31/12/2026) arriva
>     // solo salendo di livello; il totale di 20 lo controlla l'app.
>     function validClasses(l, most) {
>       return l is list && l.size() <= most
>         && (l.size() < 1 || validClass(l[0]))
>         && (l.size() < 2 || validClass(l[1]))
>         && (l.size() < 3 || validClass(l[2]))
>         && (l.size() < 4 || validClass(l[3]));
158a170,171
>     // Codice, livello e sottoclasse in un controllo solo ("CLS012/20/SCL012"), per restare nelle 1000
>     // espressioni con quattro classi. Un livello scritto come testo è rifiutato dal confronto con hp.
161,164c174,175
<         && code(c.id)
<         && c.level is int && c.level >= 1 && c.level <= 20
<         && (!('subclass' in c) || code(c.subclass))
<         && (!('skills' in c) || c.skills.size() <= 4)
---
>         && (c.id + '/' + string(c.level) + '/' + c.get('subclass', '')).matches('[^/]{1,10}/([1-9]|1[0-9]|20)/[^/]{0,10}')
>         && c.get('skills', []).size() <= 4
166c177
<         && (!('choices' in c) || (c.choices is map && c.choices.size() <= 40));
---
>         && c.get('choices', {}).keys().size() <= 40;
168a180,181
>     // Prima classe: cantrips, prepared, book. [more] = quelli delle altre classi (codice della classe →
>     // stessi tre elenchi); [extra] = codici che non contano nel massimo (doni del DM). 31/12/2026.
170c183,185
<       return s.keys().hasOnly(['cantrips', 'prepared', 'book'])
---
>       return s.keys().hasOnly(['cantrips', 'prepared', 'book', 'more', 'extra'])
>         && (!('more' in s) || (s.more is map && s.more.size() <= 3))
>         && (!('extra' in s) || (s.extra is list && s.extra.size() <= 40))
182c197
<     // Stato di gioco (uguale negli schemi 1 e 2).
---
>     // Borsa: uguale negli schemi 1 e 2. Un personaggio nuovo ha solo questa.
186c201,239
<         && p.countCoinWeight is bool
---
>         && validBag(p);
>     }
> 
>     // Modifica (31/12/2026): anche stato di gioco e compagni, facoltativi. [on] = campi cambiati e presenti.
>     function validPlayChange(p, on) {
>       return p.keys().hasOnly(['countCoinWeight', 'purse', 'items', 'state', 'companions'])
>         && p.keys().hasAll(['countCoinWeight', 'purse', 'items'])
>         && (!on.hasAny(['countCoinWeight', 'purse', 'items']) || validBag(p))
>         && (!('state' in on) || validState(p.state))
>         && (!('companions' in on) || (p.companions is map && p.companions.size() <= 10));
>     }
> 
>     // Che cosa è successo al tavolo: si salva ciò che è SPESO. Ogni campo è facoltativo (manca = 0,
>     // no o niente): così due dispositivi senza rete scrivono ognuno solo il suo e non si cancellano.
>     // damage può andare sotto zero per un attimo (due cure insieme); l'app lo legge come 0. Codici e
>     // numeri dentro le mappe li controlla l'app (character_limits.dart).
>     function validState(s) {
>       return s.keys().hasOnly(['damage', 'temp', 'slots', 'hitDice', 'uses', 'inspiration', 'conditions',
>                                'exhaustion', 'concentration', 'deathOk', 'deathFail'])
>         && whole(s.get('damage', 0), -999, 999)
>         && whole(s.get('temp', 0), 0, 999)
>         && s.get('slots', {}).keys().size() <= 10
>         && s.get('hitDice', {}).keys().size() <= 4
>         && s.get('uses', {}).keys().size() <= 60
>         && s.get('inspiration', false) is bool
>         && s.get('conditions', {}).keys().size() <= 20
>         && s.get('exhaustion', 0) in [0, 1, 2, 3, 4, 5, 6]
>         && code(s.get('concentration', ''))
>         && s.get('deathOk', 0) in [0, 1, 2, 3]
>         && s.get('deathFail', 0) in [0, 1, 2, 3];
>     }
> 
>     // Numero intero fra [low] e [high].
>     function whole(v, low, high) {
>       return v is int && v >= low && v <= high;
>     }
> 
>     function validBag(p) {
>       return p.countCoinWeight is bool
```
