// Colori fissi dei disegni della creazione (30/12/2026, disegni approvati 04_taverna): il
// PANORAMA (cielo, monti, castello, studio) e il fondo viola delle CORNICI dei ritratti. Sono
// colori di un'illustrazione, mai di testi; le finestre usano mapLamp (atlas_map_colors.dart).
// Il panorama segue lo stile scelto: la tinta gira quanto l'accento dello stile rispetto
// all'azzurro Atlas, e nel tema chiaro è più luminoso.
// Se nel tema chiaro è troppo scuro o troppo chiaro: cambiare _lightLift.
import 'package:flutter/painting.dart';
import 'atlas_palette.dart';

/// Quanto si schiarisce il panorama nel tema chiaro (0 = come nello scuro, 1 = bianco).
const double _lightLift = .3;

class AtlasSceneColors {
  AtlasSceneColors._(this._turn, this._light);

  /// Colori per la tavolozza [p]; [light] = tema chiaro.
  factory AtlasSceneColors.of(AtlasPalette p, {required bool light}) {
    final base = light ? AtlasPalette.light.primary : AtlasPalette.dark.primary;
    return AtlasSceneColors._(HSLColor.fromColor(p.primary).hue - HSLColor.fromColor(base).hue, light);
  }

  final double _turn;
  final bool _light;

  Color _c(int argb) {
    final hsl = HSLColor.fromColor(Color(argb));
    final l = _light ? hsl.lightness + (1 - hsl.lightness) * _lightLift : hsl.lightness;
    return hsl.withHue((hsl.hue + _turn) % 360).withLightness(l).toColor();
  }

  late final Color skyTop = _c(0xFF0A1C3C);
  late final Color skyBottom = _c(0xFF2B629C);
  late final Color star = _c(0xFFCFE6FF).withValues(alpha: .8);
  late final Color moon = _c(0xFFE6F1FF).withValues(alpha: .9);
  late final Color far = _c(0xFF17406F);
  late final Color near = _c(0xFF0F2C52);
  late final Color subject = _c(0xFF0B2342);
  late final Color outline = _c(0xFF5E9BD6);
  late final Color door = _c(0xFF071321);
  late final Color trees = _c(0xFF061222);
  late final Color bookLight = _c(0xFF3A6EA8);
  late final Color bookDark = _c(0xFF1D4E86);

  /// Libri color cuoio: uguali in tutti gli stili, come la luce delle finestre.
  static const Color bookLeather = Color(0xFF8A6A2B);

  @override
  bool operator ==(Object other) => other is AtlasSceneColors && other._turn == _turn && other._light == _light;

  @override
  int get hashCode => Object.hash(_turn, _light);
}

/// Fondo delle cornici dei ritratti, dall'alto in basso: blu notte, viola, quasi nero. Nel tema
/// chiaro le icone delle classi sono scure: il viola è chiaro.
List<Color> frameGradient({required bool light}) => light
    ? const [Color(0xFFE3E8FA), Color(0xFFDCCBF0), Color(0xFFC4B8E2)]
    : const [Color(0xFF1C2C5E), Color(0xFF3D2A68), Color(0xFF120F2A)];
