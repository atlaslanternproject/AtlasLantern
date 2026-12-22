// Lucien chiede UNA volta sola se ridurre le animazioni (decisione del proprietario del
// 09/12/2026, DA-CONFERMARE 33): se il sistema (Windows, Android, iPhone, browser) chiede
// meno movimento e nell'app "Riduci animazioni" è spento, Lucien domanda se spegnerle
// anche qui. Sì = acceso l'interruttore dell'app; No = resta tutto com'è. Dopo, comanda
// SOLO l'interruttore (Torre > Aspetto > Riduci animazioni). Testo fisso dei file di
// traduzione. Compare dopo la guida e le Novità, mai insieme (lucien_guide_gate.dart).
// Se la domanda torna ogni volta: controllare motionAskId in seenTips (mascot_provider).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';
import '../../settings/provider/appearance_provider.dart';
import '../provider/mascot_provider.dart';
import 'lucien_scene.dart';

/// Id della domanda tra i suggerimenti già visti (non cambiarlo: tornerebbe la domanda).
const String motionAskId = 'ask-system-motion';

/// true = il sistema chiede meno animazioni (sostituibile nei test).
final systemReducedMotionProvider = Provider<bool>((ref) {
  final f = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures;
  return f.disableAnimations || f.reduceMotion;
});

/// true = fare la domanda adesso.
final motionAskVisibleProvider = Provider<bool>((ref) {
  if (!ref.watch(systemReducedMotionProvider)) return false;
  if (ref.watch(appearanceProvider.select((a) => a.reduceMotion))) return false;
  return !ref.watch(mascotProvider.select((m) => m.seenTips.contains(motionAskId)));
});

class LucienMotionAsk extends ConsumerWidget {
  const LucienMotionAsk({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    Future<void> answer(bool reduce) async {
      if (reduce) {
        final a = ref.read(appearanceProvider);
        await ref.read(appearanceProvider.notifier).update(a.copyWith(reduceMotion: true));
      }
      await ref.read(mascotProvider.notifier).markTipSeen(motionAskId);
    }

    return LucienScene(
      mood: LucienMood.indica,
      bubble: AtlasSpeechBubble(
        speaker: l10n.mascotName,
        text: l10n.motionAskText,
        actions: [
          TextButton(key: const Key('motion-no'), onPressed: () => answer(false), child: Text(l10n.motionAskNo)),
          AtlasPopupButton(key: const Key('motion-yes'), text: l10n.motionAskYes, onPressed: () => answer(true)),
        ],
      ),
    );
  }
}
