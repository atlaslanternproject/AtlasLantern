# Questionario 10 — Identità di Atlas, versioni, errori e affidabilità (08/12/2026)

Decisioni del proprietario.

## 1. Frase guida (approvata)
> **"La migliore app per giocare D&D 2024 al tavolo fisico, dal telefono, in italiano,
> offline, chiara e affidabile."**

- Il gioco dal vivo è al centro.
- Niente tavolo virtuale completo: in futuro solo "Trasmetti" su TV + import delle mappe.
- Niente abbonamenti né negozio.
- Niente AI nel gioco.
- Solo regole 2024, niente 2014.

Fonte delle priorità: `risorse/analisi_concorrenza_2026-12-08.md` (fuori dal repository).

## 2. Versioni
- Quando le impostazioni sono complete e approvate si entra nella fase **"versione 1"**:
  tutto il lavoro da lì è per la v1 (personaggi + compendio + dadi).
- Il numero **1.0.0** arriva solo quando queste tre parti sono pronte e provate con il
  gruppo. Fino ad allora la versione resta 0.x.

## 3. Errori e affidabilità
- Ogni errore dice **perché** è successo e **come risolverlo** (es. "incompatibilità
  tra questo talento e questa classe: ecco cosa fare"), nel riquadro errori comune
  (`AtlasErrorBox`).
- **Il resto continua a funzionare**: se si rompe un calcolo, la scheda e il tiro
  restano usabili (la partita non si ferma mai).
- **Prova fissa "Lucien"**:
  - un test di regressione con un personaggio vero (Lucien Vael, Tiefling, Warlock +
    Mago) che si apre e calcola giusto;
  - gira prima di ogni pubblicazione;
  - i dati li dà il proprietario quando si arriva ai personaggi; per ora la struttura usa
    i valori del Motore di base.

## 4. Tappe successive (annotate, non da sviluppare ora)
- **v1**:
  - ricerca rapida nel compendio da qualunque schermata ("cerca regola");
  - etichetta "cambiato rispetto al 2014";
  - PDF della scheda in stile Atlas;
  - scelte consigliate nella creazione del personaggio;
  - "?" sui termini anche nella creazione passo passo;
  - condizioni visibili sui ritratti (concetto già in v1).
- **v2**:
  - personaggi pronti;
  - registro dei tiri per il DM;
  - homebrew del DM con automazioni;
  - diario della campagna (senza AI);
  - modalità "sessione" offline con sincronizzazione (concetto già in v1);
  - pagina "Stato del servizio";
  - mini-guida "la tua prima sessione";
  - pagina "Perché Atlas".
