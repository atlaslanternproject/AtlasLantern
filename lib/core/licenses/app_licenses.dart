// Licenze aggiunte a mano alla pagina delle licenze di Flutter
// (Impostazioni > Informazioni > Licenze): modelli 3D dei dadi e caratteri Lexend, Cinzel, Alegreya e Roboto.
// Le librerie si aggiungono da sole. Si registra una volta in main.dart.
// Attribuzione dei dadi richiesta dalla licenza CC BY 4.0: tenerla anche nei Crediti
// (infoCreditsBody in lib/l10n/app_*.arb).
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Testo dell'attribuzione dei modelli 3D dei dadi (fonte: indicazioni del proprietario, 02/12/2026).
const String diceModelsAttribution =
    '"Dungeons and Dragons Dice Set" di/by JayDesigns3D '
    '(https://sketchfab.com/JayDesigns)\n'
    'https://sketchfab.com/3d-models/dungeons-and-dragons-dice-set-163950cff9694fe1a686d22fe7737236\n'
    'Licenza/License: CC Attribution 4.0 (CC BY 4.0) — '
    'https://creativecommons.org/licenses/by/4.0/\n'
    'Modificati per AtlasLantern (colori e numeri). / '
    'Modified for AtlasLantern (colours and numbers).';

void registerAppLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      ['Dungeons and Dragons Dice Set (JayDesigns3D)'],
      diceModelsAttribution,
    );
  });
  // Carattere Lexend: testo ufficiale della licenza SIL OFL 1.1 (file nell'app).
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      ['Lexend'],
      await rootBundle.loadString('assets/fonts/lexend/OFL.txt'),
    );
  });
  // Carattere Cinzel dei titoli: testo ufficiale della licenza SIL OFL 1.1 (file nell'app).
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      ['Cinzel'],
      await rootBundle.loadString('assets/fonts/cinzel/OFL.txt'),
    );
  });
  // Carattere Alegreya dei testi: testo ufficiale della licenza SIL OFL 1.1 (file nell'app).
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      ['Alegreya'],
      await rootBundle.loadString('assets/fonts/alegreya/OFL.txt'),
    );
  });
  // Carattere Roboto (riserva del motore grafico sul sito): licenza Apache 2.0 (file nell'app).
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      ['Roboto'],
      await rootBundle.loadString('assets/fonts/roboto/LICENSE.txt'),
    );
  });
}
