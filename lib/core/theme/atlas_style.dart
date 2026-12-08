// Stili dell'app (Impostazioni > Aspetto > Stile, 08/12/2026): Pietra, Pergamena,
// Nessuno e uno stile per ognuna delle 12 classi 2024. Solo DATI (colori e scena):
// - accent: colore d'accento nel tema scuro (dall'anteprima approvata,
//   risorse/grafica/Animations/stili_classe.html); nel tema chiaro si scurisce da solo
//   fino a leggersi bene (atlas_style_palette.dart);
//   null = resta la palette di Atlas (Pietra, Pergamena e Nessuno: aspetto approvato);
// - dark / light: le due tinte della sfumatura dello sfondo (null = sfondo di Atlas);
// - texture: segni fissi della pietra o della pergamena (atlas_texture.dart);
// - extra: colori in più della scena (es. scintille del Guerriero), solo decorativi.
// La scena animata ha lo STESSO codice dello stile (style_scenes/).
// I codici sono salvati nelle preferenze (campo "texture"): non cambiarli.
// Se un colore non va: cambiarlo qui; i test controllano i contrasti di tutti gli stili.
import 'package:flutter/painting.dart';
import 'atlas_texture_kinds.dart';

class AtlasStyle {
  const AtlasStyle(this.id,
      {this.accent, this.dark, this.light, this.texture = textureNone, this.extra = const []});

  final String id;
  final Color? accent;
  final List<Color>? dark;
  final List<Color>? light;
  final String texture;

  /// Colori in più della scena (scintille, riflessi), solo decorativi.
  final List<Color> extra;

  bool get isClass => accent != null;
}

/// Codici degli stili delle classi (inglese, come gli identificativi del compendio).
const String styleBarbarian = 'barbarian';
const String styleBard = 'bard';
const String styleCleric = 'cleric';
const String styleDruid = 'druid';
const String styleFighter = 'fighter';
const String styleRogue = 'rogue';
const String styleWizard = 'wizard';
const String styleMonk = 'monk';
const String stylePaladin = 'paladin';
const String styleRanger = 'ranger';
const String styleSorcerer = 'sorcerer';
const String styleWarlock = 'warlock';

/// Tutti gli stili, nell'ordine in cui compaiono in Aspetto.
const List<AtlasStyle> atlasStyles = [
  AtlasStyle(textureParchment, texture: textureParchment),
  AtlasStyle(textureStone, texture: textureStone),
  AtlasStyle(textureNone),
  AtlasStyle(styleBarbarian,
      accent: Color(0xFFFF7A3D),
      dark: [Color(0xFF2E140C), Color(0xFF120806)],
      light: [Color(0xFFF6E6DD), Color(0xFFEBCDBE)]),
  AtlasStyle(styleBard,
      accent: Color(0xFFF08BD8),
      dark: [Color(0xFF2A1430), Color(0xFF110814)],
      light: [Color(0xFFF6E7F3), Color(0xFFEBCFE5)]),
  AtlasStyle(styleCleric,
      accent: Color(0xFFF3E6B8),
      dark: [Color(0xFF26231A), Color(0xFF0F0E0A)],
      light: [Color(0xFFFAF6E8), Color(0xFFEEE5C8)]),
  AtlasStyle(styleDruid,
      accent: Color(0xFF8FE08A),
      dark: [Color(0xFF12301A), Color(0xFF07120A)],
      light: [Color(0xFFE9F5E6), Color(0xFFD3EACD)]),
  AtlasStyle(styleFighter,
      accent: Color(0xFFC3D0DC),
      dark: [Color(0xFF1F2730), Color(0xFF0B0E12)],
      light: [Color(0xFFEEF1F4), Color(0xFFD7DDE3)],
      extra: [Color(0xFFFFD9A0)]), // scintille
  AtlasStyle(styleRogue,
      accent: Color(0xFF7FC4B4),
      dark: [Color(0xFF132524), Color(0xFF060C0C)],
      light: [Color(0xFFE5F1EE), Color(0xFFCCE2DD)],
      extra: [Color(0xFFFFFFFF)]), // luccichio della lama
  AtlasStyle(styleWizard,
      accent: Color(0xFF8FCBFF),
      dark: [Color(0xFF14284A), Color(0xFF070F1E)],
      light: [Color(0xFFE8F1FB), Color(0xFFCFE0F3)]),
  AtlasStyle(styleMonk,
      accent: Color(0xFFFFB067),
      dark: [Color(0xFF2C1E10), Color(0xFF110B05)],
      light: [Color(0xFFF8EEE2), Color(0xFFEEDBC2)]),
  AtlasStyle(stylePaladin,
      accent: Color(0xFFDCE6FF),
      dark: [Color(0xFF1E2638), Color(0xFF0A0D15)],
      light: [Color(0xFFF1F4FB), Color(0xFFDCE3F2)]),
  AtlasStyle(styleRanger,
      accent: Color(0xFFB5D47E),
      dark: [Color(0xFF1C2614), Color(0xFF0A0F07)],
      light: [Color(0xFFEEF3E4), Color(0xFFDAE6C8)]),
  AtlasStyle(styleSorcerer,
      accent: Color(0xFFFF7F5C),
      dark: [Color(0xFF2E120C), Color(0xFF110605)],
      light: [Color(0xFFF8E7E1), Color(0xFFEECDC2)],
      // scintille di magia selvaggia
      extra: [Color(0xFFFF7F5C), Color(0xFFFFD27A), Color(0xFFC18BFF), Color(0xFF8FE3FF)]),
  AtlasStyle(styleWarlock,
      accent: Color(0xFFB88CFF),
      dark: [Color(0xFF1E1236), Color(0xFF0A0614)],
      light: [Color(0xFFEFE8FA), Color(0xFFDCCFF2)]),
];

/// Stile da un codice salvato; se sconosciuto → Pergamena (il predefinito).
AtlasStyle atlasStyleOf(String id) =>
    atlasStyles.firstWhere((s) => s.id == id, orElse: () => atlasStyles.first);

/// Codici validi (per leggere le preferenze salvate).
final List<String> atlasStyleIds = [for (final s in atlasStyles) s.id];
