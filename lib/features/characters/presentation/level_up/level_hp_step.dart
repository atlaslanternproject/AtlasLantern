// SALI DI LIVELLO, passo 2 — i punti ferita (disegno "livello-2", 30/12/2026): la media della classe
// oppure il Dado Vita. Il tiro segue Torre > Gameplay (rollDice): in Automatico tira l'app, in
// Manuale si scrive il risultato del dado vero. Il risultato resta: non si ritira. Il conto è di
// domain/level_up/level_up_compare.dart (levelHp), con gli stessi numeri della scheda.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/dice/dice_type.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../rules/rules.dart';
import '../../../creation/presentation/creation_ability_card.dart' show signedNumber;
import '../../../creation/presentation/creation_theme.dart';
import '../../../settings/presentation/widgets/gameplay/dice_roll_action.dart';
import '../../domain/character.dart';
import '../../domain/level_up/level_up_compare.dart';
import '../../domain/level_up/level_up_view.dart';
import '../sheet/sheet_segments.dart';

class LevelHpStep extends ConsumerWidget {
  const LevelHpStep({super.key, required this.view, required this.character, required this.roll, required this.die, required this.onRoll, required this.onDie});

  final LevelUpView view;
  final Character character;

  /// true = Dado Vita; [die] = il suo risultato (null = da tirare).
  final bool roll;
  final int? die;
  final ValueChanged<bool> onRoll;
  final ValueChanged<int> onDie;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final sides = view.classData!.hitDie;
    final waiting = roll && die == null;
    final hp = waiting ? null : levelHp(view, character, die: roll ? die : null);
    final small = AtlasText.body.copyWith(color: p.textSecondary, height: 1.2);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SheetSegments(
        keyPrefix: 'level-hp',
        options: [('fixed', l10n.levelHpAverage(fixedHitPointsPerLevel(sides))), ('roll', l10n.levelHpRoll(sides))],
        selected: roll ? 'roll' : 'fixed',
        onChanged: (s) => onRoll(s == 'roll'),
      ),
      const SizedBox(height: AtlasSpacing.sm2),
      CreationCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (waiting) ...[
            Text(l10n.levelHpRollHint, textAlign: TextAlign.center, style: small),
            const SizedBox(height: AtlasSpacing.sm2),
            FilledButton(
              key: const Key('level-hp-die'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
              onPressed: () async {
                final r = await rollDice(context, ref, DiceType.values.firstWhere((t) => t.sides == sides));
                if (r != null) onDie(r.result.naturalRoll);
              },
              child: Text(rollsWithRealDice(ref) ? l10n.levelHpRollReal(sides) : l10n.levelHpRoll(sides), textAlign: TextAlign.center),
            ),
          ] else if (hp != null) ...[
            Text(l10n.levelHpGain(hp.after - hp.before),
                key: const Key('level-hp-gain'), textAlign: TextAlign.center, style: AtlasText.pageTitle.copyWith(color: p.textPrimary).withTitleFont(context)),
            const SizedBox(height: AtlasSpacing.xs),
            Text(
              [
                roll ? l10n.levelHpFromDie(hp.die) : l10n.levelHpFromAverage(hp.die),
                if (hp.con != 0) l10n.levelHpFromCon(signedNumber(hp.con)),
                if (hp.other != 0) l10n.levelHpFromOther(signedNumber(hp.other)),
              ].join(', '),
              textAlign: TextAlign.center,
              style: small,
            ),
            if (hp.die + hp.con < 1) Text(l10n.levelHpMinimum, textAlign: TextAlign.center, style: small),
            const SizedBox(height: AtlasSpacing.sm),
            Text(l10n.levelHpFromTo(hp.before, hp.after),
                textAlign: TextAlign.center, style: AtlasText.body.copyWith(color: p.success, fontWeight: FontWeight.bold)),
          ],
        ]),
      ),
      const SizedBox(height: AtlasSpacing.sm),
      Text(l10n.levelHpChoose, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
    ]);
  }
}
