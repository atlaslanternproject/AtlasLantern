# PROGRESS — diario dei lavori AtlasLantern

Ripartenza: leggere prima `CLAUDE.md`, poi l'ultima tappa qui sotto.

## Stato attuale
- Branch di lavoro: `setup/base-lavoro` (da `main`, commit `d3cd794`).
- Tappa in corso: **Passo 0 — Preparazione** (solo documenti, nessun codice).
- Prossima tappa proposta: **Passo 1 — Sicurezza e basi** (in attesa di ok).

## Roadmap (da docs/audit/AUDIT.md, approvata solo il passo 0)
0. Preparazione: cartella nuova, branch, CLAUDE.md, docs, controlli di partenza.
1. Sicurezza e basi: privacy login con username, creazione username sicura, regole Firestore nel repository, router senza letture continue, pulizia doppioni.
2. Fondamenta: traduzioni IT/EN, tema completo (tipografia, oro), colori solo da token, intestazioni nei file.
3. Web pubblicabile: build web, Google Sign-In web, registrazione con invito, Firebase Hosting (deploy solo con ok), installabile dal browser.
4. Catalogo: schema definitivo, conversione foglio Google + database, caricamento offline su Android e web.
5. Compendio v1 (Manuale del Giocatore 2024) → Personaggi (base + istanze) → dadi completi → campagne (v2).

---

## Tappa 0 — Preparazione (24/11/2026)
Valutazione:
- Esiste già? No: nessun CLAUDE.md né cartella docs nel repository.
- Scelta: nuovi file di sola documentazione, nessun modulo toccato.
- Tocca: solo `CLAUDE.md` e `docs/`. Test: nessuno (nessun codice cambiato).

Fatto:
- Creata `Desktop\AtlasLantern_v2` (copia, la vecchia cartella è intatta): `app` = clone da GitHub, `risorse` = database, grafica, strumenti.
- Creato il branch `setup/base-lavoro`.
- Aggiunti: `CLAUDE.md`, `docs/PROGRESS.md`, `docs/audit/AUDIT.md`, `docs/audit/INVENTARIO-UI.md`, `docs/audit/COSTI.md`, `docs/decisioni/` (questionari, note mockup).

Da fare per chiudere la tappa:
- [ ] Il proprietario controlla i documenti.
- [ ] `flutter analyze` e `flutter test` di partenza (quando Flutter è libero da Amaterasu) e risultati annotati qui.
- [ ] Commit sul branch solo dopo l'ok.

Prove per il proprietario (max 8):
1. Apri `AtlasLantern_v2\app\CLAUDE.md`: le regole sono quelle che vuoi?
2. Apri `docs\audit\AUDIT.md`: lo stato descritto corrisponde a quello che ricordi?
3. In PowerShell, dentro `AtlasLantern_v2\app`: `git status` deve mostrare solo i file nuovi (CLAUDE.md e docs).
4. La vecchia cartella `Desktop\AtlasLantern` è ancora tutta lì.
