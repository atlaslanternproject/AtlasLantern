// Stili dell'app (Impostazioni > Aspetto > Stile, 08/12/2026): Pietra, Pergamena,
// Nessuno e uno stile per ognuna delle 12 classi 2024. Solo DATI (colori e scena):
// - accent: colore d'accento nel tema scuro (dall'anteprima approvata,
//   risorse/grafica/Animations/stili_classe.html); nel tema chiaro si scurisce da solo
//   fino a leggersi bene (atlas_style_palette.dart);
//   null = resta la palette di Atlas (Pietra, Pergamena e Nessuno: aspetto approvato);
// - dark / light: le due tinte della sfumatura dello sfondo (null = sfondo di Atlas);
// - texture: segni fissi della pietra o della pergamena (atlas_texture.dart).
// La scena animata ha lo STESSO codice dello stile (style_scenes/).
// I codici sono salvati nelle preferenze (campo "texture"): non cambiarli.
// Se un colore non va: cambiarlo qui; i test controllano i contrasti di tutti gli stili.
import 'package:flutter/painting.dart';
import 'atlas_texture_kinds.dart';

class AtlasStyle {
  const AtlasStyle(this.id, {this.accent, this.dark, this.light, this.texture = textureNone});

  final String id;
  final Color? accent;
  final List<Color>? dark;
  final List<Color>? light;
  final String texture;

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
];

/// Stile da un codice salvato; se sconosciuto → Pergamena (il predefinito).
AtlasStyle atlasStyleOf(String id) =>
    atlasStyles.firstWhere((s) => s.id == id, orElse: () => atlasStyles.first);

/// Codici validi (per leggere le preferenze salvate).
final List<String> atlasStyleIds = [for (final s in atlasStyles) s.id];
