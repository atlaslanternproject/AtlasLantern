# Termini d'uso — bozza da approvare (03/12/2026)

Stato: **bozza**. Nell'app la voce "Termini d'uso" resta "in arrivo" finché il
proprietario non approva il testo (`FeatureFlags.termsApproved`).

Il testo è nei file di traduzione, chiave `termsBody`:
- italiano: `lib/l10n/app_it.arb`
- inglese: `lib/l10n/app_en.arb`

Punti da controllare prima dell'ok:
1. Tono e contenuto (app gratuita, "così com'è", uso corretto, account).
2. Riferimento all'SRD 5.2 (CC-BY-4.0) e "non affiliato con Wizards of the Coast".
3. Indirizzo di contatto.
4. DA VERIFICARE: se servono clausole in più (età minima, legge applicabile) — non sono un parere legale.

Dopo l'ok: `termsApproved = true` in `lib/core/config/feature_flags.dart`, controlli, versione, pubblicazione.

Nota collegata: l'Informativa privacy (approvata il 02/12/2026) elenca i dati sul
dispositivo; dal 03/12/2026 ci sono anche **storico dei tiri, scelte di gameplay e
notifiche** (solo sul dispositivo). Aggiungerli all'informativa richiede l'ok del
proprietario sul nuovo testo.
