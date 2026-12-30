// CREAZIONE GUIDATA — la bozza da e verso la memoria del dispositivo (30/12/2026).
// Lettura tollerante: un campo mancante (bozza salvata da una versione vecchia) o rovinato torna
// "non ancora scelto" e il resto resta. Se si aggiunge un campo alla bozza: scriverlo in tutti e
// due i versi. Solo Dart puro.
import 'creation_draft.dart';

Map<String, Object?> draftToJson(CreationDraft d) => {
      'step': d.step,
      'classId': d.classId,
      'classSkills': d.classSkills,
      'backgroundId': d.backgroundId,
      'bgIncrease': d.bgIncrease,
      'bgTool': d.bgTool,
      'speciesId': d.speciesId,
      'speciesSize': d.speciesSize,
      'speciesOption': d.speciesOption,
      'speciesSpellAbility': d.speciesSpellAbility,
      'speciesSkill': d.speciesSkill,
      'languages': d.languages,
      'scores': d.scores,
      'classEquipment': d.classEquipment,
      'classPicks': d.classPicks,
      'bgEquipment': d.bgEquipment,
      'bgPicks': d.bgPicks,
      'cantrips': d.cantrips,
      'prepared': d.prepared,
      'book': d.book,
      'choices': d.choices,
      'name': d.name,
      'story': d.story,
      'savedId': d.savedId,
    };

CreationDraft draftFromJson(Map<String, Object?> j) {
  String? s(String k) => j[k] is String ? j[k] as String : null;
  List<String> strings(Object? v) => [for (final x in v is List ? v : const []) if (x is String) x];
  List<String> l(String k) => strings(j[k]);
  Map m(String k) => j[k] is Map ? j[k] as Map : const {};
  Map<String, int> ints(String k) => {for (final e in m(k).entries) if (e.value is int) '${e.key}': e.value as int};
  return CreationDraft(
    step: j['step'] is int ? (j['step'] as int).clamp(0, 9) : 0,
    classId: s('classId'),
    classSkills: l('classSkills'),
    backgroundId: s('backgroundId'),
    bgIncrease: ints('bgIncrease'),
    bgTool: s('bgTool'),
    speciesId: s('speciesId'),
    speciesSize: s('speciesSize'),
    speciesOption: s('speciesOption'),
    speciesSpellAbility: s('speciesSpellAbility'),
    speciesSkill: s('speciesSkill'),
    languages: l('languages'),
    scores: ints('scores'),
    classEquipment: s('classEquipment'),
    classPicks: l('classPicks'),
    bgEquipment: s('bgEquipment'),
    bgPicks: l('bgPicks'),
    cantrips: l('cantrips'),
    prepared: l('prepared'),
    book: l('book'),
    choices: {for (final e in m('choices').entries) if (strings(e.value).isNotEmpty) '${e.key}': strings(e.value)},
    name: s('name') ?? '',
    story: {for (final e in m('story').entries) if (e.value is String) '${e.key}': e.value as String},
    savedId: s('savedId'),
  );
}
