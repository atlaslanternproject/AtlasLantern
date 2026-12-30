// CREAZIONE GUIDATA — la BOZZA del personaggio (29/12/2026, mockup 04_taverna "crea-*").
// Tutto ciò che si sceglie nei passi, per CODICE del compendio (nessun testo copiato); nome,
// aspetto e storia sono le parole del giocatore. Vive solo sul dispositivo
// (creation_draft_provider.dart) e diventa un personaggio con il Riepilogo (creation_result.dart).
// Ogni scelta ha un nome ([picks], [withPicks]): i campi storici della bozza più [choices] per le
// scelte dei privilegi e dei talenti (30/12/2026):
//   "class.<chiave>"  scelte della classe (chiave di choiceKey, SCHEMA-PERSONAGGIO-2.md)
//   "bgFeat.<chiave>" scelte del talento del background
//   "species.feat" e "speciesFeat.<chiave>"  talento a scelta della specie e le sue scelte
// Cambiare classe, background o specie azzera ciò che ne dipende; il resto lo pulisce
// creation_prune.dart. Lettura e scrittura: creation_draft_codec.dart. Solo Dart puro.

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
    this.choices = const {},
    this.name = '',
    this.story = const {},
    this.savedId,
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

  /// Scelte di privilegi e talenti (nomi in testa al file).
  final Map<String, List<String>> choices;

  /// Nome del personaggio (l'unico testo obbligatorio) e testi facoltativi (chiavi di story).
  final String name;
  final Map<String, String> story;

  /// Codice del personaggio già mandato al server, finché non risponde (creation_save.dart).
  final String? savedId;

  /// Niente di scelto né di scritto.
  bool get isEmpty =>
      classId == null && backgroundId == null && speciesId == null && languages.isEmpty && scores.isEmpty && name.isEmpty && story.isEmpty;

  /// Scelte con il nome [id] (vuoto = non ancora scelto).
  List<String> picks(String id) => switch (id) {
        'classSkills' => classSkills,
        'languages' => languages,
        'cantrips' => cantrips,
        'prepared' => prepared,
        'book' => book,
        'bgTool' => [?bgTool],
        'speciesSize' => [?speciesSize],
        'speciesOption' => [?speciesOption],
        'speciesSpellAbility' => [?speciesSpellAbility],
        'speciesSkill' => [?speciesSkill],
        _ => choices[id] ?? const [],
      };

  CreationDraft withPicks(String id, List<String> l) => switch (id) {
        'classSkills' => copy(classSkills: l),
        'languages' => copy(languages: l),
        'cantrips' => copy(cantrips: l),
        'prepared' => copy(prepared: l),
        'book' => copy(book: l),
        'bgTool' => copy(bgTool: l.firstOrNull),
        'speciesSize' => copy(speciesSize: l.firstOrNull),
        'speciesOption' => copy(speciesOption: l.firstOrNull),
        'speciesSpellAbility' => copy(speciesSpellAbility: l.firstOrNull),
        'speciesSkill' => copy(speciesSkill: l.firstOrNull),
        _ => copy(choices: {for (final e in choices.entries) if (e.key != id) e.key: e.value, if (l.isNotEmpty) id: l}),
      };

  Map<String, List<String>> _without(List<String> prefixes) =>
      {for (final e in choices.entries) if (!prefixes.any(e.key.startsWith)) e.key: e.value};

  CreationDraft withStep(int s) => copy(step: s);

  /// Nuova classe: abilità, privilegi, equipaggiamento e incantesimi della classe si rifanno.
  CreationDraft withClass(String? id) => id == classId
      ? this
      : copy(classId: id, classSkills: const [], classEquipment: null, classPicks: const [], cantrips: const [],
          prepared: const [], book: const [], choices: _without(const ['class.']));

  /// Nuovo background: aumenti, strumento, talento ed equipaggiamento del background si rifanno.
  CreationDraft withBackground(String? id) => id == backgroundId
      ? this
      : copy(backgroundId: id, bgIncrease: const {}, bgTool: null, bgEquipment: null, bgPicks: const [], choices: _without(const ['bgFeat.']));

  /// Nuova specie: taglia, opzione, caratteristica degli incantesimi, abilità e talento si rifanno.
  CreationDraft withSpecies(String? id) => id == speciesId
      ? this
      : copy(speciesId: id, speciesSize: null, speciesOption: null, speciesSpellAbility: null, speciesSkill: null,
          choices: _without(const ['species.', 'speciesFeat.']));

  CreationDraft withIncrease(Map<String, int> m) => copy(bgIncrease: m);
  CreationDraft withScores(Map<String, int> m) => copy(scores: m);
  CreationDraft withClassEquipment(String? o, [List<String> picks = const []]) => copy(classEquipment: o, classPicks: picks);
  CreationDraft withBgEquipment(String? o, [List<String> picks = const []]) => copy(bgEquipment: o, bgPicks: picks);
  CreationDraft withSavedId(String? id) => copy(savedId: id);
  CreationDraft withName(String n) => copy(name: n);

  /// Un testo facoltativo di Aspetto o Dettagli ('' = tolto).
  CreationDraft withStory(String key, String text) =>
      copy(story: {for (final e in story.entries) if (e.key != key) e.key: e.value, if (text.isNotEmpty) key: text});

  /// Copia con i campi indicati; per i campi che possono restare vuoti null = "non scelto".
  CreationDraft copy({
    int? step,
    Object? classId = _keep,
    List<String>? classSkills,
    Object? backgroundId = _keep,
    Map<String, int>? bgIncrease,
    Object? bgTool = _keep,
    Object? speciesId = _keep,
    Object? speciesSize = _keep,
    Object? speciesOption = _keep,
    Object? speciesSpellAbility = _keep,
    Object? speciesSkill = _keep,
    List<String>? languages,
    Map<String, int>? scores,
    Object? classEquipment = _keep,
    List<String>? classPicks,
    Object? bgEquipment = _keep,
    List<String>? bgPicks,
    List<String>? cantrips,
    List<String>? prepared,
    List<String>? book,
    Map<String, List<String>>? choices,
    String? name,
    Map<String, String>? story,
    Object? savedId = _keep,
  }) {
    String? s(Object? v, String? old) => identical(v, _keep) ? old : v as String?;
    return CreationDraft(
      step: step ?? this.step,
      classId: s(classId, this.classId),
      classSkills: classSkills ?? this.classSkills,
      backgroundId: s(backgroundId, this.backgroundId),
      bgIncrease: bgIncrease ?? this.bgIncrease,
      bgTool: s(bgTool, this.bgTool),
      speciesId: s(speciesId, this.speciesId),
      speciesSize: s(speciesSize, this.speciesSize),
      speciesOption: s(speciesOption, this.speciesOption),
      speciesSpellAbility: s(speciesSpellAbility, this.speciesSpellAbility),
      speciesSkill: s(speciesSkill, this.speciesSkill),
      languages: languages ?? this.languages,
      scores: scores ?? this.scores,
      classEquipment: s(classEquipment, this.classEquipment),
      classPicks: classPicks ?? this.classPicks,
      bgEquipment: s(bgEquipment, this.bgEquipment),
      bgPicks: bgPicks ?? this.bgPicks,
      cantrips: cantrips ?? this.cantrips,
      prepared: prepared ?? this.prepared,
      book: book ?? this.book,
      choices: choices ?? this.choices,
      name: name ?? this.name,
      story: story ?? this.story,
      savedId: s(savedId, this.savedId),
    );
  }
}

const Object _keep = Object();
