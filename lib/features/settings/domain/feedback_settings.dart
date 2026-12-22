// Vibrazione e Suoni (Impostazioni > Notifiche, 04/12/2026), salvati SOLO sul dispositivo:
// - un interruttore generale + uno per tipo (critico, fallimento critico, danni subiti,
//   conferme e pulsanti); si salvano i tipi SPENTI (un tipo nuovo nasce acceso);
// - vibrazione accesa di base, suoni spenti di base.
// Gli schemi delle vibrazioni sono in core/feedback/atlas_haptics.dart.
// Se un valore salvato non è valido si usa quello predefinito.

class FeedbackSettings {
  const FeedbackSettings({
    this.vibration = true,
    this.vibrationOff = const {},
    this.sounds = false,
    this.soundsOff = const {},
  });

  final bool vibration;
  final Set<String> vibrationOff;
  final bool sounds;
  final Set<String> soundsOff;

  // Tipi (codici salvati: non cambiarli).
  static const typeCritical = 'critical';
  static const typeFumble = 'fumble';
  static const typeDamage = 'damage';
  static const typeTap = 'tap';
  static const types = [typeCritical, typeFumble, typeDamage, typeTap];

  /// Vibra per questo tipo? (interruttore generale E quello del tipo).
  bool vibrates(String type) => vibration && !vibrationOff.contains(type);

  /// Suona per questo tipo?
  bool plays(String type) => sounds && !soundsOff.contains(type);

  FeedbackSettings copyWith({
    bool? vibration,
    Set<String>? vibrationOff,
    bool? sounds,
    Set<String>? soundsOff,
  }) =>
      FeedbackSettings(
        vibration: vibration ?? this.vibration,
        vibrationOff: vibrationOff ?? this.vibrationOff,
        sounds: sounds ?? this.sounds,
        soundsOff: soundsOff ?? this.soundsOff,
      );

  /// Accende o spegne un tipo ([sound] = suoni, altrimenti vibrazione).
  FeedbackSettings toggleType(String type, {required bool on, bool sound = false}) {
    final set = {...(sound ? soundsOff : vibrationOff)};
    on ? set.remove(type) : set.add(type);
    return sound ? copyWith(soundsOff: set) : copyWith(vibrationOff: set);
  }

  Map<String, Object> toMap() => {
        'vibration': vibration,
        'vibrationOff': vibrationOff.toList()..sort(),
        'sounds': sounds,
        'soundsOff': soundsOff.toList()..sort(),
      };

  factory FeedbackSettings.fromMap(Map<String, dynamic>? map, {bool? oldVibration}) {
    final d = FeedbackSettings(vibration: oldVibration ?? true);
    if (map == null) return d;
    Set<String> types(Object? list) =>
        list is List ? {for (final t in list) if (t is String) t} : const {};
    return FeedbackSettings(
      vibration: map['vibration'] is bool ? map['vibration'] as bool : d.vibration,
      vibrationOff: types(map['vibrationOff']),
      sounds: map['sounds'] is bool ? map['sounds'] as bool : d.sounds,
      soundsOff: types(map['soundsOff']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FeedbackSettings &&
      other.vibration == vibration &&
      other.sounds == sounds &&
      _same(other.vibrationOff, vibrationOff) &&
      _same(other.soundsOff, soundsOff);

  static bool _same(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);

  @override
  int get hashCode => Object.hash(vibration, sounds, Object.hashAllUnordered(vibrationOff),
      Object.hashAllUnordered(soundsOff));
}
