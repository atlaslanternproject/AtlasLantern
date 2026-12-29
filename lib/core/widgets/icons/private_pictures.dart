// Immagini PRIVATE in memoria (29/12/2026, Parte 5): icone e mappe che arrivano SOLO con il
// pacchetto privato (mai negli asset, mai su Hosting, mai nel repository). Le riempie
// compendium/data/private_files.dart dopo l'accesso di chi è nella lista del gruppo; restano
// vuote per ospiti e per chi non è nella lista. Nomi: "<ID>.png" (tema scuro), "<ID>.light.png"
// (tema chiaro), oppure il nome del file (es. una mappa). ThemedPictureIcon le guarda prima
// degli asset. Se un'icona privata non si vede: controllare il nome del file nel manifest.
import 'package:flutter/foundation.dart';

class PrivatePictures {
  PrivatePictures._();

  /// Nome del file → contenuto. Cambia quando si scarica o si cancella il privato.
  static final ValueNotifier<Map<String, Uint8List>> files = ValueNotifier(const {});

  /// Contenuto del file [name], o null.
  static Uint8List? of(String name) => files.value[name];

  /// Nome privato dell'icona di un asset ("assets/models/items_light/X.png" → "X.light.png").
  static String nameForAsset(String asset) {
    final parts = asset.split('/');
    final file = parts.last;
    final light = parts.length > 1 && parts[parts.length - 2].endsWith('_light');
    return light ? file.replaceFirst(RegExp(r'\.png$'), '.light.png') : file;
  }
}
