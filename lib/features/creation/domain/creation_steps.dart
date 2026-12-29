// CREAZIONE GUIDATA — i dieci PASSI (mockup 04_taverna, ordine dell'SRD 5.2.1 p. 18–19:
// classe, origini con background, specie e lingue, poi caratteristiche) e quando un passo è
// completo. I passi 8–10 (Aspetto, Dettagli, Riepilogo con il salvataggio) sono "in arrivo".
// Un passo incompleto non blocca gli altri: si può tornare indietro e saltare avanti dalla barra.
// Solo Dart puro. Se un controllo è sbagliato: [stepDone].
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';
import 'creation_draft.dart';
import 'creation_equipment.dart';
import 'creation_options.dart';
import 'creation_spells.dart';

enum CreationStep {
  classe,
  background,
  specie,
  lingue,
  caratteristiche,
  equipaggiamento,
  incantesimi,
  aspetto,
  dettagli,
  riepilogo;

  /// Passi già pronti (gli altri si vedono nella barra ma non si aprono).
  bool get ready => index <= CreationStep.incantesimi.index;
}

/// Ultimo passo che si può aprire.
final CreationStep lastReadyStep = CreationStep.values.lastWhere((s) => s.ready);

/// Passo completo con le scelte della bozza [d]. [byId] = voci visibili per codice.
bool stepDone(CreationStep s, CreationDraft d, Map<String, CompendiumEntry> byId) {
  final cls = byId[d.classId];
  switch (s) {
    case CreationStep.classe:
      if (cls == null) return false;
      return d.classSkills.length == classSkillChoice(cls, byId.values).count;
    case CreationStep.background:
      final bg = byId[d.backgroundId];
      if (bg == null || creationUnusable(bg).isNotEmpty) return false;
      final tools = backgroundToolChoice(bg);
      return backgroundIncreaseValid(bg, d.bgIncrease) && (tools.length <= 1 || tools.contains(d.bgTool));
    case CreationStep.specie:
      final sp = byId[d.speciesId];
      if (sp == null || creationUnusable(sp).isNotEmpty) return false;
      final c = speciesChoices(sp, byId.values);
      bool ok(List<String> options, String? pick) => options.isEmpty || options.contains(pick);
      return ok(c.sizes, d.speciesSize) && ok(c.options, d.speciesOption) && ok(c.spellAbility, d.speciesSpellAbility) &&
          (c.skills == null || c.skills!.contains(d.speciesSkill));
    case CreationStep.lingue:
      return areValidStartingLanguages(d.languages, {for (final e in byId.values) if (e.type == 'language') e.id: e.data});
    case CreationStep.caratteristiche:
      return standardScoresDone(d.scores);
    case CreationStep.equipaggiamento:
      final bg = byId[d.backgroundId];
      if (cls == null || bg == null) return false;
      return classEquipmentDone(cls, d.classEquipment, d.classPicks, equipmentTools(byId.values)) &&
          backgroundEquipmentDone(bg, d.bgEquipment, d.bgPicks, d.bgTool);
    case CreationStep.incantesimi:
      return cls != null && spellsDone(d, cls, byId.values);
    default:
      return false;
  }
}
