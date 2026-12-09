// Guida di Lucien alla prima apertura (Q11-2, mockup Guida.dc.html): 4 passi con
// Lucien e il fumetto, "Salta la guida", "Avanti"/"Iniziamo", puntini dei passi.
// Compare UNA volta per account (LucienGuideGate, mascot_provider.dart) e si rivede
// da Impostazioni > Informazioni > "Guida di Lucien".
// I testi sono fissi nei file di traduzione (guideStep1..4): niente di generato.
// Quando arriverà la Home a mappa (Q11-4) i testi dei passi 2-4 parleranno dei luoghi.
// Per cambiare un passo: _steps (espressione + testo). Sfondo e posizione: LucienScene.
import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../core/widgets/mascot/atlas_speech_bubble.dart';
import '../../../core/widgets/mascot/lucien_mood.dart';
import '../../../l10n/app_localizations.dart';
import 'lucien_scene.dart';

/// Espressione e testo di ogni passo.
final List<(LucienMood, String Function(AppLocalizations))> _steps = [
  (LucienMood.saluta, (l) => l.guideStep1),
  (LucienMood.indica, (l) => l.guideStep2),
  (LucienMood.grimorio, (l) => l.guideStep3),
  (LucienMood.ghigno, (l) => l.guideStep4),
];

/// Numero dei passi (serve ai test).
int get lucienGuideSteps => _steps.length;

class LucienGuide extends StatefulWidget {
  const LucienGuide({super.key, required this.onDone});

  /// Chiamata a fine guida o con "Salta la guida".
  final VoidCallback onDone;

  @override
  State<LucienGuide> createState() => _LucienGuideState();
}

class _LucienGuideState extends State<LucienGuide> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final (mood, text) = _steps[_step];
    final last = _step == _steps.length - 1;
    final dots = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l10n.guideStepOf(_step + 1, _steps.length), style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
        const SizedBox(width: AtlasSpacing.sm),
        for (var i = 0; i < _steps.length; i++)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: AtlasSpacing.xs),
            decoration: BoxDecoration(shape: BoxShape.circle, color: i == _step ? p.primary : p.textMuted),
          ),
      ],
    );
    return LucienScene(
      mood: mood,
      bubble: AtlasSpeechBubble(
        key: ValueKey(_step),
        speaker: l10n.mascotName,
        text: text(l10n),
        footer: dots,
        actions: [
          if (!last) TextButton(key: const Key('guide-skip'), onPressed: widget.onDone, child: Text(l10n.guideSkip)),
          AtlasPopupButton(
            key: const Key('guide-next'),
            text: last ? l10n.guideStart : l10n.guideNext,
            onPressed: last ? widget.onDone : () => setState(() => _step++),
          ),
        ],
      ),
    );
  }
}
