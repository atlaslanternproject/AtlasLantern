// COMPENDIO — pop-up con il risultato di "Tira dalla carta" (24/12/2026), spiegato riga per
// riga: per ogni dardo/raggio i dadi usciti, il numero fisso e il modificatore; poi il
// totale per tipo, la metà se il tiro salvezza riesce, gli avvisi (critico, danni che si
// ripetono) e sempre "non si applica a nessuno". Nomi dei tipi di danno e delle
// caratteristiche dal compendio (voci DMG e AST), quindi nella lingua scelta.
// 30/12/2026: i tiri "a parte" (apart) vengono dopo il totale, ognuno con la sua frase e il
// suo tiro salvezza; ogni tiro può avere un nome proprio (label) e una frase (note).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../l10n/app_localizations.dart';
import '../../../rules/incantesimi/spell_action.dart';
import '../../../rules/incantesimi/spell_roll.dart';
import '../../providers/compendium_providers.dart';

/// Nome di una voce codificata (DMG…, AST…) nella lingua [lang]; il codice se manca.
String codeName(WidgetRef ref, String code, String lang) => ref.read(compendiumProvider).value?.byId[code]?.displayName(lang) ?? code;

/// Che cosa tira un pezzo: tipo di danno, cura o PF temporanei.
String rollKindName(AppLocalizations l10n, WidgetRef ref, SpellRollSpec spec, String lang) => spec.label != null
    ? l10n.spellRollLabel(spec.label!)
    : switch (spec.kind) {
        // 29/12/2026: tipo a scelta → "del tipo scelto (Acido / Freddo …)".
        SpellRollKind.damage => spec.damage == null ? l10n.spellKindDamageChoice(spec.damageOptions.map((d) => codeName(ref, d.code, lang)).join(' / ')) : codeName(ref, spec.damage!.code, lang),
        SpellRollKind.heal => l10n.spellKindHeal,
        SpellRollKind.tempHp => l10n.spellKindTempHp,
        SpellRollKind.bonus => l10n.spellKindBonus,
        SpellRollKind.penalty => l10n.spellKindPenalty,
      };

/// Nome di una riga dei totali (chiave di SpellRollResult.totals).
String _totalName(AppLocalizations l10n, WidgetRef ref, String key, String lang) => switch (key) {
  final k when k.startsWith('DMG') => codeName(ref, k, lang),
  final k when spellRollLabels.contains(k) => l10n.spellRollLabel(k),
  'choice' => l10n.spellKindDamageChoiceShort,
  'heal' => l10n.spellKindHeal,
  'bonus' => l10n.spellKindBonus,
  'penalty' => l10n.spellKindPenalty,
  _ => l10n.spellKindTempHp,
};

/// "3 + 5 + 1 + 2 mod." (il meno tipografico per i modificatori negativi). Dadi veri
/// (28/12/2026): "23 (8d6, dadi veri) + 2 mod.".
String _formula(AppLocalizations l10n, RolledPart p) {
  final dice = p.manualCount == null ? p.values.map((v) => '$v') : [l10n.spellRollRealDice(p.values.first, '${p.manualCount}d${p.sides}')];
  final parts = [...dice, if (p.bonus > 0) '${p.bonus}'];
  var s = parts.join(' + ');
  if (p.mod != 0) s += ' ${p.mod > 0 ? '+' : '−'} ${p.mod.abs()} ${l10n.spellRollModifierWord}';
  return s;
}

Future<void> showSpellRollResult(BuildContext context, WidgetRef ref, SpellAction a, SpellRollResult r) {
  final l10n = context.l10n;
  final lang = Localizations.localeOf(context).languageCode;
  final body = AtlasText.body.copyWith(color: context.atlas.textPrimary);
  final muted = AtlasText.body.copyWith(color: context.atlas.textMuted);
  final bold = body.copyWith(fontWeight: FontWeight.bold);
  final instances = r.parts.map((p) => p.instance).toSet().length;
  final lines = <Widget>[];
  void part(RolledPart p) {
    lines.add(Text(l10n.spellRollLine(rollKindName(l10n, ref, p.spec, lang), _formula(l10n, p), p.total), style: body));
    if (p.spec.note != null) lines.add(Text(l10n.spellRollNote(p.spec.note!), style: muted));
  }

  for (var i = 0; i < instances; i++) {
    final crit = r.parts.any((p) => p.instance == i && p.critical);
    if (instances > 1) lines.add(Text('${l10n.spellRollInstance(i + 1)}${crit ? ' · ${l10n.spellRollCriticalShort}' : ''}', style: bold));
    for (final p in r.main.where((p) => p.instance == i)) {
      part(p);
    }
  }
  final totals = r.totals;
  if (r.main.isNotEmpty && (totals.length > 1 || instances > 1)) {
    lines.add(const SizedBox(height: AtlasSpacing.sm));
    for (final MapEntry(:key, :value) in totals.entries) {
      final name = _totalName(l10n, ref, key, lang);
      lines.add(Text('$name: $value', style: body));
    }
  }
  final saveName = a.save == null ? '' : codeName(ref, a.save!.code, lang);
  if (r.main.isNotEmpty) {
    lines.add(Text(l10n.spellRollTotal(r.total), style: AtlasText.sectionTitle.copyWith(color: context.atlas.primary)));
    if (a.save != null && r.main.any((p) => p.spec.kind == SpellRollKind.damage && !p.spec.noSave)) {
      lines.add(Text(l10n.spellFactSave(saveName), style: body));
    }
    if (r.onSuccessfulSave != null) lines.add(Text(l10n.spellRollHalf(r.onSuccessfulSave!), style: body));
  }
  // 30/12/2026: tiri a parte, fuori dal totale, ognuno con il suo tiro salvezza.
  if (r.apart.isNotEmpty) {
    lines.add(const SizedBox(height: AtlasSpacing.sm));
    lines.add(Text(l10n.spellRollApart, key: const Key('spell-roll-apart'), style: bold));
    for (final p in r.apart) {
      part(p);
      if (a.save == null || p.spec.noSave) continue;
      lines.add(Text(l10n.spellFactSave(saveName), style: body));
      lines.add(Text(r.savesHalf(p) ? l10n.spellRollHalf(p.total ~/ 2) : l10n.spellRollSaveNone, style: body));
    }
  }
  if (r.critical && instances == 1) lines.add(Text(l10n.spellRollCritical, style: body));
  if (r.parts.any((p) => p.critical && p.spec.perTurn)) lines.add(Text(l10n.spellRollCritOnHit, style: muted));
  if (r.parts.any((p) => p.spec.perTurn)) lines.add(Text(l10n.spellRollPerTurn, style: muted));
  lines.add(const SizedBox(height: AtlasSpacing.sm));
  lines.add(Text(l10n.spellRollNotApplied, style: muted.copyWith(fontStyle: FontStyle.italic)));
  return showAtlasPopup<void>(
    context,
    (popup) => AtlasPopup(
      title: l10n.spellRollResult,
      content: SingleChildScrollView(
        key: const Key('spell-roll-result'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: lines),
      ),
      actions: [AtlasPopupButton(text: popup.l10n.commonUnderstood, onPressed: () => Navigator.pop(popup))],
    ),
  );
}
