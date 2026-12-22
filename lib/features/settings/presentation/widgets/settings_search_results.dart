// Risultati della ricerca nelle impostazioni: una card per voce con la pagina in
// cui si trova (es. "Tema" · Aspetto); al tocco apre quella pagina.
// Nessun risultato: un testo semplice (file di traduzione).
import 'package:flutter/material.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/widgets/layout/atlas_page_list.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import 'settings_search.dart';

class SettingsSearchResults extends StatelessWidget {
  const SettingsSearchResults({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final found = searchSettings(settingsSearchIndex(context), query);
    if (found.isEmpty) {
      return AtlasPageList(children: [
        Text(
          context.l10n.settingsSearchEmpty,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.atlas.textMuted),
        ),
      ]);
    }
    return AtlasPageList(children: [
      for (final entry in found)
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setSubItem,
          title: entry.title,
          subtitle: entry.page,
          onTap: () => context.push(entry.route),
        ),
    ]);
  }
}
