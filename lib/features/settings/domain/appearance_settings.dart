// Preferenze "Aspetto" (idea di AmaterasuAppearance): dimensione del testo,
// carattere per la dislessia (Lexend) e, dal sotto-passo 5, il tema.
// Solo scelte di visualizzazione, salvate sul dispositivo (online con S13).
// Valori ammessi qui sotto: se un valore salvato non è valido si usa quello predefinito.

class AppearanceSettings {
  const AppearanceSettings({
    this.textScale = 100,
    this.dyslexiaFont = false,
    this.themeMode = 'dark',
  });

  /// Dimensione del testo in percentuale.
  final int textScale;

  /// true = tutta l'app con il carattere Lexend.
  final bool dyslexiaFont;

  /// 'dark' (predefinito), 'light' o 'system' (come il dispositivo).
  final String themeMode;

  static const List<int> textScales = [100, 110, 120, 130];
  static const List<String> themeModes = ['dark', 'light', 'system'];

  AppearanceSettings copyWith({
    int? textScale,
    bool? dyslexiaFont,
    String? themeMode,
  }) {
    return AppearanceSettings(
      textScale: textScale ?? this.textScale,
      dyslexiaFont: dyslexiaFont ?? this.dyslexiaFont,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, Object> toMap() => {
        'textScale': textScale,
        'dyslexiaFont': dyslexiaFont,
        'themeMode': themeMode,
      };

  /// Legge un salvataggio; i valori mancanti o non validi tornano ai predefiniti.
  factory AppearanceSettings.fromMap(Map<String, dynamic>? map) {
    const defaults = AppearanceSettings();
    if (map == null) return defaults;
    final scale = map['textScale'];
    final theme = map['themeMode'];
    return AppearanceSettings(
      textScale: textScales.contains(scale) ? scale as int : defaults.textScale,
      dyslexiaFont: map['dyslexiaFont'] == true,
      themeMode:
          themeModes.contains(theme) ? theme as String : defaults.themeMode,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppearanceSettings &&
      other.textScale == textScale &&
      other.dyslexiaFont == dyslexiaFont &&
      other.themeMode == themeMode;

  @override
  int get hashCode => Object.hash(textScale, dyslexiaFont, themeMode);
}
