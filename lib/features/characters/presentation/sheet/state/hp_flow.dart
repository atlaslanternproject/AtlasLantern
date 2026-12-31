// SCHEDA, STATO DI GIOCO — che cosa succede toccando − e + dei punti ferita (31/12/2026): tastierino,
// salvataggio e, quando serve, il passo dopo: tiro per la concentrazione (concentration.dart) o "a
// terra" (death_popup.dart). Regole in domain/state/state_actions.dart.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../rules/rules.dart';
import '../../../domain/sheet/sheet_skills.dart';
import '../../../domain/state/sheet_state.dart';
import '../../../domain/state/state_actions.dart';
import '../../../providers/sheet_providers.dart';
import 'amount_pad.dart';
import 'concentration.dart';
import 'death_popup.dart';
import 'play_change.dart';

Future<void> changeHitPoints(BuildContext context, WidgetRef ref, String id, AmountKind kind) async {
  final c = currentCharacter(ref, id);
  if (c == null) return;
  final l10n = context.l10n, catalog = ref.read(sheetCatalogProvider), lang = Localizations.localeOf(context).languageCode;
  final view = sheetState(c, catalog), spell = c.play.state.concentration, damage = kind == AmountKind.damage;
  final choice = await showAmountPad(
    context,
    kind: kind,
    resistances: damage ? sheetSenses(c.base, catalog).resistances : const {},
    typeName: damage ? (t) => catalog.byId[t.code]?.displayName(lang) ?? t.code : null,
    down: view.down,
    warning: (n) => switch (kind) {
      AmountKind.damage when spell.isNotEmpty && !view.down => l10n.playConcentrationWarning(spellName(catalog, spell, l10n, lang), concentrationDc(n)),
      AmountKind.temp when c.play.state.temp >= n => l10n.playTempKeeps(c.play.state.temp),
      _ => null,
    },
  );
  if (choice == null || !context.mounted) return;
  final n = choice.amount, label = l10n.playDid(kind.name, n);
  switch (kind) {
    case AmountKind.heal:
      playChange(ref, id, label, (c, v) => heal(c, v, n));
    case AmountKind.temp:
      // Non si sommano: si tiene il più alto (REG019). Per tenere il più basso: prima toglierli.
      playChange(ref, id, label, (c, v) => setTemp(c, n > c.play.state.temp ? n : c.play.state.temp));
    case AmountKind.tempOff:
      playChange(ref, id, label, (c, v) => setTemp(c, c.play.state.temp - n));
    case AmountKind.damage:
      late DamageResult r;
      final after = playChange(ref, id, label, (c, v) => (r = takeDamage(c, v, n, critical: choice.critical)).character);
      if (after == null) return;
      if (r.fell || r.instantDeath || view.down) return showDeathPopup(context, id, instant: r.instantDeath);
      if (r.concentrationCheck case final dc?) return checkConcentration(context, ref, id, dc);
  }
}
