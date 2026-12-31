// PERSONAGGI — la Taverna: elenco dei personaggi dell'account (F5.3, 22/12/2026).
// Come nel disegno "taverna" (31/12/2026): "Nuovo" accanto al titolo (massimo 20: oltre, il pulsante
// spiega perché) con "3 di 20 personaggi" sotto; poi l'avviso delle modifiche non salvate, se ce ne
// sono, e le righe in ordine di nome (tavern/tavern_row.dart, tocco = scheda), due per fila sul
// computer. Vuota: tavern/tavern_empty.dart.
// Funziona anche senza rete (copia di Firestore sul dispositivo). Guida di Lucien la prima
// volta e con il "?" (guide_steps.dart).
// Modalità sviluppatore (29/12/2026): "Creazione guidata (in prova)" apre i quattro modi di
// creare (creation_method_page.dart). Con FeatureFlags.guidedCreationForAll li apre direttamente
// "Nuovo personaggio", per tutti.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/widgets/brand/atlas_loader.dart';
import '../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_list.dart';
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
import 'character_form_popup.dart';
import 'save_issue_watcher.dart';
import 'tavern/tavern_empty.dart';
import 'tavern/tavern_row.dart';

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
    final async = ref.watch(characterListProvider), list = async.value;
    Widget body;
    if (async.hasError && async.value == null) {
      body = AtlasPageList(children: [AtlasErrorBox(message: l10n.characterLoadError, lucien: true)]);
    } else if (async.value == null) {
      body = const Center(child: AtlasLoader());
    } else {
      final listing = async.value!;
      body = AtlasPageList(children: [
        if (ref.watch(devModeProvider).enabled && !ref.watch(guidedCreationProvider))
          AtlasSettingsCard(
            key: const Key('character-guided'),
            icon: Icons.auto_stories_outlined,
            title: l10n.creationTryTitle,
            subtitle: l10n.creationTryHint,
            onTap: () => context.push(AppRoutes.creation),
          ),
        const UnsavedChangesBanner(),
        if (listing.characters.isEmpty)
          TavernEmpty(
            key: const Key('characters-empty'),
            newButton: GuideTarget(
              id: GuideTargets.charactersNew,
              child: AtlasPrimaryButton(key: const Key('character-new'), text: l10n.characterNew, onPressed: () => _create(context, ref, listing)),
            ),
            onReady: ref.watch(guidedCreationProvider) ? () => context.push(AppRoutes.creationReady) : null,
          )
        else
          GuideTarget(
            id: GuideTargets.charactersList,
            child: LayoutBuilder(builder: (context, c) {
              final columns = c.maxWidth >= AtlasLayout.tabletMinWidth ? 2 : 1;
              final width = (c.maxWidth - AtlasSpacing.sm * (columns - 1)) / columns;
              return Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
                for (final x in listing.characters)
                  SizedBox(width: width, child: TavernRow(key: Key('character-card-${x.id}'), character: x, onTap: () => context.push(AppRoutes.character(x.id)))),
              ]);
            }),
          ),
      ]);
    }
    return PageGuideGate(
      page: PageGuides.characters,
      child: AtlasFixedHeaderPage(
        contentWidth: (w) => AtlasLayout.sheetContentWidth(w, screenWidth: MediaQuery.sizeOf(context).width),
        compactOnPhone: true, // così "Taverna · Personaggi" sta su una riga
        title: l10n.navPageTitle(l10n.navCharacters, l10n.navCharactersPage), // come la barra
        subtitle: list == null ? null : l10n.characterCount(list.characters.length, maxCharacters),
        trailing: (context, width) => Row(mainAxisSize: MainAxisSize.min, children: [
          const PageGuideButton(page: PageGuides.characters),
          if (list != null && list.characters.isNotEmpty)
            GuideTarget(
              id: GuideTargets.charactersNew,
              child: Tooltip(
                message: l10n.characterNew,
                child: FilledButton.icon(
                  key: const Key('character-new'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, AtlasLayout.minTouchTarget),
                    backgroundColor: p.primary,
                    foregroundColor: p.onPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md)),
                  ),
                  onPressed: () => _create(context, ref, list),
                  icon: const AtlasIcon(AtlasIcons.setNewCharacter),
                  label: Text(l10n.characterNewShort),
                ),
              ),
            ),
        ]),
        body: SaveIssueWatcher(child: body),
      ),
    );
  }
}
