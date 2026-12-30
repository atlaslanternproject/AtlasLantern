// SCHEDA — tinte ricavate dai token, in un posto solo (30/12/2026): il fondo oro della parte
// scelta (linguetta aperta, caratteristica primaria) e i testi colorati su una card, scuriti o
// schiariti finché si leggono (contrasto almeno [_readable]) in ogni stile, chiaro e scuro.
import 'package:flutter/painting.dart';
import '../../../../core/theme/atlas_palette.dart';

/// Quanto oro c'è nel fondo della parte scelta (se si vede poco: alzare).
const double _goldTint = .12;

/// Contrasto minimo dei testi colorati.
const double _readable = 4.5;

Color sheetGoldFill(AtlasPalette p) => Color.alphaBlend(p.gold.withValues(alpha: _goldTint), _card(p));

Color _card(AtlasPalette p) => Color.alphaBlend(p.surface, p.backgroundSecondary);

/// [c] leggibile come testo sulle card: si avvicina al colore del testo finché basta.
Color sheetReadable(AtlasPalette p, Color c, {Color? on}) {
  final ground = on ?? _card(p);
  for (var i = 0; i <= 10; i++) {
    final now = Color.lerp(c, p.textPrimary, i / 10)!;
    if (contrastRatio(now, ground) >= _readable) return now;
  }
  return p.textPrimary;
}

Color sheetGoldText(AtlasPalette p) => sheetReadable(p, p.gold, on: sheetGoldFill(p));
