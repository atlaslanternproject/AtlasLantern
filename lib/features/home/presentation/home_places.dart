// Cosa fa ogni luogo della Home e "Home a elenco" (Q11-4, 09/12/2026).
// - enterPlace: Taverna, Biblioteca, Tavolo e Torre scelgono la voce della navigazione;
//   la Fucina apre "Scegli il dado" (come Impostazioni > Gameplay).
// - HomePlaceList: gli stessi cinque luoghi in card (Aspetto > "Home a elenco", per chi
//   preferisce un elenco o usa un lettore di schermo). Card comuni (AtlasSettingsCard).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/main_shell.dart';
import '../../../core/dice/dice_type.dart';
import '../../../core/dice/dice_type_provider.dart';
import '../../../core/dice/selector/dice_selector_page.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../../core/widgets/settings/atlas_settings_card.dart';
import '../domain/home_place.dart';

/// Apre la pagina del luogo [place].
void enterPlace(BuildContext context, WidgetRef ref, HomePlace place) {
  final index = place.navIndex;
  if (index != null) {
    ref.read(navIndexProvider.notifier).select(index);
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DiceSelectorPage(
        initialDice: ref.read(diceTypeProvider),
        onSelected: (DiceType die) =>
            ref.read(diceTypeProvider.notifier).select(die),
      ),
    ),
  );
}

/// Icona del luogo nella "Home a elenco" (le stesse della navigazione).
String placeIcon(HomePlace p) => switch (p) {
  HomePlace.tavern => AtlasIcons.navCharacters,
  HomePlace.library => AtlasIcons.navCompendium,
  HomePlace.table => AtlasIcons.navCampaigns,
  HomePlace.forge => AtlasIcons.setDice,
  HomePlace.tower => AtlasIcons.navSettings,
};

class HomePlaceList extends ConsumerWidget {
  const HomePlaceList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in homePlacesInOrder)
          Padding(
            padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
            child: AtlasSettingsCard(
              key: Key('place-list-${p.name}'),
              iconAsset: placeIcon(p),
              title: l10n.homePlaceName(p.name),
              subtitle: l10n.homePlacePage(p.name),
              onTap: () => enterPlace(context, ref, p),
            ),
          ),
      ],
    );
  }
}
