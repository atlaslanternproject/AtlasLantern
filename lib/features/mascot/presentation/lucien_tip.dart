// Suggerimento di Lucien (Q11-2): Lucien piccolo + fumetto con "Ho capito".
// Ogni suggerimento compare UNA volta sola (id stabile, salvato sul dispositivo);
// non compare se "Suggerimenti di Lucien" è spento (Impostazioni > Gameplay).
// "Ripristina i suggerimenti" li fa tornare tutti.
// Testi fissi nei file di traduzione. Per aggiungerne uno: LucienTip(id: 'nuovo', ...)
// con un id MAI usato prima (gli id sono in LucienTips qui sotto).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/widgets/mascot/atlas_mascot.dart';
import '../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';
import '../provider/mascot_provider.dart';

/// Identificativi dei suggerimenti (non cambiarli: tornerebbero a comparire).
abstract final class LucienTips {
  static const settings = 'settings_intro';
  static const dice = 'dice_try';
}

class LucienTip extends ConsumerWidget {
  const LucienTip({super.key, required this.id, required this.text, this.mood = LucienMood.indica});

  final String id;
  final String text;
  final LucienMood mood;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final show = ref.watch(mascotProvider.select((m) => m.tips && !m.tipSeen(id)));
    final Widget content = !show
        ? const SizedBox(width: double.infinity)
        : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AtlasMascot(mood: mood, size: 104),
              Expanded(
                child: AtlasSpeechBubble(
                  speaker: context.l10n.mascotName,
                  text: text,
                  actions: [
                    TextButton(
                      key: Key('tip-ok-$id'),
                      onPressed: () => ref.read(mascotProvider.notifier).markTipSeen(id),
                      child: Text(context.l10n.tipGotIt),
                    ),
                  ],
                ),
              ),
            ],
          );
    // Con "Riduci animazioni" compare e sparisce senza animazione.
    if (MediaQuery.disableAnimationsOf(context)) return content;
    return AnimatedSize(duration: const Duration(milliseconds: 250), child: content);
  }
}
