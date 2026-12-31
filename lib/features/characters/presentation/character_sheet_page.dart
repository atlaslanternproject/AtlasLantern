// PERSONAGGI — la scheda di un personaggio (F5.3, 22/12/2026; a linguette dal 30/12/2026, disegni
// 04_taverna). Intestazione fissa con nome, specie, classe e livello, e l'ingranaggio del menu
// (sheet/sheet_menu.dart: Modifica, guida, Elimina con Lucien serio).
// Sotto: avviso delle modifiche non salvate, avviso "versione più nuova" (si guarda ma non si
// modifica) e la linguetta aperta. La cornice (telefono, computer) è sheet/sheet_frame.dart.
// Se il personaggio non c'è più (eliminato altrove) lo dice.
// Per aggiungere una sezione: un widget in sheet/ e una riga in _content.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/widgets/brand/atlas_loader.dart';
import '../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../core/widgets/icons/atlas_icon.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_list.dart';
import '../../mascot/presentation/guide/guide_steps.dart';
import '../../mascot/presentation/guide/page_guide_gate.dart';
import '../../mascot/provider/guide_session_provider.dart';
import '../domain/character.dart';
import '../domain/level_up/level_up_view.dart';
import '../providers/character_providers.dart';
import '../providers/last_character_provider.dart';
import '../providers/portrait_providers.dart';
import '../providers/sheet_providers.dart';
import 'character_delete.dart';
import 'character_labels.dart';
import 'save_issue_watcher.dart';
import 'sheet/bag/bag_tab.dart';
import 'sheet/features/features_tab.dart';
import 'sheet/overview/overview_tab.dart';
import 'sheet/sheet_edit.dart';
import 'sheet/sheet_frame.dart';
import 'sheet/sheet_menu.dart';
import 'sheet/sheet_tabs.dart';
import 'sheet/state/play_change.dart';
import 'sheet/spells/spells_tab.dart';
import 'sheet/story/story_tab.dart';

class CharacterSheetPage extends ConsumerStatefulWidget {
  const CharacterSheetPage({super.key, required this.characterId});

  final String characterId;

  @override
  ConsumerState<CharacterSheetPage> createState() => _CharacterSheetPageState();
}

class _CharacterSheetPageState extends ConsumerState<CharacterSheetPage> {
  SheetTab _tab = SheetTab.scheda;

  /// Aperta la pagina "Tutte e tiri salvezza" dentro la linguetta Scheda.
  bool _allChecks = false;

  /// Vista Battaglia della linguetta Scheda.
  bool _battle = false;

  bool get _inside => _tab == SheetTab.scheda && _allChecks;

  /// Sul computer il comando sta a sinistra ed è sempre visibile: apre anche la linguetta giusta.
  void _setBattle(bool on) => setState(() {
        _battle = on;
        _tab = SheetTab.scheda;
        _allChecks = false;
      });

  /// La freccia torna prima dalla pagina delle abilità, poi dalla scheda.
  void _back() {
    if (_inside) return setState(() => _allChecks = false);
    context.canPop() ? context.pop() : context.go(AppRoutes.home);
  }

  List<Widget> _content(Character c, bool editable) => switch (_tab) {
        SheetTab.scheda => [OverviewTab(character: c, editable: editable, battle: _battle, onBattle: _setBattle, allChecks: _allChecks, onAllChecks: (v) => setState(() => _allChecks = v))],
        SheetTab.magia => [SpellsTab(character: c, editable: editable)],
        SheetTab.borsa => [BagTab(character: c, editable: editable)],
        SheetTab.privilegi => [FeaturesTab(character: c, editable: editable)],
        SheetTab.storia => [StoryTab(key: ValueKey('story-${c.id}'), character: c, editable: editable)],
      };

  Future<void> _menu(Character c, bool editable) async {
    final command = await showSheetMenu(context, name: c.base.name, editable: editable);
    if (!mounted) return;
    switch (command) {
      case SheetCommand.edit:
        await editCharacterBase(context, ref, c);
      case SheetCommand.guide:
        ref.read(guideSessionProvider.notifier).replay(PageGuides.characterSheet);
      case SheetCommand.delete:
        if (await confirmDeleteCharacter(context, ref, c) && mounted) _back();
      case null:
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(characterListProvider);
    final listing = async.value;
    final c = listing?.byId(widget.characterId);
    Widget body;
    var editable = false;
    if (listing == null) {
      body = async.hasError
          ? AtlasPageList(children: [AtlasErrorBox(message: l10n.characterLoadError, lucien: true)])
          : const Center(child: AtlasLoader());
    } else if (c == null) {
      body = AtlasPageList(children: [AtlasErrorBox(message: l10n.characterNotFound, info: true)]);
    } else {
      editable = listing.canEdit(c.id);
      // Ultimo personaggio aperto: "Aggiungi all'inventario" lo propone già scelto (F5.5).
      Future.microtask(() => ref.read(lastCharacterProvider.notifier).opened(c.id));
      // Il ritratto resta in ascolto anche nelle altre linguette: così tornando su Scheda non riparte.
      ref.watch(characterPortraitProvider(c.id));
      final wide = SheetFrame.isWide(context);
      body = SheetFrame(
        tab: _tab,
        page: _inside ? 'checks' : _tab.name,
        onTab: (t) => setState(() {
          _tab = t;
          _allChecks = false;
        }),
        notices: [
          const UnsavedChangesBanner(),
          PlayUndoRow(characterId: c.id),
          if (!editable) AtlasErrorBox(message: l10n.characterNewerVersion, info: true),
        ],
        side: wide ? [OverviewSide(character: c, editable: editable, battle: _battle, onBattle: _setBattle)] : const [],
        content: _content(c, editable),
      );
    }
    final who = c == null ? '' : characterWho(context, ref.watch(sheetCatalogProvider), c.base);
    // La freccia "Sali di livello" c'è solo quando si può davvero salire.
    final levelUp = c != null && editable && ref.watch(sheetReadyProvider) && levelUpBlock(c, ref.watch(sheetCatalogProvider), editable: editable) == null;
    final page = AtlasFixedHeaderPage(
      title: c?.base.name ?? l10n.navCharactersPage,
      subtitle: who.isEmpty ? null : who,
      compactOnPhone: true,
      contentWidth: (w) => AtlasLayout.sheetContentWidth(w, screenWidth: MediaQuery.sizeOf(context).width),
      onBack: _back,
      trailing: c == null
          ? null
          : (context, width) => Row(mainAxisSize: MainAxisSize.min, children: [
                if (levelUp)
                  IconButton(
                    key: const Key('character-level-up'),
                    tooltip: l10n.levelUpOpen,
                    icon: const AtlasIcon(AtlasIcons.setLevelUp),
                    onPressed: () => context.push(AppRoutes.characterLevelUp(c.id)),
                  ),
                IconButton(
                  key: const Key('character-menu'),
                  tooltip: l10n.sheetMenu,
                  icon: const AtlasIcon(AtlasIcons.navSettings),
                  onPressed: () => _menu(c, editable),
                ),
              ]),
      body: SaveIssueWatcher(child: body),
    );
    if (c == null) return page;
    // Anche il tasto Indietro del telefono torna prima dalla pagina delle abilità.
    return PopScope(
      canPop: !_inside,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(() => _allChecks = false);
      },
      child: PageGuideGate(page: PageGuides.characterSheet, child: page),
    );
  }
}
