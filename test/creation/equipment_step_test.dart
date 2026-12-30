// CREAZIONE GUIDATA — passo 6 Equipaggiamento (29/12/2026): pacchetti della classe (REG070) e del
// background (REG055) dai dati, voci a scelta dalle voci visibili, nomi e mai codici, oggetti
// senza scheda con il loro nome, classe privata solo per chi è nel gruppo.
import 'dart:convert';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_equipment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'creation_helpers.dart';

late CompendiumData _plain;
late CompendiumData _member;

Map<String, Object> _draft(Map<String, Object?> d) => {creationDraftKey: jsonEncode({'step': 5, ...d})};

void main() {
  setUpAll(() async {
    _plain = await loadCompendium();
    _member = await loadCompendium(member: true);
  });

  test('una scelta al suo posto, le altre restano', () {
    expect(setEquipmentPick(const [], 1, 'X'), ['', 'X']);
    expect(setEquipmentPick(const ['A', 'B'], 0, 'C'), ['C', 'B']);
  });

  testWidgets('Chierico + Accolito: A con il simbolo sacro da scegliere in entrambi, poi Avanti', (t) async {
    await pumpCreation(t, _plain, prefs: _draft({'classId': 'CLS003', 'backgroundId': 'BCK001'}));
    expect(find.textContaining('110 mo'), findsOneWidget);
    expect(await nextAction(t), isNull);
    await tapKey(t, 'creation-class-eq-a');
    expect(find.textContaining('Simbolo sacro, amuleto o Simbolo sacro, emblema'), findsOneWidget);
    expect(find.textContaining('OBJ'), findsNothing);
    await tapKey(t, 'creation-class-eq-pick-0-OBJ083');
    await tapKey(t, 'creation-bg-eq-a');
    expect(await nextAction(t), isNull, reason: 'manca il simbolo sacro del background');
    await tapKey(t, 'creation-bg-eq-pick-0-OBJ082');
    expect(await nextAction(t), isNotNull);
    await tapKey(t, 'creation-bg-eq-b');
    expect(await nextAction(t), isNotNull, reason: '50 mo: niente da scegliere');
  });

  testWidgets('Bardo: lo strumento musicale fra gli strumenti visibili', (t) async {
    await pumpCreation(t, _plain, prefs: _draft({'classId': 'CLS002', 'backgroundId': 'BCK005', 'bgEquipment': 'b'}));
    await tapKey(t, 'creation-class-eq-a');
    expect(find.byKey(const Key('creation-class-eq-pick-0-TLS032')), findsOneWidget);
    expect(find.byKey(const Key('creation-class-eq-pick-0-TLS019')), findsNothing);
    expect(await nextAction(t), isNull);
    await tapKey(t, 'creation-class-eq-pick-0-TLS032');
    expect(await nextAction(t), isNotNull);
  });

  testWidgets('Guerriero: tre pacchetti; Soldato: il gioco è lo strumento scelto nel background', (t) async {
    await pumpCreation(t, _plain, prefs: _draft({'classId': 'CLS005', 'backgroundId': 'BCK015', 'bgTool': 'TLS021'}));
    expect(find.byKey(const Key('creation-class-eq-c')), findsOneWidget);
    await tapKey(t, 'creation-bg-eq-a');
    expect(find.textContaining('Gioco, dadi'), findsOneWidget);
  });

  testWidgets('classe privata (copia del Mago) solo nel gruppo: libro con il suo nome', (t) async {
    await pumpCreation(t, _member, prefs: _draft({'classId': 'CLS900', 'backgroundId': 'BCK900'}));
    await tapKey(t, 'creation-class-eq-a');
    expect(find.textContaining('Libro degli incantesimi'), findsOneWidget);
    await pumpCreation(t, _plain, prefs: _draft({'classId': 'CLS900', 'backgroundId': 'BCK001'}));
    expect(find.byKey(const Key('creation-class-eq-a')), findsNothing);
    expect(find.text('Prima scegli: Classe.'), findsOneWidget);
  });

  for (final light in [false, true]) {
    testWidgets('320 px con testo al 200%, ${light ? 'chiaro' : 'scuro'}', (t) async {
      await pumpCreation(t, _plain,
          prefs: _draft({'classId': 'CLS003', 'backgroundId': 'BCK001'}), size: const Size(320, 900), text: 2, light: light);
      await tapKey(t, 'creation-class-eq-a');
      await tapKey(t, 'creation-class-eq-pick-0-OBJ084');
      expect(t.takeException(), isNull);
    });
  }
}
