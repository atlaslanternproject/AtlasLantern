// SALI DI LIVELLO — la pagina (disegni 04_taverna "livello-1…4" e "livello-fine", 30/12/2026):
// quattro passi (classe, punti ferita, novità, conferma), poi la pagina "Livello N" con "Annulla
// la salita". Le scelte vivono solo qui: uscendo prima della conferma il personaggio non cambia.
// Regole e conti: domain/level_up/. Il salvataggio passa da characterActions come ogni modifica.
// Se non si può salire (niente classe, più classi, 20º livello…) dice perché (levelUpBlock).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/brand/atlas_loader.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../../core/widgets/layout/atlas_page_inset.dart';
import '../../../../core/widgets/layout/atlas_page_list.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../../../creation/domain/creation_draft.dart';
import '../../../creation/presentation/creation_buttons.dart';
import '../../../creation/presentation/creation_names.dart';
import '../../../creation/presentation/creation_theme.dart';
import '../../data/last_level_store.dart';
import '../../domain/character.dart';
import '../../domain/character_validation.dart';
import '../../domain/level_up/level_up_result.dart';
import '../../domain/level_up/level_up_undo.dart';
import '../../domain/level_up/level_up_view.dart';
import '../../providers/character_actions.dart';
import '../../providers/character_providers.dart';
import '../../providers/portrait_providers.dart';
import '../../providers/sheet_providers.dart';
import '../save_issue_watcher.dart';
import 'level_class_step.dart';
import 'level_confirm_step.dart';
import 'level_done.dart';
import 'level_hp_step.dart';
import 'level_news_step.dart';
import 'level_step_bar.dart';
import 'level_titles.dart';

class LevelUpPage extends ConsumerStatefulWidget {
  const LevelUpPage({super.key, required this.characterId});

  final String characterId;

  @override
  ConsumerState<LevelUpPage> createState() => _LevelUpPageState();
}

class _LevelUpPageState extends ConsumerState<LevelUpPage> {
  LevelStep _step = LevelStep.classe;
  CreationDraft _draft = const CreationDraft();

  /// Dado Vita: [_roll] = si tira invece della media; [_die] = il risultato (null = da tirare).
  bool _roll = false;
  int? _die;

  /// Prima e dopo, dopo la conferma.
  (Character, Character)? _done;

  /// I conti si rifanno solo se cambiano le scelte, il personaggio o la Biblioteca.
  LevelUpView? _view;
  LevelUpView _viewOf(CharacterBase base, CreationCatalog catalog) {
    final v = _view;
    if (v != null && identical(v.base, base) && identical(v.catalog, catalog) && identical(v.draft, _draft)) return v;
    return _view = LevelUpView(_draft, catalog, base);
  }

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoutes.character(widget.characterId));

  void _back() {
    if (_done != null || _step == LevelStep.classe) return _leave();
    setState(() => _step = LevelStep.values[_step.index - 1]);
  }

  void _change(LevelUpView v, CreationDraft Function(CreationDraft) f) =>
      setState(() => _draft = cleanLevelDraft(LevelUpView(f(v.draft), v.catalog, v.base)));

  Character _after(LevelUpView v, Character c) => c.copyWith(base: result(v, die: _roll ? _die : null));

  void _confirm(LevelUpView v, Character c) {
    final after = _after(v, c);
    ref.read(characterActionsProvider).update(c, after);
    // Per annullare anche più tardi, da Modifica (level_undo_section.dart).
    ref.read(lastLevelsProvider.notifier).put(c.id, LevelUndo(c.base.build, after.base.build)).ignore();
    setState(() => _done = (c, after));
  }

  Future<void> _undo() async {
    final l10n = context.l10n;
    final (before, after) = _done!;
    final complete = ref.read(characterActionsProvider).undo(before, after);
    ref.read(lastLevelsProvider.notifier).put(before.id, null).ignore();
    await showAtlasMessage(context, complete ? l10n.levelUndone : l10n.characterUndoPartial);
    if (mounted) _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(characterListProvider);
    final c = async.value?.byId(widget.characterId);
    // In ascolto da subito: la pagina finale trova il ritratto già pronto.
    ref.watch(characterPortraitProvider(widget.characterId));
    if (_done case (final before, final after)?) {
      return SaveIssueWatcher(
        child: CreationTheme(child: LevelDone(before: before, after: after, catalog: ref.watch(sheetCatalogProvider), onSheet: _leave, onUndo: _undo)),
      );
    }
    final ready = ref.watch(sheetReadyProvider);
    final catalog = ref.watch(sheetCatalogProvider);
    Widget body;
    if (async.hasError && !async.hasValue) {
      body = AtlasPageList(children: [AtlasErrorBox(message: l10n.characterLoadError, lucien: true)]);
    } else if (!async.hasValue || !ready) {
      body = const Center(child: AtlasLoader());
    } else if (c == null) {
      body = AtlasPageList(children: [AtlasErrorBox(message: l10n.characterNotFound, info: true)]);
    } else if (levelUpBlock(c, catalog, editable: async.value!.canEdit(c.id)) case final why?) {
      body = AtlasPageList(children: [AtlasErrorBox(key: const Key('level-blocked'), message: l10n.levelBlocked(why), info: true)]);
    } else {
      final view = _viewOf(c.base, catalog);
      body = Builder(builder: (context) => _steps(context, view, c)); // il margine è quello della pagina
    }
    return PopScope(
      canPop: _step == LevelStep.classe,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: CreationTheme(
        child: AtlasFixedHeaderPage(
          compactOnPhone: true,
          title: c == null ? l10n.levelUpOpen : l10n.levelUpTitle(c.base.name, (c.base.build.level + 1).clamp(1, maxLevelOfCharacter)),
          onBack: _back,
          trailing: (_, _) => const SizedBox.shrink(), // così il titolo sta su una riga
          body: SaveIssueWatcher(child: body),
        ),
      ),
    );
  }

  Widget _steps(BuildContext context, LevelUpView v, Character c) {
    final l10n = context.l10n;
    final p = context.atlas;
    final inset = AtlasPageInset.of(context);
    final phone = AtlasLayout.isPhone(context);
    final gap = SizedBox(height: phone ? AtlasSpacing.sm2 : AtlasSpacing.md);
    final names = CreationNames.of(context, v.catalog);
    final last = _step == LevelStep.conferma;
    // Le scelte possono tornare incomplete se il personaggio cambia su un altro dispositivo.
    final missing = _step.index >= LevelStep.news.index ? v.missing : const [];
    final invalid = last && missing.isEmpty && validateCharacter(_after(v, c)).isNotEmpty;
    final ok = missing.isEmpty && !invalid && (_step.index < LevelStep.hp.index || !_roll || _die != null);
    return SingleChildScrollView(
      key: PageStorageKey('level-list-${_step.name}'),
      padding: EdgeInsets.fromLTRB(inset, 0, inset, phone ? AtlasSpacing.sm2 : AtlasSpacing.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LevelStepBar(current: _step),
        gap,
        switch (_step) {
          LevelStep.classe => LevelClassStep(view: v),
          LevelStep.hp => LevelHpStep(
              view: v,
              character: c,
              roll: _roll,
              die: _die,
              onRoll: (x) => setState(() => _roll = x),
              onDie: (n) => setState(() => _die = n),
            ),
          LevelStep.news => LevelNewsStep(view: v, onChange: (f) => _change(v, f)),
          LevelStep.conferma => LevelConfirmStep(view: v, before: c, after: _after(v, c)),
        },
        gap,
        if (missing.isNotEmpty) ...[
          Text(
            l10n.levelMissing([for (final m in missing) levelChoiceTitle(l10n, names, v, m)].join(', ')),
            key: const Key('level-missing'),
            style: AtlasText.subtitle.copyWith(color: p.gold),
          ),
          gap,
        ],
        if (invalid) ...[AtlasErrorBox(message: l10n.levelBlocked('invalid')), gap],
        CreationButtons(
          onBack: _back,
          nextLabel: last ? l10n.creationConfirm : l10n.creationNext,
          color: last ? null : p.primary,
          stretch: true,
          onNext: !ok ? null : (last ? () => _confirm(v, c) : () => setState(() => _step = LevelStep.values[_step.index + 1])),
        ),
      ]),
    );
  }
}
