// CREAZIONE — "Scheda veloce" (30/12/2026): tutto in una pagina, per chi conosce le regole. I passi
// sono righe chiuse (AtlasFoldRow) con il segno di completo e, dentro, gli STESSI componenti di
// "Ti guido io"; in fondo ciò che manca, il riquadro del Riepilogo e Conferma. La bozza è la stessa.
// Non aveva un disegno suo: riusa quelli dei passi.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../data/creation_draft_provider.dart';
import '../../data/creation_view_provider.dart';
import '../../domain/creation_steps.dart';
import '../../../../core/widgets/cards/atlas_fold_row.dart';
import '../creation_confirm.dart';
import '../creation_draft_guard.dart';
import '../creation_draft_note.dart';
import '../creation_hero_card.dart';
import '../creation_missing_text.dart';
import '../creation_names.dart';
import '../creation_notice.dart';
import '../creation_shell.dart';
import '../creation_step_body.dart';

class QuickSheetPage extends ConsumerStatefulWidget {
  const QuickSheetPage({super.key});

  @override
  ConsumerState<QuickSheetPage> createState() => _QuickSheetPageState();
}

class _QuickSheetPageState extends ConsumerState<QuickSheetPage> {
  final _keys = {for (final s in CreationStep.values) s: GlobalKey()};

  /// Quante volte "Vai" ha aperto una riga: cambiando la chiave la riga si riapre.
  final Map<CreationStep, int> _opened = {};

  void _open(CreationStep s) {
    setState(() => _opened[s] = (_opened[s] ?? 0) + 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _keys[s]!.currentContext;
      if (row != null && row.mounted) Scrollable.ensureVisible(row);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final view = ref.watch(creationViewProvider);
    final names = CreationNames.of(context, view.catalog);
    return CreationDraftGuard(
      child: CreationShell(
        title: l10n.creationMethodQuick,
        subtitle: l10n.creationMethodQuickHint,
        builder: (context) => [
          for (final s in CreationStep.values)
            if (s != CreationStep.riepilogo)
              Padding(
                key: _keys[s],
                padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
                child: _row(p, s, names, title: l10n.creationStepName(s.name), done: l10n.creationStepDone, todo: l10n.creationToFinish),
              ),
          const SizedBox(height: AtlasSpacing.sm),
          CreationProblems(view: view, onOpen: _open),
          CreationMissingList(view: view, onOpen: _open),
          CreationHeroCard(view: view),
          const SizedBox(height: AtlasSpacing.md),
          const CreationDraftNote(),
          const SizedBox(height: AtlasSpacing.md),
          CreationConfirm(view: view),
        ],
      ),
    );
  }

  Widget _row(AtlasPalette p, CreationStep s, CreationNames names, {required String title, required String done, required String todo}) {
    final view = ref.watch(creationViewProvider);
    final ok = view.done.contains(s) && (s != CreationStep.dettagli || hasName(view.draft.name));
    final drafts = ref.read(creationDraftProvider.notifier);
    return AtlasFoldRow(
      key: Key('quick-${s.name}-${_opened[s] ?? 0}'),
      title: title,
      preview: names.summary(view, s, ok),
      initiallyOpen: _opened.containsKey(s),
      leading: Icon(ok ? Icons.check : Icons.radio_button_unchecked, color: ok ? p.success : p.gold, semanticLabel: ok ? done : todo),
      child: creationStepBody(s, view, change: (f) => changeDraft(ref, f), write: (f) => drafts.updateLater(f), open: _open),
    );
  }
}
