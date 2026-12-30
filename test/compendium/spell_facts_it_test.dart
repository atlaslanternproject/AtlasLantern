// Schede degli incantesimi in italiano (30/12/2026): con l'app in italiano nessuno dei 339
// incantesimi pubblici mostra parole inglesi o "—" nelle righe Tempo di lancio, Gittata,
// Componenti e Durata (testi dall'SRD italiano: headerIt, materialIt, castingTriggerIt);
// con l'app in inglese cambiano solo le gittate che mancavano (miglia, illimitata, vista).
// Misure dentro materiali e condizioni secondo Torre > Lingua. Se fallisce: presentation/entry_facts.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_facts.dart';
import 'package:atlaslantern_flutter/core/format/atlas_formats.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/regional_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final _english = RegExp(r'\b(minutes?|hours?|days?|Instantaneous|Until|dispelled|which|you|your|feet|foot|worth|GP|the|of|and|or|with|Special)\b');
const _missingRange = {'SPL135', 'SPL308', 'SPL340', 'SPL355', 'SPL356', 'SPL153', 'SPL310'};

void main() {
  late AppLocalizations it, en;
  final spells = CompendiumPack.fromJson(jsonDecode(File('assets/compendium/spells_srd.json').readAsStringSync()) as Map<String, Object?>).entries;
  setUpAll(() async {
    it = await AppLocalizations.delegate.load(const Locale('it'));
    en = await AppLocalizations.delegate.load(const Locale('en'));
  });
  Map<String, String> facts(AppLocalizations l, CompendiumEntry e, {String unit = lengthMeters}) =>
      {for (final (k, v) in entryFacts(l, e, AtlasFormats(RegionalSettings(lengthUnit: unit), l.localeName))) k: v};

  test('in italiano: 339 incantesimi senza parole inglesi né "—"', () {
    expect(spells, hasLength(339));
    final bad = <String>[];
    for (final e in spells) {
      final f = facts(it, e);
      for (final k in [it.compCastingTime, it.compRange, it.compComponents, it.compDuration]) {
        if (_english.hasMatch(f[k]!) || f[k]!.contains('—')) bad.add('${e.id} $k: ${f[k]}');
      }
    }
    expect(bad, isEmpty);
  });

  test('in italiano: durata senza "concentrazione" (ha la sua riga), gittate in km, illimitata e vista', () {
    CompendiumEntry s(String id) => spells.firstWhere((e) => e.id == id);
    expect(facts(it, s('SPL065'))[it.compDuration], 'fino a 1 ora', reason: 'concentrazione nella sua riga');
    expect(facts(it, s('SPL135'))[it.compRange], '1,5 km');
    expect(facts(it, s('SPL308'))[it.compRange], '800 km', reason: 'numero dell\'SRD italiano');
    expect(facts(it, s('SPL308'), unit: lengthFeet)[it.compRange], '500 mi');
    expect(facts(it, s('SPL153'))[it.compRange], it.compRangeUnlimited);
    expect(facts(it, s('SPL310'))[it.compRange], it.compRangeSight);
    // Misure nella condizione della reazione e nei materiali: Torre > Lingua.
    expect(facts(it, s('SPL136'))[it.compCastingTime], contains('18 metri'));
    expect(facts(it, s('SPL136'), unit: lengthFeet)[it.compCastingTime], contains('60 piedi'));
    expect(facts(it, s('SPL213'), unit: lengthFeet)[it.compComponents], contains('3 × 2 × 2 piedi'));
  });

  test('in inglese non cambia niente, tranne le gittate che mancavano', () {
    for (final e in spells) {
      final d = e.data;
      final f = facts(en, e);
      final cast = switch (d['castingTime']) {
        'action' => en.compActionAction,
        'bonusAction' => en.compActionBonus,
        'reaction' => en.compActionReaction,
        final o => '$o',
      };
      expect(f[en.compCastingTime], d['castingTrigger'] == null ? cast : '$cast, ${d['castingTrigger']}', reason: e.id);
      expect(f[en.compDuration], '${d['duration']}', reason: e.id);
      expect(f[en.compComponents]!.contains('(') == (d['material'] != null), isTrue, reason: e.id);
      if (d['material'] != null) expect(f[en.compComponents], endsWith('(${d['material']})'), reason: e.id);
      expect(f[en.compRange] == '—', isFalse, reason: e.id);
      if (_missingRange.contains(e.id)) expect(f[en.compRange], isNot(en.compRangeSpecial), reason: e.id);
    }
  });
}
