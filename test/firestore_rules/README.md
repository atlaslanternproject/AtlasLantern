# Prove delle regole Firestore e Storage

Controllano `firestore.rules` e `storage.rules` (nella cartella principale) **sul computer**, con gli emulatori di Firestore e di Storage (`rules.test.mjs` e `storage.test.mjs`).
Nessun dato reale, nessun costo: si usa un progetto finto (`demo-atlas`) e niente arriva a Firebase.
Non fanno parte dell'app Flutter: `flutter test` non le lancia.

## Cosa serve (una volta sola)
- Node.js (versione 20 o più recente): `node --version`
- Firebase CLI: `firebase --version`
- Java (lo usa l'emulatore): `java -version`
- La prima volta l'emulatore viene scaricato da Google in automatico.

## Come si lanciano
In PowerShell o nel terminale di VS Code:

```
cd test/firestore_rules
npm install      # solo la prima volta (o se cambia package.json)
npm test
```

Risultato atteso: `N/N come atteso` per Firestore e per Storage e il comando finisce senza errori.
Le righe `KO!` indicano una prova andata diversamente dal previsto.

## Altri due comandi
- `npm run misura`: quanto manca al limite di Firestore (1000 espressioni per richiesta) nei casi peggiori. Un margine sotto 20 è poco.
- `npm run riserva`: prova `riserva.rules`, le regole di riserva da usare se quelle nuove dessero problemi (spiegazione in cima al file).

## Quando lanciarle
- Ogni volta che si modifica `firestore.rules` o `storage.rules`, **prima** di pubblicarle.
- Ogni volta che si cambiano le regole dell'username
  (`lib/features/profile/domain/username_rules.dart`): i limiti devono restare uguali.

## Note
- La cartella `node_modules/` creata da `npm install` non va nel repository (è in `.gitignore`).
- Le righe "evaluation error" / "false for 'create'" stampate dall'emulatore sono normali:
  sono le regole che rifiutano le prove fatte apposta per essere rifiutate.
- `storage.rules.emulator` è solo un segnaposto per avviare l'emulatore di Storage: le regole vere le carica `storage.test.mjs`.
