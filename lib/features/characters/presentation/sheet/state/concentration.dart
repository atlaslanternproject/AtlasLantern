// SCHEDA, STATO DI GIOCO — la concentrazione (disegni "concentrazione" e "scheda-battaglia", 31/12/2026):
// il tiro salvezza su Costituzione dopo i danni (REG058), con il d20 comune, e la riga "Concentrazione
// su…" con "Termina". Vantaggio con la supplica Mente occulta; l'Indebolimento toglie 2 per livello.
// Altri vantaggi (es. talenti privati) non si contano: decide il tavolo.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../compendium/domain/compendium_entry.dart';
import '../../../../../core/dice/dice_type.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../rules/rules.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../../settings/presentation/widgets/gameplay/dice_roll_action.dart';
import '../../../domain/sheet/sheet_build.dart';
import '../../../domain/sheet/sheet_skills.dart';
import '../../../domain/state/state_actions.dart';
import '../../../domain/state/state_effects.dart';
import '../../../providers/sheet_providers.dart';
import 'play_change.dart';

String spellName(CreationCatalog catalog, String id, AppLocalizations l10n, String lang) => catalog.byId[id]?.displayName(lang) ?? l10n.sheetSpellGone;

/// "fino a 1 minuto", dai dati della voce ('' se non c'è).
String spellDuration(CompendiumEntry? e, String lang) => switch (e?.data['headerIt']) {
      final Map h when lang == 'it' && h['duration'] != null => '${h['duration']}',
      _ => '${e?.data['duration'] ?? ''}',
    };

/// Tira Costituzione contro [dc]; se fallisce la concentrazione finisce.
Future<void> checkConcentration(BuildContext context, WidgetRef ref, String id, int dc) async {
  final c = currentCharacter(ref, id), l10n = context.l10n, catalog = ref.read(sheetCatalogProvider);
  if (c == null || c.play.state.concentration.isEmpty) return;
  final name = spellName(catalog, c.play.state.concentration, l10n, Localizations.localeOf(context).languageCode);
  final effects = StateEffects(c.play.state, catalog);
  final bonus = sheetSkills(c.base, catalog).saves.firstWhere((s) => s.of == Ast.con).bonus.value + effects.d20;
  final mind = sheetClasses(c.base, catalog).any((k) => k.options.any((o) => o.code == 'eldritchMind'));
  final roll = await showAtlasConfirm(context,
      title: l10n.playConcentrationTitle, message: l10n.playConcentrationAsk(name, dc, signed(bonus), mind ? 'yes' : 'no'), confirmText: l10n.monsterRoll, cancelText: l10n.playLater, icon: Icons.hourglass_bottom);
  if (!roll || !context.mounted) return;
  final r = await rollDice(context, ref, DiceType.d20, modifier: bonus, mode: mind ? RollMode.advantage : RollMode.normal);
  if (r == null || !context.mounted) return;
  final kept = r.result.total >= dc;
  if (!kept) playChange(ref, id, l10n.playConcentrationLostLabel, (c, _) => concentrateOn(c, ''));
  await showAtlasMessage(
    context,
    l10n.playConcentrationResult('${r.result.naturalRoll} ${bonus < 0 ? '−' : '+'} ${bonus.abs()} = ${r.result.total}', dc, name, kept ? 'kept' : 'lost'),
    title: kept ? l10n.playConcentrationKept : l10n.playConcentrationLost,
    icon: kept ? Icons.check_circle_outline : Icons.cancel_outlined,
  );
}

/// "Concentrazione su Sortilegio, fino a 1 ora" con "Termina".
class ConcentrationLine extends ConsumerWidget {
  const ConcentrationLine({super.key, required this.characterId, required this.spell, required this.editable});

  final String characterId;
  final String spell;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n, p = context.atlas, lang = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(sheetCatalogProvider), duration = spellDuration(catalog.byId[spell], lang);
    return Row(key: const Key('play-concentration'), children: [
      Icon(Icons.hourglass_bottom, color: p.gold),
      const SizedBox(width: AtlasSpacing.sm2),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.playConcentrationOn(spellName(catalog, spell, l10n, lang)), style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
          if (duration.isNotEmpty) Text(duration, style: AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2)),
        ]),
      ),
      if (editable)
        OutlinedButton(
          key: const Key('play-concentration-end'),
          onPressed: () => playChange(ref, characterId, l10n.playConcentrationEndLabel, (c, _) => concentrateOn(c, '')),
          child: Text(l10n.playEnd),
        ),
    ]);
  }
}
