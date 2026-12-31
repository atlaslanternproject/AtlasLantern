// SCHEDA, BATTAGLIA — le parole di un attacco (31/12/2026): "+5 per colpire" o "CD 13, tiro salvezza su
// Destrezza", e sotto dadi, tipo di danno e gittata. UNICO posto. Calcoli in domain/sheet/sheet_attacks.dart.
import '../../../../../l10n/app_localizations.dart';
import '../../../../../rules/rules.dart';
import '../../../../creation/domain/creation_catalog.dart';
import '../../../domain/sheet/sheet_attacks.dart';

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

  String detail(SheetAttack a) {
    final damage = _damage(a.damage), range = _range(a);
    return [a.times > 1 ? l10n.attackEach(damage) : damage, if (a.twoHands case final t?) l10n.attackTwoHands('$t'), ?range].join(', ');
  }

  String? _range(SheetAttack a) {
    if (a.entry?.data['range'] case final Map r) {
      if (r['normalFt'] case final num n) return l10n.attackRange('${feet(n.toInt())} / ${feet((r['longFt'] as num).toInt())}');
      if (r['feet'] case final num n) return l10n.attackRange(feet(n.toInt()));
    }
    return null;
  }
}
