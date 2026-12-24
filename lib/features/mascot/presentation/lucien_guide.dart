// Guida di Lucien alla prima apertura (Q11-2, mockup Guida.dc.html): 4 passi sopra la
// Mappa. Dal 09/12/2026 usa il sistema delle guide delle pagine (guide/guide_overlay.dart):
// il passo 2 evidenzia la mappa, il 3 le card in alto; in ogni passo "Salta" (dal 24/12/2026
// vale come vista per sempre), "Non mostrare più", "Rivedi" e "Avanti"/"Iniziamo".
// Compare UNA volta per account (LucienGuideGate, mascot_provider.dart) e si rivede
// da Impostazioni > Informazioni > "Guida di Lucien".
// I testi sono fissi nei file di traduzione (guideStep1..4): niente di generato.
// Per cambiare un passo: startGuideSteps in guide/guide_steps.dart.
// Q11-6: arrivare in fondo (non "Non mostrare più") dà il traguardo "Guida completata".
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../achievements/domain/achievement.dart';
import '../../achievements/provider/achievements_provider.dart';
import '../../../core/l10n/l10n_extension.dart';
import 'guide/guide_overlay.dart';
import 'guide/guide_steps.dart';

/// Numero dei passi (serve ai test).
int get lucienGuideSteps => startGuideSteps.length;

class LucienGuide extends ConsumerWidget {
  const LucienGuide({super.key, required this.onDone, required this.onSkip});

  /// Fine della guida o "Non mostrare più": vista per questo account.
  final VoidCallback onDone;

  /// "Salta": chiusa per ora, torna alla prossima apertura dell'app.
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context, WidgetRef ref) => GuideOverlay(
        steps: startGuideSteps,
        onSkip: onSkip,
        onNever: onDone,
        onDone: () {
          ref.read(achievementsProvider.notifier).unlock(Achievement.guideDone);
          onDone();
        },
        doneLabel: context.l10n.guideStart,
      );
}
