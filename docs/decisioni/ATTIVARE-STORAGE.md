# Attivare Cloud Storage per il ritratto del profilo (sotto-passo 8, 02/12/2026)

> **FATTO il 02/12/2026**: spazio `atlaslantern-533e8.firebasestorage.app`, zona **europe-west1 (Belgio)** verificata dal proprietario in Cloud Shell, CORS impostato (origin `https://atlaslantern.web.app`, GET), regole pubblicate (`firebase deploy --only storage`), ritratto acceso (v0.14.0).

Il codice e le regole sono pronti (`storage.rules`, provate sull'emulatore 11/11). Finché questi passi non sono fatti, la voce **Profilo > Ritratto** resta "Funzionalità in arrivo" e l'app **non chiama mai** Storage.

## Passi del proprietario in console
1. **Firebase console** → progetto `atlaslantern-533e8` → menu a sinistra **Build → Storage** → **Inizia / Get started**.
2. **Modalità**: scegli **produzione** (tutto chiuso: le nostre regole le pubblichiamo dopo).
3. **Località** (DA DECIDERE, non si può cambiare dopo):
   - stessa zona di Firestore (es. Europa) → coerente con l'informativa privacy, costo di pochi centesimi;
   - oppure una zona USA "senza costi" (es. `us-central1`) → quota gratuita, ma dati negli USA.
   Consiglio: **la stessa zona di Firestore** (in console: Impostazioni progetto → "Località delle risorse Google Cloud predefinita").
4. Il nome dello spazio dovrebbe essere `atlaslantern-533e8.firebasestorage.app` (è già scritto in `lib/firebase_options.dart`): se in console è diverso, dimmelo.
5. **CORS per il sito** (serve perché il browser mostri le immagini): Google Cloud console → in alto a destra **Attiva Cloud Shell** (icona `>_`) → carica il file `storage-cors.json` del repository (menu ⋮ → Carica) → esegui:
   `gsutil cors set storage-cors.json gs://atlaslantern-533e8.firebasestorage.app`
   (permette solo a `https://atlaslantern.web.app` di leggere le immagini).
6. Dimmi "Storage attivo": io pubblico le regole (`firebase deploy --only storage`, solo con il tuo ok), accendo `FeatureFlags.profilePhotoEnabled`, e si prova.

## Impatto
- Ogni utente ha **un solo file** (`users/{uid}/profile/avatar`), ridotto dall'app a 512 px (di solito 30–100 KB), **massimo 1 MB** (regola sul server).
- Lo caricano/cancellano solo i proprietari; lo vede chi ha fatto l'accesso.
- Quando si elimina l'account (con le regole S13), il ritratto viene cancellato per primo.
- Stima: 100 utenti × 100 KB = 10 MB → costo praticamente nullo (vedi `docs/audit/COSTI.md`).
