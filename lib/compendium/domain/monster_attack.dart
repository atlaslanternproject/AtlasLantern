// COMPENDIO — attacco di un MOSTRO letto dal testo di un'azione (29/12/2026, Parte 4), per il
// pulsante Tira della scheda: bonus per colpire ("Tiro per colpire in mischia: +5" / "Melee Attack
// Roll: +5") e dadi di danno del colpo ("Colpito: 6 (1d6 + 3) danni perforanti più 7 (2d6) danni
// da veleno" / "Hit: … Piercing damage plus … Poison damage"). Se il colpo ha un'alternativa
// ("…, o 6 (1d4 + 4) se…") si tira solo la prima, e [hasAlternative] lo dice. Azioni con tiro
// salvezza: i dadi di "Fallimento:" / "Failure:". Danni fissi senza dadi: niente da tirare.
// Dadi e critico: rules/danni/reg017_dadi_danno.dart (DamageDice). Solo Dart puro.
// Se un'azione non mostra Tira: controllare le espressioni qui sotto.
import '../../rules/danni/dmg.dart';
import '../../rules/danni/reg017_dadi_danno.dart';

class MonsterAttack {
  const MonsterAttack({this.bonus, required this.damage, this.hasAlternative = false});

  /// Bonus per colpire (null = azione senza tiro per colpire, es. soffio con tiro salvezza).
  final int? bonus;
  final List<DamageDice> damage;
  final bool hasAlternative;
}

final RegExp _bonus = RegExp(r'(?:Tiro per colpire[^:]*|Attack Roll):\s*([+\-−]\d+)');
final RegExp _dice = RegExp(r'\((\d+d\d+(?:\s*[+\-−]\s*\d+)?)\)\s*(?:danni\s+(?:da\s+)?(\w+)|(\w+)\s+damage)');
final RegExp _alt = RegExp(r',?\s+(?:o|or)\s+\d+\s*\(');

const Map<String, Dmg> _dmgWords = {
  'acido': Dmg.acid, 'acid': Dmg.acid,
  'contundenti': Dmg.bludgeoning, 'bludgeoning': Dmg.bludgeoning,
  'freddo': Dmg.cold, 'cold': Dmg.cold,
  'fuoco': Dmg.fire, 'fire': Dmg.fire,
  'forza': Dmg.force, 'force': Dmg.force,
  'fulmine': Dmg.lightning, 'lightning': Dmg.lightning,
  'necrotici': Dmg.necrotic, 'necrotic': Dmg.necrotic,
  'perforanti': Dmg.piercing, 'piercing': Dmg.piercing,
  'veleno': Dmg.poison, 'poison': Dmg.poison,
  'psichici': Dmg.psychic, 'psychic': Dmg.psychic,
  'radiosi': Dmg.radiant, 'radiant': Dmg.radiant,
  'taglienti': Dmg.slashing, 'slashing': Dmg.slashing,
  'tuono': Dmg.thunder, 'thunder': Dmg.thunder,
};

/// Parte del testo con i danni da tirare: dopo "Colpito:"/"Hit:" o "Fallimento:"/"Failure:".
String? _damageClause(String text) {
  final hit = RegExp(r'(?:Colpito|Hit|Fallimento|Failure):').firstMatch(text);
  if (hit == null) return null;
  var rest = text.substring(hit.end);
  final stop = RegExp(r'(?:Successo|Success|Colpito o mancato|Hit or Miss):').firstMatch(rest);
  if (stop != null) rest = rest.substring(0, stop.start);
  return rest;
}

/// Attacco dell'azione; null se non c'è niente da tirare.
MonsterAttack? parseMonsterAttack(String text) {
  final b = _bonus.firstMatch(text);
  final bonus = b == null ? null : int.parse(b[1]!.replaceAll('−', '-').replaceAll('+', ''));
  var clause = _damageClause(text);
  var alternative = false;
  if (clause != null) {
    final alt = _alt.firstMatch(clause);
    if (alt != null) {
      alternative = true;
      clause = clause.substring(0, alt.start);
    }
  }
  final damage = <DamageDice>[];
  for (final m in _dice.allMatches(clause ?? '')) {
    final type = _dmgWords[(m[2] ?? m[3] ?? '').toLowerCase()];
    final d = type == null ? null : DamageDice.parse(m[1]!.replaceAll('−', '-'), type);
    if (d != null) damage.add(d);
  }
  if (bonus == null && damage.isEmpty) return null;
  return MonsterAttack(bonus: bonus, damage: damage, hasAlternative: alternative);
}
