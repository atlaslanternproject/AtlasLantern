// Preferenze "Gameplay" (03/12/2026), salvate sul dispositivo:
// - animazione dei dadi: '3d' (modello 3D che gira) o 'fast2d' (numeri veloci,
//   predefinita: leggera su ogni telefono e sul sito);
// La vibrazione è passata in Notifiche (feedback_settings.dart, 04/12/2026).
// 04/12/2026: tolta la scelta "Conferma prima di applicare": la conferma è SEMPRE
// attiva (confirm_before_apply.dart). Un vecchio valore salvato viene ignorato.
// La modalità di lancio (automatico/manuale) resta dov'era (settings_controller.dart).
// Se un valore salvato non è valido si usa quello predefinito.

class GameplaySettings {
  const GameplaySettings({
    this.diceAnimation = animationFast2d,
  });

  final String diceAnimation;

  static const String animation3d = '3d';
  static const String animationFast2d = 'fast2d';
  static const List<String> animations = [animation3d, animationFast2d];

  GameplaySettings copyWith({String? diceAnimation}) => GameplaySettings(
        diceAnimation: diceAnimation ?? this.diceAnimation,
      );

  Map<String, Object> toMap() => {
        'diceAnimation': diceAnimation,
      };

  factory GameplaySettings.fromMap(Map<String, dynamic>? map) {
    const d = GameplaySettings();
    if (map == null) return d;
    return GameplaySettings(
      diceAnimation: animations.contains(map['diceAnimation'])
          ? map['diceAnimation'] as String
          : d.diceAnimation,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GameplaySettings &&
      other.diceAnimation == diceAnimation;

  @override
  int get hashCode => diceAnimation.hashCode;
}
