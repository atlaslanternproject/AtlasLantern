// FONDAMENTA — i 13 tipi di danno come voci codificate DMG001–DMG013 (F1, 09/12/2026).
// Fonte: SRD 5.2.1 p. 181 EN / p. 218 IT (glossario, tabella "Damage Types" /
// "Tipi di danno"). Ordine = tabella inglese. Colori in core/theme/atlas_damage_colors.dart,
// simboli in core/widgets/icons/damage_symbol.dart, nomi e testi nel compendio.
// Esempio: Dmg.fire.code == 'DMG004'. Solo Dart puro.

enum Dmg {
  acid('DMG001'),
  bludgeoning('DMG002'),
  cold('DMG003'),
  fire('DMG004'),
  force('DMG005'),
  lightning('DMG006'),
  necrotic('DMG007'),
  piercing('DMG008'),
  poison('DMG009'),
  psychic('DMG010'),
  radiant('DMG011'),
  slashing('DMG012'),
  thunder('DMG013');

  const Dmg(this.code);

  /// Codice stabile (non cambiarlo).
  final String code;

  static Dmg? byCode(String? code) => values.where((d) => d.code == code).firstOrNull;
}
