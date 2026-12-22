# Carattere fantasy per i titoli — proposta (02/12/2026)

**Stato: APPROVATO Cinzel il 02/12/2026, applicato nella v0.23.0** (titoli `pageTitle` e `cardTitle`, con `.withTitleFont(context)`).

Anteprima accanto al carattere attuale: `Documents\Progetti\AtlasLantern_v2\risorse\anteprime_caratteri\anteprima_titoli.png` (fuori da Git).
Il testo normale resta com'è (Roboto, o Lexend se attivo).

| Carattere | Stile | Leggibilità | Pro | Contro |
|---|---|---|---|---|
| **Cinzel** (consigliato) | lettere romane incise, tutto in maiuscoletto | alta | elegante e "da tomo antico", accenti italiani completi, ha il grassetto | non ha minuscole vere: i titoli lunghi pesano un po' |
| Uncial Antiqua | scrittura celtica medievale | media | molto caratterizzato, subito "fantasy" | alcune lettere si confondono ("t", "d"), un solo peso |
| MedievalSharp | pennino medievale | media | stile "pergamena" | un solo peso, sembra più sottile ai 26–28 px dei titoli |

Tutti e tre sono gratuiti su Google Fonts, con licenza SIL OFL 1.1: si possono usare e distribuire, includendo la licenza.

**Come si applicherebbe**
- Il file del carattere va **dentro l'app**, come Lexend: nessuna chiamata a Google mentre si usa l'app, nessun costo.
- Si usa **solo** per i due stili dei titoli: `AtlasText.pageTitle` e `AtlasText.cardTitle`.
- Con **Lexend attivo** (carattere per la dislessia), anche i titoli passano a Lexend: la leggibilità viene prima dello stile.
- La licenza si aggiunge in Informazioni → Licenze.
