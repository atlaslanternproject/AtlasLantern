// Forma del ritaglio, decisa da chi usa il componente di ritaglio (atlas_image_cropper.dart).
// - portrait: quadrato mostrato a cerchio (ritratti), salvato max 512 px;
// - free: libera; ratio(16 / 9 ...): proporzioni fisse (mappe, immagini delle campagne).

class AtlasCropShape {
  const AtlasCropShape._({
    required this.aspectRatio,
    required this.circle,
    required this.maxSide,
  });

  /// null = libera (l'utente sceglie le proporzioni).
  final double? aspectRatio;

  /// true = l'area si vede come cerchio (il file salvato resta quadrato).
  final bool circle;

  /// Lato più lungo dell'immagine salvata (JPEG qualità 85).
  final int maxSide;

  /// Ritratto del profilo: quadrato a cerchio, 512 px.
  static const portrait = AtlasCropShape._(aspectRatio: 1, circle: true, maxSide: 512);

  /// Ritaglio libero.
  static const free = AtlasCropShape._(aspectRatio: null, circle: false, maxSide: 1600);

  /// Proporzioni fisse (es. 16 / 9).
  const AtlasCropShape.ratio(double ratio, {int maxSide = 1600})
      : this._(aspectRatio: ratio, circle: false, maxSide: maxSide);
}
