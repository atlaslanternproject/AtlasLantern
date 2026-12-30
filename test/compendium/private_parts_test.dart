// PARTI DEL PACCHETTO PRIVATO nelle schermate pubbliche (29/12/2026, Parte 5). Voci FINTE.
// - il riquadro Multiverso c'è solo se chi guarda vede almeno un piano;
// - "Creature collegate": solo le creature che citano la voce in richiamataDa (testo o elenco);
// - campi delle voci private: intestazione italiana degli incantesimi, addestramento nelle
//   armature e aumento "senza competenza nei tiri salvezza" dei talenti, resistenze in elenco e
//   forme a scelta delle specie, sottoclassi che lanciano incantesimi da sole.
import 'package:atlaslantern_flutter/compendium/domain/compendium_category.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/library_grid.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_facts.dart';
import 'package:atlaslantern_flutter/compendium/presentation/feat_background_facts.dart';
import 'package:atlaslantern_flutter/compendium/presentation/monster/linked_creatures.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/regional_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

CompendiumEntry _e(String id, String type, Map<String, Object?> data) => CompendiumEntry.fromJson({
      'id': id, 'slug': 'prova.${id.toLowerCase()}', 'type': type, 'source': 'privato', 'status': 'approvata',
      'version': 1, 'name': {'it': 'Prova $id', 'en': 'Test $id'}, 'data': data,
    });

void main() {
  test('Multiverso: nascosto senza piani, visibile con un piano', () {
    expect(libraryCategories({}), isNot(contains(CompendiumCategory.multiverse)));
    expect(libraryCategories({CompendiumCategory.multiverse: 1}), contains(CompendiumCategory.multiverse));
    expect(libraryCategories({}), contains(CompendiumCategory.spells));
  });

  test('creature collegate da richiamataDa (testo o elenco)', () {
    final list = [
      _e('CRE901', 'monster', {'richiamataDa': 'SPL900'}),
      _e('CRE902', 'monster', {'richiamataDa': ['SCL900', 'SPL900']}),
      _e('CRE903', 'monster', {'richiamataDa': 'SPL901'}),
      _e('SPL902', 'spell', {'richiamataDa': 'SPL900'}),
    ];
    expect(creaturesCalledBy(list, 'SPL900').map((e) => e.id), ['CRE901', 'CRE902']);
    expect(creaturesCalledBy(list, 'SCL900').map((e) => e.id), ['CRE902']);
  });

  test('campi delle voci private', () async {
    final it = await AppLocalizations.delegate.load(const Locale('it'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    const f = AtlasFormats(RegionalSettings(), 'it');
    final spell = _e('SPL900', 'spell', {
      'level': 1, 'school': 'evocation', 'classes': ['wizard'], 'castingTime': 'action', 'range': {'kind': 'self'},
      'components': ['v', 'm'], 'material': 'a test', 'duration': 'Instantaneous', 'concentration': false, 'ritual': false,
      'materialIt': 'una prova', 'headerIt': {'castingTime': 'Azione finta', 'range': 'Portata finta', 'duration': 'Durata finta'},
    });
    final rows = {for (final (k, v) in entryFacts(it, spell, f)) k: v};
    expect(rows[it.compCastingTime], 'Azione finta');
    expect(rows[it.compRange], 'Portata finta');
    expect(rows[it.compDuration], 'Durata finta');
    expect(rows[it.compComponents], 'V, M (una prova)');
    final rowsEn = {for (final (k, v) in entryFacts(en, spell, f)) k: v};
    expect(rowsEn[en.compComponents], 'V, M (a test)');

    expect(featPrerequisiteText(it, {'level': 4, 'armorTraining': 'heavy'}), contains(it.compFeatArmorTraining('heavy')));
    expect(featIncreaseText(it, {'abilities': ['AST001'], 'options': [[1]], 'max': 20, 'onlyWithoutSaveProficiency': true}),
        endsWith(it.compFeatIncreaseNoSave));
  });
}
