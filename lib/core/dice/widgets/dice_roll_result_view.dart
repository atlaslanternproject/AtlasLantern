// Risultato di un tiro, UNICO per tutta l'app (motore dei dadi, 03/12/2026):
// 1. breve animazione del lancio: '3d' = modello 3D del dado che gira,
//    'fast2d' = numeri veloci (niente animazione con "Riduci animazioni" o se il
//    tiro è di un dado fisico: il dado è già stato tirato al tavolo);
// 2. totale grande + dettaglio sempre visibile ("14 + 5 = 19");
// 3. critico / fallimento critico con icona e scritta (non solo colore) ed effetto
//    (dice_roll_effects.dart; dal 28/12/2026 nel fallimento il dado si spezza a metà);
// 4. vantaggio/svantaggio ed esito contro la CD (dice_roll_outcome_line.dart).
// Ogni tiro nuovo va passato con una chiave nuova (es. ValueKey dell'ora del tiro).
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';
import '../3d/dice_3d_viewer.dart';
import '../dice_roll_format.dart';
import '../dice_roll_result.dart';
import '../dice_type.dart';
import 'dice_roll_effects.dart';
import 'dice_roll_outcome_line.dart';

/// Durata dell'animazione del lancio (se è troppo lunga: cambiare qui).
const Duration diceRollAnimation = Duration(milliseconds: 700);

class DiceRollResultView extends StatefulWidget {
  const DiceRollResultView({
    super.key,
    required this.result,
    this.animation = 'fast2d',
    this.physical = false,
  });

  final DiceRollResult result;
  final String animation; // '3d' o 'fast2d' (GameplaySettings)
  final bool physical;

  @override
  State<DiceRollResultView> createState() => _DiceRollResultViewState();
}

class _DiceRollResultViewState extends State<DiceRollResultView> {
  bool _rolling = false;
  int _shown = 1;
  Timer? _ticker;
  final _random = Random();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ticker != null || _rolling) return;
    if (widget.physical || MediaQuery.disableAnimationsOf(context)) return;
    _rolling = true;
    final sides = widget.result.diceType.sides;
    final started = DateTime.now();
    _ticker = Timer.periodic(const Duration(milliseconds: 60), (t) {
      if (!mounted) return t.cancel();
      final done = DateTime.now().difference(started) >= diceRollAnimation;
      setState(() {
        _shown = _random.nextInt(sides) + 1;
        if (done) _rolling = false;
      });
      if (done) t.cancel();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = widget.result;
    if (_rolling) {
      final model = widget.animation == '3d' ? diceModelAsset(r.diceType.name) : null;
      return _Frame(
        child: SizedBox(
          height: 120,
          child: Center(
            child: model != null
                ? Dice3DViewer(assetPath: model, size: 120, autoRotate: true)
                : Text('$_shown',
                    style: AtlasText.rollResult.copyWith(color: context.atlas.textMuted)),
          ),
        ),
      );
    }
    final effect = r.isCritical
        ? DiceRollEffect.critical
        : r.isCriticalFailure
            ? DiceRollEffect.fumble
            : DiceRollEffect.none;
    final (IconData? icon, String? label, Color color) = switch (effect) {
      DiceRollEffect.critical => (Icons.auto_awesome, l10n.rollCritical, context.atlas.gold),
      DiceRollEffect.fumble => (Icons.heart_broken_outlined, l10n.rollFumble, context.atlas.error),
      DiceRollEffect.none => (null, null, context.atlas.primary),
    };
    return DiceRollEffects(
      effect: effect,
      diceType: r.diceType,
      child: _Frame(
        border: color,
        child: Semantics(
          liveRegion: true,
          label: l10n.rollSemantic(r.diceType.name, r.detail,
              [label, rollModeText(l10n, r), rollOutcomeText(l10n, r)].nonNulls.join('. ')),
          excludeSemantics: true,
          child: Column(
            children: [
              Text('${r.total}', style: AtlasText.rollResult.copyWith(color: context.atlas.textPrimary)),
              Text('${r.diceType.name}: ${r.detail}',
                  style: AtlasText.lead.copyWith(color: context.atlas.textSecondary)),
              DiceRollOutcomeLine(result: r),
              if (widget.physical)
                Text(l10n.rollPhysical, style: TextStyle(color: context.atlas.textMuted)),
              if (icon != null) ...[
                const SizedBox(height: AtlasSpacing.sm),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, color: color),
                  const SizedBox(width: AtlasSpacing.sm),
                  // Flexible (28/12/2026): con il testo grande la scritta va a capo invece di uscire.
                  Flexible(child: Text(label!, style: AtlasText.optionTitle.copyWith(color: color))),
                ]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Riquadro comune del risultato.
class _Frame extends StatelessWidget {
  const _Frame({required this.child, this.border});
  final Widget child;
  final Color? border;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AtlasSpacing.lg),
        decoration: BoxDecoration(
          color: context.atlas.surface,
          borderRadius: BorderRadius.circular(AtlasRadius.md),
          border: Border.all(color: border ?? context.atlas.border, width: 2),
        ),
        child: child,
      );
}
