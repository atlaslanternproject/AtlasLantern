// Preferenze "Gameplay" (03/12/2026), salvate sul dispositivo:
// - animazione dei dadi: '3d' (modello 3D che gira) o 'fast2d' (numeri veloci,
//   predefinita: leggera su ogni telefono e sul sito);
// - vibrazione al tiro (e più forte su critico e fallimento critico).
// 04/12/2026: tolta la scelta "Conferma prima di applicare": la conferma è SEMPRE
// attiva (confirm_before_apply.dart). Un vecchio valore salvato viene ignorato.
// La modalità di lancio (automatico/manuale) resta dov'era (settings_controller.dart).
// Se un valore salvato non è valido si usa quello predefinito.

class GameplaySettings {
  const GameplaySettings({
    this.diceAnimation = animationFast2d,
    this.vibration = true,
  });

  final String diceAnimation;
  final bool vibration;

  static const String animation3d = '3d';
  static const String animationFast2d = 'fast2d';
  static const List<String> animations = [animation3d, animationFast2d];

  GameplaySettings copyWith({String? diceAnimation, bool? vibration}) => GameplaySettings(
        diceAnimation: diceAnimation ?? this.diceAnimation,
        vibration: vibration ?? this.vibration,
      );

  Map<String, Object> toMap() => {
        'diceAnimation': diceAnimation,
        'vibration': vibration,
      };

  factory GameplaySettings.fromMap(Map<String, dynamic>? map) {
    const d = GameplaySettings();
    if (map == null) return d;
    return GameplaySettings(
      diceAnimation: animations.contains(map['diceAnimation'])
          ? map['diceAnimation'] as String
          : d.diceAnimation,
      vibration: map['vibration'] is bool ? map['vibration'] as bool : d.vibration,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GameplaySettings &&
      other.diceAnimation == diceAnimation &&
      other.vibration == vibration;

  @override
  int get hashCode => Object.hash(diceAnimation, vibration);
}
