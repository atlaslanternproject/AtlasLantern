// Colori degli OGGETTI (F4, 09/12/2026): cornice delle card del compendio.
// - oggetti comuni: un colore per CATEGORIA (contenitori, luce e fuoco, consumabili…);
// - oggetti magici: un colore per RARITÀ (comune … artefatto), già pronto per la tappa
//   degli oggetti magici.
// Uguali in tutti gli stili, una serie per il tema scuro e una per il chiaro. Scelti con
// un programma: contrasto ≥ 7 (AAA, vale anche come testo) sulle card di ogni stile, in
// tutte le tavolozze per il daltonismo e con l'alto contrasto; ΔE ≥ 10 tra ogni coppia
// della stessa serie in visione normale, protanopia, deuteranopia e tritanopia
// (test/item_colors_test.dart). Il colore non è mai l'unico segno: c'è sempre il nome
// della categoria o della rarità sulla card.
// Se un colore si confonde o non si legge: cambiarlo qui e rifare il test.
import 'package:flutter/painting.dart';

/// Chiavi = data.category delle voci OBJ.
const Map<String, Color> _catDark = {
  'container': Color(0xFFDDCDA6),
  'light': Color(0xFFFDFFA3),
  'consumable': Color(0xFF4EDA4E),
  'focus': Color(0xFFC6B4F9),
  'utility': Color(0xFFAAF7F8),
  'camp': Color(0xFFF8AAC4),
};

const Map<String, Color> _catLight = {
  'container': Color(0xFF680808),
  'light': Color(0xFF7B4F0A),
  'consumable': Color(0xFF1F5138),
  'focus': Color(0xFF3512E2),
  'utility': Color(0xFF000B85),
  'camp': Color(0xFF4A1C3E),
};

/// Chiavi = data.rarity degli oggetti magici.
const Map<String, Color> _rarDark = {
  'common': Color(0xFFC2C2C2),
  'uncommon': Color(0xFFD6E9C4),
  'rare': Color(0xFF97EFF7),
  'veryRare': Color(0xFFDCADFF),
  'legendary': Color(0xFFFFDC5C),
  'artifact': Color(0xFFF5B184),
};

const Map<String, Color> _rarLight = {
  'common': Color(0xFF3D3D3D),
  'uncommon': Color(0xFF426024),
  'rare': Color(0xFF0D59A0),
  'veryRare': Color(0xFF1D1254),
  'legendary': Color(0xFF541712),
  'artifact': Color(0xFFAA0E5C),
};

/// Categorie degli oggetti, nell'ordine dei filtri.
List<String> get itemCategories => _catDark.keys.toList();

/// Rarità, dalla più comune alla più rara.
List<String> get itemRarities => _rarDark.keys.toList();

/// Colore della categoria; null se sconosciuta.
Color? itemCategoryColor(Object? code, {required bool light}) => (light ? _catLight : _catDark)[code];

/// Colore della rarità; null se sconosciuta.
Color? itemRarityColor(Object? code, {required bool light}) => (light ? _rarLight : _rarDark)[code];

/// Cornice di una voce oggetto: rarità se magica, altrimenti categoria.
Color? itemColor(Map<String, Object?> data, {required bool light}) =>
    itemRarityColor(data['rarity'], light: light) ?? itemCategoryColor(data['category'], light: light);
