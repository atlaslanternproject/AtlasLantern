// Preferenze "Notifiche" (03/12/2026), salvate sul dispositivo. Per ora solo
// avvisi dentro l'app:
// - whatsNew: dopo un aggiornamento mostra le Novità una volta;
// - updateNotice: sul sito avvisa quando è pubblicata una versione più nuova.
// Le notifiche push arriveranno con le campagne ("in arrivo").

class NotificationSettings {
  const NotificationSettings({this.whatsNew = true, this.updateNotice = true});

  final bool whatsNew;
  final bool updateNotice;

  NotificationSettings copyWith({bool? whatsNew, bool? updateNotice}) => NotificationSettings(
        whatsNew: whatsNew ?? this.whatsNew,
        updateNotice: updateNotice ?? this.updateNotice,
      );

  Map<String, Object> toMap() => {'whatsNew': whatsNew, 'updateNotice': updateNotice};

  factory NotificationSettings.fromMap(Map<String, dynamic>? map) {
    const d = NotificationSettings();
    if (map == null) return d;
    return NotificationSettings(
      whatsNew: map['whatsNew'] is bool ? map['whatsNew'] as bool : d.whatsNew,
      updateNotice: map['updateNotice'] is bool ? map['updateNotice'] as bool : d.updateNotice,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationSettings &&
      other.whatsNew == whatsNew &&
      other.updateNotice == updateNotice;

  @override
  int get hashCode => Object.hash(whatsNew, updateNotice);
}
