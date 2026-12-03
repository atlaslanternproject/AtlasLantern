// Preferenze "Gameplay" (03/12/2026), salvate sul dispositivo:
// - animazione dei dadi: '3d' (modello 3D che gira) o 'fast2d' (numeri veloci,
//   predefinita: leggera su ogni telefono e sul sito);
// - vibrazione al tiro (e più forte su critico e fallimento critico);
// - conferma prima di applicare danni o effetti suggeriti (predefinita: sì;
//   la usano le funzioni che applicano danni, con confirmBeforeApply).
// La modalità di lancio (automatico/manuale) resta dov'era (settings_controller.dart).
// Se un valore salvato non è valido si usa quello predefinito.

class GameplaySettings {
  const GameplaySettings({
    this.diceAnimation = animationFast2d,
    this.vibration = true,
    this.confirmApply = true,
  });

  final String diceAnimation;
  final bool vibration;
  final bool confirmApply;

  static const String animation3d = '3d';
  static const String animationFast2d = 'fast2d';
  static const List<String> animations = [animation3d, animationFast2d];

  GameplaySettings copyWith({String? diceAnimation, bool? vibration, bool? confirmApply}) =>
      GameplaySettings(
        diceAnimation: diceAnimation ?? this.diceAnimation,
        vibration: vibration ?? this.vibration,
        confirmApply: confirmApply ?? this.confirmApply,
      );

  Map<String, Object> toMap() => {
        'diceAnimation': diceAnimation,
        'vibration': vibration,
        'confirmApply': confirmApply,
      };

  factory GameplaySettings.fromMap(Map<String, dynamic>? map) {
    const d = GameplaySettings();
    if (map == null) return d;
    return GameplaySettings(
      diceAnimation: animations.contains(map['diceAnimation'])
          ? map['diceAnimation'] as String
          : d.diceAnimation,
      vibration: map['vibration'] is bool ? map['vibration'] as bool : d.vibration,
      confirmApply:
          map['confirmApply'] is bool ? map['confirmApply'] as bool : d.confirmApply,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GameplaySettings &&
      other.diceAnimation == diceAnimation &&
      other.vibration == vibration &&
      other.confirmApply == confirmApply;

  @override
  int get hashCode => Object.hash(diceAnimation, vibration, confirmApply);
}
