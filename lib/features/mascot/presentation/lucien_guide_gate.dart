// Mostra la guida di Lucien sopra la Home (Q11-2): alla prima apertura di ogni
// account e quando si chiede "Rivedi la guida" (guideRequestProvider).
// Finita o saltata, l'account è segnato come "guida vista" (mascot_provider.dart).
// [pending] dice alla Home se la guida sta per comparire: così le Novità non
// compaiono insieme alla guida.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/mascot_provider.dart';
import 'lucien_guide.dart';

/// true = la guida è da mostrare adesso.
final guideVisibleProvider = Provider<bool>((ref) {
  final account = ref.watch(mascotAccountProvider);
  final seen = ref.watch(mascotProvider.select((m) => m.guideSeen(account)));
  return !seen || ref.watch(guideRequestProvider);
});

class LucienGuideGate extends ConsumerWidget {
  const LucienGuideGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = ref.watch(guideVisibleProvider);
    void done() {
      ref.read(mascotProvider.notifier).markGuideSeen(ref.read(mascotAccountProvider));
      ref.read(guideRequestProvider.notifier).close();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (visible) Positioned.fill(child: LucienGuide(onDone: done)),
      ],
    );
  }
}
