// Voci della navigazione principale, scritte UNA volta sola: le usano sia la
// barra in basso (telefono) sia la barra laterale (tablet e computer).
// Per aggiungere una sezione: una riga qui + la pagina in home_page.dart.
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';

class AtlasNavDestination {
  const AtlasNavDestination(this.icon, this.label);
  final IconData icon;
  final String label;
}

List<AtlasNavDestination> atlasNavDestinations(BuildContext context) {
  final l10n = context.l10n;
  return [
    AtlasNavDestination(Icons.home_rounded, l10n.navHome),
    AtlasNavDestination(Icons.groups_rounded, l10n.navCharacters),
    AtlasNavDestination(Icons.shield_rounded, l10n.navCampaigns),
    AtlasNavDestination(Icons.menu_book_rounded, l10n.navCompendium),
    AtlasNavDestination(Icons.settings_rounded, l10n.navSettings),
  ];
}
