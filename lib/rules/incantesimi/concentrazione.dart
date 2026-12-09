// INCANTESIMI — CD per mantenere la concentrazione (spostata da hit_points.dart il
// 09/12/2026). DA RIVEDERE ALLA TAPPA 9: per ora nessun codice REG.
// TS Costituzione, CD = 10 o metà del danno (per difetto) se più alta, massimo 30
// (SRD 5.2.1 p. 180). Esempio: 25 danni → CD 12. Solo Dart puro.

/// CD del tiro salvezza per mantenere la concentrazione.
int concentrationDc(int damage) {
  final half = damage ~/ 2;
  final dc = half > 10 ? half : 10;
  return dc > 30 ? 30 : dc;
}
