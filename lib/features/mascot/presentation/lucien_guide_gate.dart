// Mostra la guida di Lucien sopra la Home (Q11-2): alla prima apertura di ogni
// account e quando si chiede "Rivedi la guida" (guideRequestProvider).
// Finita o saltata, l'account è segnato come "guida vista" (mascot_provider.dart).
// Dal 09/12/2026 mostra anche le Novità con Lucien (lucien_news.dart): solo quando la
// guida NON c'è, quindi sempre dopo e mai insieme. [showNews] = Notifiche > Novità.
// Prove del 09/12/2026: la guida sta sopra TUTTO lo schermo (overlay principale, anche
// sopra la barra di navigazione), così il passo 3 illumina davvero Biblioteca e Torre.
// Decisione del 09/12/2026 (DA-CONFERMARE 33): per ultima, una volta sola, la domanda
// di Lucien sulle animazioni del sistema (lucien_motion_ask.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/changelog/whats_new.dart';
import '../provider/guide_session_provider.dart';
import '../provider/mascot_provider.dart';
import 'lucien_guide.dart';
import 'lucien_motion_ask.dart';
import 'lucien_news.dart';

/// true = la guida è da mostrare adesso.
final guideVisibleProvider = Provider<bool>((ref) {
  final account = ref.watch(mascotAccountProvider);
  final seen = ref.watch(mascotProvider.select((m) => m.guideSeen(account)));
  // "Salta" la chiude fino alla prossima apertura dell'app (guide_session_provider.dart).
  final skipped = ref.watch(guideSessionProvider.select((g) => g.skipped.contains(startGuideId)));
  return (!seen && !skipped) || ref.watch(guideRequestProvider);
});

class LucienGuideGate extends ConsumerWidget {
  const LucienGuideGate({super.key, required this.child, this.showNews = true});

  final Widget child;
  final bool showNews;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = ref.watch(guideVisibleProvider);
    // Novità ancora da vedere (null = niente, o non ancora lette dal dispositivo).
    final news = showNews ? ref.watch(whatsNewProvider).value : null;
    final askMotion = ref.watch(motionAskVisibleProvider);
    void done() {
      ref.read(mascotProvider.notifier).markGuideSeen(ref.read(mascotAccountProvider));
      ref.read(guideRequestProvider.notifier).close();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (visible)
          Positioned.fill(
            child: _FullScreen(
              child: LucienGuide(
                onDone: done,
                onSkip: () {
                  ref.read(guideSessionProvider.notifier).skip(startGuideId);
                  ref.read(guideRequestProvider.notifier).close();
                },
              ),
            ),
          )
        else if (news != null)
          Positioned.fill(
            // Come la guida: sopra anche la barra di navigazione (correzioni del 09/12/2026).
            child: _FullScreen(
              child: LucienNews(entry: news, onDone: () => ref.read(whatsNewProvider.notifier).dismiss()),
            ),
          )
        else if (askMotion)
          const Positioned.fill(child: _FullScreen(child: LucienMotionAsk())),
      ],
    );
  }
}

/// Mostra [child] nell'overlay principale dell'app, sopra la navigazione (stesso
/// contesto: tema, lingua e stato restano quelli della pagina).
class _FullScreen extends StatefulWidget {
  const _FullScreen({required this.child});

  final Widget child;

  @override
  State<_FullScreen> createState() => _FullScreenState();
}

class _FullScreenState extends State<_FullScreen> {
  // Visibile da subito (show prima dell'aggancio: si apre al primo disegno).
  final _portal = OverlayPortalController()..show();

  @override
  Widget build(BuildContext context) => OverlayPortal(
        controller: _portal,
        overlayLocation: OverlayChildLocation.rootOverlay,
        overlayChildBuilder: (_) => Positioned.fill(child: widget.child),
        child: const SizedBox.expand(),
      );
}
