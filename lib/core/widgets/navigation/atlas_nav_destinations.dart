// Voci della navigazione principale, scritte UNA volta sola: le usano sia la
// barra in basso (telefono) sia la barra laterale (tablet e computer).
// Per aggiungere una sezione: una riga qui + la pagina in home_page.dart.
// Icone del proprietario (nav_*), colorate dal tema in atlas_nav_item.dart.
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';
import '../icons/atlas_icon.dart';

class AtlasNavDestination {
  const AtlasNavDestination(this.icon, this.label);
  /// Costante di AtlasIcons.
  final String icon;
  final String label;
}

List<AtlasNavDestination> atlasNavDestinations(BuildContext context) {
  final l10n = context.l10n;
  return [
    AtlasNavDestination(AtlasIcons.navHome, l10n.navHome),
    AtlasNavDestination(AtlasIcons.navCharacters, l10n.navCharacters),
    AtlasNavDestination(AtlasIcons.navCampaigns, l10n.navCampaigns),
    AtlasNavDestination(AtlasIcons.navCompendium, l10n.navCompendium),
    AtlasNavDestination(AtlasIcons.navSettings, l10n.navSettings),
  ];
}
