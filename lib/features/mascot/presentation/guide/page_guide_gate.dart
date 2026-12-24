// Guide di Lucien — GUIDA DI UNA PAGINA (09/12/2026). PageGuideGate(id: ..., child: pagina)
// mostra la guida la prima volta che si apre la pagina, se "Suggerimenti di Lucien" è
// acceso e se in quel momento non ci sono la guida iniziale o le Novità (mai insieme).
// "Non mostrare più" e la fine la segnano vista (come i suggerimenti: "Ripristina i
// suggerimenti" la fa tornare). Dal 24/12/2026 anche "Salta" la segna vista per sempre.
// Finché l'account non è caricato non compare (come la guida iniziale).
// PageGuideButton è il "?" che la fa rivedere. Passi e testi: guide_steps.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/changelog/whats_new.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../provider/guide_session_provider.dart';
import '../../provider/mascot_provider.dart';
import '../lucien_guide_gate.dart';
import 'guide_overlay.dart';
import 'guide_steps.dart';

/// true = la guida della pagina [page] è da mostrare adesso.
final pageGuideVisibleProvider = Provider.family<bool, String>((ref, page) {
  final session = ref.watch(guideSessionProvider);
  if (session.replay.contains(page)) return true;
  final mascot = ref.watch(mascotProvider);
  if (!mascot.tips || mascot.tipSeen(pageGuideSeenId(page))) return false;
  if (ref.watch(mascotAccountProvider) == null) return false;
  // Mai insieme alla guida iniziale o alle Novità.
  return !ref.watch(guideVisibleProvider) && ref.watch(whatsNewProvider).value == null;
});

class PageGuideGate extends ConsumerWidget {
  const PageGuideGate({super.key, required this.page, required this.child});

  final String page;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = ref.watch(pageGuideVisibleProvider(page));
    void seen() {
      ref.read(mascotProvider.notifier).markTipSeen(pageGuideSeenId(page));
      ref.read(guideSessionProvider.notifier).close(page);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (visible)
          Positioned.fill(
            child: GuideOverlay(
              key: ValueKey('page-guide-$page'),
              steps: pageGuideSteps[page]!,
              onSkip: seen,
              onNever: seen,
              onDone: seen,
            ),
          ),
      ],
    );
  }
}

/// Pulsante "?" che fa rivedere la guida della pagina [page].
class PageGuideButton extends ConsumerWidget {
  const PageGuideButton({super.key, required this.page});

  final String page;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
        key: Key('page-guide-replay-$page'),
        tooltip: context.l10n.pageGuideReplay,
        icon: const Icon(Icons.help_outline),
        onPressed: () => ref.read(guideSessionProvider.notifier).replay(page),
      );
}
