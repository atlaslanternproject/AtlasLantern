// Preferenze "Aspetto" (idea di AmaterasuAppearance): dimensione del testo,
// carattere per la dislessia (Lexend), tema e navigazione su tablet e computer
// (barra laterale o in basso, decisione del 03/12/2026) e "Riduci animazioni"
// (vale anche se è attivo sul dispositivo: app.dart) e la texture dello sfondo
// (pergamena predefinita, pietra o nessuna: core/widgets/layout/atlas_texture.dart).
// Dal 08/12/2026 "texture" contiene lo STILE (anche le 12 classi: core/theme/atlas_style.dart);
// il nome del campo resta uguale per non perdere le scelte salvate.
// Q11-4 (09/12/2026): "Home a elenco" (homeList) = i luoghi della Home in card invece della mappa.
// Da Accessibilità: visione dei colori e alto contrasto (atlas_palette_adapt.dart).
// Solo scelte di visualizzazione, salvate sul dispositivo.
// Valori ammessi qui sotto: se un valore salvato non è valido si usa quello predefinito.

import '../../../core/theme/atlas_palette_adapt.dart';
import '../../../core/theme/atlas_style.dart';
import '../../../core/theme/atlas_texture_kinds.dart';

class AppearanceSettings {
  const AppearanceSettings({
    this.textScale = 100,
    this.dyslexiaFont = false,
    this.themeMode = 'dark',
    this.navigation = navigationSide,
    this.reduceMotion = false,
    this.texture = textureParchment,
    this.colorVision = colorVisionNone,
    this.highContrast = false,
    this.homeList = false,
  });

  /// Dimensione del testo in percentuale.
  final int textScale;

  /// true = tutta l'app con il carattere Lexend.
  final bool dyslexiaFont;

  /// 'dark' (predefinito), 'light' o 'system' (come il dispositivo).
  final String themeMode;

  /// Navigazione su tablet e computer: 'side' (barra laterale, predefinita) o
  /// 'bottom' (barra in basso, come il telefono). Sul telefono non conta.
  final String navigation;

  /// true = meno movimento (AtlasLoader, dadi, effetti). Si somma alla scelta
  /// del dispositivo: basta una delle due.
  final bool reduceMotion;

  /// Texture dello sfondo: 'parchment' (predefinita), 'stone' o 'none'.
  final String texture;

  /// Tavolozza per il daltonismo: 'none', 'protanopia', 'deuteranopia',
  /// 'tritanopia' o 'achromatopsia'.
  final String colorVision;

  /// true = testi secondari e bordi più marcati.
  final bool highContrast;

  /// true = Home a elenco (i cinque luoghi in card, senza la mappa).
  final bool homeList;

  static const List<int> textScales = [100, 110, 120, 130];
  static const List<String> themeModes = ['dark', 'light', 'system'];
  static const String navigationSide = 'side';
  static const String navigationBottom = 'bottom';
  static const List<String> navigations = [navigationSide, navigationBottom];

  AppearanceSettings copyWith({
    int? textScale,
    bool? dyslexiaFont,
    String? themeMode,
    String? navigation,
    bool? reduceMotion,
    String? texture,
    String? colorVision,
    bool? highContrast,
    bool? homeList,
  }) {
    return AppearanceSettings(
      textScale: textScale ?? this.textScale,
      dyslexiaFont: dyslexiaFont ?? this.dyslexiaFont,
      themeMode: themeMode ?? this.themeMode,
      navigation: navigation ?? this.navigation,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      texture: texture ?? this.texture,
      colorVision: colorVision ?? this.colorVision,
      highContrast: highContrast ?? this.highContrast,
      homeList: homeList ?? this.homeList,
    );
  }

  Map<String, Object> toMap() => {
        'textScale': textScale,
        'dyslexiaFont': dyslexiaFont,
        'themeMode': themeMode,
        'navigation': navigation,
        'reduceMotion': reduceMotion,
        'texture': texture,
        'colorVision': colorVision,
        'highContrast': highContrast,
        'homeList': homeList,
      };

  /// Legge un salvataggio; i valori mancanti o non validi tornano ai predefiniti.
  factory AppearanceSettings.fromMap(Map<String, dynamic>? map) {
    const defaults = AppearanceSettings();
    if (map == null) return defaults;
    final scale = map['textScale'];
    final theme = map['themeMode'];
    final nav = map['navigation'];
    return AppearanceSettings(
      textScale: textScales.contains(scale) ? scale as int : defaults.textScale,
      dyslexiaFont: map['dyslexiaFont'] == true,
      themeMode:
          themeModes.contains(theme) ? theme as String : defaults.themeMode,
      navigation: navigations.contains(nav) ? nav as String : defaults.navigation,
      reduceMotion: map['reduceMotion'] == true,
      texture: atlasStyleIds.contains(map['texture'])
          ? map['texture'] as String
          : defaults.texture,
      colorVision: colorVisionModes.contains(map['colorVision'])
          ? map['colorVision'] as String
          : defaults.colorVision,
      highContrast: map['highContrast'] == true,
      homeList: map['homeList'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppearanceSettings &&
      other.textScale == textScale &&
      other.dyslexiaFont == dyslexiaFont &&
      other.themeMode == themeMode &&
      other.navigation == navigation &&
      other.reduceMotion == reduceMotion &&
      other.texture == texture &&
      other.colorVision == colorVision &&
      other.highContrast == highContrast &&
      other.homeList == homeList;

  @override
  int get hashCode =>
      Object.hash(textScale, dyslexiaFont, themeMode, navigation, reduceMotion,
          texture, colorVision, highContrast, homeList);
}
