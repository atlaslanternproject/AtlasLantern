// COMPENDIO — "Tira" di un'azione di un MOSTRO (29/12/2026, Parte 4, disegno "mostro"): tiro per
// colpire e danni con il tiro comune degli attacchi (attack_roll.dart, dal 31/12/2026 usato anche
// dalla scheda del personaggio). Il risultato si spiega in un pop-up e non si applica a nessuno.
// Lettura dell'azione: compendium/domain/monster_attack.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../rules/danni/attack_damage.dart';
import '../../domain/monster_attack.dart';
import '../attack_roll.dart';

Future<void> rollMonsterAction(BuildContext context, WidgetRef ref, String name, MonsterAttack a) => rollAttack(
      context,
      ref,
      name: name,
      bonus: a.bonus,
      damage: [for (final d in a.damage) AttackDamage(count: d.count, sides: d.sides, modifier: d.modifier, type: d.type)],
      notes: [
        if (a.damage.isEmpty && a.bonus != null) context.l10n.monsterRollFixed,
        if (a.hasAlternative) context.l10n.monsterRollAlternative,
      ],
    );
