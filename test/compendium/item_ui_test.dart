// Oggetti nella carta aperta (F4, 09/12/2026): dati (prezzo, cambio, peso in kg),
// pulsanti Usa / Aggiungi all'inventario / Preferito, pop-up "Accendi" con REG037.
// Se fallisce: compendium/presentation/item_facts.dart, browse/entry_viewer_actions.dart,
// browse/light_timer_popup.dart.
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/entry_viewer_actions.dart';
import 'package:atlaslantern_flutter/compendium/presentation/item_facts.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/auth/providers/guest_provider.dart';
import 'package:atlaslantern_flutter/features/characters/providers/character_providers.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/regional_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../rules/fondamenta_helpers.dart';

CompendiumEntry _torch() => CompendiumEntry(
      id: 'OBJ090', slug: 'item.torch', type: 'item', source: EntrySource.srd52,
      status: EntryStatus.approvata, version: 1, name: const {'it': 'Torcia', 'en': 'Torch'},
      data: const {
        'category': 'light', 'priceCp': 1, 'weightLb': 1, 'consumable': true, 'attunement': false,
        'light': {'minutes': 60, 'brightFt': 20, 'dimFt': 20, 'shape': 'radius'}, 'use': 'light',
      });

// Accesso fatto ma nessun personaggio: l'elenco dei personaggi è vuoto (senza Firebase).
Widget _app(Widget child) => ProviderScope(
      overrides: [
        currentUidProvider.overrideWithValue(null),
        isGuestProvider.overrideWithValue(false), // accesso fatto (ospiti: guest_library_test.dart)
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );

void main() {
  test('dati del forziere: prezzo, cambio e peso in kg', () async {
    final l10n = await l10nFor('it');
    final chest = packEntries('objects_srd.json', 'item').firstWhere((e) => e.id == 'OBJ047');
    final facts = Map.fromEntries(itemFacts(l10n, chest, const AtlasFormats(RegionalSettings(), 'it'))
        .map((r) => MapEntry(r.$1, r.$2)));
    expect(facts[l10n.compItemPrice], '5 mo');
    expect(facts[l10n.compItemExchange], '0,5 mp · 50 ma · 500 mr');
    expect(facts[l10n.compItemWeight], '12,5 kg');
    expect(facts[l10n.compItemCategoryLabel], 'Contenitore');
  });

  testWidgets('torcia: Accendi apre il contatore, promemoria e poi si spegne', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(_app(EntryViewerActions(entry: _torch())));
    expect(find.text('Aggiungi all\'inventario'), findsOneWidget);
    await t.tap(find.byKey(const Key('viewer-use')));
    await t.pumpAndSettle();
    expect(find.text('Resta: 1 ora'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await t.tap(find.byKey(const Key('light-pass')));
      await t.pump();
    }
    expect(find.text('Resta: 10 minuti'), findsOneWidget);
    expect(find.byKey(const Key('light-reminder')), findsOneWidget);
    await t.tap(find.byKey(const Key('light-pass')));
    await t.pump();
    expect(find.text('Si è spenta.'), findsOneWidget);
    expect(find.byKey(const Key('light-pass')), findsNothing);
  });

  // Da F5.5 "Aggiungi all'inventario" funziona: senza personaggi spiega di crearne uno.
  testWidgets('oggetto senza uso: niente pulsante Usa; senza personaggi spiega di crearne uno', (t) async {
    SharedPreferences.setMockInitialValues({});
    final chest = packEntries('objects_srd.json', 'item').firstWhere((e) => e.id == 'OBJ047');
    await t.pumpWidget(_app(EntryViewerActions(entry: chest)));
    expect(find.byKey(const Key('viewer-use')), findsNothing);
    await t.tap(find.byKey(const Key('viewer-add')));
    await t.pumpAndSettle();
    expect(find.textContaining('serve un personaggio'), findsOneWidget);
  });
}
