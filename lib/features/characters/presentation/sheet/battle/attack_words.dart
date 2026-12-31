// SCHEDA, BATTAGLIA — le parole di un attacco (31/12/2026): "+5 per colpire" o "CD 13, tiro salvezza su
// Destrezza", e sotto dadi, tipo di danno e gittata. UNICO posto. Calcoli in domain/sheet/sheet_attacks.dart.
import '../../../../../l10n/app_localizations.dart';
import '../../../../../rules/rules.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../domain/sheet/sheet_attacks.dart';
import '../features/sheet_feature_row.dart' show localName;

/// Deflagrazione respingente: quanto spinge, in piedi.
const int _pushFeet = 10;

class AttackWords {
  const AttackWords(this.l10n, this.catalog, this.lang, this.feet);

  final AppLocalizations l10n;
  final CreationCatalog catalog;
  final String lang;

  /// Distanza nelle unità scelte (Torre > Lingua).
  final String Function(int feet) feet;

  String name(SheetAttack a) => a.entry?.displayName(lang) ?? l10n.attackUnarmed;

  String hit(SheetAttack a) => [
        if (a.hit case final h?) l10n.creationMoveHit(signed(h.value)),
        if (a.dc case final d?) l10n.attackDc(d.value, l10n.ruleAbilityName(a.save!.code)),
        if (a.times > 1) l10n.attackTimes(a.times),
      ].join(', ');

  String _damage(AttackDamage d) {
    final type = d.type == null ? null : catalog.byId[d.type!.code]?.displayName(lang).toLowerCase();
    return type == null ? l10n.creationMoveDamage('$d') : l10n.creationMoveDamageType('$d', type);
  }

  /// Nomi delle suppliche e dei talenti che contano, per la riga.
  String extraNames(SheetAttack a) => {for (final e in a.extras) if (e.name.isNotEmpty) localName(e.name, lang)}.join(', ');

  /// Che cosa fanno, per il risultato del tiro.
  List<String> extraNotes(SheetAttack a) => [
        for (final e in a.extras) [if (e.name.isNotEmpty) localName(e.name, lang), l10n.attackExtra(e.code, feet(_pushFeet), e.value)].join(': '),
      ];

  /// Telefono, una riga: "+7, 2 raggi, 1d10 forza, 36 m".
  String short(SheetAttack a) => [
        if (a.hit case final h?) signed(h.value),
        if (a.dc case final d?) l10n.attackDcShort(d.value, l10n.ruleAbilityAbbr(a.save!.code)),
        if (a.times > 1) l10n.attackTimes(a.times),
        [
          '${a.damage}',
          if (a.damage.type case final t?) ?catalog.byId[t.code]?.displayName(lang).toLowerCase(),
        ].join(' '),
        if (a.twoHands case final t?) l10n.attackTwoHands('$t'),
        ?_range(a, short: true),
        if (a.attacks > 1) l10n.attackPerAction(a.attacks),
      ].join(', ');

  String detail(SheetAttack a) {
    final damage = _damage(a.damage), range = _range(a);
    return [a.times > 1 ? l10n.attackEach(damage) : damage, if (a.twoHands case final t?) l10n.attackTwoHands('$t'), ?range, if (a.attacks > 1) l10n.attackPerAction(a.attacks)].join(', ');
  }

  String? _range(SheetAttack a, {bool short = false}) {
    String said(String d) => short ? d : l10n.attackRange(d);
    if (a.entry?.data['range'] case final Map r) {
      if (r['normalFt'] case final num n) return said('${feet(n.toInt())} / ${feet((r['longFt'] as num).toInt())}');
      if (r['feet'] case final num n) return said(feet(n.toInt() + a.extraRange));
    }
    return null;
  }
}
