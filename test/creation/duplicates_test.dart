// CREAZIONE — competenze doppie e scelte del 1° livello (30/12/2026, prompt creazione al 100%,
// Parti 1 e 2), sulla logica (creation_view.dart, creation_choices.dart, creation_prune.dart):
// Mago Sapiente, Ladro Criminale, Umano con Iniziato alla magia, Warlock con Patto del tomo,
// Monaco, ordini di Chierico e Druido, voci private tolte. Dati veri del compendio SRD.
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_choice.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft_codec.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_equipment.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_languages.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_prune.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_steps.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'creation_helpers.dart';

late CreationCatalog _srd;
late CreationCatalog _member;

CreationView _view(CreationDraft d, [CreationCatalog? c]) => CreationView(d, c ?? _srd);
List<String> _ids(CreationView v, CreationStep s) => [for (final c in v.choicesOf(s)) c.id];

void main() {
  setUpAll(() async {
    CreationCatalog cat(CompendiumData d) => CreationCatalog(d.byId.values);
    _srd = cat(await loadCompendium());
    _member = cat(await loadCompendium(member: true));
  });

  test('Mago Sapiente: Arcano e Storia dal background non si scelgono; se nascono dopo, il passo torna incompleto', () {
    final mage = const CreationDraft().withClass('CLS007').withPicks('classSkills', ['ABL003', 'ABL018']);
    expect(_view(mage).done, contains(CreationStep.classe));
    final v = _view(mage.withBackground('BCK013'));
    final skills = v.choice('classSkills')!;
    final gone = [for (final s in skills.from) if (v.takenBy(skills, s) != null) s];
    expect(gone.length, 2);
    expect(v.takenBy(skills, gone.first)!.source, GrantSource.background);
    expect(v.done, isNot(contains(CreationStep.classe)));
    expect(v.problems.map((p) => (p.choice.step, p.id, p.by!.source)), everyElement(predicate(((CreationStep, String, GrantSource) x) => x.$1 == CreationStep.classe && x.$3 == GrantSource.background)));
    expect(v.problems, isNotEmpty);
  });

  test('Ladro Criminale: gli arnesi da scasso doppi avvisano e non bloccano; lingua in più; Maestria solo su abilità possedute', () {
    var d = const CreationDraft().withClass('CLS006').withBackground('BCK005');
    var v = _view(d);
    expect(v.fixedDuplicates.map((x) => x.$1.id), ['TLS019']);
    expect(v.problems, isEmpty);
    expect(v.choice('classSkills')!.count, 4);
    final expertise = v.choicesOf(CreationStep.classe).firstWhere((c) => c.kind == ChoiceKind.expertise);
    expect(expertise.from.toSet(), v.skills, reason: 'solo quelle che ha già (ora: dal background)');
    d = d.withPicks('classSkills', ['ABL001']).withPicks(expertise.id, ['ABL001']);
    v = _view(d);
    expect(v.problems, isEmpty);
    // Tolta l'abilità, la Maestria resta scritta ma è da rifare (anche dopo la pulizia).
    v = _view(pruneDraft(d.withPicks('classSkills', const []), _srd));
    expect(v.problems.single.by, isNull);
    expect(v.done, isNot(contains(CreationStep.classe)));
    final lang = v.choicesOf(CreationStep.classe).firstWhere((c) => c.kind == ChoiceKind.language);
    expect(v.freeOf(lang), isNot(contains('LNG015')), reason: 'il Gergo ladresco lo ha già');
    expect(v.freeOf(lang), isNot(contains('LNG001')), reason: 'il Comune lo hanno tutti');
  });

  test('padronanza d\'armi: solo armi con competenza; il Barbaro solo da mischia', () {
    CreationChoice weapons(String cls) => _view(const CreationDraft().withClass(cls)).choices.firstWhere((c) => c.kind == ChoiceKind.weapon);
    bool any(CreationChoice c, bool Function(Map<String, Object?>) f) => c.from.any((w) => f(_srd.byId[w]!.data));
    expect(any(weapons('CLS001'), (d) => d['attackKind'] == 'ranged'), isFalse);
    expect(any(weapons('CLS005'), (d) => d['attackKind'] == 'ranged'), isTrue);
    expect(any(weapons('CLS006'), (d) => d['weaponCategory'] == 'martial' && !(d['properties'] as List).any(const ['WPP002', 'WPP004'].contains)), isFalse);
    expect([for (final c in ['CLS001', 'CLS005', 'CLS006', 'CLS009', 'CLS010']) weapons(c).count], [2, 3, 2, 2, 2]);
  });

  test('Umano: Iniziato alla magia una seconda volta solo con un\'altra lista', () {
    var d = const CreationDraft().withBackground('BCK013').withSpecies('SPC010').withPicks('species.feat', ['TLN048']);
    var v = _view(d);
    expect(v.takenBy(v.choice('species.feat')!, 'TLN048'), isNull, reason: 'ripetibile');
    final list = v.choice('speciesFeat.spellList')!;
    expect(v.takenBy(list, 'wizard')!.source, GrantSource.background);
    expect(_ids(v, CreationStep.specie), isNot(contains('speciesFeat.cantrips')), reason: 'prima la lista');
    d = d.withPicks(list.id, ['cleric']);
    v = _view(d);
    expect(v.choice('speciesFeat.cantrips')!.count, 2);
    expect(v.choice('speciesFeat.spell')!.count, 1);
    // Cambiando lista i trucchetti della vecchia spariscono dalla bozza.
    d = d.withPicks('speciesFeat.cantrips', v.choice('speciesFeat.cantrips')!.from.take(2).toList());
    expect(pruneDraft(d.withPicks(list.id, ['druid']), _srd).picks('speciesFeat.cantrips').length, lessThan(2));
    // Un talento non ripetibile già dato dal background non si prende di nuovo.
    v = _view(const CreationDraft().withBackground('BCK005').withSpecies('SPC010'));
    expect(v.takenBy(v.choice('species.feat')!, 'TLN005')!.source, GrantSource.background);
  });

  test('Warlock: solo le suppliche del 1° livello; il Patto del tomo chiede 3 trucchetti e 2 rituali', () {
    var d = const CreationDraft().withClass('CLS012');
    final inv = _view(d).choicesOf(CreationStep.classe).firstWhere((c) => c.kind == ChoiceKind.option);
    expect(inv.count, 1);
    expect(inv.from.toSet(), {'armorOfShadows', 'eldritchMind', 'pactOfTheBlade', 'pactOfTheChain', 'pactOfTheTome'});
    d = d.withPicks(inv.id, ['pactOfTheTome']);
    final v = _view(d);
    final cantrips = v.choice('class.pactOfTheTome_1_cantrip')!, rituals = v.choice('class.pactOfTheTome_1_spell_1')!;
    expect((cantrips.count, rituals.count), (3, 2));
    expect(rituals.from.every((s) => _srd.byId[s]!.data['ritual'] == true), isTrue);
    d = d.withPicks(cantrips.id, cantrips.from.take(3).toList());
    expect(pruneDraft(d.withPicks(inv.id, ['eldritchMind']), _srd).picks(cantrips.id), isEmpty, reason: 'tolta l\'opzione, vanno via anche le sue scelte');
  });

  test('Taumaturgo e Mago druidico danno un trucchetto; Bardo 3 strumenti, Monaco 1 che vale anche per il pacchetto', () {
    for (final (cls, option) in [('CLS003', 'thaumaturge'), ('CLS004', 'magician')]) {
      final d = const CreationDraft().withClass(cls);
      final order = _view(d).choicesOf(CreationStep.classe).firstWhere((c) => c.kind == ChoiceKind.option);
      final v = _view(d.withPicks(order.id, [option]));
      expect(v.choice('class.${option}_1_cantrip')!.count, 1);
    }
    expect(_view(const CreationDraft().withClass('CLS002')).choice('class.tools_1')!.count, 3);
    var monk = const CreationDraft().withClass('CLS008').withClassEquipment('a');
    final tools = _view(monk).choice('class.tools_1')!;
    expect(tools.count, 1);
    expect(classEquipmentLines(monk, _srd.byId['CLS008']!, _srd), isNull);
    monk = monk.withPicks(tools.id, [tools.from.first]);
    expect(classEquipmentLines(monk, _srd.byId['CLS008']!, _srd)!.map((l) => l.id), contains(tools.from.first));
  });

  test('voci private: tolte dalla bozza quando non si vedono più, il resto resta', () {
    final d = const CreationDraft().withClass('CLS007').withBackground('BCK900').withSpecies('SPC003').withPicks('book', ['SPL001', 'SPL900']);
    expect(pruneDraft(d, _member).picks('book'), ['SPL001', 'SPL900']);
    final clean = pruneDraft(d, _srd);
    expect(clean.backgroundId, isNull);
    expect(clean.picks('book'), ['SPL001']);
    expect((clean.classId, clean.speciesId), ('CLS007', 'SPC003'));
  });

  test('la bozza si scrive e si rilegge; una bozza vecchia o rovinata si legge ancora', () {
    final d = const CreationDraft().withClass('CLS008').withPicks('class.tools_1', ['TLS001']).withName('Prova').withStory('ideals', 'Testo');
    expect(draftToJson(draftFromJson(draftToJson(d))), draftToJson(d));
    final old = draftFromJson({'step': 6, 'classId': 'CLS007', 'book': ['SPL001'], 'choices': 'rovinato'});
    expect((old.step, old.classId, old.name), (6, 'CLS007', ''));
    expect(old.book, ['SPL001']);
    expect(old.choices, isEmpty);
  });

  test('d12 delle lingue standard: ogni numero ha la sua lingua, mai il Comune (SRD p. 20)', () {
    final out = [for (var i = 1; i <= 12; i++) rolledLanguage(_srd.ofType('language'), i)];
    expect(out, ['LNG008', 'LNG002', 'LNG009', 'LNG009', 'LNG003', 'LNG003', 'LNG004', 'LNG005', 'LNG006', 'LNG007', 'LNG007', 'LNG010']);
  });
}
