// SCHEDA IN PDF — le righe della tabella degli incantesimi (disegno "pdf-incantesimi", regole 10 e 11):
// livello, nome, tempo, gittata, tiro o CD, danni al livello base, concentrazione, rituale, V/S/M e
// da dove viene. Gli incantesimi nel libro ma non preparati stanno a parte.
import 'package:flutter/widgets.dart';
import '../../../../../compendium/domain/compendium_entry.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../rules/rules.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../../settings/provider/regional_provider.dart';
import '../../../domain/character.dart';
import '../../../domain/character_scores.dart';
import '../../../domain/sheet/sheet_attacks.dart';
import '../../../domain/sheet/sheet_casting.dart';
import '../../../domain/sheet/sheet_spells.dart';
import '../spells/spell_labels.dart';
import 'paper_table.dart';

/// Righe del primo foglio degli incantesimi (con slot e legenda) e dei successivi.
const int spellRowsFirst = 27;
const int spellRowsNext = 40;

class PaperSpells {
  PaperSpells(BuildContext context, CharacterBase base, CreationCatalog catalog, Map<String, SpellAction> actions, AtlasFormats f, {Map<String, SheetAttack> cantrips = const {}}) {
    final l10n = context.l10n, labels = SpellLabels.of(context, catalog), all = sheetSpells(base, catalog);
    final level = sheetLevel(base) ?? 1, scores = finalAbilities(base);
    castings = castingNumbers(base, catalog);
    slots = sheetSlots(base, catalog);
    final ready = labels.sorted(all.all.where((s) => s.state != SpellState.book && s.entry != null));
    final book = labels.sorted(all.all.where((s) => s.state == SpellState.book && s.entry != null));
    bookOnly = book.map(labels.name).join(', ');
    count = ready.length;
    ritual = ready.any((s) => s.entry!.data['ritual'] == true) || book.any((s) => s.entry!.data['ritual'] == true);

    String range(CompendiumEntry e) {
      final r = (e.data['range'] as Map?) ?? const {};
      return switch (r['kind']) {
        'self' => l10n.pdfRangeSelf,
        'touch' => l10n.compRangeTouch,
        _ when r['feet'] is num => f.length((r['feet'] as num).toDouble()),
        _ when r['miles'] is num => f.miles((r['miles'] as num).toDouble(), km: (r['km'] as num?)?.toDouble()),
        _ => switch (r['raw']) { 'Unlimited' => l10n.compRangeUnlimited, 'Sight' => l10n.compRangeSight, _ => l10n.compRangeSpecial },
      };
    }

    (String, String) roll(SheetSpell s) {
      final a = actions[s.id], k = castingFor(castings, s);
      if (a == null || k == null) return ('', '');
      final plan = planSpellRoll(a, s.level == 0 ? level : s.level!), mod = abilityModifier(scores[k.ability]!);
      // Trucchetti di Battaglia: stessi danni, con suppliche e talenti (Deflagrazione agonizzante).
      final same = plan.rolls.length == 1 ? cantrips[s.id] : null;
      final parts = [
        if (same != null)
          '${same.damage} ${catalog.byId[same.damage.type?.code]?.displayName(labels.lang).toLowerCase() ?? ''}'.trim()
        else
          for (final r in plan.rolls)
            if (r.spec.kind != SpellRollKind.bonus && r.spec.kind != SpellRollKind.penalty)
            [
              _dice(r.dice, r.spec.addMod ? mod : 0),
              switch (r.spec.kind) {
                SpellRollKind.heal => l10n.creationNumber('hp'),
                SpellRollKind.tempHp => l10n.pdfTempShort,
                _ => catalog.byId[r.spec.damage?.code]?.displayName(labels.lang).toLowerCase() ?? '',
              },
            ].join(' ').trim(),
      ].join(', ');
      return (
        a.attack != null ? signedPlus(k.attack.value) : a.save == null ? '' : '${l10n.ruleAbilityAbbr(a.save!.code)} ${k.dc.value}',
        parts.isEmpty || plan.instances == 1 ? parts : '${plan.instances} × $parts',
      );
    }

    rows = [
      for (final s in ready)
        () {
          final d = s.entry!.data;
          final (hit, damage) = roll(s);
          return [
            s.level == 0 ? l10n.pdfCantrip : '${s.level}º',
            labels.name(s),
            labels.castingTime(s.entry!),
            range(s.entry!),
            hit,
            damage,
            d['concentration'] == true ? paperMark : '',
            d['ritual'] == true ? paperMark : '',
            ((d['components'] as List?) ?? const []).map((c) => '$c'.toUpperCase()).join(' '),
            {for (final x in s.sources) labels.nameOf(x).isEmpty ? labels.chip(x) : labels.nameOf(x)}.join(', '),
          ];
        }(),
    ];
    strongAfter = {for (var i = 0; i + 1 < ready.length; i++) if (ready[i].level != ready[i + 1].level) i};
  }

  static String _dice(SpellDice d, int mod) {
    final bonus = d.bonus + mod;
    return '${d.count}d${d.sides}${bonus == 0 ? '' : bonus > 0 ? ' + $bonus' : ' − ${-bonus}'}';
  }

  late final List<SheetCasting> castings;
  late final List<SheetSlots> slots;
  late final List<List<String>> rows;

  /// Righe dopo le quali cambia il livello.
  late final Set<int> strongAfter;
  late final String bookOnly;
  late final int count;
  late final bool ritual;

  bool get isEmpty => rows.isEmpty && castings.isEmpty;

  /// Fogli che servono per tutte le righe.
  int get sheets => rows.length <= spellRowsFirst ? 1 : 1 + ((rows.length - spellRowsFirst) / spellRowsNext).ceil();
}
