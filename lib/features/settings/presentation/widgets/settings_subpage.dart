// Base comune di tutte le sottopagine delle impostazioni (come in AmaterasuTrip):
// intestazione FISSA in alto (AtlasFixedHeaderPage) e sotto l'elenco delle voci
// che scorre, con la stessa distanza. Ogni sottopagina passa solo titolo,
// sottotitolo e voci.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../../core/widgets/layout/atlas_page_list.dart';

class SettingsSubpage extends StatelessWidget {
  const SettingsSubpage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AtlasFixedHeaderPage(
      title: title,
      subtitle: subtitle,
      onBack: () => context.pop(),
      // Margini, larghezza massima e distanza tra le voci: AtlasPageList.
      body: AtlasPageList(children: children),
    );
  }
}
