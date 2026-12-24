// Background SRD 5.2.1 (24/12/2026): i 4 dell'SRD (Accolito, Criminale, Sapiente, Soldato),
// collegati alle voci esistenti (caratteristiche, talento, abilità, strumento, equipaggiamento),
// icone scure e chiare, voci da approvare (solo Revisione, mai agli ospiti) e righe della scheda.
// Se fallisce: tool/compendium/source/backgrounds/ e dart run tool/build_compendium.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_category.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_facts.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/item_icon.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/regional_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../rules/fondamenta_helpers.dart';
import '../equipment/equipment_helpers.dart';

/// Tutte le voci di un pacchetto vero, di ogni tipo.
List<CompendiumEntry> packAll(String file) =>
    CompendiumPack.fromJson(jsonDecode(File('assets/compendium/$file').readAsStringSync()) as Map<String, Object?>).entries;

void main() {
  final bgs = packEntries('backgrounds_srd.json', 'background');
  final all = {
    for (final f in ['objects_srd.json', 'tools_srd.json', 'weapons_srd.json', 'rules_srd.json', 'feats_srd.json'])
      for (final e in packAll(f)) e.id: e,
  };

  test('4 background come l\'SRD, nella categoria Background', () {
    expect(bgs.map((e) => e.id), ['BCK001', 'BCK005', 'BCK013', 'BCK015']);
    expect(bgs.map((e) => e.name['it']), ['Accolito', 'Criminale', 'Sapiente', 'Soldato']);
    expect(bgs.every((e) => CompendiumCategory.of(e) == CompendiumCategory.backgrounds), isTrue);
    expectFolderSource('backgrounds', bgs);
  });

  test('collegamenti: tre caratteristiche, un talento Origini, due abilità, voci esistenti e approvate', () {
    for (final b in bgs) {
      final d = b.data;
      expect((d['abilities'] as List).length, 3, reason: b.id);
      final feat = all[(d['feat'] as Map)['id']]!;
      expect(feat.data['category'], 'origin', reason: b.id);
      expect((d['skills'] as List).every((s) => all[s]?.type == 'skill'), isTrue, reason: b.id);
      for (final l in b.links) {
        expect(all[l], isNotNull, reason: '${b.id}: $l');
        if (!l.startsWith('TLN')) expect(all[l]!.isApproved, isTrue, reason: '${b.id}: $l non approvato');
      }
      expect(((d['equipment'] as Map)['b'] as Map)['gp'], 50, reason: b.id);
      for (final light in [false, true]) {
        expect(File(itemIconAsset(b.id, light: light)).existsSync(), isTrue, reason: '${b.id} light=$light');
      }
    }
  });

  // Approvate dal proprietario il 24/12/2026 (con le regole REG051-055).
  test('approvate il 24/12/2026: le vede anche un ospite', () async {
    final rules = packEntries('rules_srd.json', 'rule').where((e) => ['REG054', 'REG055'].contains(e.id)).toList();
    expect(rules.length, 2);
    expectAllApproved([...bgs, ...rules]);
    final guest = await guestIds();
    expect(guest.where((id) => id.startsWith('BCK')).length, 4);
    expect(guest.containsAll({'REG054', 'REG055'}), isTrue);
  });

  test('scheda: caratteristiche, talento, abilità, strumento, equipaggiamento A e B', () async {
    final l10n = await l10nFor('it');
    const f = AtlasFormats(RegionalSettings(), 'it');
    String? nameOf(String id) => all[id]?.name['it'];
    final soldier = {for (final (k, v) in entryFacts(l10n, bgs.last, f, nameOf: nameOf)) k: v};
    expect(soldier['Punteggi di caratteristica'], 'Forza, Destrezza, Costituzione');
    expect(soldier['Talento'], 'Aggressore selvaggio');
    expect(soldier['Competenze nelle abilità'], 'Atletica, Intimidire');
    expect(soldier['Competenza negli strumenti'], startsWith('uno a scelta tra Gioco, dadi / '));
    expect(soldier['Equipaggiamento A'], 'Lancia, Arco corto, 20 × Frecce, lo stesso scelto sopra, Borsa del guaritore, Faretra, Abiti da viaggiatore, 14 mo');
    expect(soldier['Equipaggiamento B'], '50 mo');
    final acolyte = {for (final (k, v) in entryFacts(l10n, bgs.first, f, nameOf: nameOf)) k: v};
    expect(acolyte['Talento'], 'Iniziato alla magia (Chierico)');
  });
}
