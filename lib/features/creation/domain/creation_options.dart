// CREAZIONE GUIDATA — cosa si può scegliere in ogni passo, letto SOLO dalle voci del compendio
// che chi guarda vede in Biblioteca (visibleCompendiumProvider: SRD per tutti, più il pacchetto
// privato per chi è nel gruppo). Nessun elenco, numero o ID scritto a mano: una voce aggiunta
// domani, anche privata, compare da sola nel passo giusto (29/12/2026, regola di Yato).
// - [creationUnusable]: una voce a cui mancano dati necessari ai calcoli si vede ma non si
//   sceglie (il perché è nel testo "creationMissingData"); il testo mancante non blocca.
// Solo Dart puro: nessun widget qui.
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/domain/pack_validator.dart' show requiredData;
import '../../../rules/rules.dart';

/// Voci di un tipo, in ordine di nome nella lingua [lang].
List<CompendiumEntry> creationEntries(Iterable<CompendiumEntry> visible, String type, String lang) =>
    visible.where((e) => e.type == type).toList()..sort((a, b) => a.displayName(lang).compareTo(b.displayName(lang)));

/// Campi dei dati che mancano per i calcoli della creazione (vuoto = si può scegliere).
List<String> creationUnusable(CompendiumEntry e) {
  final missing = [for (final f in requiredData[e.type] ?? const <String>[]) if (!e.data.containsKey(f)) f];
  if (missing.isNotEmpty) return missing;
  final ok = switch (e.type) {
    'class' => ClassData.fromData(e.data) != null,
    'species' => SpeciesData.fromData(e.data) != null,
    _ => true,
  };
  return ok ? const [] : const ['data'];
}

/// Sottoclassi della classe [classEntry] (data.class = ID della classe, es. CLS007).
List<CompendiumEntry> subclassesOf(Iterable<CompendiumEntry> visible, CompendiumEntry classEntry, String lang) =>
    creationEntries(visible, 'subclass', lang).where((s) => s.data['class'] == classEntry.id).toList();

/// Abilità della classe: quante e tra quali ([from] vuoto nei dati = tutte le abilità visibili).
({int count, List<String> from}) classSkillChoice(CompendiumEntry classEntry, Iterable<CompendiumEntry> visible) {
  final skills = (classEntry.data['skills'] as Map?) ?? const {};
  final from = [for (final s in (skills['from'] as List?) ?? const []) '$s'];
  return (
    count: (skills['count'] as num? ?? 0).toInt(),
    from: from.isNotEmpty ? from : [for (final e in visible) if (e.type == 'skill') e.id],
  );
}

/// Caratteristiche primarie della classe (AST…): tutte ([all]) o una a scelta.
List<String> classPrimary(CompendiumEntry classEntry) {
  final p = (classEntry.data['primary'] as Map?) ?? const {};
  return [for (final a in (p['all'] ?? p['any'] ?? const []) as List) '$a'];
}

/// Le primarie da evidenziare in un personaggio già fatto: con una primaria a scelta (Guerriero:
/// Forza o Destrezza) solo quella più alta fra i suoi [scores].
List<String> playedPrimary(CompendiumEntry classEntry, Map<String, int> scores) {
  final any = (classEntry.data['primary'] as Map?)?['any'];
  final all = classPrimary(classEntry);
  if (any == null || all.length < 2) return all;
  return [all.reduce((a, b) => (scores[b] ?? 0) > (scores[a] ?? 0) ? b : a)];
}

// --- Background (passo 2) ---

/// Le tre caratteristiche del background (AST…, data.abilities).
List<String> backgroundAbilityCodes(CompendiumEntry bg) => [for (final a in backgroundAbilities(bg.data['abilities'])) a.code];

/// Abilità del background (ABL…).
List<String> backgroundSkills(CompendiumEntry bg) => [for (final s in (bg.data['skills'] as List?) ?? const []) '$s'];

/// Talento del background (TLN…), se c'è.
String? backgroundFeat(CompendiumEntry bg) => switch (bg.data['feat']) {
      final Map f when f['id'] is String => f['id'] as String,
      _ => null,
    };

/// Lista di incantesimi del talento decisa dal background (es. "cleric" per l'Accolito).
String? backgroundFeatList(CompendiumEntry bg) => switch (bg.data['feat']) {
      final Map f when f['spellList'] is String => f['spellList'] as String,
      _ => null,
    };

/// Strumento: uno fisso (lista di un elemento) o quelli fra cui scegliere.
List<String> backgroundToolChoice(CompendiumEntry bg) => switch (bg.data['tool']) {
      final Map t when t['id'] is String => [t['id'] as String],
      final Map t when t['choose'] is List => [for (final x in t['choose'] as List) '$x'],
      _ => const [],
    };

/// Aumenti scelti ammessi da REG054 (+2/+1 o +1/+1/+1 sulle tre del background).
bool backgroundIncreaseValid(CompendiumEntry bg, Map<String, int> choice) {
  final picked = <Ast, int>{for (final MapEntry(:key, :value) in choice.entries) ?Ast.byCode(key): value};
  return picked.length == choice.length && isValidIncrease(backgroundIncrease(backgroundAbilities(bg.data['abilities'])), picked);
}

// --- Specie (passo 3) ---

/// Scelte della specie dai dati (REG060 per la taglia): taglie, opzioni (discendenza,
/// lignaggio, retaggio), caratteristica per gli incantesimi, abilità di un tratto.
/// Liste vuote = niente da scegliere.
({List<String> sizes, List<String> options, List<String> spellAbility, List<String>? skills}) speciesChoices(
    CompendiumEntry sp, Iterable<CompendiumEntry> visible) {
  final s = SpeciesData.fromData(sp.data);
  if (s == null) return (sizes: const [], options: const [], spellAbility: const [], skills: null);
  final skillTrait = s.traits.where((t) => t.raw['skills'] is List).firstOrNull;
  final listed = [for (final x in (skillTrait?.raw['skills'] as List?) ?? const []) '$x'];
  return (
    sizes: speciesSizeIsChoice(s) ? [for (final z in s.sizes) z.name] : const [],
    options: [for (final o in s.options) o.code],
    spellAbility: s.spellAbility,
    skills: skillTrait == null ? null : (listed.isNotEmpty ? listed : [for (final e in visible) if (e.type == 'skill') e.id]),
  );
}

// --- Caratteristiche (passo 5): solo la serie standard fuori dalle campagne (scelta di Yato) ---

/// Assegna [value] della serie standard (REG026) a [ability]: se lo aveva un'altra
/// caratteristica, le due si scambiano (così ogni valore resta usato una volta sola).
Map<String, int> assignStandardValue(Map<String, int> scores, String ability, int value) {
  final out = Map.of(scores);
  final old = out[ability];
  final holder = out.entries.where((e) => e.value == value && e.key != ability).firstOrNull?.key;
  out[ability] = value;
  if (holder != null) {
    if (old != null) {
      out[holder] = old;
    } else {
      out.remove(holder);
    }
  }
  return out;
}

/// Serie standard completa e valida (REG026).
bool standardScoresDone(Map<String, int> scores) =>
    isStandardArrayAssignment({for (final MapEntry(:key, :value) in scores.entries) ?Ast.byCode(key): value});

/// Punteggio finale: serie standard più l'aumento del background, fermato a 20 (REG054/REG053).
/// Con un aumento non ancora valido restano i punteggi della serie.
Map<String, int> scoresWithBackground(Map<String, int> scores, CompendiumEntry? bg, Map<String, int> increase) {
  if (bg == null || !backgroundIncreaseValid(bg, increase) || !standardScoresDone(scores)) return scores;
  final base = {for (final MapEntry(:key, :value) in scores.entries) Ast.byCode(key)!: value};
  final r = applyBackgroundIncrease(base, backgroundAbilities(bg.data['abilities']), {
    for (final MapEntry(:key, :value) in increase.entries) Ast.byCode(key)!: value,
  });
  return r == null ? scores : {for (final MapEntry(:key, :value) in r.scores.entries) key.code: value};
}
