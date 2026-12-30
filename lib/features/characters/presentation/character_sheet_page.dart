// PERSONAGGI — la scheda di un personaggio (F5.3, 22/12/2026; sezioni nuove in F5.4–F5.6).
// Intestazione fissa con il nome, freccia indietro ed "Elimina" (Lucien serio).
// Sotto, in ordine: avviso delle modifiche non salvate, avviso "versione più nuova" (si
// guarda ma non si modifica), poi le sezioni della scheda (sheet/…, riquadro comune
// SheetSection). Se il personaggio non c'è più (eliminato altrove) lo dice.
// Per aggiungere una sezione: un widget in sheet/ e una riga in _sections.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/widgets/brand/atlas_loader.dart';
import '../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_list.dart';
import '../../mascot/presentation/guide/guide_steps.dart';
import '../../mascot/presentation/guide/page_guide_gate.dart';
import '../domain/character.dart';
import '../providers/character_providers.dart';
import '../providers/last_character_provider.dart';
import '../providers/portrait_providers.dart';
import 'character_delete.dart';
import 'save_issue_watcher.dart';
import 'inventory/inventory_section.dart';
import 'sheet/base_section.dart';
import 'sheet/load_section.dart';
import 'sheet/portrait_section.dart';
import 'sheet/purse_section.dart';
import 'sheet/rest_section.dart';

class CharacterSheetPage extends ConsumerWidget {
  const CharacterSheetPage({super.key, required this.characterId});

  final String characterId;

  List<Widget> _sections(Character c, bool editable, bool portraits) => [
        if (editable && portraits) PortraitSection(character: c),
        BaseSection(character: c, editable: editable),
        PurseSection(character: c, editable: editable), // F5.4
        LoadSection(character: c), // F5.4
        InventorySection(character: c, editable: editable), // F5.5
        if (editable) RestSection(character: c), // F5.6
      ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(characterListProvider);
    final listing = async.value;
    final c = listing?.byId(characterId);
    void back() => context.canPop() ? context.pop() : context.go(AppRoutes.home);
    Widget body;
    if (listing == null) {
      body = async.hasError
          ? AtlasPageList(children: [AtlasErrorBox(message: l10n.characterLoadError, lucien: true)])
          : const Center(child: AtlasLoader());
    } else if (c == null) {
      body = AtlasPageList(children: [AtlasErrorBox(message: l10n.characterNotFound, info: true)]);
    } else {
      final editable = listing.canEdit(c.id);
      // Ultimo personaggio aperto: "Aggiungi all'inventario" lo propone già scelto (F5.5).
      Future.microtask(() => ref.read(lastCharacterProvider.notifier).opened(c.id));
      body = AtlasPageList(children: [
        const UnsavedChangesBanner(),
        if (!editable) AtlasErrorBox(message: l10n.characterNewerVersion, info: true),
        ..._sections(c, editable, ref.watch(portraitsEnabledProvider)),
      ]);
    }
    final page = AtlasFixedHeaderPage(
      title: c?.base.name ?? l10n.navCharactersPage,
      onBack: back,
      trailing: c == null
          ? null
          : (context, width) => Row(mainAxisSize: MainAxisSize.min, children: [
                const PageGuideButton(page: PageGuides.characterSheet),
                IconButton(
                  key: const Key('character-delete'),
                  tooltip: l10n.characterDelete,
                  icon: AtlasIcon(AtlasIcons.setTrash, color: context.atlas.error),
                  onPressed: () async {
                    if (await confirmDeleteCharacter(context, ref, c) && context.mounted) back();
                  },
                ),
              ]),
      body: SaveIssueWatcher(child: body),
    );
    return c == null ? page : PageGuideGate(page: PageGuides.characterSheet, child: page);
  }
}
