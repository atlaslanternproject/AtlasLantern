// SCHEDA, STATO DI GIOCO — "Spendi Dadi Vita per i PF" (disegno "riposo-breve", 31/12/2026): un dado alla
// volta, con il tiro comune; ogni dado ridà il risultato + Costituzione, almeno 1 (REG021). I PF si
// segnano subito: si può decidere dopo ogni tiro se spenderne un altro.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/dice/dice_type.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../rules/rules.dart';
import '../../../../settings/presentation/widgets/gameplay/dice_roll_action.dart';
import '../../../domain/character.dart';
import '../../../domain/character_scores.dart';
import '../../../domain/state/sheet_state.dart';
import '../../../domain/state/state_actions.dart';
import '../../../providers/sheet_providers.dart';
import '../sheet_card.dart';
import 'play_change.dart';

class RestDiceCard extends ConsumerWidget {
  const RestDiceCard({super.key, required this.character, required this.view, required this.enabled});

  final Character character;
  final SheetState view;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n, p = context.atlas, lang = Localizations.localeOf(context).languageCode, catalog = ref.watch(sheetCatalogProvider);
    final con = abilityModifier(finalAbilities(character.base)[Ast.con]!), hp = view.hp;
    final muted = AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2);

    Future<void> roll(HitDicePool d) async {
      final r = await rollDice(context, ref, DiceType.values.firstWhere((t) => t.sides == d.die), modifier: con);
      if (r == null) return;
      final got = hitDieHealing(r.result.naturalRoll, con);
      playChange(ref, character.id, l10n.playDieLabel(d.die, got), (c, v) => spendHitDie(c, v, v.hitDice.firstWhere((x) => x.classId == d.classId), rolled: r.result.naturalRoll, conMod: con));
    }

    return SheetCard(
      title: l10n.playDiceTitle,
      icon: const Icon(Icons.favorite_border),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (hp != null) Text(l10n.playHpSpoken(hp.current, hp.max), key: const Key('rest-hp'), style: AtlasText.body.copyWith(color: p.textPrimary, height: 1.2)),
        for (final d in view.hitDice)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.xs),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('d${d.die}, ${catalog.byId[d.classId]?.displayName(lang) ?? ''}', style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
                  Text(l10n.playLeftOf(d.left, d.max), style: muted),
                ]),
              ),
              OutlinedButton.icon(
                key: Key('rest-die-${d.classId}'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, AtlasLayout.minTouchTarget)),
                onPressed: enabled && d.left > 0 && hp != null && hp.current < hp.max ? () => roll(d) : null,
                icon: const Icon(Icons.casino_outlined),
                label: Text(l10n.monsterRoll),
              ),
            ]),
          ),
        Text(l10n.playDiceNote(signed(con)), style: muted),
      ]),
    );
  }
}
