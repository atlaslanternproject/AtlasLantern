# Informativa privacy — APPROVATA e attiva dal 02/12/2026 (v0.12.0)

> Completata con le risposte del Questionario 5: titolare "Tommaso Dal Santo (AtlasLantern)", zona dei dati **eur3 (Europa)** letta dalla configurazione di Firestore, nessuna età minima. Il testo in vigore è quello di `privacyPolicyBody` nei file di traduzione; quello qui sotto è la bozza storica.

Non è consulenza legale: è una bozza scritta a partire da cosa fa davvero l'app oggi (codice e regole Firestore). Il proprietario la rilegge e la approva.

- **Dove sta il testo**: `lib/l10n/app_it.arb` e `app_en.arb`, chiave `privacyPolicyBody` (si legge in Impostazioni > Dati e privacy > Informativa privacy).
- **Come si attiva**: dopo l'ok, `FeatureFlags.privacyPolicyApproved = true` in `lib/core/config/feature_flags.dart` (finché è `false` la voce mostra "Funzionalità in arrivo").

## Punti da completare o verificare prima dell'ok
1. **Titolare**: nome (o nome del gruppo) che gestisce l'app → al posto di `[TITOLARE: DA COMPLETARE]`.
2. **Zona dei dati**: in console Firebase → Impostazioni progetto → "Località delle risorse Google Cloud predefinita" (es. `eur3` = Europa) → al posto di "DA VERIFICARE".
3. **Ritratto del profilo**: la frase "In futuro" va aggiornata quando la foto sarà attiva (sotto-passo 8: Cloud Storage).
4. **Eliminazione dell'account**: la frase "quando lo elimini, profilo e username vengono cancellati" vale quando sarà attiva l'eliminazione dall'app (sotto-passo 7, regole S13). Fino ad allora: su richiesta via email.
5. **Età minima**: decidere se scrivere un'età minima per usare l'app (es. 14 anni in Italia per il consenso digitale): DA DECIDERE.

## Testo italiano (uguale a `privacyPolicyBody` in app_it.arb)

**Informativa privacy di AtlasLantern** (bozza del 1° dicembre 2026)

**Chi siamo** — AtlasLantern è un'app gratuita per gruppi di gioco, gestita da [TITOLARE: DA COMPLETARE]. Contatto: atlaslanternproject@gmail.com.

**Quali dati raccogliamo**
- Il tuo indirizzo email e come accedi (email e password, oppure Google).
- Il tuo username e la data di creazione del profilo.
- In futuro, il ritratto che scegli di caricare.

Solo sul tuo dispositivo: lingua, scelte di aspetto, modalità dei dadi, "Rimani connesso" e l'ultima versione di cui hai visto le novità.

**Cosa non facciamo mai** — Niente pubblicità, niente profilazione, niente vendita dei dati, niente intelligenza artificiale.

**Dove stanno i dati** — Sui servizi Google Firebase (Authentication, Firestore, Hosting). Google può conservare registri tecnici (per esempio l'indirizzo IP) per far funzionare il servizio. Zona dei dati: DA VERIFICARE.

**Perché li usiamo** — Per farti accedere e per mostrare il tuo username agli altri giocatori. Base giuridica: fornirti il servizio che chiedi.

**Chi li vede** — Gli altri giocatori vedono il tuo username. Email e profilo li vedi solo tu (e il titolare, quando chiedi assistenza).

**Per quanto li teniamo** — Finché hai l'account. Quando lo elimini, profilo e username vengono cancellati.

**I tuoi diritti** — Puoi chiedere di vedere, correggere, cancellare o ricevere una copia dei tuoi dati, e opporti al loro uso, scrivendo all'indirizzo di contatto. Puoi anche presentare reclamo al Garante per la protezione dei dati personali.

**Email all'assistenza** — Se ci scrivi, riceviamo il tuo indirizzo email e quello che scrivi; l'app aggiunge solo versione, lingua e piattaforma.

(Il testo inglese è la traduzione fedele, in `app_en.arb`.)
