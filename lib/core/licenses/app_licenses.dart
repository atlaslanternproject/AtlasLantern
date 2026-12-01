// Licenze aggiunte a mano alla pagina delle licenze di Flutter
// (Impostazioni > Informazioni > Licenze): modelli 3D dei dadi e, dal
// sotto-passo 4, il carattere Lexend. Le librerie si aggiungono da sole.
// Si registra una volta in main.dart.
import 'package:flutter/foundation.dart';

void registerAppLicenses() {
  LicenseRegistry.addLicense(() async* {
    // Testo DA CONFERMARE con il proprietario (autore dei modelli).
    yield const LicenseEntryWithLineBreaks(
      ['AtlasLantern — modelli 3D dei dadi / 3D dice models'],
      'Modelli 3D dei dadi (d4, d6, d8, d10, d12, d20) creati per AtlasLantern '
      'dal proprietario del progetto. Tutti i diritti riservati.\n\n'
      '3D dice models (d4, d6, d8, d10, d12, d20) made for AtlasLantern by the '
      'project owner. All rights reserved.',
    );
  });
}
