// Voci della navigazione principale, scritte UNA volta sola: le usano sia la
// barra in basso (telefono) sia la barra laterale (tablet e computer).
// Per aggiungere una sezione: una riga qui + la pagina in home_page.dart.
// Dal 09/12/2026 (correzioni, punto 4) le voci sono i LUOGHI di Atlas (Mappa, Taverna,
// Tavolo, Biblioteca, Torre) con le loro icone (place_glyphs.dart); il lettore di
// schermo legge anche la funzione (es. "Taverna, Personaggi").
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';
import 'place_glyphs.dart';

class AtlasNavDestination {
  const AtlasNavDestination(this.icon, this.label, this.spoken);

  final PlaceGlyph icon;

  /// Nome del luogo scritto nella barra (uguale all'inizio del titolo della pagina).
  final String label;

  /// Nome letto dal lettore di schermo: luogo + funzione.
  final String spoken;
}

List<AtlasNavDestination> atlasNavDestinations(BuildContext context) {
  final l10n = context.l10n;
  AtlasNavDestination d(PlaceGlyph icon, String label, String page) =>
      AtlasNavDestination(icon, label, l10n.navSpoken(label, page));
  return [
    d(PlaceGlyph.map, l10n.navHome, l10n.navHomePage),
    d(PlaceGlyph.tavern, l10n.navCharacters, l10n.navCharactersPage),
    d(PlaceGlyph.table, l10n.navCampaigns, l10n.navCampaignsPage),
    d(PlaceGlyph.library, l10n.navCompendium, l10n.navCompendiumPage),
    d(PlaceGlyph.tower, l10n.navSettings, l10n.navSettingsPage),
  ];
}
