// CREAZIONE — un personaggio pronto (disegno "pronto", 30/12/2026): cornice, i quattro numeri, le
// caratteristiche, tre mosse e cosa porta. "Gioca subito così" chiede solo il nome e salva; "Cambia
// nome e aspetto" apre il passo 8, "Cambia tutto il resto" il passo 1. È sempre una copia.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_card.dart';
import '../../../../core/widgets/feedback/atlas_error_box.dart';
import '../../data/creation_ready_provider.dart';
import '../../data/creation_view_provider.dart';
import '../../domain/creation_draft.dart';
import '../../domain/creation_steps.dart';
import '../../domain/creation_view.dart';
import '../creation_confirm.dart';
import '../creation_layout.dart';
import '../creation_name_popup.dart';
import '../creation_names.dart';
import '../creation_ornate_frame.dart';
import '../creation_replace.dart';
import '../creation_shell.dart';
import '../creation_why.dart';
import 'ready_moves.dart';

class ReadyCharacterPage extends ConsumerStatefulWidget {
  const ReadyCharacterPage({super.key, required this.classId});

  final String classId;

  @override
  ConsumerState<ReadyCharacterPage> createState() => _ReadyCharacterPageState();
}

class _ReadyCharacterPageState extends ConsumerState<ReadyCharacterPage> with CreationSaving {
  Future<void> _play(CreationDraft draft) async {
    final name = await showCreationName(context);
    if (name == null || !mounted) return;
    if (!await replaceDraft(context, ref, draft.withName(name).withStep(CreationStep.riepilogo.index)) || !mounted) return;
    await saveCreation(ref.read(creationViewProvider));
  }

  Future<void> _edit(CreationDraft draft, CreationStep step) async {
    if (!await replaceDraft(context, ref, draft.withStep(step.index)) || !mounted) return;
    context.push(AppRoutes.creationGuided);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final all = ref.watch(readyCharactersProvider);
    final ready = all.value?.where((c) => c.id == widget.classId).firstOrNull;
    final names = CreationNames.of(context, ref.watch(creationCatalogProvider));
    if (ready == null) {
      return CreationShell(
        title: l10n.creationMethodReady,
        builder: (context) => [if (!all.isLoading) AtlasErrorBox(message: l10n.creationReadyError)],
      );
    }
    final view = CreationView(ready.draft, names.catalog);
    return CreationShell(
      title: names.hero(view),
      subtitle: l10n.creationReadyLevel(names.entry(ready.draft.backgroundId!)),
      builder: (context) {
        const gap = SizedBox(height: AtlasSpacing.md);
        Widget button(String key, String text, VoidCallback onTap, {bool main = false}) {
          const size = Size.fromHeight(AtlasLayout.minTouchTarget);
          return main
              ? FilledButton(
                  key: Key(key),
                  style: FilledButton.styleFrom(minimumSize: size, backgroundColor: p.gold, foregroundColor: p.readableOn(p.gold)),
                  onPressed: saving ? null : onTap,
                  child: saving ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(text, textAlign: TextAlign.center),
                )
              : OutlinedButton(key: Key(key), style: OutlinedButton.styleFrom(minimumSize: size), onPressed: saving ? null : onTap, child: Text(text, textAlign: TextAlign.center));
        }

        return [
          CreationTwoPanes(
            main: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AtlasCard(
                child: LayoutBuilder(builder: (context, c) {
                  final info = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(l10n.creationReadyLine(ready.id), style: AtlasText.body.copyWith(color: p.textPrimary, height: 1.2)),
                    const SizedBox(height: AtlasSpacing.sm),
                    CreationNumbersRow(view: view),
                  ]);
                  final frame = CreationOrnateFrame(cls: view.cls);
                  if (AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1))) {
                    return Column(children: [frame, const SizedBox(height: AtlasSpacing.sm), info]);
                  }
                  return Row(children: [frame, const SizedBox(width: AtlasSpacing.md), Expanded(child: info)]);
                }),
              ),
              gap,
              ReadyScores(view: view),
              gap,
              ReadyMoves(view: view, moves: ready.moves),
            ]),
            side: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ReadyGear(view: view),
              gap,
              ...saveError(context),
              button('ready-play', l10n.creationReadyPlay, () => _play(ready.draft), main: true),
              const SizedBox(height: AtlasSpacing.sm),
              button('ready-looks', l10n.creationReadyLooks, () => _edit(ready.draft, CreationStep.aspetto)),
              const SizedBox(height: AtlasSpacing.sm),
              button('ready-all', l10n.creationReadyAll, () => _edit(ready.draft, CreationStep.classe)),
              const SizedBox(height: AtlasSpacing.sm),
              Text(l10n.creationReadyNote, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
            ]),
          ),
        ];
      },
    );
  }
}
