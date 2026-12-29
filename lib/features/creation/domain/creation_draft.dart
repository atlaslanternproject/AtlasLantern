// CREAZIONE GUIDATA — la BOZZA del personaggio (29/12/2026, mockup 04_taverna "crea-*").
// Tutto ciò che si sceglie nei passi, per CODICE del compendio (nessun testo copiato).
// Vive solo sul dispositivo (creation_draft_provider.dart): diventa un personaggio vero solo
// con il Riepilogo (passo 10, in arrivo), che la trasforma in CharacterBuild (schema 2).
// Cambiare una scelta azzera quelle che ne dipendono (es. nuova classe → abilità della classe,
// equipaggiamento e incantesimi da rifare). Solo Dart puro.

class CreationDraft {
  const CreationDraft({
    this.step = 0,
    this.classId,
    this.classSkills = const [],
    this.backgroundId,
    this.bgIncrease = const {},
    this.bgTool,
    this.speciesId,
    this.speciesSize,
    this.speciesOption,
    this.speciesSpellAbility,
    this.speciesSkill,
    this.languages = const [],
    this.scores = const {},
    this.classEquipment,
    this.classPicks = const [],
    this.bgEquipment,
    this.bgPicks = const [],
    this.cantrips = const [],
    this.prepared = const [],
    this.book = const [],
  });

  /// Passo aperto (0 = Classe … 9 = Riepilogo).
  final int step;
  final String? classId;
  final List<String> classSkills;
  final String? backgroundId;

  /// Aumenti del background: AST → +2 o +1 (REG054).
  final Map<String, int> bgIncrease;
  final String? bgTool;
  final String? speciesId;
  final String? speciesSize;
  final String? speciesOption;
  final String? speciesSpellAbility;
  final String? speciesSkill;

  /// Lingue scelte oltre al Comune (REG068).
  final List<String> languages;

  /// Punteggi della serie standard prima degli aumenti: AST → valore (REG026).
  final Map<String, int> scores;
  final String? classEquipment;
  final List<String> classPicks;
  final String? bgEquipment;
  final List<String> bgPicks;
  final List<String> cantrips;
  final List<String> prepared;

  /// Libro degli incantesimi (REG069): solo per le classi che lo hanno.
  final List<String> book;

  bool get isEmpty => classId == null && backgroundId == null && speciesId == null;

  CreationDraft withStep(int s) => _copy(step: s);

  /// Nuova classe: abilità, equipaggiamento e incantesimi della classe si rifanno.
  CreationDraft withClass(String id) => id == classId
      ? this
      : CreationDraft(
          step: step, classId: id, backgroundId: backgroundId, bgIncrease: bgIncrease, bgTool: bgTool,
          speciesId: speciesId, speciesSize: speciesSize, speciesOption: speciesOption,
          speciesSpellAbility: speciesSpellAbility, speciesSkill: speciesSkill, languages: languages, scores: scores,
          bgEquipment: bgEquipment, bgPicks: bgPicks);

  CreationDraft withClassSkills(List<String> l) => _copy(classSkills: l);

  /// Nuovo background: aumenti, strumento ed equipaggiamento del background si rifanno.
  CreationDraft withBackground(String id) => id == backgroundId
      ? this
      : CreationDraft(
          step: step, classId: classId, classSkills: classSkills, backgroundId: id,
          speciesId: speciesId, speciesSize: speciesSize, speciesOption: speciesOption,
          speciesSpellAbility: speciesSpellAbility, speciesSkill: speciesSkill, languages: languages, scores: scores,
          classEquipment: classEquipment, classPicks: classPicks, cantrips: cantrips, prepared: prepared, book: book);

  CreationDraft withIncrease(Map<String, int> m) => _copy(bgIncrease: m);
  CreationDraft withBgTool(String? t) => _copy(bgTool: t, bgPicks: const []);

  /// Nuova specie: taglia, opzione, caratteristica degli incantesimi e abilità si rifanno.
  CreationDraft withSpecies(String id) => id == speciesId
      ? this
      : CreationDraft(
          step: step, classId: classId, classSkills: classSkills, backgroundId: backgroundId, bgIncrease: bgIncrease,
          bgTool: bgTool, speciesId: id, languages: languages, scores: scores, classEquipment: classEquipment,
          classPicks: classPicks, bgEquipment: bgEquipment, bgPicks: bgPicks, cantrips: cantrips, prepared: prepared, book: book);

  CreationDraft withSpeciesChoice({String? size, String? option, String? spellAbility, String? skill}) => _copy(
        speciesSize: size ?? speciesSize,
        speciesOption: option ?? speciesOption,
        speciesSpellAbility: spellAbility ?? speciesSpellAbility,
        speciesSkill: skill ?? speciesSkill,
      );

  CreationDraft withLanguages(List<String> l) => _copy(languages: l);
  CreationDraft withScores(Map<String, int> m) => _copy(scores: m);
  CreationDraft withClassEquipment(String o, [List<String> picks = const []]) => _copy(classEquipment: o, classPicks: picks);
  CreationDraft withBgEquipment(String o, [List<String> picks = const []]) => _copy(bgEquipment: o, bgPicks: picks);
  CreationDraft withSpells({List<String>? cantrips, List<String>? prepared, List<String>? book}) =>
      _copy(cantrips: cantrips ?? this.cantrips, prepared: prepared ?? this.prepared, book: book ?? this.book);

  CreationDraft _copy({
    int? step,
    List<String>? classSkills,
    Map<String, int>? bgIncrease,
    Object? bgTool = _keep,
    String? speciesSize,
    String? speciesOption,
    String? speciesSpellAbility,
    String? speciesSkill,
    List<String>? languages,
    Map<String, int>? scores,
    String? classEquipment,
    List<String>? classPicks,
    String? bgEquipment,
    List<String>? bgPicks,
    List<String>? cantrips,
    List<String>? prepared,
    List<String>? book,
  }) =>
      CreationDraft(
        step: step ?? this.step,
        classId: classId,
        classSkills: classSkills ?? this.classSkills,
        backgroundId: backgroundId,
        bgIncrease: bgIncrease ?? this.bgIncrease,
        bgTool: bgTool == _keep ? this.bgTool : bgTool as String?,
        speciesId: speciesId,
        speciesSize: speciesSize ?? this.speciesSize,
        speciesOption: speciesOption ?? this.speciesOption,
        speciesSpellAbility: speciesSpellAbility ?? this.speciesSpellAbility,
        speciesSkill: speciesSkill ?? this.speciesSkill,
        languages: languages ?? this.languages,
        scores: scores ?? this.scores,
        classEquipment: classEquipment ?? this.classEquipment,
        classPicks: classPicks ?? this.classPicks,
        bgEquipment: bgEquipment ?? this.bgEquipment,
        bgPicks: bgPicks ?? this.bgPicks,
        cantrips: cantrips ?? this.cantrips,
        prepared: prepared ?? this.prepared,
        book: book ?? this.book,
      );

  Map<String, Object?> toJson() => {
        'step': step,
        'classId': classId,
        'classSkills': classSkills,
        'backgroundId': backgroundId,
        'bgIncrease': bgIncrease,
        'bgTool': bgTool,
        'speciesId': speciesId,
        'speciesSize': speciesSize,
        'speciesOption': speciesOption,
        'speciesSpellAbility': speciesSpellAbility,
        'speciesSkill': speciesSkill,
        'languages': languages,
        'scores': scores,
        'classEquipment': classEquipment,
        'classPicks': classPicks,
        'bgEquipment': bgEquipment,
        'bgPicks': bgPicks,
        'cantrips': cantrips,
        'prepared': prepared,
        'book': book,
      };

  /// Lettura tollerante: un campo rovinato torna "non ancora scelto", la bozza resta usabile.
  factory CreationDraft.fromJson(Map<String, Object?> j) {
    String? s(String k) => j[k] is String ? j[k] as String : null;
    List<String> l(String k) => [for (final x in (j[k] is List ? j[k] as List : const [])) if (x is String) x];
    Map<String, int> m(String k) => {
          for (final MapEntry(:key, :value) in (j[k] is Map ? j[k] as Map : const {}).entries)
            if (value is int) '$key': value,
        };
    return CreationDraft(
      step: j['step'] is int ? j['step'] as int : 0,
      classId: s('classId'),
      classSkills: l('classSkills'),
      backgroundId: s('backgroundId'),
      bgIncrease: m('bgIncrease'),
      bgTool: s('bgTool'),
      speciesId: s('speciesId'),
      speciesSize: s('speciesSize'),
      speciesOption: s('speciesOption'),
      speciesSpellAbility: s('speciesSpellAbility'),
      speciesSkill: s('speciesSkill'),
      languages: l('languages'),
      scores: m('scores'),
      classEquipment: s('classEquipment'),
      classPicks: l('classPicks'),
      bgEquipment: s('bgEquipment'),
      bgPicks: l('bgPicks'),
      cantrips: l('cantrips'),
      prepared: l('prepared'),
      book: l('book'),
    );
  }
}

const Object _keep = Object();
