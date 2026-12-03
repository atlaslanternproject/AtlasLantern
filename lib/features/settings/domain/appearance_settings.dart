// Preferenze "Aspetto" (idea di AmaterasuAppearance): dimensione del testo,
// carattere per la dislessia (Lexend), tema e navigazione su tablet e computer
// (barra laterale o in basso, decisione del 03/12/2026).
// Solo scelte di visualizzazione, salvate sul dispositivo.
// Valori ammessi qui sotto: se un valore salvato non è valido si usa quello predefinito.

class AppearanceSettings {
  const AppearanceSettings({
    this.textScale = 100,
    this.dyslexiaFont = false,
    this.themeMode = 'dark',
    this.navigation = navigationSide,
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
  }) {
    return AppearanceSettings(
      textScale: textScale ?? this.textScale,
      dyslexiaFont: dyslexiaFont ?? this.dyslexiaFont,
      themeMode: themeMode ?? this.themeMode,
      navigation: navigation ?? this.navigation,
    );
  }

  Map<String, Object> toMap() => {
        'textScale': textScale,
        'dyslexiaFont': dyslexiaFont,
        'themeMode': themeMode,
        'navigation': navigation,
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
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppearanceSettings &&
      other.textScale == textScale &&
      other.dyslexiaFont == dyslexiaFont &&
      other.themeMode == themeMode &&
      other.navigation == navigation;

  @override
  int get hashCode => Object.hash(textScale, dyslexiaFont, themeMode, navigation);
}
