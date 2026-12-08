// Preferenze di Lucien (Q11-2, 08/12/2026), salvate SOLO sul dispositivo
// (nessun dato nuovo su Firestore, nessuna regola da cambiare):
// - tips: "Suggerimenti di Lucien" acceso/spento (acceso all'inizio);
// - seenTips: suggerimenti già mostrati (ognuno compare UNA volta);
// - guideSeenBy: account che hanno già visto la guida della prima apertura
//   ("una volta per account": si salva l'identificativo dell'account, mai l'email).
// Se un valore salvato non è valido si usa quello predefinito.

class MascotSettings {
  const MascotSettings({this.tips = true, this.seenTips = const {}, this.guideSeenBy = const {}});

  final bool tips;
  final Set<String> seenTips;
  final Set<String> guideSeenBy;

  bool tipSeen(String id) => seenTips.contains(id);

  bool guideSeen(String account) => guideSeenBy.contains(account);

  MascotSettings copyWith({bool? tips, Set<String>? seenTips, Set<String>? guideSeenBy}) => MascotSettings(
    tips: tips ?? this.tips,
    seenTips: seenTips ?? this.seenTips,
    guideSeenBy: guideSeenBy ?? this.guideSeenBy,
  );

  Map<String, Object> toMap() => {
    'tips': tips,
    'seenTips': seenTips.toList()..sort(),
    'guideSeenBy': guideSeenBy.toList()..sort(),
  };

  factory MascotSettings.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const MascotSettings();
    Set<String> strings(Object? v) => v is List ? v.whereType<String>().toSet() : const {};
    return MascotSettings(
      tips: map['tips'] != false,
      seenTips: strings(map['seenTips']),
      guideSeenBy: strings(map['guideSeenBy']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MascotSettings &&
      other.tips == tips &&
      other.seenTips.length == seenTips.length &&
      other.seenTips.containsAll(seenTips) &&
      other.guideSeenBy.length == guideSeenBy.length &&
      other.guideSeenBy.containsAll(guideSeenBy);

  @override
  int get hashCode => Object.hash(tips, seenTips.length, guideSeenBy.length);
}
