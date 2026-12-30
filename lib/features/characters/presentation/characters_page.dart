// PERSONAGGI — la Taverna: elenco dei personaggi dell'account (F5.3, 22/12/2026).
// In alto "Nuovo personaggio" (massimo 20: oltre, il pulsante spiega perché) e "3 di 20
// personaggi"; poi l'avviso delle modifiche non salvate, se ce ne sono, e le carte dei
// personaggi in ordine di nome (tocco = scheda). Vuota: Lucien spiega cosa fare.
// Funziona anche senza rete (copia di Firestore sul dispositivo). Guida di Lucien la prima
// volta e con il "?" (guide_steps.dart). Componenti comuni: AtlasFixedHeaderPage,
// AtlasPageList, AtlasSettingsCard, AtlasPrimaryButton.
// Modalità sviluppatore (29/12/2026): "Creazione guidata (in prova)" apre i quattro modi di
// creare (creation_method_page.dart). Con FeatureFlags.guidedCreationForAll li apre direttamente
// "Nuovo personaggio", per tutti.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/brand/atlas_loader.dart';
import '../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_list.dart';
import '../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';
import '../../../core/widgets/settings/atlas_settings_card.dart';
import '../../creation/data/creation_open_provider.dart';
import '../../mascot/presentation/guide/guide_steps.dart';
import '../../settings/provider/dev_mode_provider.dart';
import '../../mascot/presentation/guide/guide_target.dart';
import '../../mascot/presentation/guide/page_guide_gate.dart';
import '../domain/character_limits.dart';
import '../domain/character_listing.dart';
import '../providers/character_actions.dart';
import '../providers/character_providers.dart';
import '../providers/portrait_providers.dart';
import 'character_form_popup.dart';
import 'character_labels.dart';
import 'portrait/ornate_portrait.dart';
import 'save_issue_watcher.dart';

/// Misura di Lucien quando la Taverna è vuota (se troppo grande: cambiare qui).
const double _lucienSize = 96;

/// Ritratto nella carta di un personaggio (senza ritratto resta l'icona).
const double _portraitSize = 48;

class CharactersPage extends ConsumerWidget {
  const CharactersPage({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref, CharacterListing listing) async {
    final l10n = context.l10n;
    if (!listing.canCreate) {
      await showAtlasMessage(context, l10n.characterLimitReached(maxCharacters));
      return;
    }
    if (ref.read(guidedCreationProvider)) {
      context.push(AppRoutes.creation);
      return;
    }
    final base = await showCharacterForm(context);
    if (base == null || !context.mounted) return;
    final id = ref.read(characterActionsProvider).create(base);
    if (id != null) context.push(AppRoutes.character(id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final async = ref.watch(characterListProvider);
    Widget body;
    if (async.hasError && async.value == null) {
      body = AtlasPageList(children: [AtlasErrorBox(message: l10n.characterLoadError, lucien: true)]);
    } else if (async.value == null) {
      body = const Center(child: AtlasLoader());
    } else {
      final listing = async.value!;
      body = AtlasPageList(children: [
        GuideTarget(
          id: GuideTargets.charactersNew,
          child: AtlasPrimaryButton(
            key: const Key('character-new'),
            text: l10n.characterNew,
            icon: const AtlasIcon(AtlasIcons.setNewCharacter),
            onPressed: () => _create(context, ref, listing),
          ),
        ),
        if (ref.watch(devModeProvider).enabled && !ref.watch(guidedCreationProvider))
          AtlasSettingsCard(
            key: const Key('character-guided'),
            icon: Icons.auto_stories_outlined,
            title: l10n.creationTryTitle,
            subtitle: l10n.creationTryHint,
            onTap: () => context.push(AppRoutes.creation),
          ),
        Text(
          l10n.characterCount(listing.characters.length, maxCharacters),
          textAlign: TextAlign.center,
          style: AtlasText.subtitle.copyWith(color: p.textMuted),
        ),
        const UnsavedChangesBanner(),
        if (listing.characters.isEmpty)
          Row(key: const Key('characters-empty'), crossAxisAlignment: CrossAxisAlignment.end, children: [
            const AtlasMascot(mood: LucienMood.saluta, size: _lucienSize),
            Expanded(
              child: AtlasSpeechBubble(
                speaker: l10n.mascotName,
                text: '${l10n.characterEmptyTitle}. ${l10n.characterEmptyBody}',
              ),
            ),
          ])
        else
          GuideTarget(
            id: GuideTargets.charactersList,
            child: Column(children: [
              for (final c in listing.characters)
                Padding(
                  padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
                  child: AtlasSettingsCard(
                    key: Key('character-card-${c.id}'),
                    iconAsset: AtlasIcons.navCharacters,
                    leading: switch (ref.watch(characterPortraitProvider(c.id))) {
                      final image? => RoundPortrait(image: image, size: _portraitSize, fallback: AtlasIcon(AtlasIcons.navCharacters, color: p.primary)),
                      null => null,
                    },
                    title: c.base.name,
                    subtitle: characterSummaryText(l10n, c.base),
                    onTap: () => context.push(AppRoutes.character(c.id)),
                  ),
                ),
            ]),
          ),
      ]);
    }
    return PageGuideGate(
      page: PageGuides.characters,
      child: AtlasFixedHeaderPage(
        compactOnPhone: true, // così "Taverna · Personaggi" sta su una riga
        title: l10n.navPageTitle(l10n.navCharacters, l10n.navCharactersPage), // come la barra
        trailing: (context, width) => const PageGuideButton(page: PageGuides.characters),
        body: SaveIssueWatcher(child: body),
      ),
    );
  }
}
