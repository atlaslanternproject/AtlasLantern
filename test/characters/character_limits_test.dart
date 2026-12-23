// F5.1 — limiti e identificativi. Se cambi un limite qui, cambialo anche nelle regole
// Firestore di F5.2. Se fallisce: character_limits.dart o item_ids.dart.
import 'package:atlaslantern_flutter/features/characters/domain/character_limits.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/item_ids.dart';
import 'package:flutter_test/flutter_test.dart';

import 'character_helpers.dart';

void main() {
  test('limiti attuali (gli stessi delle regole Firestore di F5.2)', () {
    expect(maxCharacters, 20);
    expect(maxCharacterNameLength, 40);
    expect(maxInventoryItems, 300);
    expect(maxItemQuantity, 9999);
    expect(maxCoinsPerType, 9999999);
  });

  test('identificativi: 10 caratteri, niente punti, tutti diversi', () {
    final ids = {for (var i = 0; i < 2000; i++) newItemId()};
    expect(ids.length, 2000);
    expect(ids.every(isValidItemId), isTrue);
    expect(isValidItemId('play.items'), isFalse);
  });

  test('quantità oltre il massimo: errore, il personaggio resta com\'era', () {
    final c = addFromCatalog(hero(), obj(arrows), quantity: maxItemQuantity, random: seeded());
    expect(() => addFromCatalog(c, obj(arrows)), throwsStateError);
    expect(c.play.items.values.single.quantity, maxItemQuantity);
  });
}
