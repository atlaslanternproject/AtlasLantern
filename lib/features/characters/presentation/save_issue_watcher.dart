// PERSONAGGI — chi mostra l'avviso "Modifica non salvata" (F5.3, 22/12/2026).
// - SaveIssueWatcher: intorno alle pagine dei personaggi; quando c'è una modifica
//   rifiutata non ancora mostrata (saveIssuesProvider) apre il pop-up (save_issue_message.dart)
//   dalla pagina in primo piano, una volta per sessione.
// - UnsavedChangesBanner: finché ce ne sono, una riga in cima alla pagina ("2 modifiche
//   non salvate online: tocca per decidere") che riapre il pop-up della più vecchia.
// Così una modifica rifiutata non si perde mai in silenzio, anche se il pop-up si chiude.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../data/save_issue_store.dart';
import '../domain/save_issue.dart';
import 'save_issue_message.dart';
import '../../../core/widgets/icons/atlas_icon.dart';

/// Avvisi già mostrati in questa sessione (ognuno compare da solo una volta; poi resta la riga).
final _shownIssuesProvider = Provider<Set<SaveIssue>>((ref) => {});

class SaveIssueWatcher extends ConsumerWidget {
  const SaveIssueWatcher({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ogni modifica rifiutata non ancora mostrata (anche quelle rimaste dall'ultima volta).
    final shown = ref.read(_shownIssuesProvider);
    final pending = ref.watch(saveIssuesProvider).where((i) => !shown.contains(i)).firstOrNull;
    if (pending != null) _show(context, ref, pending);
    return child;
  }

  // Aspetta la fine del disegno (se si sta aprendo una pagina, es. la scheda appena
  // creata) e mostra il pop-up solo dalla pagina in primo piano: altrimenti finirebbe
  // SOTTO la pagina nuova. La pagina che arriva in primo piano lo mostrerà lei.
  Future<void> _show(BuildContext context, WidgetRef ref, SaveIssue issue) async {
    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted || ModalRoute.of(context)?.isCurrent == false) return;
    if (!ref.read(saveIssuesProvider).contains(issue)) return; // già deciso
    if (!ref.read(_shownIssuesProvider).add(issue)) return; // già mostrato da un'altra pagina
    await showSaveIssue(context, ref, issue);
  }
}

class UnsavedChangesBanner extends ConsumerWidget {
  const UnsavedChangesBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issues = ref.watch(saveIssuesProvider);
    if (issues.isEmpty) return const SizedBox.shrink();
    final p = context.atlas;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('unsaved-banner'),
        borderRadius: BorderRadius.circular(AtlasRadius.md),
        onTap: () => showSaveIssue(context, ref, issues.first),
        child: Ink(
          padding: const EdgeInsets.all(AtlasSpacing.sm2),
          decoration: BoxDecoration(
            color: p.warning.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AtlasRadius.md),
            border: Border.all(color: p.warning.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              AtlasIcon(AtlasIcons.setOffline, color: p.warning),
              const SizedBox(width: AtlasSpacing.sm),
              Expanded(
                child: Text(context.l10n.characterUnsavedBanner(issues.length),
                    style: TextStyle(color: p.textPrimary)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
